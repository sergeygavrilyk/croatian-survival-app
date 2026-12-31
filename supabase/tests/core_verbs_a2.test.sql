-- =====================================================================
-- Тести: базові дієслова в уроках A2 і htjeti в A0 · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261223_core_verbs_a2.sql і 20261223_core_verbs_reading_known.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp table plan (lvl text, n int, lemma text, kind text, total int);
insert into plan values
  ('A0', 51, 'htjeti', 'meaning', 25),
  ('A2', 1, 'razmišljati', 'meaning', 23),
  ('A2', 7, 'preporučivati', 'meaning', 22),
  ('A2', 8, 'posuđivati', 'meaning', 23),
  ('A2', 10, 'ispunjavati', 'meaning', 22),
  ('A2', 19, 'smanjiti', 'type', 22),
  ('A2', 20, 'ostajati', 'meaning', 23),
  ('A2', 21, 'primijetiti', 'type', 21),
  ('A2', 23, 'lagati', 'type', 23),
  ('A2', 26, 'opraštati', 'meaning', 22),
  ('A2', 26, 'šutjeti', 'type', 22),
  ('A2', 27, 'dokazati', 'meaning', 22),
  ('A2', 30, 'dovršiti', 'meaning', 23),
  ('A2', 31, 'kontaktirati', 'choose', 22),
  ('A2', 32, 'obavještavati', 'meaning', 22),
  ('A2', 33, 'dogovarati', 'meaning', 22),
  ('A2', 34, 'isplatiti', 'type', 25),
  ('A2', 35, 'odbijati', 'meaning', 22),
  ('A2', 36, 'upravljati', 'choose', 23),
  ('A2', 36, 'ulagati', 'meaning', 23),
  ('A2', 38, 'naplaćivati', 'meaning', 22),
  ('A2', 40, 'izračunati', 'type', 22),
  ('A2', 43, 'liječiti', 'type', 23),
  ('A2', 45, 'izbjeći', 'type', 22),
  ('A2', 51, 'kršiti', 'type', 22),
  ('A2', 52, 'prelaziti', 'meaning', 22),
  ('A2', 56, 'maknuti', 'meaning', 21),
  ('A2', 57, 'štetiti', 'type', 23),
  ('A2', 57, 'spašavati', 'meaning', 23),
  ('A2', 60, 'saznati', 'choose', 22),
  ('A2', 61, 'pretpostaviti', 'meaning', 22),
  ('A2', 62, 'opisivati', 'type', 22),
  ('A2', 65, 'tvrditi', 'meaning', 21),
  ('A2', 66, 'proizvoditi', 'type', 22),
  ('A2', 71, 'održavati', 'meaning', 22),
  ('A2', 76, 'isporučiti', 'meaning', 22),
  ('A2', 78, 'razlikovati se', 'choose', 21),
  ('A2', 79, 'postizati', 'meaning', 22),
  ('A2', 80, 'zamisliti', 'type', 21),
  ('A2', 81, 'predomisliti se', 'choose', 21),
  ('A2', 82, 'dopuštati', 'meaning', 22),
  ('A2', 82, 'zabraniti', 'choose', 22),
  ('A2', 83, 'ovisiti', 'type', 21);
create temp view les as
  select l.id, l.level_code lvl, substring(l.title_ua from '^Урок ([0-9]+):')::int n, l.estimated_minutes
    from public.lessons l where l.status = 'PUBLISHED' and l.level_code in ('A0', 'A1', 'A2');
create temp view wrd as
  select les.lvl, les.n, li.order_index, li.target_skill, x.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'lexeme' join public.lexemes x on x.id = li.item_id;
create temp view exs as
  select les.lvl, les.n, li.required, e.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'exercise' join public.exercises e on e.id = li.item_id;

select pg_temp.ok((select count(*) from plan) = 43 and (select count(distinct (lvl, n)) from plan) = 39, '43 дієслова в 39 уроках');
select pg_temp.ok(not exists (select 1 from plan p where (select count(*) from wrd where wrd.lvl = p.lvl and wrd.n = p.n and wrd.lemma = p.lemma
     and wrd.status = 'PUBLISHED' and wrd.part_of_speech = 'verb' and wrd.target_skill = 'vocabulary') <> 1), 'кожне дієслово — у своєму уроці, один раз');
select pg_temp.ok(not exists (select 1 from plan p where (select count(*) from wrd where wrd.lvl = p.lvl and wrd.n = p.n) <> p.total) and (select max(total) from plan) <= 25,
  'слів в уроці — за планом, не більше 25');
select pg_temp.ok(not exists (select 1 from plan p join public.lexemes x on x.lemma = p.lemma where x.cefr <> p.lvl), 'рівень слова — рівень уроку');
select pg_temp.ok((select array_agg(p.lemma || ' ' || wrd.lvl || '/' || wrd.n order by wrd.n) from plan p join wrd on wrd.lemma = p.lemma and (wrd.lvl, wrd.n) <> (p.lvl, p.n))
    = array['htjeti A1/79'],
  'повторюється лише htjeti (A0 51 і модальні в A1)');
select pg_temp.ok(not exists (select 1 from plan p where (select count(*) from exs join public.lexemes x on x.id = exs.lexeme_id
     where exs.lvl = p.lvl and exs.n = p.n and x.lemma = p.lemma and exs.status = 'PUBLISHED' and exs.required
       and exs.exercise_type = case p.kind when 'type' then 'type_answer' else 'multiple_choice' end
       and exs.correct_answer = case p.kind when 'meaning' then x.ukrainian_translation else x.lemma end) <> 1), 'на кожне дієслово — одна вправа з правильною відповіддю');
select pg_temp.ok(not exists (select 1 from les join (select distinct lvl, n from plan) p using (lvl, n)
   where les.estimated_minutes <> case les.lvl when 'A2' then 20 else 15 end or (select count(*) from exs where exs.lvl = les.lvl and exs.n = les.n and required and status = 'PUBLISHED') <> 15), 'у кожному уроці 15 обов''язкових вправ, час уроку не змінився');
select pg_temp.ok(not exists (select 1 from exs join plan p using (lvl, n) join public.lexemes x on x.id = exs.lexeme_id and x.lemma = p.lemma where exercise_type = 'multiple_choice'
     and (jsonb_array_length(options) <> 4 or not options ? correct_answer or (select count(distinct o) from jsonb_array_elements_text(options) o) <> 4)), 'вибір: 4 різні варіанти, серед них правильний');
select pg_temp.ok((select examples from public.lexemes where lemma = 'razmišljati') = '["Razmišljamo o ljetovanju na otoku."]'::jsonb
  and (select examples from public.lexemes where lemma = 'proizvoditi') = '["U Istri proizvode odlično maslinovo ulje."]'::jsonb
  and (select ukrainian_translation from public.lexemes where lemma = 'prelaziti') = 'переходити; перетинати', 'приклади — за темою уроку, переклад prelaziti — точніший');
select pg_temp.ok((select count(*) from public.content_versions where change_reason = 'core_verbs a2: стара версія') = 39
  and (select count(*) from public.content_versions where change_reason = 'core_verbs a2: слово — стара версія') = 43, 'старі версії 39 уроків і 43 слів — у content_versions, без повторів');
select pg_temp.ok((select count(*) from public.content_versions v, jsonb_array_elements(v.payload -> 'items') i
     join public.exercises e on e.id = (i ->> 'item_id')::uuid and e.status = 'DEPRECATED'
    where v.change_reason = 'core_verbs a2: стара версія' and i ->> 'item_type' = 'exercise') = 48, '48 старих вправ — DEPRECATED, не видалено (43 цього пакета + 3 в уроці 66, 20270103, + 2 в уроці 57, 20270104, замінені вправами про картину)');

-- знайомі слова в текстах для читання
create temp view old as
  select v.entity_id id, v.payload from public.content_versions v where v.entity_type = 'reading_text' and v.change_reason like 'core_verbs_reading_known 2026-12-22:%';
select pg_temp.ok((select count(*) from old) = (select count(distinct id) from old)
  and (select count(*) from old join public.reading_texts r on r.id = old.id where r.known_ratio > (old.payload ->> 'known_ratio')::numeric) = 27
  and not exists (select 1 from old join public.reading_texts r on r.id = old.id where r.known_ratio < (old.payload ->> 'known_ratio')::numeric or r.known_ratio > 1),
  'частка знайомих слів зросла у 24 текстах (і ще в RD-A2-017 — zrak, 20270106, RD-A2-025 і RD-A2-035 — potreban, kazati, 20270109) і ніде не зменшилась; стара версія — без повторів');
select pg_temp.ok(not exists (select 1 from public.reading_texts r, jsonb_array_elements(r.glossary) e join plan p on p.lemma = lower(e ->> 'lemma')
   where r.status = 'PUBLISHED' and e -> 'lesson' is distinct from 'true'::jsonb), 'дієслова уроків у словничках — з позначкою «з уроків»');
select pg_temp.ok(not exists (select 1 from old join public.reading_texts r on r.id = old.id
   where (select jsonb_agg(e - 'lesson' order by i) from jsonb_array_elements(r.glossary) with ordinality x(e, i))
      is distinct from (select jsonb_agg(e - 'lesson' order by i) from jsonb_array_elements(old.payload -> 'glossary') with ordinality x(e, i))),
  'у словничках змінилась лише позначка «з уроків»');

select 'ALL TESTS PASSED' as result;
rollback;

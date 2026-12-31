-- =====================================================================
-- Тести: базові дієслова в уроках A0 і A1 · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261223_core_verbs_a0_a1.sql.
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
  ('A0', 10, 'značiti', 'meaning', 25),
  ('A0', 24, 'moći', 'meaning', 24),
  ('A0', 24, 'morati', 'choose', 24),
  ('A0', 30, 'dobiti', 'choose', 25),
  ('A0', 35, 'pričati', 'meaning', 24),
  ('A0', 47, 'držati', 'type', 23),
  ('A0', 48, 'koristiti', 'meaning', 23),
  ('A0', 53, 'popiti', 'choose', 24),
  ('A0', 54, 'napraviti', 'meaning', 24),
  ('A0', 57, 'kupovati', 'meaning', 22),
  ('A0', 62, 'hodati', 'meaning', 24),
  ('A0', 70, 'dogoditi se', 'meaning', 24),
  ('A1', 7, 'uživati', 'choose', 21),
  ('A1', 11, 'pripremiti', 'choose', 21),
  ('A1', 13, 'birati', 'meaning', 21),
  ('A1', 15, 'donositi', 'choose', 21),
  ('A1', 16, 'oprati', 'type', 21),
  ('A1', 18, 'skuhati', 'meaning', 20),
  ('A1', 27, 'izabrati', 'meaning', 21),
  ('A1', 34, 'letjeti', 'type', 21),
  ('A1', 40, 'iznajmljivati', 'meaning', 20),
  ('A1', 42, 'stavljati', 'meaning', 21),
  ('A1', 45, 'riješiti', 'choose', 21),
  ('A1', 49, 'otvarati', 'meaning', 21),
  ('A1', 49, 'zatvarati', 'choose', 21),
  ('A1', 50, 'voditi', 'meaning', 22),
  ('A1', 50, 'graditi', 'type', 22),
  ('A1', 52, 'pokušati', 'meaning', 21),
  ('A1', 54, 'zaraditi', 'meaning', 18),
  ('A1', 54, 'zarađivati', 'choose', 18),
  ('A1', 55, 'pokazivati', 'meaning', 20),
  ('A1', 60, 'puniti', 'meaning', 21),
  ('A1', 62, 'slati', 'choose', 19),
  ('A1', 68, 'osjetiti', 'choose', 21),
  ('A1', 72, 'kontrolirati', 'meaning', 21),
  ('A1', 78, 'radovati se', 'type', 21),
  ('A1', 80, 'sresti', 'meaning', 21),
  ('A1', 83, 'zabaviti se', 'meaning', 21),
  ('A1', 88, 'posjećivati', 'choose', 21),
  ('A1', 92, 'istražiti', 'meaning', 21),
  ('A1', 93, 'skakati', 'type', 21),
  ('A1', 102, 'rasti', 'type', 21),
  ('A1', 103, 'davati', 'type', 22),
  ('A1', 105, 'pamtiti', 'choose', 22),
  ('A1', 105, 'shvatiti', 'meaning', 22),
  ('A1', 106, 'dobivati', 'meaning', 20),
  ('A1', 111, 'očekivati', 'choose', 21);
create temp view les as
  select l.id, l.level_code lvl, substring(l.title_ua from '^Урок ([0-9]+):')::int n, l.estimated_minutes
    from public.lessons l where l.status = 'PUBLISHED' and l.level_code in ('A0', 'A1')
     and exists (select 1 from public.units cu join public.modules cm on cm.id = cu.module_id where cu.id = l.unit_id and cm.track = 'core');
create temp view wrd as
  select les.lvl, les.n, li.order_index, li.target_skill, x.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'lexeme' join public.lexemes x on x.id = li.item_id;
create temp view exs as
  select les.lvl, les.n, li.required, e.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'exercise' join public.exercises e on e.id = li.item_id;

select pg_temp.ok((select count(*) from plan) = 47 and (select count(distinct (lvl, n)) from plan) = 42, '47 дієслів у 42 уроках');
select pg_temp.ok(not exists (select 1 from plan p where (select count(*) from wrd where wrd.lvl = p.lvl and wrd.n = p.n and wrd.lemma = p.lemma
     and wrd.status = 'PUBLISHED' and wrd.part_of_speech = 'verb' and wrd.target_skill = 'vocabulary') <> 1), 'кожне дієслово — у своєму уроці, один раз');
select pg_temp.ok(not exists (select 1 from plan p where (select count(*) from wrd where wrd.lvl = p.lvl and wrd.n = p.n) <> p.total) and (select max(total) from plan) <= 25,
  'слів в уроці — за планом, не більше 25');
select pg_temp.ok(not exists (select 1 from plan p join public.lexemes x on x.lemma = p.lemma where x.cefr <> p.lvl), 'рівень слова — рівень уроку');
select pg_temp.ok((select array_agg(p.lemma || ' ' || wrd.lvl || '/' || wrd.n order by wrd.n) from plan p join wrd on wrd.lemma = p.lemma and (wrd.lvl, wrd.n) <> (p.lvl, p.n))
    = array['morati A1/56', 'moći A1/79'],
  'повторюються лише moći й morati (A0 24 і модальні в A1)');
select pg_temp.ok(not exists (select 1 from plan p where (select count(*) from exs join public.lexemes x on x.id = exs.lexeme_id
     where exs.lvl = p.lvl and exs.n = p.n and x.lemma = p.lemma and exs.status = 'PUBLISHED' and exs.required
       and exs.exercise_type = case p.kind when 'type' then 'type_answer' else 'multiple_choice' end
       and exs.correct_answer = case p.kind when 'meaning' then x.ukrainian_translation else x.lemma end) <> 1), 'на кожне дієслово — одна вправа з правильною відповіддю');
select pg_temp.ok(not exists (select 1 from les join (select distinct lvl, n from plan) p using (lvl, n)
   where les.estimated_minutes <> 15 or (select count(*) from exs where exs.lvl = les.lvl and exs.n = les.n and required and status = 'PUBLISHED') <> 15), 'у кожному уроці 15 обов''язкових вправ і 15 хв');
select pg_temp.ok(not exists (select 1 from exs join plan p using (lvl, n) join public.lexemes x on x.id = exs.lexeme_id and x.lemma = p.lemma where exercise_type = 'multiple_choice'
     and (jsonb_array_length(options) <> 4 or not options ? correct_answer or (select count(distinct o) from jsonb_array_elements_text(options) o) <> 4)), 'вибір: 4 різні варіанти, серед них правильний');
select pg_temp.ok((select count(*) from public.lexemes where lemma in ('slati', 'stavljati', 'skuhati') and source = 'claude_core_verbs_a0_a1' and register = 'standard' and regionality = 'general'
     and usage_tags = '{}' and forms ? 'aspect' and forms ? 'pair') = 3, '3 нові слова: мітки, вид, видова пара');
select pg_temp.ok((select examples from public.lexemes where lemma = 'pripremiti') = '["Moram pripremiti doručak."]'::jsonb
  and (select examples ->> 1 from public.lexemes where lemma = 'zabaviti se') = 'Dobro smo se zabavili na koncertu.', 'pripremiti й zabaviti se: приклади виправлено');
select pg_temp.ok((select count(*) from public.content_versions where change_reason = 'core_verbs a0–a1: стара версія') = 42
  and (select count(*) from public.content_versions where change_reason = 'core_verbs a0–a1: слово — стара версія') = 44, 'старі версії 42 уроків і 44 слів — у content_versions, без повторів');
select pg_temp.ok((select count(*) from public.content_versions v, jsonb_array_elements(v.payload -> 'items') i
     join public.exercises e on e.id = (i ->> 'item_id')::uuid and e.status = 'DEPRECATED'
    where v.change_reason = 'core_verbs a0–a1: стара версія' and i ->> 'item_type' = 'exercise') = 52, '52 старі вправи — DEPRECATED, не видалено (47 + 2 замінено вправами про фото в уроці 93, 20270104, + 3 в уроках A0 10 і A1 111, 20270109)');

select 'ALL TESTS PASSED' as result;
rollback;

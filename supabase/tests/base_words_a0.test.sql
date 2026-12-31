-- =====================================================================
-- Тести: слова бази A0 в уроках A0 · 2026-12-31
-- Запускати ПІСЛЯ supabase/data_fixes/20270109_1_base_words_a0.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

-- Слово («kod|preposition» — однакова лема) → урок
create temp table plan (n int, word text);
insert into plan select n, w from (values
  (3, array['imam pitanje', 'još jednom']), (4, array['izvoli', 'nema veze']), (5, array['se', 'a']), (6, array['netko', 'nitko', 'i']),
  (7, array['li', 'jer', 'ništa', 'misliti']), (8, array['život', 'otići']), (10, array['kazati', 'o', 'jako']), (11, array['u', 'na', 'tu', 'izlaz']),
  (15, array['za', 's', 'nemati', 'ostali']), (16, array['samo trenutak', 'opet', 'siguran']), (17, array['od', 'do']), (18, array['mnogi']),
  (19, array['tko je zadnji', 'pa']), (20, array['po']), (21, array['dio', 'mnogo', 'oko|preposition']), (23, array['jeftin', 'treba mi']),
  (25, array['spavati', 'često', 'nikad']), (26, array['pola sata']), (27, array['svaki']), (29, array['kad', 'bez', 'zbog']), (50, array['pojesti']),
  (58, array['sviđati se']), (59, array['drugačiji']), (60, array['nego', 'moguć']), (61, array['gledati']), (63, array['zatvoren']), (65, array['preko']),
  (66, array['internet']), (68, array['hitan', 'kod|preposition']), (69, array['neka']), (71, array['događati se', 'moliti']), (73, array['potreban'])) t(n, ws), unnest(ws) w;

create temp view les as
  select l.id, l.level_code lvl, substring(l.title_ua from '^Урок ([0-9]+):')::int n from public.lessons l
    join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id and m.track = 'core'
   where l.status = 'PUBLISHED' and l.level_code in ('A0', 'A1');
create temp view wrd as
  select les.id lesson_id, les.lvl, les.n, li.target_skill, x.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'lexeme' join public.lexemes x on x.id = li.item_id;
create temp view exs as
  select les.id lesson_id, les.lvl, les.n, li.required, e.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'exercise' join public.exercises e on e.id = li.item_id;
create temp view old as
  select v.entity_id lesson_id, v.payload from public.content_versions v where v.entity_type = 'lesson' and v.change_reason = 'base_words_a0 2026-12-31: стара версія';

select pg_temp.ok((select count(*) from plan) = 63 and (select count(distinct n) from plan) = 32, '63 слова й вирази в 32 уроках');
select pg_temp.ok(not exists (select 1 from plan p where (select count(*) from wrd w where w.lvl = 'A0' and w.n = p.n and w.lemma = split_part(p.word, '|', 1)
     and (p.word not like '%|%' or w.part_of_speech = split_part(p.word, '|', 2)) and w.status = 'PUBLISHED' and w.cefr = 'A0' and w.base_level = 'A0' and w.target_skill = 'vocabulary') <> 1),
  'кожне слово — у своєму уроці, рівень A0, база A0');
select pg_temp.ok((select count(*) from public.lexemes where status = 'PUBLISHED' and part_of_speech = 'preposition'
     and (lemma, ukrainian_translation) in (('kod', 'у (кого), біля'), ('oko', 'навколо; близько'))) = 2
  and exists (select 1 from wrd where lemma = 'oko' and part_of_speech = 'noun' and lvl = 'A0' and n = 36)
  and not exists (select 1 from wrd where lemma = 'kod' and part_of_speech = 'noun' and lvl = 'A0'), 'kod «у, біля» і oko «навколо» — окремі слова, не «код» і «око»');
select pg_temp.ok((select count(*) from public.lexemes where source = 'claude_base_words_a0' and status = 'PUBLISHED' and register = 'standard' and regionality = 'general' and usage_tags = '{}'
     and normalized = translate(lower(lemma), 'čćđšž', 'ccdsz') and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) = 1 and (examples ->> 0) !~ '[Ѐ-ӿ]'
     and (cefr = 'A0') = (base_level is not distinct from 'A0')) = 18
  and (select count(*) from public.lexemes where source = 'claude_base_words_a0' and cefr = 'A0') = 12, '18 нових слів (12 — A0, 6 — A1): мітки, normalized, переклад, приклад');
select pg_temp.ok((select max(c) from (select count(*) c from wrd group by lesson_id) t) <= 25, 'в уроці — не більше 25 слів');

-- Уроки A1: слово, яке тепер учать в A0, замінено новим; у діалогах уроку лишається
select pg_temp.ok(not exists (select 1 from (values (3, 'svaki', 'nekoliko puta'), (41, 'siguran', 'perivoj'), (66, 'hitan', 'medicinska dokumentacija'),
     (84, 'netko', 'bilo kad'), (84, 'ništa', 'bilo gdje'), (111, 'život', 'položiti ispit')) t(n, was, now)
   where exists (select 1 from wrd w where w.lvl = 'A1' and w.lemma = t.was)
      or (select count(*) from wrd w where w.lvl = 'A1' and w.n = t.n and w.lemma = t.now and w.cefr = 'A1' and w.base_level is null) <> 1), '6 замін у 5 уроках A1');

select pg_temp.ok(not exists (select 1 from old where (select count(*) from exs where exs.lesson_id = old.lesson_id and required and status = 'PUBLISHED') <> 15), 'у змінених уроках 15 обов''язкових вправ');
select pg_temp.ok(not exists (select 1 from exs join old using (lesson_id) where exercise_type in ('multiple_choice', 'fill_in_the_blank')
     and (jsonb_array_length(options) <> 4 or not options ? correct_answer or (select count(distinct o) from jsonb_array_elements_text(options) o) <> 4)), 'вибір: 4 різні варіанти, серед них правильний');
select pg_temp.ok(not exists (select 1 from exs join old using (lesson_id) where exs.lexeme_id is not null
     and not exists (select 1 from wrd w where w.lesson_id = exs.lesson_id and w.id = exs.lexeme_id)), 'вправи на слова — лише на слова свого уроку');
select pg_temp.ok(not exists (select 1 from plan p where not exists (select 1 from exs join plan p2 on p2.n = exs.n join public.lexemes x on x.id = exs.lexeme_id and x.lemma = split_part(p2.word, '|', 1)
     where exs.lvl = 'A0' and exs.n = p.n)), 'у кожному з 32 уроків є вправа на нове слово');

select pg_temp.ok((select count(*) from old) = 37 and (select count(distinct lesson_id) from old) = 37, 'стара версія 37 уроків — у content_versions, без повторів');
select pg_temp.ok((select count(*) from old, jsonb_array_elements(old.payload -> 'items') i join public.exercises e on e.id = (i ->> 'item_id')::uuid and e.status = 'DEPRECATED'
    where i ->> 'item_type' = 'exercise') = (select count(*) from exs join old using (lesson_id)
    where not exists (select 1 from jsonb_array_elements(old.payload -> 'items') i where i ->> 'item_id' = exs.id::text)), 'скільки нових вправ, стільки старих — DEPRECATED');
select pg_temp.ok(not has_table_privilege('anon', 'backup.lesson_items_base_words_20270109', 'select')
  and not has_table_privilege('authenticated', 'backup.lesson_items_base_words_20270109', 'select'), 'копія складу уроків людям недоступна');

select 'ALL TESTS PASSED' as result;
rollback;

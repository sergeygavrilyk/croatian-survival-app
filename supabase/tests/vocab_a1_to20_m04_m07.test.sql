-- =====================================================================
-- Тести: нові слова в уроках A1.4–A1.7 · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261222_vocab_a1_to20_m04_m07.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view les as
  select l.id, l.estimated_minutes, substring(l.title_ua from '^Урок ([0-9]+):')::int n
    from public.lessons l join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
   where m.level_code = 'A1' and m.order_index between 4 and 7 and l.status = 'PUBLISHED';
create temp view wrd as
  select les.n, x.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'lexeme' join public.lexemes x on x.id = li.item_id;
create temp view exs as
  select les.n, li.required, e.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'exercise' join public.exercises e on e.id = li.item_id;

select pg_temp.ok((select count(*) from les) = 36, 'A1.4–A1.7 — 36 уроків');
select pg_temp.ok(not exists (select 1 from (select n, count(*) c from wrd group by n) t
  where t.c <> case when t.n = 57 then 17 when t.n in (33, 35, 54) then 18 when t.n in (31, 43, 51, 56, 62, 63) then 19 when t.n in (34, 42, 45, 49, 52, 60) then 21 when t.n = 50 then 22 else 20 end),
  'слів в уроці — 20; коротші: 57 (17), 33, 35, 54 (18), 31, 43, 51, 56, 62, 63 (19); з базовими дієсловами (20261223): 34, 42, 45, 49, 52, 60 — 21, 50 — 22');
select pg_temp.ok(not exists (select 1 from wrd group by id having count(*) > 1), 'слова не повторюються між уроками');
select pg_temp.ok(not exists (select 1 from wrd where status <> 'PUBLISHED'), 'усі слова уроків опубліковано');
select pg_temp.ok(not exists (select 1 from wrd join public.lesson_items li on li.item_id = wrd.id and li.item_type = 'lexeme'
    join public.lessons l on l.id = li.lesson_id and l.status = 'PUBLISHED' and l.level_code in ('A0', 'A2')
   where wrd.source = 'claude_vocab_a1_to20_m04_m07'
     and exists (select 1 from public.units cu join public.modules cm on cm.id = cu.module_id where cu.id = l.unit_id and cm.track = 'core')), 'нових слів немає в уроках A0 і A2');
select pg_temp.ok((select count(*) from public.lexemes where source = 'claude_vocab_a1_to20_m04_m07' and status = 'PUBLISHED' and cefr = 'A1'
     and (register = 'standard' or lemma = 'lajkati' and register = 'colloquial') and regionality = 'general' and usage_tags is not null and normalized = translate(lower(lemma), 'čćđšž', 'ccdsz')
     and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) = 1 and (examples ->> 0) !~ '[Ѐ-ӿ]') >= 129,
  '129 нових слів A1: мітки, normalized, переклад, приклад');
select pg_temp.ok((select count(*) from wrd where lemma in ('pritisnuti', 'putovanje', 'ekonomska klasa', 'sjesti', 'vozilo', 'volan', 'cvjećarnica', 'knjižara', 'robna kuća', 'noćna lampa', 'trošiti', 'kanalizacija', 'mokar', 'paziti', 'lupati', 'usluga', 'čistoća', 'arhitekt', 'trgovac', 'prevoditelj', 'projekt', 'poslovni sastanak', 'direktor', 'zaposlenik', 'zaposlen', 'kandidat', 'nezaposlenost', 'praksa', 'znanje', 'iskaznica', 'uputiti', 'pravo', 'monitor', 'mreža', 'program', 'elektronika', 'produžni kabel', 'napisati', 'pristupni kod', 'sigurnosna kopija', 'zaštita', 'domovnica') and cefr = 'A1') = 42,
  '42 наявні слова — в уроках, рівень A1');
select pg_temp.ok(not exists (select 1 from wrd where lemma in ('šifra', 'stanarina', 'najmodavac', 'zaslon', 'grijač', 'klima uređaj', 'poveznica', 'fascikl',
     'dozvoliti', 'unatrag', 'nadesno', 'nalijevo', 'automobil', 'parking', 'sporo', 'bruto', 'neto', 'doprinosi')),
  'немає слів, які дублюють уже вивчені (lozinka, najamnina, stanodavac, ekran, grijalica, klima, link, mapa…), і податкових слів у «Договір і зарплата»');
select pg_temp.ok(not exists (select 1 from les where estimated_minutes <> 15
     or (select count(*) from exs where exs.n = les.n and required and status = 'PUBLISHED') <> 15), 'у кожному уроці 15 обов''язкових вправ і 15 хв');
select pg_temp.ok((select count(*) from exs join public.lexemes x on x.id = exs.lexeme_id
     join public.content_versions v on v.entity_type = 'lesson' and v.change_reason = 'vocab_a1_to20 m04–m07: стара версія'
     join les on les.id = v.entity_id and les.n = exs.n
    where not exists (select 1 from jsonb_array_elements(v.payload -> 'items') i where i ->> 'item_id' = exs.id::text)) = 109, '109 нових вправ на слова (95 + 12 на базові дієслова + 2 в уроці 41, 20270109)');
select pg_temp.ok(not exists (select 1 from exs where exercise_type = 'multiple_choice'
     and (jsonb_array_length(options) <> 4 or not options ? correct_answer or (select count(distinct o) from jsonb_array_elements_text(options) o) <> 4)),
  'вибір: 4 різні варіанти, серед них правильний');
select pg_temp.ok(not exists (select 1 from exs where exercise_type in ('multiple_choice', 'type_answer') and lexeme_id is not null
     and not exists (select 1 from wrd where wrd.n = exs.n and wrd.id = exs.lexeme_id)), 'вправи на слова — лише на слова свого уроку');
select pg_temp.ok((select count(*) from public.content_versions v join les on les.id = v.entity_id
    where v.entity_type = 'lesson' and v.change_reason = 'vocab_a1_to20 m04–m07: стара версія') = 35, 'стара версія 35 уроків — у content_versions, без повторів');
select pg_temp.ok((select count(*) from public.content_versions v, jsonb_array_elements(v.payload -> 'items') i
     join public.exercises e on e.id = (i ->> 'item_id')::uuid and e.status = 'DEPRECATED'
    where v.change_reason = 'vocab_a1_to20 m04–m07: стара версія' and i ->> 'item_type' = 'exercise') = 109, '109 старих вправ — DEPRECATED, не видалено (+ 2 в уроці 41, 20270109)');

select 'ALL TESTS PASSED' as result;
rollback;

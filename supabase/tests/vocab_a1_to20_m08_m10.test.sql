-- =====================================================================
-- Тести: нові слова в уроках A1.8–A1.10 · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261222_vocab_a1_to20_m08_m10.sql.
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
   where m.level_code = 'A1' and m.order_index between 8 and 10 and l.status = 'PUBLISHED';
create temp view wrd as
  select les.n, x.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'lexeme' join public.lexemes x on x.id = li.item_id;
create temp view exs as
  select les.n, li.required, e.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'exercise' join public.exercises e on e.id = li.item_id;

select pg_temp.ok((select count(*) from les) = 28, 'A1.8–A1.10 — 28 уроків');
select pg_temp.ok(not exists (select 1 from (select n, count(*) c from wrd group by n) t
  where t.c <> case when t.n in (66, 77) then 18 when t.n in (68, 72, 78, 80, 83, 85, 87, 88, 92, 93) then 21 else 20 end),
  'слів в уроці — 20; коротші: 66, 77 (18); 85 — 21 (na primjer); 87 — 21 (zrak, 20270106); з базовим дієсловом (20261223) 68, 72, 78, 80, 83, 88, 92, 93 — 21');
select pg_temp.ok(not exists (select 1 from wrd group by id having count(*) > 1), 'слова не повторюються між уроками');
select pg_temp.ok(not exists (select 1 from wrd where status <> 'PUBLISHED'), 'усі слова уроків опубліковано');
select pg_temp.ok(not exists (select 1 from wrd join public.lesson_items li on li.item_id = wrd.id and li.item_type = 'lexeme'
    join public.lessons l on l.id = li.lesson_id and l.status = 'PUBLISHED' and l.level_code in ('A0', 'A2')
   where wrd.source = 'claude_vocab_a1_to20_m08_m10'
     and exists (select 1 from public.units cu join public.modules cm on cm.id = cu.module_id where cu.id = l.unit_id and cm.track = 'core')), 'нових слів немає в уроках A0 і A2');
select pg_temp.ok((select count(*) from public.lexemes where source = 'claude_vocab_a1_to20_m08_m10' and status = 'PUBLISHED' and cefr = 'A1'
     and (register = 'standard' or lemma = 'tulum' and register = 'informal') and regionality = 'general' and usage_tags is not null and normalized = translate(lower(lemma), 'čćđšž', 'ccdsz')
     and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) = 1 and (examples ->> 0) !~ '[Ѐ-ӿ]') >= 139,
  '139 нових слів A1: мітки, normalized, переклад, приклад');
select pg_temp.ok((select count(*) from wrd where lemma in ('opća bolnica', 'štaka', 'energija', 'bježati', 'tuga', 'sreća', 'ljutnja', 'suza', 'zahvaliti', 'pješačiti', 'glazba', 'baviti se', 'medalja', 'glazbenik', 'pjesma', 'ideja', 'vjerojatno', 'glup', 'ocijeniti', 'nebo', 'padati', 'viza', 'lokalan', 'mediteranska klima', 'krajolik', 'vinograd', 'luka', 'svjetionik', 'ribar', 'instalacija', 'jahta', 'dubok', 'plitak', 'cvijet', 'drvo', 'pješački most') and cefr = 'A1') = 36,
  '36 наявних слів — в уроках, рівень A1');
select pg_temp.ok(not exists (select 1 from wrd where lemma in ('stomatolog', 'poliklinika', 'zdravstveni karton', 'visok tlak', 'mast za kožu', 'putnička agencija', 'budžet', 'morski jež',
     'čamac', 'uvaženi', 'živčan', 'sastati se', 'dijabetes', 'fizioterapija', 'maska za ronjenje', 'instrument', 'list')),
  'немає слів, які дублюють уже вивчені (zubar, dom zdravlja, karton, povišen tlak, turistička agencija, proračun, ježinac, naći se…)');
select pg_temp.ok(not exists (select 1 from les where estimated_minutes <> 15
     or (select count(*) from exs where exs.n = les.n and required and status = 'PUBLISHED') <> 15), 'у кожному уроці 15 обов''язкових вправ і 15 хв');
select pg_temp.ok((select count(*) from exs join public.lexemes x on x.id = exs.lexeme_id
     join public.content_versions v on v.entity_type = 'lesson' and v.change_reason = 'vocab_a1_to20 m08–m10: стара версія'
     join les on les.id = v.entity_id and les.n = exs.n
    where not exists (select 1 from jsonb_array_elements(v.payload -> 'items') i where i ->> 'item_id' = exs.id::text)) = 104, '104 нові вправи на слова (91 + na primjer в уроці 85 + 1 про фото в уроці 93, 20270104, + 3 в уроках 66 і 84, 20270109)');
select pg_temp.ok(not exists (select 1 from exs where exercise_type = 'multiple_choice'
     and (jsonb_array_length(options) <> 4 or not options ? correct_answer or (select count(distinct o) from jsonb_array_elements_text(options) o) <> 4)),
  'вибір: 4 різні варіанти, серед них правильний');
select pg_temp.ok(not exists (select 1 from exs where exercise_type in ('multiple_choice', 'type_answer') and lexeme_id is not null
     and not exists (select 1 from wrd where wrd.n = exs.n and wrd.id = exs.lexeme_id)), 'вправи на слова — лише на слова свого уроку');
select pg_temp.ok((select count(*) from public.content_versions v join les on les.id = v.entity_id
    where v.entity_type = 'lesson' and v.change_reason = 'vocab_a1_to20 m08–m10: стара версія') = 28, 'стара версія 28 уроків — у content_versions, без повторів');
select pg_temp.ok((select count(*) from public.content_versions v, jsonb_array_elements(v.payload -> 'items') i
     join public.exercises e on e.id = (i ->> 'item_id')::uuid and e.status = 'DEPRECATED'
    where v.change_reason = 'vocab_a1_to20 m08–m10: стара версія' and i ->> 'item_type' = 'exercise') = 104, '104 старі вправи — DEPRECATED, не видалено (100 + 1 замінено вправою про фото в уроці 93, 20270104, + 3 в уроках 66 і 84, 20270109)');

select 'ALL TESTS PASSED' as result;
rollback;

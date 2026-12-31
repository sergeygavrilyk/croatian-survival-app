-- =====================================================================
-- Тести: база A0 (пакети 20270106_2_base_a0.sql, 20270107_1_base_a0_groups.sql, 20270108_1_base_a0_expressions.sql, 20270109_1_base_words_a0.sql) · 2026-12-31
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create or replace function pg_temp.words(p_lesson uuid) returns setof text language sql as $$
  select x.lemma from public.lesson_items i join public.lexemes x on x.id = i.item_id and x.status = 'PUBLISHED'
   where i.lesson_id = p_lesson and i.item_type = 'lexeme'
$$;

select pg_temp.ok((select count(*) from public.lexemes where base_level = 'A0' and status = 'PUBLISHED') = 668, 'база A0 — 668 слів і виразів, усі опубліковані');
select pg_temp.ok((select count(*) from public.lexemes where base_level = 'A0' and lemma in ('dobar dan', 'kako si', 'kako ste', 'ne razumijem', 'drago mi je', 'koliko to košta', 'zovite hitnu', 'je li')) = 8, 'вітання й найпотрібніші вирази — у базі');
-- Модуль проби (lib/base-review.ts): після кожного уроку є що повторювати, і є слова за вибором
select pg_temp.ok((select bool_and(n between 6 and 14 and n < total) and count(*) = 6 from (
  select count(*) filter (where x.base_level = 'A0') as n, count(*) as total from public.lessons l
    join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id and m.level_code = 'A0' and m.order_index = 7 and m.track = 'core'
    join public.lesson_items i on i.lesson_id = l.id and i.item_type = 'lexeme' join public.lexemes x on x.id = i.item_id
   where l.status = 'PUBLISHED' group by l.id) t), 'A0.7: у кожному з 6 уроків 6–14 слів бази');
select pg_temp.ok((select count(*) from public.lexemes where base_level = 'A0' and lemma in ('raditi', 'u', 'na', 'i', 'gdje', 'voda', 'nešto', 'gospođa', 'hrvatski', 'zvati se')) = 10,
  'у базі — часті, службові й додані слова');
-- Групи, які вчать цілими: числа 0–20 (nula — іменник) і десятки, 12 місяців, 7 днів, пари протилежних
select pg_temp.ok((select count(distinct lemma) from public.lexemes where base_level = 'A0' and status = 'PUBLISHED' and lemma in (
  'nula', 'jedan', 'dva', 'tri', 'četiri', 'pet', 'šest', 'sedam', 'osam', 'devet', 'deset', 'jedanaest', 'dvanaest', 'trinaest', 'četrnaest', 'petnaest',
  'šesnaest', 'sedamnaest', 'osamnaest', 'devetnaest', 'dvadeset', 'trideset', 'četrdeset', 'pedeset', 'šezdeset', 'sedamdeset', 'osamdeset', 'devedeset', 'sto')) = 29,
  'числа 0–20, десятки й сто — усі в базі');
select pg_temp.ok((select count(*) from public.lexemes where base_level = 'A0' and status = 'PUBLISHED' and part_of_speech = 'noun' and lemma in (
  'siječanj', 'veljača', 'ožujak', 'travanj', 'svibanj', 'lipanj', 'srpanj', 'kolovoz', 'rujan', 'listopad', 'studeni', 'prosinac')) = 12, '12 місяців — усі в базі');
select pg_temp.ok((select count(*) from public.lexemes where base_level = 'A0' and status = 'PUBLISHED' and part_of_speech = 'noun' and lemma in (
  'ponedjeljak', 'utorak', 'srijeda', 'četvrtak', 'petak', 'subota', 'nedjelja')) = 7, '7 днів тижня — усі в базі');
select pg_temp.ok((select count(*) from public.lexemes where base_level = 'A0' and status = 'PUBLISHED' and part_of_speech = 'adjective' and lemma in (
  'čist', 'prljav', 'brz', 'spor', 'težak', 'lagan')) = 6, 'протилежні — парами');
select pg_temp.ok(not exists (select 1 from public.lexemes where base_level is not null and lemma in ('zrak', 'sredstvo', 'vrh', 'udovica', 'brnjica')), 'слова за темою — без base_level');

select pg_temp.ok((select count(*) from pg_temp.words('a4455f67-27c7-5ad7-a454-771a94ca4e02') w where w = 'nešto') = 1
  and (select count(*) from pg_temp.words('a4455f67-27c7-5ad7-a454-771a94ca4e02')) = 21
  and not exists (select 1 from pg_temp.words('a4455f67-27c7-5ad7-a454-771a94ca4e02') w where w = 'sredstvo'), '«В аптеці»: nešto замість sredstvo, + neka (20270109) — 21 слово');
select pg_temp.ok((select count(*) from pg_temp.words('9ba8e62a-83fd-5b08-9e01-760bc0f7219f') w where w = 'sredstvo') = 1
  and (select count(*) from pg_temp.words('9ba8e62a-83fd-5b08-9e01-760bc0f7219f')) = 21, '«Дрогерія й косметика»: + sredstvo, 21 слово');
select pg_temp.ok((select count(*) from pg_temp.words('0cb42e87-0ece-5e12-a07c-05cb5c370157') w where w = 'zrak') = 1
  and (select count(*) from pg_temp.words('0cb42e87-0ece-5e12-a07c-05cb5c370157')) = 21, '«Прогноз погоди»: + zrak, 21 слово');
select pg_temp.ok((select string_agg(lemma || ' ' || cefr, ', ' order by lemma) from public.lexemes where lemma in ('zrak', 'sredstvo', 'nešto') and status = 'PUBLISHED')
  = 'nešto A0, sredstvo A1, zrak A1', 'рівень слова — рівень першого уроку');

select pg_temp.ok(not exists (select 1 from public.reading_texts r, jsonb_array_elements(r.glossary) g
  where r.status = 'PUBLISHED' and r.cefr = 'A2' and g ->> 'lemma' = 'zrak' and g -> 'lesson' <> 'true'::jsonb), 'zrak у текстах A2 — «з уроків»');
select pg_temp.ok((select count(*) from public.reading_texts where (code, known_ratio) in (('RD-A2-017', 0.956), ('RD-A2-067', 0.944))) = 2,
  'частка знайомих слів у двох текстах зросла (RD-A2-017 — ще й mnogi, 20270109)');
select pg_temp.ok((select forms ->> 'gender' from public.lexemes where lemma = 'dio' and part_of_speech = 'noun') = 'm', 'dio — чоловічий рід');
select pg_temp.ok((select count(*) from public.content_versions where entity_type = 'lesson' and change_reason = 'base_a0 2026-12-31: стара версія') = 3
  and (select count(*) from backup.lesson_items_base_a0_20270106) = 1, 'стара версія трьох уроків і прибраний зв''язок збережено');

select 'ALL TESTS PASSED';
rollback;

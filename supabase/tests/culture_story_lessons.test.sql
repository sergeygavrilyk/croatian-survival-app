-- =====================================================================
-- Тести: пакет 20270102_1_culture_story_lessons.sql — уроки про казки (A1) і спадщину (A2) з історією й картинами
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view c_texts as select t.*, l.title_ua as lesson_title from public.reading_texts t join public.lessons l on l.id = t.lesson_id and l.status = 'PUBLISHED'
  where t.status = 'PUBLISHED' and t.code in ('RD-A1-057', 'RD-A2-062');
create temp view c_pics as select t.code, t.lesson_id, x from c_texts t, jsonb_array_elements(t.images) x where x ->> 'kind' = 'picture';

select pg_temp.ok((select array_agg(code || ' ' || cefr || '.' || module_order || ' ' || lesson_title order by code) from c_texts)
  = array['RD-A1-057 A1.11 Урок 101: Казки й легенди', 'RD-A2-062 A2.11 Урок 72: Клапа, тамбурица й спадщина ЮНЕСКО'], 'дві історії — у своїх уроках і модулях');
select pg_temp.ok((select bool_and(word_count between 120 and 180 and known_ratio >= 0.9 and jsonb_array_length(questions) = 3
  and body_hr !~ '[Ѐ-ӿ]' and body_ua ~ '[Ѐ-ӿ]'
  and array_length(string_to_array(body_hr, E'\n'), 1) = array_length(string_to_array(body_ua, E'\n'), 1)) from c_texts),
  'історія: 120–180 слів, ≥ 90 % знайомих, 3 запитання, переклад — абзац до абзацу');
select pg_temp.ok((select array_agg(n order by code) from (select code, count(*) n from c_pics group by code) s) = array[4, 5]::bigint[], '4 картини до казки, 5 фото до спадщини');
select pg_temp.ok((select count(*) from c_texts t, jsonb_array_elements(t.images) x where x ->> 'kind' = 'person') = 4, '«Хто є хто» — 4 людини в уроці про казки');
select pg_temp.ok((select bool_and(x ->> 'source_url' like 'https://commons.wikimedia.org/wiki/File:%' and (x ->> 'width')::int > 0 and (x ->> 'height')::int > 0
  and (x ->> 'license' = 'суспільне надбання' or x ->> 'license_url' like 'https://creativecommons.org/licenses/%')) from c_pics),
  'у кожної картини — розмір, посилання на джерело; у Creative Commons — і на ліцензію');
select pg_temp.ok((select count(*) from c_pics p join public.lesson_items i on i.lesson_id = p.lesson_id and i.item_type = 'exercise' and i.required
    join public.exercises e on e.id = i.item_id and e.id = (p.x ->> 'exercise')::uuid and e.status = 'PUBLISHED' and e.exercise_type = 'multiple_choice'
    where e.options ? e.correct_answer and jsonb_array_length(e.options) = 4 and e.lexeme_id is not null) = 6
  and (select count(*) from c_pics where x ? 'exercise') = 6, '6 вправ про картину — обов’язкові вправи свого уроку, відповідь серед 4 варіантів');
select pg_temp.ok((select bool_and((select count(*) from public.lesson_items i join public.exercises e on e.id = i.item_id and e.status = 'PUBLISHED'
    where i.lesson_id = t.lesson_id and i.item_type = 'exercise' and i.required) = 15) from c_texts t), 'в уроках лишилося по 15 обов’язкових вправ');
select pg_temp.ok((select count(*) from public.content_versions v join public.exercises e on e.id = v.entity_id and e.status = 'DEPRECATED'
  where v.entity_type = 'exercise' and v.change_reason like 'culture_story 20270102:%') = 6, 'старі версії 6 вправ — без повторів');

select pg_temp.ok((select coalesce(max(n), 0) from (select count(*) n from public.reading_texts where status = 'PUBLISHED' and lesson_id is not null group by lesson_id) s) <= 1
  and not exists (select 1 from public.reading_texts t join public.lessons l on l.id = t.lesson_id join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
    where t.status = 'PUBLISHED' and (t.cefr, t.module_order) is distinct from (m.level_code, m.order_index)), 'історія — не більше однієї на урок, рівень і модуль — як в уроку (усі рівні)');

select 'ALL TESTS PASSED' as result;
rollback;

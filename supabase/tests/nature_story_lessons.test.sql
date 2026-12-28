-- =====================================================================
-- Тести: пакет 20270104_1_nature_story_lessons.sql — 6 уроків з історією й фото (A1 93, 95, 100; A2 57, 74; «Хорватія в ЄС»)
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view n_texts as select t.*, l.title_ua as lesson_title from public.reading_texts t join public.lessons l on l.id = t.lesson_id and l.status = 'PUBLISHED'
  where t.status = 'PUBLISHED' and (t.source = 'claude_story_lessons_nature' or t.code = 'RD-A2-060');
create temp view n_pics as select t.code, t.lesson_id, x from n_texts t, jsonb_array_elements(t.images) x where x ->> 'kind' = 'picture';

select pg_temp.ok((select array_agg(code || ' ' || cefr || '.' || module_order || ' ' || split_part(lesson_title, ':', 1) order by code) from n_texts)
  = array['RD-A1-061 A1.10 Урок 93', 'RD-A1-062 A1.11 Урок 95', 'RD-A1-063 A1.11 Урок 100', 'RD-A2-060 A2.15 Хорватія в ЄС', 'RD-A2-068 A2.9 Урок 57',
          'RD-A2-069 A2.12 Урок 74'], 'шість історій — у своїх уроках і модулях');
select pg_temp.ok((select bool_and(word_count between 120 and 180 and known_ratio >= 0.9 and jsonb_array_length(questions) = 3
  and body_hr !~ '[Ѐ-ӿ]' and body_ua ~ '[Ѐ-ӿ]'
  and array_length(string_to_array(body_hr, E'\n'), 1) = array_length(string_to_array(body_ua, E'\n'), 1)) from n_texts),
  'історія: 120–180 слів, ≥ 90 % знайомих, 3 запитання, переклад — абзац до абзацу');
select pg_temp.ok((select count(*) = 12 and count(distinct x ->> 'file') = 12 from n_pics)
  and (select count(*) = 6 and bool_and(n between 2 and 3) from (select count(*) n from n_pics group by code) s), '12 різних фото, по 2–3 в кожному уроці');
select pg_temp.ok((select bool_and(x ->> 'source_url' like 'https://commons.wikimedia.org/wiki/File:%' and (x ->> 'width')::int > 0 and (x ->> 'height')::int > 0
  and x ->> 'author' <> '' and x ->> 'license_url' like 'https://creativecommons.org/licenses/%') from n_pics),
  'у кожного фото — автор, розмір, посилання на джерело й на ліцензію');
select pg_temp.ok((select count(*) from n_pics p join public.lesson_items i on i.lesson_id = p.lesson_id and i.item_type = 'exercise' and i.required
    join public.exercises e on e.id = i.item_id and e.id = (p.x ->> 'exercise')::uuid and e.status = 'PUBLISHED' and e.exercise_type = 'multiple_choice'
    where e.options ? e.correct_answer and jsonb_array_length(e.options) = 4
      and exists (select 1 from public.lesson_items w join public.lexemes x on x.id = w.item_id and lower(x.lemma) = lower(e.correct_answer)
                   where w.lesson_id = p.lesson_id and w.item_type = 'lexeme' and x.id = e.lexeme_id)) = 12,
  '12 вправ про фото — обов’язкові, відповідь серед 4 варіантів і є словом цього уроку');
select pg_temp.ok((select bool_and((select count(*) from public.lesson_items i join public.exercises e on e.id = i.item_id and e.status = 'PUBLISHED'
    where i.lesson_id = t.lesson_id and i.item_type = 'exercise' and i.required) = 15) from n_texts t), 'в уроках лишилося по 15 обов’язкових вправ');
select pg_temp.ok((select count(*) from public.content_versions v join public.exercises e on e.id = v.entity_id and e.status = 'DEPRECATED'
  where v.entity_type = 'exercise' and v.change_reason like 'nature_story 20270104:%') = 12, 'старі версії 12 вправ — без повторів');
select pg_temp.ok((select body_hr like '%Pelješkog mosta%' and body_hr like '%jedan euro je sedam i pol kuna%' and word_count <= 140 from n_texts where code = 'RD-A2-060')
  and (select count(*) = 1 and bool_and(payload ->> 'title_ua' = 'Що змінилося 1 січня 2023 року') from public.content_versions
        where entity_type = 'reading_text' and change_reason like 'nature_story 20270104:%'),
  '«Хорватія в ЄС»: старий текст з новим абзацом про міст; стара версія — у content_versions');

select 'ALL TESTS PASSED' as result;
rollback;

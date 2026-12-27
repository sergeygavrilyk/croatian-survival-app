-- =====================================================================
-- Тест пакета 20261225_a0_study_module.sql: модуль A0.13 «Učenje: prvi koraci» — поза рівнем, 7 уроків (6 і 7 — географія, пакет 20270101_2_a0_geography.sql), фрази, тексти.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view w_lessons as
  select l.*, m.track, m.order_index as mo from public.lessons l
    join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
   where m.level_code = 'A0' and m.order_index = 13 and l.status = 'PUBLISHED';
create temp view w_words as
  select l.order_index as n, x.* from w_lessons l
    join public.lesson_items i on i.lesson_id = l.id and i.item_type = 'lexeme' join public.lexemes x on x.id = i.item_id;

select pg_temp.ok((select count(*) = 1 and bool_and(track = 'extra' and status = 'PUBLISHED' and title_ua like 'Модуль A0.13 — %')
  from public.modules where level_code = 'A0' and order_index = 13), 'A0.13 — один модуль, поза рівнем');
select pg_temp.ok((select count(*) = 7 and bool_and(title_ua !~ '[0-9]' and title_hr !~ '[0-9]' and order_index between 1 and 7
  and estimated_minutes = 15 and jsonb_array_length(objectives) >= 2) from w_lessons), '7 уроків, назви без номерів, по 15 хвилин');
select pg_temp.ok((select array_agg(c order by n) from (select n, count(*) as c from w_words group by n) t) = array[20, 22, 21, 21, 22, 24, 20]::bigint[],
  'слів в уроках: 20, 22, 21, 21, 22, 24, 20');
select pg_temp.ok((select count(distinct id) from w_words) = 150, 'слова в модулі не повторюються');
select pg_temp.ok(not exists (select 1 from w_words where status <> 'PUBLISHED'), 'усі слова опубліковані');
select pg_temp.ok((select bool_and(req = 15 and opt = 2 and types = 6 and gram = 1) from (
  select l.id, count(*) filter (where i.item_type = 'exercise' and i.required) as req,
         count(*) filter (where e.exercise_type in ('write_message', 'mediation') and not i.required) as opt,
         count(distinct e.exercise_type) filter (where i.required) as types, count(*) filter (where i.item_type = 'grammar') as gram
    from w_lessons l join public.lesson_items i on i.lesson_id = l.id
    left join public.exercises e on i.item_type = 'exercise' and e.id = i.item_id group by l.id) t),
  'кожен урок: 15 вправ 6 типів, граматика, письмо й переказ (необов’язкові)');
select pg_temp.ok((select count(*) = 14 and bool_and(situation = 'education' and turns between 6 and 8 and own >= 2) from (
  select c.id, c.situation, count(*) as turns, count(*) filter (where t.speaker_name in ('Daša', 'Darja')) as own
    from w_lessons l join public.conversations c on c.lesson_id = l.id and c.status = 'PUBLISHED'
    join public.conversation_turns t on t.conversation_id = c.id group by c.id) t),
  '14 діалогів ситуації «Навчання» по 6–8 реплік; у ролі учня — щонайменше 2');

select pg_temp.ok((select count(*) = 77 and bool_and(cefr = 'A0' and status = 'PUBLISHED' and normalized !~ '[čćđšž]' and lemma !~ '[Ѐ-ӿ]'
  and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) between 1 and 2 and regionality = 'general'
  and (part_of_speech <> 'noun' or forms ? 'gender') and (part_of_speech <> 'verb' or forms ? 'aspect'))
  from public.lexemes where source = 'claude_curriculum_a0_study'), '77 нових слів: A0, рід / вид, приклад, мітки');
select pg_temp.ok((select count(*) from public.lexemes where cefr = 'A0' and lower(lemma) in
  ('student', 'povezati', 'naglas', 'praznici', 'tekst', 'primjer', 'značenje')) = 7, 'слова, які вперше вчать тут, — рівень A0');
select pg_temp.ok((select ukrainian_translation = 'зв’язати; з’єднати (лініями)' from public.lexemes where lower(lemma) = 'povezati')
  and (select examples ? 'Imate li plavu kemijsku?' and not examples ? 'Imate li plavu kemijsko olovku?' from public.lexemes where lower(lemma) = 'kemijska')
  and not exists (select 1 from public.lexemes x where lower(x.lemma) in ('povezati', 'naglas', 'tekst', 'primjer', 'značenje', 'kemijska')
    and not exists (select 1 from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = x.id and v.change_reason like 'a0_study:%')),
  'povezati — точніший переклад, kemijska — приклад без одруківки; старі версії — у content_versions');

select pg_temp.ok((select count(*) = 12 and bool_and(cefr = 'A0' and situation = 'education' and status = 'PUBLISHED')
  from public.phrases where source = 'claude_curriculum_a0_study'), '12 фраз ситуації «Навчання»');
select pg_temp.ok((select count(*) = 2 and bool_and(cefr = 'A0' and situation = 'education' and module_order = 13 and known_ratio >= 0.85
  and jsonb_array_length(questions) = 3) from public.reading_texts where source = 'claude_curriculum_a0_study' and status = 'PUBLISHED'),
  '2 тексти модуля A0.13: 3 питання, ≥ 85 % знайомих слів');
select pg_temp.ok(not exists (select 1 from public.assessments a join public.modules m on m.id = a.module_id where m.track <> 'core' and m.level_code = 'A0')
  and not exists (select 1 from public.assessment_items i join w_lessons l on l.id = i.lesson_id), 'перевірки рівня не беруть завдань з модуля');

set local role anon;
select pg_temp.ok((select count(*) from public.lessons where unit_id = '9e901671-ff6b-5466-b890-e10caf4295cd' and level_code = 'A0') = 7, 'гість бачить уроки модуля');
reset role;

select 'ALL TESTS PASSED' as result;
rollback;

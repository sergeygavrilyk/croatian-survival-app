-- =====================================================================
-- Тест пакета 20261224_a0_work_module.sql: модуль A0.12 «Posao: prvi dani» — поза рівнем, 5 уроків, фрази, тексти, типові помилки.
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
   where m.level_code = 'A0' and m.order_index = 12 and l.status = 'PUBLISHED';
create temp view w_words as
  select l.order_index as n, x.* from w_lessons l
    join public.lesson_items i on i.lesson_id = l.id and i.item_type = 'lexeme' join public.lexemes x on x.id = i.item_id;

select pg_temp.ok((select count(*) = 1 and bool_and(track = 'extra' and status = 'PUBLISHED' and title_ua like 'Модуль A0.12 — %')
  from public.modules where level_code = 'A0' and order_index = 12), 'A0.12 — один модуль, поза рівнем');
select pg_temp.ok((select count(*) = 5 and bool_and(title_ua !~ '[0-9]' and title_hr !~ '[0-9]' and order_index between 1 and 5
  and estimated_minutes = 15 and jsonb_array_length(objectives) >= 2) from w_lessons), '5 уроків, назви без номерів, по 15 хвилин');
select pg_temp.ok((select array_agg(c order by n) from (select n, count(*) as c from w_words group by n) t) = array[24, 25, 24, 23, 25]::bigint[],
  'слів в уроках: 24, 25, 24, 23, 25');
select pg_temp.ok((select count(distinct id) from w_words) = 121, 'слова в модулі не повторюються');
select pg_temp.ok(not exists (select 1 from w_words where status <> 'PUBLISHED'), 'усі слова опубліковані');
select pg_temp.ok((select bool_and(req = 15 and opt = 2 and types = 6 and gram = 1) from (
  select l.id, count(*) filter (where i.item_type = 'exercise' and i.required) as req,
         count(*) filter (where e.exercise_type in ('write_message', 'mediation') and not i.required) as opt,
         count(distinct e.exercise_type) filter (where i.required) as types, count(*) filter (where i.item_type = 'grammar') as gram
    from w_lessons l join public.lesson_items i on i.lesson_id = l.id
    left join public.exercises e on i.item_type = 'exercise' and e.id = i.item_id group by l.id) t),
  'кожен урок: 15 вправ 6 типів, граматика, письмо й переказ (необов’язкові)');
select pg_temp.ok((select count(*) = 10 and bool_and(situation = 'work' and turns between 6 and 8 and own >= 2) from (
  select c.id, c.situation, count(*) as turns, count(*) filter (where t.speaker_name in ('Daša', 'Darja', 'Oleh')) as own
    from w_lessons l join public.conversations c on c.lesson_id = l.id and c.status = 'PUBLISHED'
    join public.conversation_turns t on t.conversation_id = c.id group by c.id) t),
  '10 діалогів ситуації «Робота» по 6–8 реплік; у ролі учня — щонайменше 2');

select pg_temp.ok((select count(*) = 82 and bool_and(cefr = 'A0' and status = 'PUBLISHED' and normalized !~ '[čćđšž]' and lemma !~ '[Ѐ-ӿ]'
  and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) between 1 and 2 and regionality = 'general'
  and (part_of_speech <> 'noun' or forms ? 'gender') and (part_of_speech <> 'verb' or forms ? 'aspect'))
  from public.lexemes where source = 'claude_curriculum_a0_work'), '82 нові слова: A0, рід / вид, приклад, мітки');
select pg_temp.ok((select count(*) from public.lexemes where cefr = 'A0' and lower(lemma) in
  ('blagajnik', 'mušterija', 'radionica', 'kanta', 'papirnati ručnik', 'evo', 'baciti', 'brisati')) = 8, 'слова, які вперше вчать тут, — рівень A0');
select pg_temp.ok((select count(*) from public.lexemes where (lemma, ukrainian_translation) in (('kolica', 'візок'), ('jutarnja smjena', 'ранкова зміна'),
  ('popodnevna smjena', 'післяобідня зміна'), ('kaciga', 'шолом; каска'), ('baciti', 'кинути; викинути'), ('brisati', 'витирати; видаляти'))) = 6
  and (select count(distinct entity_id) from public.content_versions where entity_type = 'lexeme' and change_reason like 'a0_work:%') = 12,
  '6 точніших перекладів; стара версія 12 змінених слів — у content_versions');

select pg_temp.ok((select count(*) = 12 and bool_and(cefr = 'A0' and situation = 'work' and status = 'PUBLISHED')
  from public.phrases where source = 'claude_curriculum_a0_work'), '12 фраз ситуації «Робота»');
select pg_temp.ok((select count(*) = 2 and bool_and(cefr = 'A0' and situation = 'work' and module_order = 12 and known_ratio >= 0.85
  and jsonb_array_length(questions) = 3) from public.reading_texts where source = 'claude_curriculum_a0_work' and status = 'PUBLISHED'),
  '2 тексти модуля A0.12: 3 питання, ≥ 85 % знайомих слів');
select pg_temp.ok((select count(*) = 3 and bool_and(e.code between 'UKR-HR-0087' and 'UKR-HR-0089' and w.id is not null)
  from public.linguistic_errors e left join w_words w on w.id = e.lexeme_id where e.source = 'claude_curriculum_a0_work'),
  '3 типові помилки прив’язано до слів уроків модуля');

select pg_temp.ok(not exists (select 1 from public.assessments a join public.modules m on m.id = a.module_id where m.track <> 'core' and m.level_code = 'A0')
  and not exists (select 1 from public.assessment_items i join w_lessons l on l.id = i.lesson_id), 'перевірки рівня не беруть завдань з модуля');

set local role anon;
select pg_temp.ok((select count(*) from public.lessons where unit_id = '428a377c-a102-58d8-b037-e20861d24de3' and level_code = 'A0') = 5, 'гість бачить уроки модуля');
reset role;

select 'ALL TESTS PASSED' as result;
rollback;

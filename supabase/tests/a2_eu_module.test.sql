-- =====================================================================
-- Тест пакета 20261231_a2_eu_module.sql: модуль A2.15 «Europska unija» — поза рівнем, 7 уроків, 164 слова, 2 тексти.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view e_lessons as
  select l.*, m.track, m.order_index as mo from public.lessons l
    join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
   where m.level_code = 'A2' and m.order_index = 15 and l.status = 'PUBLISHED';
create temp view e_words as
  select l.order_index as n, x.* from e_lessons l
    join public.lesson_items i on i.lesson_id = l.id and i.item_type = 'lexeme' join public.lexemes x on x.id = i.item_id;

select pg_temp.ok((select count(*) = 1 and bool_and(track = 'extra' and status = 'PUBLISHED' and title_ua = 'Модуль A2.15 — Європейський Союз'
  and description like '%не юридична порада%') from public.modules where level_code = 'A2' and order_index = 15),
  'A2.15 — один модуль, поза рівнем; в описі — що це не юридична порада');
select pg_temp.ok((select count(*) = 7 and bool_and(title_ua !~ '[0-9]' and title_hr !~ '[0-9]'
  and estimated_minutes = 20 and jsonb_array_length(objectives) >= 2) from e_lessons), '7 уроків, назви без номерів, по 20 хвилин');
select pg_temp.ok((select array_agg(c order by n) from (select n, count(*) as c from e_words group by n) t) = array[27, 25, 24, 23, 22, 22, 21]::bigint[],
  'слів в уроках: 27 (усі країни ЄС), 25, 24, 23, 22, 22, 21');
select pg_temp.ok((select count(distinct id) from e_words) = 164, 'слова в модулі не повторюються');
select pg_temp.ok(not exists (select 1 from e_words where status <> 'PUBLISHED'), 'усі слова опубліковані');
select pg_temp.ok((select array_agg(lemma order by lemma collate "C") from e_words where n = 1) = (select array_agg(c order by c collate "C") from unnest(array[
  'Austrija', 'Belgija', 'Bugarska', 'Cipar', 'Češka', 'Danska', 'Estonija', 'Finska', 'Francuska', 'Grčka', 'Hrvatska', 'Irska', 'Italija', 'Latvija',
  'Litva', 'Luksemburg', 'Mađarska', 'Malta', 'Nizozemska', 'Njemačka', 'Poljska', 'Portugal', 'Rumunjska', 'Slovačka', 'Slovenija', 'Španjolska', 'Švedska']) c),
  '«Країни ЄС» — рівно 27 країн ЄС');
select pg_temp.ok((select bool_and(req = 15 and opt = 2 and types = 7 and aud = 1 and gram = 1) from (
  select l.id, count(*) filter (where i.item_type = 'exercise' and i.required) as req,
         count(*) filter (where e.exercise_type in ('write_message', 'mediation') and not i.required) as opt,
         count(*) filter (where e.exercise_type = 'listening_dialogue' and i.required) as aud,
         count(distinct e.exercise_type) filter (where i.required) as types, count(*) filter (where i.item_type = 'grammar') as gram
    from e_lessons l join public.lesson_items i on i.lesson_id = l.id
    left join public.exercises e on i.item_type = 'exercise' and e.id = i.item_id group by l.id) t),
  'кожен урок: 15 вправ 7 типів, «на слух», граматика, письмо й переказ (необов’язкові)');
select pg_temp.ok(not exists (select 1 from e_lessons l join public.lesson_items i on i.lesson_id = l.id and i.item_type = 'exercise'
  join public.exercises e on e.id = i.item_id where e.status <> 'PUBLISHED'), 'усі вправи опубліковані');
-- Уроки 6 і 7 відкриваються після A2.8 і A2.12, решта — раніше: коротка відповідь «на слух» — лише з A2.8
select pg_temp.ok((select bool_and((select count(*) from jsonb_array_elements(e.task -> 'questions') q where q ? 'answer_text')
    = case when l.order_index >= 6 then 1 else 0 end) from e_lessons l join public.lesson_items i on i.lesson_id = l.id and i.item_type = 'exercise'
  join public.exercises e on e.id = i.item_id and e.exercise_type = 'listening_dialogue'), '«на слух»: коротка відповідь — лише в уроках 6 і 7');
select pg_temp.ok((select count(*) = 14 and bool_and(situation = 'education' and turns between 6 and 8) from (
  select c.id, c.situation, count(*) as turns from e_lessons l join public.conversations c on c.lesson_id = l.id and c.status = 'PUBLISHED'
    join public.conversation_turns t on t.conversation_id = c.id group by c.id) t),
  '14 діалогів ситуації «Навчання» по 6–8 реплік');

-- з уроків рівня — лише 10 знайомих слів, усі з A0: слова A1 і A2 не повторюються
select pg_temp.ok((select count(distinct w.id) = 10 and bool_and(m.level_code = 'A0') from e_words w
    join public.lesson_items i on i.item_id = w.id and i.item_type = 'lexeme' join public.lessons l on l.id = i.lesson_id and l.status = 'PUBLISHED'
    join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
   where m.track = 'core'), 'зі слів рівнів — рівно 10, усі з A0');
select pg_temp.ok((select count(*) = 115 and bool_and(cefr = case when lemma in ('Češka', 'Slovačka', 'Rumunjska', 'Grčka') then 'A0' else 'A2' end and status = 'PUBLISHED' and normalized !~ '[čćđšž]' and lemma !~ '[Ѐ-ӿ0-9]'
  and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) = 1 and regionality = 'general' and register = 'standard'
  and (part_of_speech <> 'noun' or forms ? 'gender') and (part_of_speech <> 'verb' or forms ? 'aspect'))
  from public.lexemes where source = 'claude_curriculum_a2_eu'), '115 нових слів: A2 (4 країни — A0: їх тепер учить урок географії), рід / вид, приклад, мітки');
select pg_temp.ok((select count(*) = 39 and bool_and(cefr = 'A2') from e_words w where source is distinct from 'claude_curriculum_a2_eu'
  and not exists (select 1 from public.lesson_items i join public.lessons l on l.id = i.lesson_id join public.units u on u.id = l.unit_id
    join public.modules m on m.id = u.module_id where i.item_id = w.id and m.track = 'core' and l.status = 'PUBLISHED')),
  '39 слів словника, які вперше вчать тут, — рівень A2');
select pg_temp.ok((select count(*) from public.lexemes x join (values
    ('kopno', 'суходіл, суша; материк'), ('mir', 'мир; спокій'), ('gospodarstvo', 'економіка, господарство'), ('sklad', 'гармонія, злагода'),
    ('raznolikost', 'розмаїття, різноманітність'), ('vrijednost', 'вартість; цінність'), ('predsjednik', 'президент; голова')) as v(lemma, ua)
    on v.lemma = lower(x.lemma) and v.ua = x.ukrainian_translation
   where exists (select 1 from public.content_versions c where c.entity_type = 'lexeme' and c.entity_id = x.id and c.change_reason like 'a2_eu:%')) = 7,
  '7 слів словника — точніший переклад; старі версії — у content_versions');

select pg_temp.ok((select count(*) = 2 and bool_and(cefr = 'A2' and situation = 'education' and module_order = 15 and known_ratio >= 0.9
  and word_count between 60 and 140 and jsonb_array_length(questions) = 3
  and not exists (select 1 from jsonb_array_elements(questions) x where jsonb_array_length(x -> 'options') <> 3 or not (x -> 'options') ? (x ->> 'answer')))
  from public.reading_texts where code in ('RD-A2-059', 'RD-A2-060') and source = 'claude_curriculum_a2_eu' and status = 'PUBLISHED'),
  '2 тексти модуля A2.15: 3 питання, ≥ 90 % знайомих слів');
select pg_temp.ok(not exists (select 1 from public.assessments a join public.modules m on m.id = a.module_id where m.track <> 'core' and m.level_code = 'A2')
  and not exists (select 1 from public.assessment_items i join e_lessons l on l.id = i.lesson_id), 'перевірки рівня не беруть завдань з модуля');

set local role anon;
select pg_temp.ok((select count(*) from public.lessons l join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
  where m.level_code = 'A2' and m.order_index = 15) = 7, 'гість бачить уроки модуля');
reset role;

select 'ALL TESTS PASSED' as result;
rollback;

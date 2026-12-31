-- =====================================================================
-- Тест пакета 20261227_a0_documents_module.sql: модуль A0.14 «Dokumenti: prvi koraci» — поза рівнем, 8 уроків, фрази, тексти.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view d_lessons as
  select l.*, m.track, m.order_index as mo from public.lessons l
    join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
   where m.level_code = 'A0' and m.order_index = 14 and l.status = 'PUBLISHED';
create temp view d_words as
  select l.order_index as n, x.* from d_lessons l
    join public.lesson_items i on i.lesson_id = l.id and i.item_type = 'lexeme' join public.lexemes x on x.id = i.item_id;

select pg_temp.ok((select count(*) = 1 and bool_and(track = 'extra' and status = 'PUBLISHED' and title_ua like 'Модуль A0.14 — %'
  and description like '%не юридична порада%') from public.modules where level_code = 'A0' and order_index = 14),
  'A0.14 — один модуль, поза рівнем; в описі — що це не юридична порада');
select pg_temp.ok((select count(*) = 8 and bool_and(title_ua !~ '[0-9]' and title_hr !~ '[0-9]' and order_index between 1 and 8
  and estimated_minutes = 15 and jsonb_array_length(objectives) >= 2) from d_lessons), '8 уроків, назви без номерів, по 15 хвилин');
select pg_temp.ok((select array_agg(c order by n) from (select n, count(*) as c from d_words group by n) t) = array[22, 22, 22, 21, 22, 22, 22, 22]::bigint[],
  'слів в уроках: 22, 22, 22, 21, 22, 22, 22, 22');
select pg_temp.ok((select count(distinct id) from d_words) = 175, 'слова в модулі не повторюються');
select pg_temp.ok(not exists (select 1 from d_words where status <> 'PUBLISHED'), 'усі слова опубліковані');
select pg_temp.ok((select bool_and(req = 15 and opt = 2 and types = 6 and gram = 1) from (
  select l.id, count(*) filter (where i.item_type = 'exercise' and i.required) as req,
         count(*) filter (where e.exercise_type in ('write_message', 'mediation') and not i.required) as opt,
         count(distinct e.exercise_type) filter (where i.required) as types, count(*) filter (where i.item_type = 'grammar') as gram
    from d_lessons l join public.lesson_items i on i.lesson_id = l.id
    left join public.exercises e on i.item_type = 'exercise' and e.id = i.item_id group by l.id) t),
  'кожен урок: 15 вправ 6 типів, граматика, письмо й переказ (необов’язкові)');
select pg_temp.ok((select count(*) = 16 and bool_and(situation = 'administration' and turns between 6 and 8 and own >= 2) from (
  select c.id, c.situation, count(*) as turns, count(*) filter (where t.speaker_name in ('Daša', 'Darja')) as own
    from d_lessons l join public.conversations c on c.lesson_id = l.id and c.status = 'PUBLISHED'
    join public.conversation_turns t on t.conversation_id = c.id group by c.id) t),
  '16 діалогів ситуації «Документи» по 6–8 реплік; у ролі учня — щонайменше 2');

-- 24 слова рівень учить пізніше (A0.10–A0.11): модуль дає їх раніше навмисно; samo trenutak і tko je zadnji — і в уроках 16 та 19 (20270109);
-- інших слів рівня тут немає
select pg_temp.ok((select count(distinct w.id) = 26 and count(distinct w.id) filter (where m.order_index >= 10) = 24
    and array_agg(distinct w.lemma) filter (where m.order_index < 10) = array['samo trenutak', 'tko je zadnji'] from d_words w
    join public.lesson_items i on i.item_id = w.id and i.item_type = 'lexeme' join public.lessons l on l.id = i.lesson_id and l.status = 'PUBLISHED'
    join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
   where m.level_code = 'A0' and m.track = 'core'), 'зі слів рівня A0 — рівно 26: 24 з A0.10–A0.11 і samo trenutak, tko je zadnji');

select pg_temp.ok((select count(*) = 89 and bool_and(cefr = 'A0' and status = 'PUBLISHED' and normalized !~ '[čćđšž]' and lemma !~ '[Ѐ-ӿ]'
  and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) between 1 and 2 and regionality = 'general' and register = 'standard'
  and (part_of_speech <> 'noun' or forms ? 'gender') and (part_of_speech <> 'verb' or forms ? 'aspect'))
  from public.lexemes where source = 'claude_curriculum_a0_documents'), '89 нових слів: A0, рід / вид, приклад, мітки');
select pg_temp.ok((select count(*) from public.lexemes where cefr = 'A0' and lower(lemma) in
  ('vjenčani list', 'sve je u redu', 'sud', 'sudac', 'odvjetnik', 'presuda', 'odluka')) = 7, 'слова, які вперше вчать тут, — рівень A0');
select pg_temp.ok((select count(*) from public.lexemes x join (values
    ('iskaznica', 'посвідчення; картка'), ('razmak', 'дистанція, відстань (між авто); пробіл'), ('sve je u redu', 'усе гаразд'),
    ('hzzo', 'Хорватський фонд медичного страхування'), ('udruga', 'громадська організація; асоціація, спілка'), ('presuda', 'вирок; рішення суду'),
    ('sudac', 'суддя')) as v(lemma, ua) on v.lemma = lower(x.lemma) and v.ua = x.ukrainian_translation
   where exists (select 1 from public.content_versions c where c.entity_type = 'lexeme' and c.entity_id = x.id and c.change_reason like 'a0_documents:%')) = 7,
  '7 слів словника — точніший переклад чи приклад; старі версії — у content_versions');

select pg_temp.ok((select count(*) = 18 and bool_and(cefr = 'A0' and situation = 'administration' and status = 'PUBLISHED')
  from public.phrases where source = 'claude_curriculum_a0_documents'), '18 фраз ситуації «Документи»');
select pg_temp.ok((select count(*) = 3 and bool_and(cefr = 'A0' and situation = 'administration' and module_order = 14 and known_ratio >= 0.85
  and jsonb_array_length(questions) = 3) from public.reading_texts where source = 'claude_curriculum_a0_documents' and status = 'PUBLISHED'),
  '3 тексти модуля A0.14: 3 питання, ≥ 85 % знайомих слів');
select pg_temp.ok((select count(*) = 4 and bool_and(r.situation = 'education' and r.status = 'PUBLISHED' and exists (select 1 from public.content_versions c
    where c.entity_type = 'reading_text' and c.entity_id = r.id and c.change_reason like 'a0_documents:%' and c.payload ->> 'situation' is distinct from 'education'))
  from public.reading_texts r where code in ('RD-A1-038', 'RD-A1-039', 'RD-A2-016', 'RD-A2-023')),
  '4 тексти про курси хорватської — «Навчання»; старі версії — у content_versions');
select pg_temp.ok(not exists (select 1 from public.assessments a join public.modules m on m.id = a.module_id where m.track <> 'core' and m.level_code = 'A0')
  and not exists (select 1 from public.assessment_items i join d_lessons l on l.id = i.lesson_id), 'перевірки рівня не беруть завдань з модуля');

set local role anon;
select pg_temp.ok((select count(*) from public.lessons where unit_id = '5489bae9-16d5-5c01-b19c-2016baa6f5a1' and level_code = 'A0') = 8, 'гість бачить уроки модуля');
reset role;

select 'ALL TESTS PASSED' as result;
rollback;

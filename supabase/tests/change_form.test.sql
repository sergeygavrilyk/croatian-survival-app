-- =====================================================================
-- Тести: M44 (вправа change_form, exercises.grammar_topic_id) і пакет 20270113_1_change_form_trial.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create or replace function pg_temp.accepts(question text, answer text, task jsonb) returns boolean language plpgsql as $$
begin
  insert into public.exercises (exercise_type, question_text, correct_answer, task) values ('change_form', question, answer, task);
  return true;
exception when check_violation then return false;
end $$;

select pg_temp.ok(pg_temp.accepts('Trebam ___.', 'kartu', '{"base": "karta", "ua": "Треба.", "rule_ua": "Кого?"}'), 'повне завдання — можна');
select pg_temp.ok(not pg_temp.accepts('Trebam ___.', 'kartu', null), 'без завдання — ні');
select pg_temp.ok(not pg_temp.accepts('Trebam ___.', 'kartu', '{"base": "karta", "ua": "Треба."}'), 'без правила — ні');
select pg_temp.ok(not pg_temp.accepts('Trebam ___.', 'kartu', '{"base": "karta", "rule_ua": "Кого?"}'), 'без перекладу — ні');
select pg_temp.ok(not pg_temp.accepts('Trebam kartu.', 'kartu', '{"base": "karta", "ua": "Треба.", "rule_ua": "Кого?"}'), 'без пропуску — ні');
select pg_temp.ok(not pg_temp.accepts('Trebam ___.', 'karta', '{"base": "karta", "ua": "Треба.", "rule_ua": "Кого?"}'), 'форма не змінюється — ні');

create temp view trial as
  select e.*, t.cefr from public.exercises e join public.grammar_topics t on t.id = e.grammar_topic_id
   where e.status = 'PUBLISHED' and t.id in ('87d9e203-7b7e-5937-a36b-46e64d4ab14a', '0db658cb-b2ed-5719-bced-f95a93cf15ce', '387f7bea-839e-56ae-bbfd-213aacbe7c26');

select pg_temp.ok((select count(*) = 3 and bool_and(n = 10) from (
  select grammar_topic_id, count(*) as n from trial e where exercise_type = 'change_form'
     and exists (select 1 from public.content_reviews c where c.entity_type = 'exercise' and c.entity_id = e.id and c.notes like 'change_form_trial:%')
   group by 1) x), 'у кожній темі проби — 10 вправ пакета, кожна з записом перевірки');
select pg_temp.ok(not exists (select 1 from trial where exercise_type = 'change_form' and level <> cefr), 'рівень вправи — як у теми');
select pg_temp.ok(not exists (select 1 from trial where exercise_type = 'fill_in_the_blank' and correct_answer in ('vruća', 'ne', 'crvenoj')),
  'вправи не про цю тему — без позначки');
select pg_temp.ok(not exists (select 1 from public.lesson_items i join trial e on e.id = i.item_id
   where i.item_type = 'exercise' and e.exercise_type = 'change_form'), 'нові вправи — поза уроками');

-- тему видалено — вправа лишається без позначки
insert into public.grammar_topics (id, title_ua, cefr) values ('44000000-0000-4000-8000-000000000001', 'Проба', 'A1');
insert into public.exercises (id, exercise_type, question_text, correct_answer, grammar_topic_id)
values ('44000000-0000-4000-8000-000000000002', 'type_answer', 'x', 'x', '44000000-0000-4000-8000-000000000001');
delete from public.grammar_topics where id = '44000000-0000-4000-8000-000000000001';
select pg_temp.ok((select grammar_topic_id is null from public.exercises where id = '44000000-0000-4000-8000-000000000002'), 'видалення теми не видаляє вправу');

select 'ALL TESTS PASSED' as result;
rollback;

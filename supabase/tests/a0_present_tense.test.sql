-- =====================================================================
-- Тести: «Теперішній час: radim, radiš, radi» в уроці 12 · 2026-12-22
-- Запускати ПІСЛЯ 20261222_a0_present_tense.sql. БЕЗПЕЧНО: одна транзакція, у кінці ROLLBACK.
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view l12 as select * from public.lesson_items where lesson_id = '2fa5fa38-9641-5dc5-9156-6a3f7fe8035b';

select pg_temp.ok((select count(*) from public.grammar_rules r join public.grammar_topics g on g.id = r.topic_id
   where g.id = 'db2c78a0-e33b-55ff-b102-4c085e38f1c1' and g.cefr = 'A0' and g.status = 'PUBLISHED'
     and jsonb_array_length(r.examples) >= 4 and length(r.explanation_ua) >= 150) = 3, 'тема A0: 3 правила, у кожному — пояснення й 4+ приклади');
select pg_temp.ok((select array_agg(item_id::text) from l12 where item_type = 'grammar') = array['db2c78a0-e33b-55ff-b102-4c085e38f1c1']
  and exists (select 1 from public.lesson_grammar where lesson_id = '2fa5fa38-9641-5dc5-9156-6a3f7fe8035b' and grammar_topic_id = 'db2c78a0-e33b-55ff-b102-4c085e38f1c1'),
  'урок 12: одна тема граматики — теперішній час');
select pg_temp.ok((select g.order_index from l12 g where g.item_type = 'grammar') < (select min(order_index) from l12 where item_type = 'exercise')
  and not exists (select 1 from l12 group by order_index having count(*) > 1), 'тема стоїть перед вправами; місця не повторюються');
select pg_temp.ok((select count(*) from l12 i join public.exercises e on e.id = i.item_id and e.status = 'PUBLISHED' where i.item_type = 'exercise' and i.required) = 15
  and (select count(*) from l12 i join public.exercises e on e.id = i.item_id where i.item_type = 'exercise' and i.target_skill = 'grammar') = 3
  and not exists (select 1 from l12 i join public.exercises e on e.id = i.item_id where i.item_type = 'exercise' and e.status <> 'PUBLISHED'),
  '15 обов''язкових вправ, з них 3 — на граматику');
select pg_temp.ok(not exists (select 1 from l12 i join public.exercises e on e.id = i.item_id
   where i.item_type = 'exercise' and e.exercise_type = 'multiple_choice' and not e.options ? e.correct_answer), 'правильна відповідь є серед варіантів');
select pg_temp.ok((select count(*) from public.exercises where id in ('aae3e503-f726-539a-9be1-c4ee73c99b35', '16138d9f-ba6c-512a-ab17-ad17d107e12c') and status = 'DEPRECATED') = 2
  and (select count(*) from public.content_versions where entity_id = '2fa5fa38-9641-5dc5-9156-6a3f7fe8035b' and change_reason = 'a0_present_tense: стара версія') = 1,
  'старі вправи — DEPRECATED, стара версія уроку збережена один раз');

select 'ALL TESTS PASSED' as result;
rollback;

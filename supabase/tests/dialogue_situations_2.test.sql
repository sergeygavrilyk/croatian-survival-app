-- =====================================================================
-- Тест пакета 20270112_1_dialogue_situations_2.sql: 16 діалогів — у своїх ситуаціях; у «Банку» — лише про банк.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view moved as
  select c.*, d.was, d.want from public.conversations c join (values
    ('b6dd8e3b-1702-5439-bdc2-3524feecf7d1'::uuid, 'small_talk', 'health'),
    ('6c4768c0-e6c4-5ac0-b4d3-953f655a0cb4'::uuid, 'small_talk', 'health'),
    ('9f4f9ff7-6d4c-5988-ae7a-b3e32cf1bb4d'::uuid, 'small_talk', 'education'),
    ('478c52ca-ccf4-5b83-8f0e-2d35adfccfb9'::uuid, 'small_talk', 'education'),
    ('420004fb-40ca-5b0b-8ea6-a602d5b3ff5a'::uuid, 'small_talk', 'education'),
    ('d8bce6ec-0316-5fe5-a79c-7a3f296ddf01'::uuid, 'small_talk', 'education'),
    ('06850f31-dc68-5110-ac28-0f86e98b1791'::uuid, 'small_talk', 'education'),
    ('f17c113b-71a5-50a2-9b00-03d781e34eb2'::uuid, 'small_talk', 'education'),
    ('b2f1d008-6695-5461-bba0-4495732d5145'::uuid, 'small_talk', 'education'),
    ('32fbae58-4fa2-52ed-ab9c-e3045f0b36fe'::uuid, 'small_talk', 'education'),
    ('7e25e3e7-161a-5d8b-8b2b-65e08ddeacdc'::uuid, 'bank', 'housing'),
    ('2fb6ce2d-1734-5a31-994e-3b96d36c0522'::uuid, 'bank', 'housing'),
    ('24206769-8574-5525-b2ef-a8e2e29dbcb5'::uuid, 'bank', 'administration'),
    ('3f4fb8ff-2285-5d71-b0e7-f87fc265df15'::uuid, 'administration', 'bank'),
    ('15ccc6bf-00ef-531e-8a1a-ce0ef852febd'::uuid, 'administration', 'bank'),
    ('3c745497-6d3c-55f1-8258-16ce417fbbbf'::uuid, 'administration', 'bank')
  ) as d(id, was, want) on d.id = c.id;

select pg_temp.ok((select count(*) = 16 and bool_and(m.situation = m.want and m.status = 'PUBLISHED' and l.status = 'PUBLISHED')
  from moved m join public.lessons l on l.id = m.lesson_id), '16 діалогів — у своїх ситуаціях і у своїх уроках');
select pg_temp.ok((select count(*) = 16 and bool_and(v.payload ->> 'situation' = m.was) from moved m
    join public.content_versions v on v.entity_type = 'conversation' and v.entity_id = m.id and v.change_reason like 'dialogue_situations_2:%'),
  'стара версія кожного — у content_versions, рівно одна');
select pg_temp.ok(not exists (select 1 from public.conversations c where c.status = 'PUBLISHED' and c.situation = 'bank'
    and not exists (select 1 from public.conversation_turns t where t.conversation_id = c.id and t.hr_text ~* 'bank|račun|novac')
    and c.title_hr <> 'U banci'), 'у «Банку» — лише діалоги про банк, рахунок чи гроші');

select 'ALL TESTS PASSED' as result;
rollback;

-- =====================================================================
-- Тест пакета 20270111_1_dialogue_situations.sql: «У банку» — у «Банку», «У поліклініці» — у «Здоров'ї».
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view moved as
  select c.*, d.want from public.conversations c
    join (values ('0f598eed-50bd-539c-8fdd-a5634c0c4626'::uuid, 'bank'), ('2c6bdf66-d1c0-5db4-bb83-1fb938e373bb'::uuid, 'health')) as d(id, want) on d.id = c.id;

select pg_temp.ok((select count(*) = 2 and bool_and(situation = want and status = 'PUBLISHED' and level = 'A0') from moved),
  'два діалоги A0 — у своїх ситуаціях');
select pg_temp.ok((select count(*) = 2 and bool_and(l.status = 'PUBLISHED') from moved m join public.lessons l on l.id = m.lesson_id),
  'діалоги лишились у своїх уроках');
select pg_temp.ok((select count(*) = 2 and bool_and(v.payload ->> 'situation' = 'small_talk') from moved m
    join public.content_versions v on v.entity_type = 'conversation' and v.entity_id = m.id and v.change_reason like 'dialogue_situations:%'),
  'стара версія кожного — у content_versions, рівно одна');

select 'ALL TESTS PASSED' as result;
rollback;

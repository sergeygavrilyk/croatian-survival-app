-- =====================================================================
-- Тест M31: записи, які робить лише сервер, і email профілю
--   * anon / authenticated не мають права insert на ai_conversations, ai_messages, ai_usage_events,
--     assessment_attempts і update на ai_conversations; читати свої рядки — можуть;
--   * service_role (сервер застосунку) — пише;
--   * користувач не змінює profiles.email сам, інші поля профілю — змінює; власник БД — змінює.
-- Транзакція з ROLLBACK — слідів не лишається. Успіх — «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.raises(q text) returns boolean language plpgsql as $$
begin
  execute q;
  return false;
exception when others then
  return true;
end $$;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

-- ---------------------------------------------------------------- права
select pg_temp.ok(
  not exists (
    select 1
    from unnest(array['public.ai_conversations', 'public.ai_messages', 'public.ai_usage_events', 'public.assessment_attempts']) t,
         unnest(array['anon', 'authenticated']) r
    where has_table_privilege(r, t, 'insert')
  ),
  'anon і authenticated не вставляють розмови, репліки AI, облік AI і результати тестів');
select pg_temp.ok(not has_table_privilege('authenticated', 'public.ai_conversations', 'update')
              and not has_table_privilege('anon', 'public.ai_conversations', 'update'),
  'anon і authenticated не змінюють розмови');
select pg_temp.ok(
  not exists (
    select 1
    from unnest(array['public.ai_conversations', 'public.ai_messages', 'public.ai_usage_events', 'public.assessment_attempts']) t
    where not has_table_privilege('authenticated', t, 'select')
  ),
  'authenticated і далі читає ці таблиці (свої рядки — RLS)');
select pg_temp.ok(
  not exists (
    select 1
    from unnest(array['public.ai_conversations', 'public.ai_messages', 'public.ai_usage_events', 'public.assessment_attempts']) t
    where not has_table_privilege('service_role', t, 'insert')
  ),
  'service_role (сервер застосунку) вставляє в ці таблиці');

-- ---------------------------------------------------------------- email профілю
insert into auth.users (id, email) values
  ('a3100000-0000-4000-8000-0000000000a1', 'm31-user-a@example.invalid'),
  ('b3100000-0000-4000-8000-0000000000b1', 'm31-user-b@example.invalid');
insert into public.profiles (id, email) values
  ('a3100000-0000-4000-8000-0000000000a1', 'm31-user-a@example.invalid'),
  ('b3100000-0000-4000-8000-0000000000b1', 'm31-user-b@example.invalid')
on conflict (id) do nothing;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a3100000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
update public.profiles set email = 'm31-victim@example.invalid', daily_goal_minutes = 15
  where id = 'a3100000-0000-4000-8000-0000000000a1';
reset role;
select pg_temp.ok((select email = 'm31-user-a@example.invalid' and daily_goal_minutes = 15 from public.profiles
                   where id = 'a3100000-0000-4000-8000-0000000000a1'),
  'користувач не змінює свій email, інші поля профілю змінює');

set local role authenticated;
update public.profiles set email = 'm31-user-b@example.invalid' where id = 'a3100000-0000-4000-8000-0000000000a1';
reset role;
select pg_temp.ok((select email from public.profiles where id = 'a3100000-0000-4000-8000-0000000000a1') = 'm31-user-a@example.invalid',
  'чужу адресу собі не записати');

update public.profiles set email = 'm31-new-a@example.invalid' where id = 'a3100000-0000-4000-8000-0000000000a1';
select pg_temp.ok((select email from public.profiles where id = 'a3100000-0000-4000-8000-0000000000a1') = 'm31-new-a@example.invalid',
  'власник БД змінює email');

-- ---------------------------------------------------------------- сервер пише, користувач читає
set local role service_role;
select set_config('request.jwt.claims', '{"sub":"a3100000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
select pg_temp.ok(not pg_temp.raises($q$insert into public.ai_conversations (id, user_id, mode)
  values ('a3100000-1111-4000-8000-0000000000a1', 'a3100000-0000-4000-8000-0000000000a1', 'roleplay')$q$),
  'сервер створює розмову');
select pg_temp.ok(not pg_temp.raises($q$insert into public.ai_messages (conversation_id, role, content)
  values ('a3100000-1111-4000-8000-0000000000a1', 'assistant', 'Dobar dan!')$q$),
  'сервер додає репліку');

set local role authenticated;
select pg_temp.ok((select count(*) from public.ai_messages where conversation_id = 'a3100000-1111-4000-8000-0000000000a1') = 1,
  'A бачить репліку у своїй розмові');
select pg_temp.ok(pg_temp.raises($q$insert into public.ai_messages (conversation_id, role, content)
  values ('a3100000-1111-4000-8000-0000000000a1', 'assistant', 'підробка')$q$),
  'A не додає репліку AI напряму');
select pg_temp.ok(pg_temp.raises($q$update public.ai_conversations set user_turns = 0$q$),
  'A не змінює розмову напряму');

select set_config('request.jwt.claims', '{"sub":"b3100000-0000-4000-8000-0000000000b1","role":"authenticated"}', true);
select pg_temp.ok((select count(*) from public.ai_messages where conversation_id = 'a3100000-1111-4000-8000-0000000000a1') = 0,
  'B не бачить реплік A');

reset role;
select 'ALL TESTS PASSED' as result;
rollback;

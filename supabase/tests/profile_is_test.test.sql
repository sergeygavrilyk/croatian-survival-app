-- =====================================================================
-- Тест M30: profiles.is_test і ops.analytics_events_real
--   * за замовчуванням is_test = false; користувач не може змінити позначку сам;
--   * інші поля профілю користувач і далі змінює;
--   * ops.analytics_events_real не містить подій тестового акаунта, а події звичайного — містить;
--   * anon / authenticated не читають ops.analytics_events_real.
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

insert into auth.users (id, email) values
  ('aaaaaaaa-0000-4000-8000-0000000000a1', 'is-test-real@example.invalid'),
  ('bbbbbbbb-0000-4000-8000-0000000000b2', 'is-test-e2e@example.invalid');
insert into public.profiles (id, email) values
  ('aaaaaaaa-0000-4000-8000-0000000000a1', 'is-test-real@example.invalid'),
  ('bbbbbbbb-0000-4000-8000-0000000000b2', 'is-test-e2e@example.invalid')
on conflict (id) do nothing;

select pg_temp.ok((select count(*) from public.profiles
                   where id in ('aaaaaaaa-0000-4000-8000-0000000000a1', 'bbbbbbbb-0000-4000-8000-0000000000b2')
                     and not is_test) = 2,
  'новий профіль — is_test = false');

-- Власник БД позначає тестовий акаунт (так робить пакет у data_fixes/)
update public.profiles set is_test = true where id = 'bbbbbbbb-0000-4000-8000-0000000000b2';
select pg_temp.ok((select is_test from public.profiles where id = 'bbbbbbbb-0000-4000-8000-0000000000b2'),
  'власник БД ставить is_test = true');

insert into public.analytics_events (user_id, event_name) values
  ('aaaaaaaa-0000-4000-8000-0000000000a1', 'app_open'),
  ('bbbbbbbb-0000-4000-8000-0000000000b2', 'app_open'),
  ('bbbbbbbb-0000-4000-8000-0000000000b2', 'lesson_started');

select pg_temp.ok((select count(*) from ops.analytics_events_real
                   where user_id = 'aaaaaaaa-0000-4000-8000-0000000000a1') = 1,
  'події звичайного користувача — в ops.analytics_events_real');
select pg_temp.ok((select count(*) from ops.analytics_events_real
                   where user_id = 'bbbbbbbb-0000-4000-8000-0000000000b2') = 0,
  'події тестового акаунта — не в ops.analytics_events_real');
select pg_temp.ok((select count(*) from public.analytics_events
                   where user_id = 'bbbbbbbb-0000-4000-8000-0000000000b2') = 2,
  'самі події тестового акаунта лишаються в public.analytics_events');

-- ---------------------------------------------------------------- звичайний користувач
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-4000-8000-0000000000a1","role":"authenticated"}', true);

update public.profiles set is_test = true, daily_goal_minutes = 15 where id = 'aaaaaaaa-0000-4000-8000-0000000000a1';
reset role;
select pg_temp.ok((select not is_test and daily_goal_minutes = 15 from public.profiles
                   where id = 'aaaaaaaa-0000-4000-8000-0000000000a1'),
  'користувач не ставить собі is_test, інші поля профілю змінює');

-- ---------------------------------------------------------------- тестовий акаунт
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"bbbbbbbb-0000-4000-8000-0000000000b2","role":"authenticated"}', true);

update public.profiles set is_test = false where id = 'bbbbbbbb-0000-4000-8000-0000000000b2';
select pg_temp.ok(pg_temp.raises($q$select count(*) from ops.analytics_events_real$q$),
  'authenticated не читає ops.analytics_events_real');
reset role;
select pg_temp.ok((select is_test from public.profiles where id = 'bbbbbbbb-0000-4000-8000-0000000000b2'),
  'тестовий акаунт не знімає позначку сам');

set local role anon;
select pg_temp.ok(pg_temp.raises($q$select count(*) from ops.analytics_events_real$q$),
  'anon не читає ops.analytics_events_real');
reset role;

select 'ALL TESTS PASSED';
rollback;

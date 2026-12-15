-- =====================================================================
-- Тест M34: public.learning_days() — денні підсумки для серії 🔥
--   * день — у часовому поясі профілю; без поясу — Europe/Zagreb; невідомий пояс — UTC;
--   * рахуються лише навчальні події з переліку і повторення карток; p_since обрізає вікно;
--   * понад 1 000 дій — жоден день не губиться (рядок на день, а не на подію);
--   * видно лише свої дні; anon і без входу — нічого.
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

-- a1 — Варшава; b2 — без поясу; c3 — невідомий пояс; d4 — 100 днів по 24 дії
insert into auth.users (id, email) values
  ('aaaaaaaa-0034-4000-8000-0000000000a1', 'days-a@example.invalid'),
  ('bbbbbbbb-0034-4000-8000-0000000000b2', 'days-b@example.invalid'),
  ('cccccccc-0034-4000-8000-0000000000c3', 'days-c@example.invalid'),
  ('dddddddd-0034-4000-8000-0000000000d4', 'days-d@example.invalid');
insert into public.profiles (id, email) values
  ('aaaaaaaa-0034-4000-8000-0000000000a1', 'days-a@example.invalid'),
  ('bbbbbbbb-0034-4000-8000-0000000000b2', 'days-b@example.invalid'),
  ('cccccccc-0034-4000-8000-0000000000c3', 'days-c@example.invalid'),
  ('dddddddd-0034-4000-8000-0000000000d4', 'days-d@example.invalid')
on conflict (id) do nothing;
update public.profiles set timezone = 'Europe/Warsaw' where id = 'aaaaaaaa-0034-4000-8000-0000000000a1';
update public.profiles set timezone = null            where id = 'bbbbbbbb-0034-4000-8000-0000000000b2';
update public.profiles set timezone = 'Mars/Base'     where id = 'cccccccc-0034-4000-8000-0000000000c3';
update public.profiles set timezone = 'Europe/Zagreb' where id = 'dddddddd-0034-4000-8000-0000000000d4';

-- Опорний день — 10 днів тому (UTC): тест не залежить від дати запуску й вікна 400 днів
create temporary table t_base on commit drop as
  select (date_trunc('day', now() at time zone 'UTC') - interval '10 days') as d;
grant select on t_base to anon, authenticated;

insert into public.analytics_events (user_id, event_name, occurred_at)
select u::uuid, e, (b.d + t::interval) at time zone 'UTC'
from t_base b, (values
  ('aaaaaaaa-0034-4000-8000-0000000000a1', 'lesson_completed',   '10 hours'),
  ('aaaaaaaa-0034-4000-8000-0000000000a1', 'exercise_completed', '23 hours 30 minutes'),  -- у Варшаві вже наступний день
  ('aaaaaaaa-0034-4000-8000-0000000000a1', 'app_open',           '50 hours'),             -- не навчання
  ('aaaaaaaa-0034-4000-8000-0000000000a1', 'lesson_completed',   '-100 hours'),           -- до p_since
  ('bbbbbbbb-0034-4000-8000-0000000000b2', 'lesson_completed',   '23 hours 30 minutes'),
  ('cccccccc-0034-4000-8000-0000000000c3', 'lesson_completed',   '23 hours 30 minutes')
) v(u, e, t);

insert into public.srs_reviews (user_id, lexeme_id, result, created_at)
select 'aaaaaaaa-0034-4000-8000-0000000000a1', (select id from public.lexemes order by id limit 1), 1,
       (b.d + interval '10 hours 5 minutes') at time zone 'UTC'
from t_base b;

insert into public.analytics_events (user_id, event_name, occurred_at)
select 'dddddddd-0034-4000-8000-0000000000d4', 'exercise_completed',
       ((b.d - make_interval(days => n)) + interval '10 hours' + make_interval(mins => k)) at time zone 'UTC'
from t_base b, generate_series(0, 99) n, generate_series(1, 24) k;

create or replace function pg_temp.days(p_since timestamptz)
returns table (day date, actions integer, last_at timestamptz) language sql as $$
  select * from public.learning_days(p_since, array['lesson_completed', 'exercise_completed'])
$$;

-- ---------------------------------------------------------------- Варшава
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0034-4000-8000-0000000000a1","role":"authenticated"}', true);

select pg_temp.ok((select array_agg(x.day - b.d::date order by x.day) = array[0, 1]
                   from t_base b, pg_temp.days((select d from t_base) at time zone 'UTC') x),
  'заняття о 23:30 UTC у Варшаві — наступний день; не навчальні події й давніші за p_since не рахуються');
select pg_temp.ok((select x.actions = 2 and x.last_at = (b.d + interval '10 hours 5 minutes') at time zone 'UTC'
                   from t_base b, pg_temp.days((select d from t_base) at time zone 'UTC') x where x.day = b.d::date),
  'подія уроку + повторення картки = 2 дії; last_at — остання з них');
select pg_temp.ok((select count(*) = 3 from pg_temp.days(now() - interval '120 days')),
  'ширше вікно — видно і давніший день');
select pg_temp.ok((select count(*) = 1 from public.learning_days(now() - interval '120 days', array[]::text[])),
  'порожній перелік подій — лишаються повторення карток');

-- ---------------------------------------------------------------- без поясу й невідомий пояс
select set_config('request.jwt.claims', '{"sub":"bbbbbbbb-0034-4000-8000-0000000000b2","role":"authenticated"}', true);
select pg_temp.ok((select x.day = b.d::date + 1 from t_base b, pg_temp.days(now() - interval '120 days') x),
  'немає поясу в профілі — Europe/Zagreb');
select set_config('request.jwt.claims', '{"sub":"cccccccc-0034-4000-8000-0000000000c3","role":"authenticated"}', true);
select pg_temp.ok((select x.day = b.d::date from t_base b, pg_temp.days(now() - interval '120 days') x),
  'невідомий пояс — UTC, без помилки');

-- ---------------------------------------------------------------- 2 400 дій за 100 днів
select set_config('request.jwt.claims', '{"sub":"dddddddd-0034-4000-8000-0000000000d4","role":"authenticated"}', true);
select pg_temp.ok((select count(*) = 100 and min(x.actions) = 24 and max(x.actions) = 24 and max(x.day) - min(x.day) = 99
                   from pg_temp.days(now() - interval '120 days') x),
  '2 400 дій за 100 днів — рівно 100 рядків по 24 дії');
select pg_temp.ok((select count(*) = 0 from pg_temp.days(now() + interval '1 day')), 'вікно з майбутнього — порожньо');

-- ---------------------------------------------------------------- доступ
select set_config('request.jwt.claims', '{}', true);
select pg_temp.ok((select count(*) = 0 from pg_temp.days(now() - interval '120 days')), 'без користувача в токені — порожньо');
set local role anon;
select pg_temp.ok(pg_temp.raises($q$select * from public.learning_days(now() - interval '1 day', array['lesson_completed'])$q$),
  'anon не запускає функцію');
reset role;
select pg_temp.ok((select not p.prosecdef and p.provolatile = 's' from pg_proc p
                   where p.oid = 'public.learning_days(timestamptz, text[])'::regprocedure),
  'security invoker (діють RLS) і stable (лише читання)');

select 'ALL TESTS PASSED' as result;
rollback;

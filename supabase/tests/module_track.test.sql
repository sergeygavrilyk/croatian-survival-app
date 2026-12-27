-- =====================================================================
-- Тести: modules.track (M36) · 2026-12-22
-- Запускати ПІСЛЯ 20261222180000_m36_module_track.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

-- true — база не прийняла таке значення track
create or replace function pg_temp.rejects(v text) returns boolean language plpgsql as $$
begin
  update public.modules set track = v where level_code = 'A0' and order_index = 1;
  return false;
exception when check_violation or not_null_violation then
  return true;
end $$;

select pg_temp.ok((select array_agg(level_code || '.' || order_index || ' ' || track order by level_code, order_index) from public.modules
   where level_code in ('A0', 'A1', 'A2') and track <> 'core') = array['A0.12 extra', 'A0.13 extra', 'A0.14 extra', 'A2.15 extra'],
  'модулі A0–A2 — core, крім A0.12 (робота), A0.13 (навчання), A0.14 (документи) і A2.15 (Європейський Союз) — поза рівнем');
select pg_temp.ok((select column_default from information_schema.columns
   where table_schema = 'public' and table_name = 'modules' and column_name = 'track') = '''core''::text',
  'новий модуль без виду — core');

select pg_temp.ok(bool_and(pg_temp.rejects(v)), 'невідомий, порожній чи відсутній вид — відхилено')
  from unnest(array['', 'Adult', '18+', 'slang', null]) as v;
select pg_temp.ok(bool_and(not pg_temp.rejects(v)), 'extra, adult і core приймаються')
  from unnest(array['extra', 'adult', 'core']) as v;

-- Звичайний користувач бачить вид модуля, але не змінює його
grant select, update on public.modules to authenticated;
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
select pg_temp.ok((select count(track) from public.modules where level_code = 'A0' and status = 'PUBLISHED') > 0,
  'звичайний користувач читає вид модуля');
update public.modules set track = 'adult' where level_code = 'A0';
reset role;
select pg_temp.ok(not exists (select 1 from public.modules where level_code = 'A0' and track = 'adult'),
  'звичайний користувач вид модуля не змінює (RLS)');

select 'ALL TESTS PASSED' as result;
rollback;

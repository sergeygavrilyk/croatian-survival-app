-- =====================================================================
-- Тести: група фрази за метою (M43, phrases.purpose)
-- Запускати ПІСЛЯ supabase/data_fixes/20270110_2_phrase_purpose.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

select pg_temp.ok(not exists (select 1 from public.phrases where status = 'PUBLISHED' and situation is not null and purpose is null),
  'у кожної опублікованої фрази ситуації є група');
select pg_temp.ok(not exists (select 1 from public.phrases where status = 'PUBLISHED' and purpose = 'fillers' and situation <> 'small_talk'), 'слівця — лише в дружній розмові');

do $$
begin
  update public.phrases set purpose = 'vyhadana' where id = (select id from public.phrases limit 1);
  raise exception 'FAIL: невідома група пройшла';
exception when check_violation then null;
end $$;

select 'ALL TESTS PASSED' as result;
rollback;

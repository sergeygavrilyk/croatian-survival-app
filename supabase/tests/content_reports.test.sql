-- =====================================================================
-- Тести M40, M41: «Повідомити про помилку» (content_reports) — хто що може, ліміт, автотести
-- Запускати ПІСЛЯ supabase/migrations/20261230110000_m41_content_reports_test_cleanup.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;
-- Код помилки запиту; порожньо — запит пройшов
create or replace function pg_temp.err(q text) returns text language plpgsql as $$
begin
  execute q;
  return '';
exception when others then
  return sqlstate;
end $$;
create or replace function pg_temp.as_user(u uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', u, 'role', 'authenticated')::text, true),
         set_config('request.jwt.claim.sub', u::text, true) $$;
grant execute on all functions in schema pg_temp to authenticated;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000040a1', 'm40-a@example.com'),
  ('00000000-0000-4000-8000-0000000040b2', 'm40-b@example.com'),
  ('00000000-0000-4000-8000-0000000040c3', 'm40-admin@example.com'),
  ('00000000-0000-4000-8000-0000000040d4', 'm40-e2e@example.com');
insert into public.profiles (id, email) values
  ('00000000-0000-4000-8000-0000000040a1', 'm40-a@example.com'), ('00000000-0000-4000-8000-0000000040d4', 'm40-e2e@example.com') on conflict (id) do nothing;
insert into public.app_admins (user_id) values ('00000000-0000-4000-8000-0000000040c3');
update public.profiles set is_test = true where id = '00000000-0000-4000-8000-0000000040d4';

select pg_temp.ok(not has_table_privilege('anon', 'public.content_reports', 'select') and not has_table_privilege('anon', 'public.content_reports', 'insert')
  and not has_table_privilege('authenticated', 'public.content_reports', 'delete')
  and not has_column_privilege('authenticated', 'public.content_reports', 'comment', 'update'), 'гість не має доступу; людина не видаляє й не переписує повідомлень');
select pg_temp.ok(not has_function_privilege('authenticated', 'public.content_reports_before_insert()', 'execute'), 'функцію тригера напряму не викликати');

set local role authenticated;
select pg_temp.as_user('00000000-0000-4000-8000-0000000040a1');
select pg_temp.ok(pg_temp.err($q$insert into public.content_reports (id, user_id, target, reason, comment, status, is_test)
  values ('00000000-0000-4000-8000-000000004001', '00000000-0000-4000-8000-0000000040a1', 'exercise', 'also_correct', 'Zub me boli', 'done', true)$q$) = '', 'людина додає своє');
select pg_temp.ok((select status = 'new' and not is_test from public.content_reports where id = '00000000-0000-4000-8000-000000004001'), 'стан і «автотест» ставить база, а не людина');
select pg_temp.ok(pg_temp.err($q$insert into public.content_reports (user_id, target, reason) values ('00000000-0000-4000-8000-0000000040b2', 'app', 'other')$q$) = '42501', 'від чужого імені — не можна');
select pg_temp.ok(pg_temp.err($q$insert into public.content_reports (user_id, target, reason) values ('00000000-0000-4000-8000-0000000040a1', 'lesson', 'other')$q$) = '23514'
  and pg_temp.err($q$insert into public.content_reports (user_id, target, reason) values ('00000000-0000-4000-8000-0000000040a1', 'app', 'spam')$q$) = '23514'
  and pg_temp.err($q$insert into public.content_reports (user_id, target, reason, comment) values ('00000000-0000-4000-8000-0000000040a1', 'app', 'other', repeat('а', 501))$q$) = '23514',
  'невідомі види й задовгий коментар база відкидає');
update public.content_reports set status = 'done' where id = '00000000-0000-4000-8000-000000004001';
select pg_temp.ok((select status from public.content_reports where id = '00000000-0000-4000-8000-000000004001') = 'new', 'людина не закриває повідомлень');

insert into public.content_reports (user_id, target, reason, created_at) select '00000000-0000-4000-8000-0000000040a1', 'app', 'other', now() - interval '3 days' from generate_series(1, 19);
select pg_temp.ok(pg_temp.err($q$insert into public.content_reports (user_id, target, reason) values ('00000000-0000-4000-8000-0000000040a1', 'app', 'other')$q$) = 'PT429', '21-ше за добу — ліміт, навіть з давньою датою');
select pg_temp.ok(pg_temp.err($q$insert into public.content_reports (id, user_id, target, reason) values ('00000000-0000-4000-8000-000000004001', '00000000-0000-4000-8000-0000000040a1', 'app', 'other')$q$) = '23505', 'повтор того самого номера — «уже є», а не ліміт');

select pg_temp.as_user('00000000-0000-4000-8000-0000000040b2');
select pg_temp.ok((select count(*) from public.content_reports) = 0, 'чужих повідомлень не видно');

select pg_temp.as_user('00000000-0000-4000-8000-0000000040d4');
insert into public.content_reports (user_id, target, reason) select '00000000-0000-4000-8000-0000000040d4', 'app', 'other' from generate_series(1, 25);
select pg_temp.ok((select count(*) from public.content_reports where is_test) = 25, 'автотести — з позначкою й без ліміту');

select pg_temp.as_user('00000000-0000-4000-8000-0000000040c3');
select pg_temp.ok((select count(*) from public.content_reports where user_id = '00000000-0000-4000-8000-0000000040a1') = 20, 'адміністратор бачить повідомлення людей');
update public.content_reports set status = 'done', resolved_at = now() where id = '00000000-0000-4000-8000-000000004001';
select pg_temp.ok((select status from public.content_reports where id = '00000000-0000-4000-8000-000000004001') = 'done', 'адміністратор закриває повідомлення');
reset role;

-- M41: старі повідомлення автотестів прибираються з новим; повідомлення людей і свіжі — ні
update public.content_reports set created_at = now() - interval '31 days' where user_id = '00000000-0000-4000-8000-0000000040a1';
update public.content_reports set created_at = now() - interval '29 days' where user_id = '00000000-0000-4000-8000-0000000040d4';
update public.content_reports set created_at = now() - interval '31 days'
  where id in (select id from public.content_reports where user_id = '00000000-0000-4000-8000-0000000040d4' limit 5);
insert into public.content_reports (user_id, target, reason) values ('00000000-0000-4000-8000-0000000040b2', 'app', 'other');
select pg_temp.ok((select count(*) from public.content_reports where user_id = '00000000-0000-4000-8000-0000000040d4') = 25, 'повідомлення людини нічого не прибирає');
set local role authenticated;
select pg_temp.as_user('00000000-0000-4000-8000-0000000040d4');
insert into public.content_reports (user_id, target, reason) values ('00000000-0000-4000-8000-0000000040d4', 'app', 'other');
reset role;
select pg_temp.ok((select count(*) from public.content_reports where user_id = '00000000-0000-4000-8000-0000000040d4') = 21, 'старші за 30 днів автотести прибрано, 20 свіжіших і нове — на місці');
select pg_temp.ok((select count(*) from public.content_reports where user_id = '00000000-0000-4000-8000-0000000040a1') = 20, 'старі повідомлення людей — на місці');

delete from auth.users where id = '00000000-0000-4000-8000-0000000040a1';
select pg_temp.ok(not exists (select 1 from public.content_reports where user_id = '00000000-0000-4000-8000-0000000040a1'), 'разом з акаунтом зникають і повідомлення');

select 'ALL TESTS PASSED' as result;
rollback;

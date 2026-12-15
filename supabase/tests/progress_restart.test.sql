-- =====================================================================
-- Тест M33: «Почати з початку»
--   * увесь курс: прогрес прибрано, рівень — A0, історія занять лишилась, інший користувач не зачеплений;
--   * один рівень: інші рівні й спільні слова лишаються;
--   * повернення: усе на місці, вивчене після перезапуску не губиться; копія — 30 днів;
--   * права: функції запускає лише сервер, чужу копію не видно, таблицю напряму не змінити.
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

-- ---------------------------------------------------------------- дані: A — уроки A0 і A1, B — сторонній
insert into auth.users (id, email) values
  ('a3300000-0000-4000-8000-0000000000a1', 'm33-user-a@example.invalid'),
  ('b3300000-0000-4000-8000-0000000000b1', 'm33-user-b@example.invalid');
insert into public.profiles (id, email) values
  ('a3300000-0000-4000-8000-0000000000a1', 'm33-user-a@example.invalid'),
  ('b3300000-0000-4000-8000-0000000000b1', 'm33-user-b@example.invalid')
on conflict (id) do nothing;
update public.profiles set current_level = 'A1' where id = 'a3300000-0000-4000-8000-0000000000a1';

insert into public.lessons (id, title_ua, level_code) values
  ('c3300000-0000-4000-8000-0000000000a0', 'M33 урок A0', 'A0'),
  ('c3300000-0000-4000-8000-0000000000a1', 'M33 урок A1', 'A1');
-- слова: 1 — A0, 2 — A1, 3 — в обох уроках, 4 — A1 зі словника (без уроку)
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, cefr, register, regionality, usage_tags)
select ('d3300000-0000-4000-8000-00000000000' || n)::uuid, 'mtrideset' || n, 'mtrideset' || n, 'тест', lvl, 'standard', 'general', '{}'
from (values (1, 'A0'), (2, 'A1'), (3, 'A0'), (4, 'A1')) v(n, lvl);
insert into public.lesson_items (lesson_id, item_type, item_id, order_index) values
  ('c3300000-0000-4000-8000-0000000000a0', 'lexeme', 'd3300000-0000-4000-8000-000000000001', 1),
  ('c3300000-0000-4000-8000-0000000000a0', 'lexeme', 'd3300000-0000-4000-8000-000000000003', 2),
  ('c3300000-0000-4000-8000-0000000000a1', 'lexeme', 'd3300000-0000-4000-8000-000000000002', 1),
  ('c3300000-0000-4000-8000-0000000000a1', 'lexeme', 'd3300000-0000-4000-8000-000000000003', 2);

insert into public.lesson_progress (user_id, lesson_id, status, completed_at)
select u, l, 'completed', now() - interval '60 days'
from unnest(array['a3300000-0000-4000-8000-0000000000a1', 'b3300000-0000-4000-8000-0000000000b1']::uuid[]) u,
     unnest(array['c3300000-0000-4000-8000-0000000000a0', 'c3300000-0000-4000-8000-0000000000a1']::uuid[]) l;
insert into public.user_progress (user_id, lexeme_id, interval_days, repetition_count, next_review_date)
select u, ('d3300000-0000-4000-8000-00000000000' || n)::uuid, 10, 3, now()
from unnest(array['a3300000-0000-4000-8000-0000000000a1', 'b3300000-0000-4000-8000-0000000000b1']::uuid[]) u, generate_series(1, 4) n;
insert into public.user_errors (user_id, source, original_text, corrected_text, error_type)
values ('a3300000-0000-4000-8000-0000000000a1', 'exercise', 'ja sam ucim', 'učim', 'grammar');
insert into public.skill_progress (user_id, skill, level_estimate, xp_or_score)
values ('a3300000-0000-4000-8000-0000000000a1', 'reading', 'A1', 5);
insert into public.srs_reviews (user_id, lexeme_id, result)
values ('a3300000-0000-4000-8000-0000000000a1', 'd3300000-0000-4000-8000-000000000001', 1);

create or replace function pg_temp.counts(u uuid) returns text language sql as $$
  select (select count(*) from public.lesson_progress where user_id = u) || ' уроки, '
      || (select count(*) from public.user_progress where user_id = u) || ' слова, '
      || (select count(*) from public.user_errors where user_id = u) || ' помилки, '
      || (select count(*) from public.skill_progress where user_id = u) || ' навички, '
      || (select count(*) from public.srs_reviews where user_id = u) || ' повторення';
$$;

-- ---------------------------------------------------------------- права
select pg_temp.ok(
  not exists (
    select 1
    from unnest(array['public.restart_progress(uuid, text)', 'public.undo_progress_restart(uuid)', 'public.progress_restart_info(uuid)']) f,
         unnest(array['anon', 'authenticated']) r
    where has_function_privilege(r, f, 'execute')
  )
  and has_function_privilege('service_role', 'public.restart_progress(uuid, text)', 'execute'),
  'функції запускає лише сервер: anon і authenticated — ні');
select pg_temp.ok(
  not has_table_privilege('authenticated', 'public.progress_restarts', 'insert')
  and not has_table_privilege('authenticated', 'public.progress_restarts', 'update')
  and not has_table_privilege('authenticated', 'public.progress_restarts', 'delete')
  and not has_any_column_privilege('anon', 'public.progress_restarts', 'select')
  and not has_column_privilege('authenticated', 'public.progress_restarts', 'snapshot', 'select'),
  'таблицю копій напряму не змінити, вміст копії через API не прочитати');

-- ---------------------------------------------------------------- один рівень: A1
set local role service_role;
select pg_temp.ok(pg_temp.raises($q$select public.restart_progress('a3300000-0000-4000-8000-0000000000a1', 'Z9')$q$) and pg_temp.raises($q$select public.restart_progress('a3300000-0000-4000-8000-0000000000a1', null)$q$)
                  and pg_temp.raises($q$select public.restart_progress(null, 'ALL')$q$),
  'невідомий рівень або не вказано, чий прогрес, — помилка');
select pg_temp.ok((public.restart_progress('a3300000-0000-4000-8000-0000000000a1', 'A1') - 'id' - 'expires_at') = '{"changed": true, "lessons": 1, "words": 2}'::jsonb,
  'рівень A1: прибрано 1 урок і 2 слова');
reset role;
select pg_temp.ok(
  (select array_agg(right(lexeme_id::text, 1) order by lexeme_id) from public.user_progress
   where user_id = 'a3300000-0000-4000-8000-0000000000a1') = array['1', '3'],
  'слово A0 і спільне слово пройденого уроку A0 лишилися');
select pg_temp.ok(pg_temp.counts('a3300000-0000-4000-8000-0000000000a1') = '1 уроки, 2 слова, 1 помилки, 1 навички, 1 повторення',
  'рівень: помилки, навички й інші рівні не змінено');

set local role service_role;
select pg_temp.ok((public.undo_progress_restart('a3300000-0000-4000-8000-0000000000a1') ->> 'changed')::boolean, 'рівень повернуто');
select pg_temp.ok(not (public.undo_progress_restart('a3300000-0000-4000-8000-0000000000a1') ->> 'changed')::boolean, 'удруге повертати нічого');
reset role;
select pg_temp.ok(pg_temp.counts('a3300000-0000-4000-8000-0000000000a1') = '2 уроки, 4 слова, 1 помилки, 1 навички, 1 повторення',
  'після повернення рівня все на місці');

-- ---------------------------------------------------------------- увесь курс
set local role service_role;
select pg_temp.ok((public.restart_progress('a3300000-0000-4000-8000-0000000000a1', 'ALL') ->> 'words')::int = 4, 'увесь курс: прибрано 4 слова');
select pg_temp.ok(not (public.restart_progress('a3300000-0000-4000-8000-0000000000a1', 'ALL') ->> 'changed')::boolean, 'повторне натискання нічого не робить і копії не створює');
reset role;
select pg_temp.ok(pg_temp.counts('a3300000-0000-4000-8000-0000000000a1') = '0 уроки, 0 слова, 0 помилки, 0 навички, 1 повторення',
  'увесь курс: прогрес порожній, історія повторень лишилася');
select pg_temp.ok((select current_level = 'A0' from public.profiles where id = 'a3300000-0000-4000-8000-0000000000a1'), 'рівень профілю — A0');
select pg_temp.ok(pg_temp.counts('b3300000-0000-4000-8000-0000000000b1') = '2 уроки, 4 слова, 0 помилки, 0 навички, 0 повторення',
  'інший користувач не зачеплений');
select pg_temp.ok((select count(*) = 1 and bool_and(expires_at between now() + interval '29 days' and now() + interval '31 days')
                   from public.progress_restarts where user_id = 'a3300000-0000-4000-8000-0000000000a1' and restored_at is null),
  'є одна копія на 30 днів');

-- B не бачить чужої копії, а повернення для B не чіпає A
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"b3300000-0000-4000-8000-0000000000b1","role":"authenticated"}', true);
select pg_temp.ok((select count(*) = 0 from (select id from public.progress_restarts) x), 'B не бачить копію A');
select set_config('request.jwt.claims', '{"sub":"a3300000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
select pg_temp.ok((select count(*) = 1 from (select id from public.progress_restarts where restored_at is null) x), 'A бачить свою копію (без вмісту)');
reset role;
set local role service_role;
select pg_temp.ok(public.progress_restart_info('b3300000-0000-4000-8000-0000000000b1') is null
                  and not (public.undo_progress_restart('b3300000-0000-4000-8000-0000000000b1') ->> 'changed')::boolean,
  'для B повертати нічого');
reset role;

-- A вчиться заново: слово 1 — сильніше за старе, слово 2 — слабше
set local role service_role;
insert into public.user_progress (user_id, lexeme_id, interval_days, repetition_count, next_review_date) values
  ('a3300000-0000-4000-8000-0000000000a1', 'd3300000-0000-4000-8000-000000000001', 25, 5, now()),
  ('a3300000-0000-4000-8000-0000000000a1', 'd3300000-0000-4000-8000-000000000002', 1, 0, now());
select pg_temp.ok((public.progress_restart_info('a3300000-0000-4000-8000-0000000000a1') ->> 'lessons')::int = 2, 'застосунок бачить, що є що повернути');
select pg_temp.ok((public.undo_progress_restart('a3300000-0000-4000-8000-0000000000a1') ->> 'changed')::boolean, 'увесь курс повернуто');
reset role;
select pg_temp.ok(
  (select array_agg(interval_days order by lexeme_id) from public.user_progress
   where user_id = 'a3300000-0000-4000-8000-0000000000a1') = array[25, 10, 10, 10],
  'з двох записів слова лишається сильніший');
select pg_temp.ok(pg_temp.counts('a3300000-0000-4000-8000-0000000000a1') = '2 уроки, 4 слова, 1 помилки, 1 навички, 1 повторення'
              and (select current_level = 'A1' from public.profiles where id = 'a3300000-0000-4000-8000-0000000000a1'),
  'уроки, помилки, навички й рівень повернуто');
select pg_temp.ok((select bool_and(snapshot = '{}'::jsonb) from public.progress_restarts
                   where user_id = 'a3300000-0000-4000-8000-0000000000a1' and restored_at is not null),
  'повернуту копію очищено');

-- ---------------------------------------------------------------- минуло 30 днів
set local role service_role;
select public.restart_progress('a3300000-0000-4000-8000-0000000000a1', 'ALL');
reset role;
update public.progress_restarts set expires_at = now() - interval '1 second' where restored_at is null;
set local role service_role;
select pg_temp.ok(not (public.undo_progress_restart('a3300000-0000-4000-8000-0000000000a1') ->> 'changed')::boolean, 'прострочену копію не повернути');
select pg_temp.ok(public.progress_restart_info('a3300000-0000-4000-8000-0000000000a1') is null, 'прострочену копію не пропонуємо');
reset role;
select pg_temp.ok(not exists (select 1 from public.progress_restarts where user_id = 'a3300000-0000-4000-8000-0000000000a1' and restored_at is null),
  'прострочену копію видалено з бази');

-- видалення акаунта прибирає й копії
delete from auth.users where id = 'a3300000-0000-4000-8000-0000000000a1';
select pg_temp.ok(not exists (select 1 from public.progress_restarts where user_id = 'a3300000-0000-4000-8000-0000000000a1'),
  'разом з акаунтом видаляються його копії');

select 'ALL TESTS PASSED' as result;
rollback;

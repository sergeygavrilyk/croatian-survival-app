-- =====================================================================
-- Тести: lessons.external_links (M35) і посилання на записи носіїв · 2026-12-22
-- Запускати ПІСЛЯ 20261222160000_m35_lesson_external_links.sql і 20261222_lesson_native_audio.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

-- true — база не прийняла таке значення external_links
create or replace function pg_temp.rejects(v jsonb) returns boolean language plpgsql as $$
begin
  update public.lessons set external_links = v where level_code = 'A1' and title_ua = 'Урок 89: Краї Хорватії';
  return false;
exception when check_violation or not_null_violation then
  return true;
end $$;

create or replace function pg_temp.link(over jsonb) returns jsonb language sql as $$
  select '{"title_ua":"Кайкавська","place":"Krapina","hr":"Može li on to?","ua":"Чи може він це?","url":"https://example.org/a?r=1&m=2","source":"Атлас","license":"лише посилання"}'::jsonb || over
$$;

select pg_temp.ok((select jsonb_array_length(external_links) from public.lessons where level_code = 'A1' and title_ua = 'Урок 89: Краї Хорватії' and status = 'PUBLISHED') = 2
  and (select jsonb_array_length(external_links) from public.lessons where level_code = 'A2' and title_ua = 'Урок 69: Загреб і Загор’є' and status = 'PUBLISHED') = 1,
  'A1 урок 89 — 2 записи, A2 урок 69 — 1 запис');
select pg_temp.ok(not exists (select 1 from public.lessons l, jsonb_array_elements(l.external_links) e
   where e->>'url' !~ '^https://hrvatski-zvucni-atlas\.com/interaktivni-zemljovid\.html\?r=\d+&m=\d+$'),
  'усі посилання — на запис Звукового атласу');
select pg_temp.ok(not exists (select 1 from public.lessons l, jsonb_array_elements(l.external_links) e
   where e->>'hr' ~ '[а-яіїєґА-ЯІЇЄҐ]' or e->>'ua' !~ '[а-яіїєґ]' or e->>'title_ua' !~ '[а-яіїєґ]'),
  'хорватське — без кирилиці, переклад — українською');
select pg_temp.ok((select count(*) from public.content_versions where entity_type = 'lesson' and change_reason like 'lesson_native_audio 2026-12-22:%') = 2,
  'стара версія 2 уроків — у content_versions, без повторів');

select pg_temp.ok(not pg_temp.rejects(jsonb_build_array(pg_temp.link('{}'))) and not pg_temp.rejects('[]'), 'правильне посилання й порожній список приймаються');
select pg_temp.ok(pg_temp.rejects(null) and pg_temp.rejects('{}') and pg_temp.rejects('"x"') and pg_temp.rejects('["x"]') and pg_temp.rejects('[null]') and pg_temp.rejects('[[]]'),
  'не список об’єктів — відхилено');
select pg_temp.ok(bool_and(pg_temp.rejects(jsonb_build_array(pg_temp.link(jsonb_build_object('url', u))))), 'не https чи з небезпечними знаками — відхилено')
  from unnest(array['javascript:alert(1)', 'http://example.org/', 'data:text/html,x', '//example.org', '', ' https://example.org/', 'https://example.org/"onclick', 'https://example.org/<b>', null]) as u;
select pg_temp.ok(bool_and(pg_temp.rejects(jsonb_build_array(pg_temp.link('{}') - f)) and pg_temp.rejects(jsonb_build_array(pg_temp.link(jsonb_build_object(f, ' ')))) and pg_temp.rejects(jsonb_build_array(pg_temp.link(jsonb_build_object(f, 5))))),
  'поле відсутнє, порожнє чи не текст — відхилено')
  from unnest(array['title_ua', 'place', 'hr', 'ua', 'url', 'source', 'license']) as f;
select pg_temp.ok(pg_temp.rejects(jsonb_build_array(pg_temp.link('{}'), 5)) and pg_temp.rejects((select jsonb_agg(pg_temp.link('{}')) from generate_series(1, 7))),
  'одне хибне серед правильних і понад 6 записів — відхилено');

-- Користувач (не адмін) посилання не змінює
grant select, update on public.lessons to authenticated;
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
update public.lessons set external_links = '[]' where level_code = 'A2' and title_ua = 'Урок 69: Загреб і Загор’є';
reset role;
select pg_temp.ok((select jsonb_array_length(external_links) from public.lessons where level_code = 'A2' and title_ua = 'Урок 69: Загреб і Загор’є' and status = 'PUBLISHED') = 1,
  'звичайний користувач посилання не змінює (RLS)');

select 'ALL TESTS PASSED' as result;
rollback;

-- =====================================================================
-- Тести: свій початок відповіді в переказі hr → ua (task.starter_ua) · 2026-12-08
-- Запускати ПІСЛЯ пакета 20261208_mediation_starter.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create or replace function pg_temp.n(q text) returns bigint language plpgsql as $$
declare r bigint;
begin
  execute 'select count(*) from (' || q || ') s' into r;
  return r;
end $$;

create temp view mx as
select * from public.exercises where exercise_type = 'mediation' and status = 'PUBLISHED';

select pg_temp.ok(pg_temp.n($q$select 1 from mx where task ? 'starter_ua' and task ->> 'direction' <> 'hr_ua'$q$) = 0,
  'початок відповіді — лише в переказі хорватського українською');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where task ? 'starter_ua'
  and task ->> 'starter_ua' !~ '^[А-ЯІЇЄҐ][а-яіїєґʼ’ ]{1,40}(, що |, |: )$'$q$) = 0,
  'початок — коротка фраза на «, що », «, » чи «: »');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where task ->> 'starter_ua' = 'Там написано, що '$q$) = 0,
  'типовий «Там написано, що » у даних не дублюємо');
select pg_temp.ok((select task ->> 'starter_ua' from mx where id = '949a8887-0330-5c95-be3a-7413680dd0e1') = 'Вона пише, що ',
  '«Bok, Olena!» — «Вона пише, що »');
select pg_temp.ok((select task ->> 'starter_ua' from mx where left(id::text, 8) = '9e3c2463') = 'Оголосили, що ',
  'оголошення на вокзалі — «Оголосили, що »');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where task ? 'starter_ua'$q$) = 52,
  '52 вправи зі своїм початком');
-- Стан одразу після пакета — наступна версія вправи в content_versions (якщо пізніший пакет, напр. mediation_who_to_whom,
-- змінив ту саму вправу після цього), інакше поточний. Тест не залежить від порядку пакетів: у робочій базі who_to_whom
-- запустився раніше (порядок мержу), у CI база з нуля — за назвою файлу, і mediation_starter іде першим.
select pg_temp.ok(pg_temp.n($q$select 1 from public.content_versions c join public.exercises e on e.id = c.entity_id
  left join public.content_versions nx on nx.entity_type = 'exercise' and nx.entity_id = c.entity_id and nx.version = c.version + 1
  where c.entity_type = 'exercise' and c.change_reason like 'mediation_starter 2026-12-08%'
    and (c.payload -> 'task') - 'starter_ua' is distinct from coalesce(nx.payload -> 'task', e.task) - 'starter_ua'$q$) = 0,
  'крім starter_ua, завдання не змінилося');

select 'ALL TESTS PASSED' as result;
rollback;

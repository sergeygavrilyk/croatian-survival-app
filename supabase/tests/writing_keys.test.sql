-- =====================================================================
-- Тести: точніші ключі письма й переказу (A0–A2)
-- Запускати ПІСЛЯ supabase/data_fixes/20270110_1_writing_keys.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- Чи зараховуються відповіді — перевіряє scripts/gen_writing_keys.py --check (кодом застосунку).
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view pt as
  select e.id, p ->> 'ua' as ua, p -> 'keys' as keys
    from public.exercises e, jsonb_array_elements(e.task -> 'points') p
   where e.status = 'PUBLISHED' and e.exercise_type in ('write_message', 'mediation') and jsonb_typeof(e.task -> 'points') = 'array';

select pg_temp.ok(not exists (select 1 from pt where ua ~ '(^| )(не працює|не гріє|не можна|не користуватися|не їсть)( |$)'
  and exists (select 1 from jsonb_array_elements(keys) k where jsonb_array_length(k) = 1 and k ->> 0 in
    ('bojler', 'radijator', 'pisac', 'klim', 'rasvjet', 'dizal', 'svinjetin', 'ліфт', 'басейн', 'тварин', 'кав', 'плач'))),
  'пункт із запереченням не зараховується за самим іменником');
select pg_temp.ok((select keys from pt where id = 'b74bf2e9-9b03-530e-a6ba-b1cbf04b3052' and ua = 'письмовий стіл') = '[["stol="], ["stola="], ["stolove="]]'::jsonb,
  'stolica — не stol');
select pg_temp.ok((select count(*) from public.content_versions where entity_type = 'exercise' and change_reason like 'writing_keys:%') = 47, 'старі версії 47 вправ збережено один раз');
select pg_temp.ok(not exists (select 1 from pt where jsonb_array_length(keys) = 0), 'у кожного пункту є ключі');

select 'ALL TESTS PASSED' as result;
rollback;

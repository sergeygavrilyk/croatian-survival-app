-- =====================================================================
-- Тести: M38 — вправи B1 «Виправте помилку», «Лист по кроках», довге слухання · 2026-12-28
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

/** Чи приймає база таку вправу (вставка одразу відкочується). Лише порушення CHECK — «ні»; інша помилка — провал тесту. */
create or replace function pg_temp.accepts(kind text, q text, a text, t jsonb) returns boolean language plpgsql as $$
begin
  begin
    insert into public.exercises (exercise_type, question_text, correct_answer, task) values (kind, q, a, t);
    raise exception using errcode = 'P0099';
  exception
    when sqlstate 'P0099' then return true;
    when check_violation then return false;
  end;
end $$;

-- ---------------------------------------------------------------- «Виправте помилку»
select pg_temp.ok(pg_temp.accepts('fix_error', 'Čestitam te.', 'Čestitam ti.', '{"why_ua": "Кому?"}'), 'fix_error із поясненням — можна');
select pg_temp.ok(not pg_temp.accepts('fix_error', 'Čestitam te.', 'Čestitam ti.', null), 'fix_error без завдання — ні');
select pg_temp.ok(not pg_temp.accepts('fix_error', 'Čestitam te.', 'Čestitam ti.', '{}'), 'fix_error без пояснення — ні');
select pg_temp.ok(not pg_temp.accepts('fix_error', 'Čestitam ti.', 'Čestitam ti.', '{"why_ua": "Кому?"}'), 'fix_error без помилки в реченні — ні');

-- ---------------------------------------------------------------- «Лист по кроках»
create or replace function pg_temp.letter(n int) returns jsonb language sql as $$
  select jsonb_build_object('steps', (select coalesce(jsonb_agg(jsonb_build_object('q_ua', 'Що?')), '[]') from generate_series(1, n)));
$$;
select pg_temp.ok(pg_temp.accepts('letter', 'Лист', 'Bok', pg_temp.letter(3)) and pg_temp.accepts('letter', 'Лист', 'Bok', pg_temp.letter(8)), 'лист із 3–8 кроків — можна');
select pg_temp.ok(not pg_temp.accepts('letter', 'Лист', 'Bok', pg_temp.letter(2)) and not pg_temp.accepts('letter', 'Лист', 'Bok', pg_temp.letter(9)), 'менше 3 чи понад 8 кроків — ні');
select pg_temp.ok(not pg_temp.accepts('letter', 'Лист', 'Bok', null) and not pg_temp.accepts('letter', 'Лист', 'Bok', '{}')
  and not pg_temp.accepts('letter', 'Лист', 'Bok', '{"steps": "три"}') and not pg_temp.accepts('letter', 'Лист', 'Bok', '[]'), 'лист без кроків — ні');

-- ---------------------------------------------------------------- довге слухання
create or replace function pg_temp.listening(kind text, long boolean, lines int, questions int) returns jsonb language sql as $$
  select jsonb_build_object('kind', kind, 'situation_ua', 'Радіо',
    'script', (select jsonb_agg(jsonb_build_object('hr', 'Bok.', 'ua', 'Привіт.')) from generate_series(1, lines)),
    'questions', (select jsonb_agg(jsonb_build_object('q_ua', 'Що?')) from generate_series(1, questions)))
    || case when long then '{"long": true}'::jsonb else '{}'::jsonb end;
$$;
select pg_temp.ok(pg_temp.accepts('listening_dialogue', 'x', 'x', pg_temp.listening('news', true, 8, 4))
  and pg_temp.accepts('listening_dialogue', 'x', 'x', pg_temp.listening('story', true, 12, 4)), 'довге: 8–12 реплік, 4 запитання — можна');
select pg_temp.ok(not pg_temp.accepts('listening_dialogue', 'x', 'x', pg_temp.listening('news', true, 7, 4))
  and not pg_temp.accepts('listening_dialogue', 'x', 'x', pg_temp.listening('news', true, 13, 4))
  and not pg_temp.accepts('listening_dialogue', 'x', 'x', pg_temp.listening('news', true, 8, 3)), 'довге: коротше, довше чи не 4 запитання — ні');
select pg_temp.ok(pg_temp.accepts('listening_dialogue', 'x', 'x', pg_temp.listening('dialogue', false, 4, 2)), 'звичайне «Прослухайте діалог» — як і раніше');
select pg_temp.ok(not pg_temp.accepts('listening_dialogue', 'x', 'x', pg_temp.listening('song', false, 4, 2)), 'невідомий вид запису — ні');

-- ---------------------------------------------------------------- решта типів — як і раніше
select pg_temp.ok(pg_temp.accepts('type_answer', 'x', 'x', null) and not pg_temp.accepts('type_answer', 'x', 'x', '{"why_ua": "x"}'), 'проста вправа — без завдання');
select pg_temp.ok(not pg_temp.accepts('podcast', 'x', 'x', null), 'невідомий тип вправи — ні');
select pg_temp.ok((select count(*) from public.exercises where exercise_type in ('fix_error', 'letter')) = 0
  or not exists (select 1 from public.exercises where exercise_type in ('fix_error', 'letter') and task is null), 'у базі немає нових вправ без завдання');

select 'ALL TESTS PASSED' as result;
rollback;

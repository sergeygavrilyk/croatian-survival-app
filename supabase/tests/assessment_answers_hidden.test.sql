-- =====================================================================
-- Тест M32: відповіді перевірок рівня не читаються через API
--   * anon і authenticated читають дозволені колонки assessment_items (завдання без відповідей);
--   * correct_index, answer_text, answer_alternatives, explanation_ua, passage_ua — помилка прав,
--     і select * теж;
--   * кожна колонка таблиці — або в дозволених, або в прихованих (нова колонка без рішення → тест червоний);
--   * service_role (сервер застосунку) читає все.
-- Транзакція з ROLLBACK — слідів не лишається. Успіх — «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.raises(q text) returns boolean language plpgsql as $$
begin
  execute q;
  return false;
exception when insufficient_privilege then
  return true;
end $$;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp table allowed_cols(c text) on commit drop;
insert into allowed_cols values
  ('id'), ('assessment_id'), ('order_index'), ('cefr'), ('skill'), ('item_type'), ('prompt_ua'), ('prompt_hr'),
  ('options'), ('weight'), ('status'), ('version'), ('source'), ('created_at'), ('updated_at'), ('area'),
  ('audio_hr'), ('passage_hr'), ('lesson_id');
create temp table hidden_cols(c text) on commit drop;
insert into hidden_cols values
  ('correct_index'), ('answer_text'), ('answer_alternatives'), ('explanation_ua'), ('passage_ua');
grant select on allowed_cols, hidden_cols to anon, authenticated;

-- ---------------------------------------------------------------- перелік колонок
select pg_temp.ok(
  (select count(*) = 19 from allowed_cols) and (select count(*) = 5 from hidden_cols),
  'рівно 19 дозволених і 5 прихованих колонок');
select pg_temp.ok(
  not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'assessment_items'
      and column_name not in (select c from allowed_cols union all select c from hidden_cols)
  ),
  'кожна колонка assessment_items — у дозволених або прихованих (нова — лише з рішенням)');
select pg_temp.ok(
  (select count(*) = 24 from information_schema.columns where table_schema = 'public' and table_name = 'assessment_items'),
  'у таблиці рівно 24 колонки, усі з переліків');

-- ---------------------------------------------------------------- права
select pg_temp.ok(
  not exists (
    select 1 from allowed_cols a, unnest(array['anon', 'authenticated']) r
    where not has_column_privilege(r, 'public.assessment_items', a.c, 'select')
  ),
  'anon і authenticated читають 19 дозволених колонок');
select pg_temp.ok(
  not exists (
    select 1 from hidden_cols h, unnest(array['anon', 'authenticated']) r
    where has_column_privilege(r, 'public.assessment_items', h.c, 'select')
  ),
  'anon і authenticated не читають 5 колонок з відповідями');
select pg_temp.ok(
  not has_table_privilege('anon', 'public.assessment_items', 'select')
  and not has_table_privilege('authenticated', 'public.assessment_items', 'select'),
  'права select на всю таблицю в anon і authenticated немає');
select pg_temp.ok(
  not exists (select 1 from hidden_cols h where not has_column_privilege('service_role', 'public.assessment_items', h.c, 'select')),
  'service_role (сервер застосунку) читає відповіді');

-- ---------------------------------------------------------------- запити від імені ролей
-- Завдання для перевірки (без даних у базі CI тест однаковий): опубліковане, з відповіддю
insert into public.assessments (id, slug, kind, cefr, title_ua, status)
values ('a3200000-0000-4000-8000-000000000001', 'm32-test', 'diagnostic', 'A1', 'M32 тест', 'PUBLISHED')
on conflict (id) do nothing;
insert into public.assessment_items (id, assessment_id, order_index, cefr, skill, item_type, prompt_ua, options,
                                     correct_index, explanation_ua, status)
values ('a3200000-0000-4000-8000-000000000002', 'a3200000-0000-4000-8000-000000000001', 1, 'A1', 'vocabulary',
        'multiple_choice', 'Оберіть «так»', '["da", "ne"]'::jsonb, 0, 'da — так', 'PUBLISHED');

set local role anon;
select pg_temp.ok(
  (select count(*) = 1 from public.assessment_items where id = 'a3200000-0000-4000-8000-000000000002'
     and prompt_ua = 'Оберіть «так»' and options = '["da", "ne"]'::jsonb),
  'anon бачить опубліковане завдання з варіантами');
select pg_temp.ok(
  not exists (select 1 from hidden_cols h
              where not pg_temp.raises(format('select %I from public.assessment_items limit 1', h.c))),
  'anon: запит будь-якої з 5 колонок — помилка прав');
select pg_temp.ok(pg_temp.raises('select * from public.assessment_items limit 1'), 'anon: select * — помилка прав');
reset role;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a3200000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
select pg_temp.ok(
  (select count(*) = 1 from public.assessment_items where id = 'a3200000-0000-4000-8000-000000000002'),
  'authenticated бачить опубліковане завдання');
select pg_temp.ok(
  not exists (select 1 from hidden_cols h
              where not pg_temp.raises(format('select %I from public.assessment_items limit 1', h.c))),
  'authenticated: запит будь-якої з 5 колонок — помилка прав');
select pg_temp.ok(pg_temp.raises('select * from public.assessment_items limit 1'), 'authenticated: select * — помилка прав');
reset role;

select 'ALL TESTS PASSED' as result;
rollback;

-- =====================================================================
-- M29 (PERF-05, PERF-06): індекси пошуку й зовнішніх ключів, політики RLS з (select auth.uid()).
-- Транзакція з ROLLBACK — слідів не лишає. Успіх: «ALL TESTS PASSED».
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

-- 1. Кожен зовнішній ключ у public має індекс, що починається з його колонок
select pg_temp.ok((
  select count(*) from pg_constraint c
  where c.contype = 'f' and c.connamespace = 'public'::regnamespace
    and not exists (
      select 1 from pg_index i
      where i.indrelid = c.conrelid
        and (i.indkey::int2[])[0:array_length(c.conkey, 1) - 1] = c.conkey)
) = 0, 'немає зовнішніх ключів без індексу');

-- 2. Жодна політика в public не викликає auth.uid() без (select …)
select pg_temp.ok((
  select count(*) from pg_policies
  where schemaname = 'public'
    and regexp_replace(coalesce(qual, '') || ' ' || coalesce(with_check, ''),
                       '\(\s*SELECT\s+auth\.uid\(\)\s+AS\s+uid\s*\)', '', 'gi') ~ 'auth\.uid\(\)'
) = 0, 'усі політики рахують auth.uid() раз на запит');

-- 3. Триграмні індекси пошуку на місці
select pg_temp.ok((
  select count(*) from pg_indexes
  where schemaname = 'public' and indexname in (
    'idx_lexemes_lemma_trgm', 'idx_lexemes_normalized_trgm',
    'idx_lexemes_ukrainian_translation_trgm', 'idx_phrases_ukrainian_translation_trgm')
    and indexdef ~ 'gin_trgm_ops'
) = 4, '4 триграмні індекси пошуку');

-- 4. Планувальник бере індекс для ilike '%…%' (seqscan вимкнено — перевіряємо, що індекс придатний)
set local enable_seqscan = off;
do $$
declare plan text := '';
declare r record;
begin
  for r in execute $q$explain select id from public.lexemes
    where lemma ilike '%kuć%' or normalized ilike '%kuc%' or ukrainian_translation ilike '%будин%'$q$ loop
    plan := plan || r."QUERY PLAN" || E'\n';
  end loop;
  if plan !~ 'idx_lexemes_lemma_trgm' or plan !~ 'idx_lexemes_normalized_trgm'
     or plan !~ 'idx_lexemes_ukrainian_translation_trgm' then
    raise exception 'FAIL: пошук у словнику не використовує триграмні індекси:%', E'\n' || plan;
  end if;
end $$;
reset enable_seqscan;

-- 5. Ізоляція даних після зміни політик (A бачить і пише своє, не чуже)
insert into auth.users (id, email) values
  ('aaaaaaaa-0000-4000-8000-0000000000a1', 'perf-rls-a@example.invalid'),
  ('bbbbbbbb-0000-4000-8000-0000000000b2', 'perf-rls-b@example.invalid');
insert into public.profiles (id, email) values
  ('aaaaaaaa-0000-4000-8000-0000000000a1', 'perf-rls-a@example.invalid'),
  ('bbbbbbbb-0000-4000-8000-0000000000b2', 'perf-rls-b@example.invalid')
on conflict (id) do nothing;
insert into public.skill_progress (user_id, skill) values
  ('aaaaaaaa-0000-4000-8000-0000000000a1', 'reading'),
  ('bbbbbbbb-0000-4000-8000-0000000000b2', 'reading');
insert into public.ai_conversations (id, user_id, mode) values
  ('aaaaaaaa-1111-4000-8000-0000000000a1', 'aaaaaaaa-0000-4000-8000-0000000000a1', 'chat'),
  ('bbbbbbbb-1111-4000-8000-0000000000b2', 'bbbbbbbb-0000-4000-8000-0000000000b2', 'chat');
insert into public.ai_messages (conversation_id, role, content) values
  ('aaaaaaaa-1111-4000-8000-0000000000a1', 'user', 'Bok'),
  ('bbbbbbbb-1111-4000-8000-0000000000b2', 'user', 'Bok');
insert into public.srs_reviews (user_id, result) values
  ('aaaaaaaa-0000-4000-8000-0000000000a1', 3),
  ('bbbbbbbb-0000-4000-8000-0000000000b2', 3);

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-4000-8000-0000000000a1","role":"authenticated"}', true);

select pg_temp.ok((select count(*) from public.profiles) = 1
  and (select id from public.profiles) = 'aaaaaaaa-0000-4000-8000-0000000000a1', 'A бачить лише свій профіль');
select pg_temp.ok((select count(*) from public.skill_progress) = 1, 'A бачить лише свій прогрес навичок');
select pg_temp.ok((select count(*) from public.ai_messages) = 1, 'A бачить лише свої повідомлення AI');
select pg_temp.ok((select count(*) from public.srs_reviews) = 1, 'A бачить лише свої повторення');
select pg_temp.ok(not pg_temp.raises($q$insert into public.srs_reviews (user_id, result)
  values ('aaaaaaaa-0000-4000-8000-0000000000a1', 4)$q$), 'A може записати своє повторення');
select pg_temp.ok(pg_temp.raises($q$insert into public.srs_reviews (user_id, result)
  values ('bbbbbbbb-0000-4000-8000-0000000000b2', 4)$q$), 'A НЕ може записати повторення за B');
select pg_temp.ok(pg_temp.raises($q$insert into public.ai_messages (conversation_id, role, content)
  values ('bbbbbbbb-1111-4000-8000-0000000000b2', 'user', 'Bok')$q$), 'A НЕ може писати в розмову B');
select pg_temp.ok(pg_temp.raises($q$insert into public.ai_messages (conversation_id, role, content)
  values ('aaaaaaaa-1111-4000-8000-0000000000a1', 'user', 'Hvala')$q$), 'A не пише у свою розмову напряму: лише сервер (M31)');

reset role;
select 'ALL TESTS PASSED' as result;
rollback;

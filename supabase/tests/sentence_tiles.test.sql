-- =====================================================================
-- Тести: «Складіть речення» — плитки без підказок та інші порядки слів (M39)
-- Запускати ПІСЛЯ supabase/data_fixes/20270105_1_sentence_tiles.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

-- Слова речення за абеткою, без регістру й розділових знаків — як normalizeSentence у lib/mistakes.ts
create or replace function pg_temp.words(s text) returns text language sql as $$
  select string_agg(w, ' ' order by w) from regexp_split_to_table(lower(s), '[^[:alnum:]]+') w where w <> '' $$;
create or replace function pg_temp.flat(s text) returns text language sql as $$
  select trim(regexp_replace(lower(s), '[^[:alnum:]]+', ' ', 'g')) $$;

create temp view sb as
  select e.id, e.correct_answer as answer, e.task,
         (select string_agg(t, ' ' order by n) from jsonb_array_elements_text(e.task -> 'tiles') with ordinality x(t, n)) as tiles
    from public.exercises e where e.exercise_type = 'sentence_builder' and e.status = 'PUBLISHED';

select pg_temp.ok(not exists (select 1 from sb where task is null), 'кожна опублікована «Складіть» має плитки без підказок');
select pg_temp.ok(not exists (select 1 from sb where pg_temp.flat(tiles) is distinct from pg_temp.flat(answer)), 'плитки — слова відповіді');
select pg_temp.ok(not exists (select 1 from sb, jsonb_array_elements_text(task -> 'tiles') t where t ~ '[,!?;:…"]' or (t ~ '\.$' and t !~ '^\d+\.$')),
  'на плитках немає розділових знаків (крім порядкового числа)');
-- Перше слово з великої — лише власна назва; нова назва в новому уроці — додати сюди й у NAMES (scripts/sentence_tiles_data.py)
select pg_temp.ok(not exists (select 1 from sb where task -> 'tiles' ->> 0 ~ '^[A-ZČĆĐŠŽ]' and task -> 'tiles' ->> 0 not in
  ('Alpe', 'Češka', 'Dunav', 'Europska', 'Hrvatska', 'Ivane', 'Lika', 'Lviv', 'Motovun', 'Slavonci', 'Slavonija', 'Švedska', 'Unija', 'Vukovar')),
  'перша плитка з великої літери — лише власна назва');
select pg_temp.ok(not exists (select 1 from sb, jsonb_array_elements_text(task -> 'orders') o
  where pg_temp.words(o) <> pg_temp.words(answer) or pg_temp.flat(o) = pg_temp.flat(answer) or o !~ '^[A-ZČĆĐŠŽ].*[.!?]$'),
  'інший порядок — ті самі слова, не повтор головного, речення з великої літери й зі знаком');
select pg_temp.ok((select count(*) from sb where jsonb_array_length(task -> 'orders') > 0) >= 400, 'у більшості речень є інші порядки');
select pg_temp.ok((select task -> 'orders' from sb where answer = 'Boli me zub.' limit 1) = '["Zub me boli."]'::jsonb, 'Boli me zub. — і Zub me boli.');
select pg_temp.ok(exists (select 1 from public.exercises where status = 'PUBLISHED' and correct_answer = 'Gdje se nalazimo sutra?' and question_text like '%завтра%'), 'переклад має всі слова речення');

-- Обмеження бази
create or replace function pg_temp.fails(t jsonb) returns boolean language plpgsql as $$
begin
  update public.exercises set task = t where id = (select id from sb limit 1);
  return false;
exception when check_violation then return true;
end $$;
select pg_temp.ok(pg_temp.fails('{"tiles": ["boli"], "orders": []}') and pg_temp.fails('{"tiles": ["boli", "me"]}') and pg_temp.fails('[]')
  and pg_temp.fails('{"tiles": ["a", "b"], "orders": ["1", "2", "3", "4", "5", "6", "7"]}'), 'база відкидає неповне завдання');
select pg_temp.ok(not pg_temp.fails('{"tiles": ["boli", "me"], "orders": []}'), 'повне завдання приймає');

select 'ALL TESTS PASSED' as result;
rollback;

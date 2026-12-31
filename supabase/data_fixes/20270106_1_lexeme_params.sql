-- =====================================================================
-- Параметри слів: core → word, службові слова, однакове слово з різною частиною мови, рівень за уроком · 2026-12-31
-- Після міграції M42. Ідемпотентно: повторний запуск нічого не змінює.
--
--   1. Копія старих значень — backup.lexemes_params_20270106.
--   2. Займенники, прийменники, сполучники й частки з типом core → function_word (стара версія — у content_versions).
--   3. Решта core → word (лише назва значення); core більше не дозволене.
--   4. Унікальність: лема + частина мови замість самої леми (kod — іменник і kod — прийменник). Нових слів тут не додаємо.
--   5. cefr = рівень першого уроку — ops.sync_lexeme_levels().
-- Тест: supabase/tests/lexeme_params.test.sql → «ALL TESTS PASSED».
-- =====================================================================
begin;

create schema if not exists backup;
create table if not exists backup.lexemes_params_20270106 as
  select id, vocabulary_type, cefr from public.lexemes;
alter table backup.lexemes_params_20270106 enable row level security;

do $params$
declare
  c_reason constant text := 'lexeme_params 2026-12-31';
  v_function int; v_word int; v_level int;
begin
  -- 2. Службові слова
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lexeme', x.id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = x.id), 0) + 1,
         to_jsonb(x), c_reason || ': службове слово'
    from public.lexemes x
   where x.vocabulary_type = 'core' and x.part_of_speech in ('pronoun', 'preposition', 'conjunction', 'particle');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  select 'lexeme', x.id, x.status, x.status, 'auto_passed', 'script', '[]'::jsonb, c_reason || ': тип core → function_word'
    from public.lexemes x
   where x.vocabulary_type = 'core' and x.part_of_speech in ('pronoun', 'preposition', 'conjunction', 'particle');
  update public.lexemes set vocabulary_type = 'function_word', version = coalesce(version, 1) + 1
   where vocabulary_type = 'core' and part_of_speech in ('pronoun', 'preposition', 'conjunction', 'particle');
  get diagnostics v_function = row_count;

  -- 3. Нова назва значення
  update public.lexemes set vocabulary_type = 'word' where vocabulary_type = 'core';
  get diagnostics v_word = row_count;

  -- 5. Рівень слова
  v_level := ops.sync_lexeme_levels(c_reason);

  raise notice 'Готово: 20270106_1_lexeme_params.sql — службових слів %, core → word %, рівень за уроком %', v_function, v_word, v_level;
end $params$;

alter table public.lexemes drop constraint if exists lexemes_vocabulary_type_check;
alter table public.lexemes add constraint lexemes_vocabulary_type_check
  check (vocabulary_type in ('word', 'function_word', 'formulaic', 'collocation', 'chunk'));

-- 4. Спершу новий індекс, потім прибрати старий
create unique index if not exists unique_lower_lemma_pos on public.lexemes (lower(lemma), coalesce(part_of_speech, ''));
drop index if exists public.unique_lower_lemma;

commit;

-- =====================================================================
-- M43 · phrases: група за метою (purpose) · 2026-12-31
-- Адитивна, ідемпотентна: дані не змінює. Далі — пакет data_fixes/20270110_2_phrase_purpose.sql.
--
--   * purpose — що людина хоче сказати цією фразою; за нею сторінка ситуації ділить фрази на групи.
--     Порожньо — фраза йде в «Інші фрази». Назви груп і порядок — lib/phrase-groups.ts.
--   * RLS таблиці не змінюється: нова колонка читається так само, як решта.
-- Тест: supabase/tests/phrase_purpose.test.sql → «ALL TESTS PASSED».
-- =====================================================================

alter table public.phrases add column if not exists purpose text;

alter table public.phrases drop constraint if exists phrases_purpose_check;
alter table public.phrases add constraint phrases_purpose_check
  check (purpose is null or purpose in ('fillers', 'understand', 'problem', 'need', 'where', 'queue', 'ask', 'pay', 'papers', 'opinion', 'arrange', 'polite', 'about'));

comment on column public.phrases.purpose is
  'Що людина хоче сказати (група на сторінці ситуації). Перелік і назви — lib/phrase-groups.ts. NULL — «Інші фрази»';

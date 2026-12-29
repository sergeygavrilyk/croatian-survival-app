-- =====================================================================
-- M39 · «Складіть речення»: плитки без підказок та інші порядки слів · 2026-12-29
-- Адитивна, ідемпотентна. Даних не змінює; нових таблиць і колонок немає.
--
--   * sentence_builder: task може бути порожнім (як досі) або {tiles: [hr], orders: [hr]} — lib/sentence.ts:
--     tiles — слова відповіді з малої літери й без розділових знаків (власні назви — з великої), orders — 0–6 інших правильних порядків.
--   * exercises_task_check — та сама перевірка + sentence_builder (not valid, як у M38: наявні рядки не перевіряються).
-- Тест: supabase/tests/sentence_tiles.test.sql → «ALL TESTS PASSED».
-- =====================================================================

alter table public.exercises drop constraint if exists exercises_task_check;
alter table public.exercises add constraint exercises_task_check
  check (
    (exercise_type not in ('write_message', 'mediation', 'listening_dialogue', 'fix_error', 'letter') and task is null)
    or (exercise_type in ('write_message', 'mediation') and jsonb_typeof(task) = 'object'
        and jsonb_typeof(task -> 'points') = 'array' and jsonb_array_length(task -> 'points') between 1 and 5
        and jsonb_typeof(task -> 'models') = 'array' and jsonb_array_length(task -> 'models') >= 1
        and (exercise_type <> 'mediation' or task ->> 'direction' in ('hr_ua', 'ua_hr')))
    or (exercise_type = 'listening_dialogue' and jsonb_typeof(task) = 'object'
        and task ->> 'kind' in ('dialogue', 'announcement', 'voicemail', 'forecast', 'news', 'story', 'report', 'advice')
        and coalesce(task ->> 'situation_ua', '') <> ''
        and jsonb_typeof(task -> 'script') = 'array' and jsonb_array_length(task -> 'script') between 1 and 12
        and jsonb_typeof(task -> 'questions') = 'array' and jsonb_array_length(task -> 'questions') between 1 and 4
        and (coalesce(task -> 'long', 'false'::jsonb) <> 'true'::jsonb
             or (jsonb_array_length(task -> 'script') >= 8 and jsonb_array_length(task -> 'questions') = 4)))
    or (exercise_type = 'fix_error' and coalesce(jsonb_typeof(task) = 'object', false)
        and coalesce(task ->> 'why_ua', '') <> '' and question_text <> correct_answer)
    or (exercise_type = 'letter' and coalesce(jsonb_typeof(task) = 'object', false)
        and coalesce(jsonb_typeof(task -> 'steps') = 'array', false)
        and case when jsonb_typeof(task -> 'steps') = 'array' then jsonb_array_length(task -> 'steps') between 3 and 8 else false end)
    or (exercise_type = 'sentence_builder' and coalesce(jsonb_typeof(task) = 'object', false)
        and case when jsonb_typeof(task -> 'tiles') = 'array' then jsonb_array_length(task -> 'tiles') >= 2 else false end
        and case when jsonb_typeof(task -> 'orders') = 'array' then jsonb_array_length(task -> 'orders') <= 6 else false end)
  ) not valid;

comment on column public.exercises.task is
  'write_message / mediation: {situation_ua, source_hr?, friend_ua?, direction?: hr_ua | ua_hr, '
  'points: [{ua, keys: [["stem", …], …]}], hints: [hr], models: [text]} — lib/writing.ts. '
  'listening_dialogue: {kind, situation_ua, script: [{speaker?, hr, ua}], questions: [{q_ua, options, correct} | '
  '{q_ua, answer_text, accept, keys?}], max_plays?, long?} — lib/listening.ts. '
  'fix_error: {why_ua, accept?} — lib/fix-error.ts. '
  'letter: {intro_ua?, reread_ua?, steps: [{title_ua, q_ua, note_ua?, starters, hints, points, example}]} — lib/letter.ts. '
  'sentence_builder: {tiles: [hr], orders: [hr]} або null — lib/sentence.ts';

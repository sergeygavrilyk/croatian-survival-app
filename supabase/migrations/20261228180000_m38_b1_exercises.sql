-- =====================================================================
-- M38 · Вправи B1: «Виправте помилку» (fix_error), «Лист по кроках» (letter), довге слухання · 2026-12-28
-- Адитивна, ідемпотентна. Наявні дані не змінює й не видаляє; нових таблиць і колонок немає.
--
--   * exercises.exercise_type: + 'fix_error', 'letter'.
--   * fix_error: question_text — речення з помилкою, correct_answer — правильне (різниця — одне слово),
--     task: {why_ua, accept?: [hr]} — lib/fix-error.ts.
--   * letter: question_text — заголовок, task: {intro_ua?, reread_ua?, steps: 3–8 × {title_ua, q_ua, note_ua?,
--     starters: [hr], hints: [hr], points: [{ua, keys, tip_ua?}], example}} — lib/letter.ts.
--     Готовий лист — у writing_attempts (text; points_total — кроків, points_ok — кроків, де є головне).
--   * listening_dialogue: + kind 'story', 'report', 'advice'; `long: true` — довге слухання: 8–12 реплік, рівно 4 запитання;
--     у короткій відповіді — keys (своїми словами), у запитанні — answer_hr (що підсвітити) — lib/listening.ts.
--   * exercises_task_check — та сама перевірка + нові типи (not valid, як у M23: наявні рядки не перевіряються).
-- Тест: supabase/tests/b1_exercises.test.sql → «ALL TESTS PASSED».
-- =====================================================================

alter table public.exercises drop constraint if exists exercises_type_check;
alter table public.exercises add constraint exercises_type_check
  check (exercise_type = any (array['fill_in_the_blank', 'sentence_builder', 'listening', 'multiple_choice', 'type_answer', 'speaking',
                                    'write_message', 'mediation', 'listening_dialogue', 'fix_error', 'letter']));

-- coalesce(…, false): відсутнє поле дає NULL, а CHECK пропускає NULL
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
  ) not valid;

comment on column public.exercises.task is
  'write_message / mediation: {situation_ua, source_hr?, friend_ua?, direction?: hr_ua | ua_hr, '
  'points: [{ua, keys: [["stem", …], …]}], hints: [hr], models: [text]} — lib/writing.ts. '
  'listening_dialogue: {kind, situation_ua, script: [{speaker?, hr, ua}], questions: [{q_ua, options, correct} | '
  '{q_ua, answer_text, accept, keys?}], max_plays?, long?} — lib/listening.ts. '
  'fix_error: {why_ua, accept?} — lib/fix-error.ts. '
  'letter: {intro_ua?, reread_ua?, steps: [{title_ua, q_ua, note_ua?, starters, hints, points, example}]} — lib/letter.ts';

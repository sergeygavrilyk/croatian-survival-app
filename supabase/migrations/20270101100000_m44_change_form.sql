-- =====================================================================
-- M44 · Вправа «Змініть форму слова» (change_form) і тема граматики у вправі · 2026-12-31
-- Адитивна, ідемпотентна: наявні дані не змінює. Далі — пакет data_fixes/20270113_1_change_form_trial.sql.
--
--   * exercises.grammar_topic_id — яку тему граматики тренує вправа (одна, головна). За нею «Потренувати тему» бере
--     лише свої вправи; немає позначених — вправи з уроків теми, як досі (lib/grammar-repo-supabase.ts).
--   * exercises.exercise_type: + 'change_form': question_text — речення з «___», correct_answer — форма,
--     task: {base, ua, rule_ua, accept?} — lib/change-form.ts.
--   * exercises_task_check — та сама перевірка (M39) + новий тип (not valid: наявні рядки не перевіряються).
--   * RLS таблиці не змінюється: нова колонка читається так само, як решта.
-- Тест: supabase/tests/change_form.test.sql → «ALL TESTS PASSED».
-- =====================================================================

alter table public.exercises add column if not exists grammar_topic_id uuid references public.grammar_topics (id) on delete set null;
create index if not exists idx_exercises_grammar_topic on public.exercises (grammar_topic_id) where grammar_topic_id is not null;
comment on column public.exercises.grammar_topic_id is
  'Тема граматики, яку тренує вправа («Потренувати тему»). NULL — не позначено або вправа не про граматику';

alter table public.exercises drop constraint if exists exercises_type_check;
alter table public.exercises add constraint exercises_type_check
  check (exercise_type = any (array['fill_in_the_blank', 'sentence_builder', 'listening', 'multiple_choice', 'type_answer', 'speaking',
                                    'write_message', 'mediation', 'listening_dialogue', 'fix_error', 'letter', 'change_form']));

alter table public.exercises drop constraint if exists exercises_task_check;
alter table public.exercises add constraint exercises_task_check
  check (
    (exercise_type not in ('write_message', 'mediation', 'listening_dialogue', 'fix_error', 'letter', 'change_form') and task is null)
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
    or (exercise_type = 'change_form' and coalesce(jsonb_typeof(task) = 'object', false)
        and coalesce(task ->> 'base', '') <> '' and coalesce(task ->> 'ua', '') <> '' and coalesce(task ->> 'rule_ua', '') <> ''
        and question_text ~ '___' and task ->> 'base' <> correct_answer)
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
  'change_form: {base, ua, rule_ua, accept?} — lib/change-form.ts. '
  'letter: {intro_ua?, reread_ua?, steps: [{title_ua, q_ua, note_ua?, starters, hints, points, example}]} — lib/letter.ts. '
  'sentence_builder: {tiles: [hr], orders: [hr]} або null — lib/sentence.ts';

-- =====================================================================
-- M29: швидкість бази — індекси й політики RLS (PERF-05, PERF-06).
-- Адитивно й ідемпотентно: можна запускати повторно. Даних не змінює, нічого не видаляє.
--   1. Пошук у словнику й перекладі (`ilike '%…%'`): триграмні GIN-індекси (pg_trgm, схема extensions)
--      на lexemes.lemma / normalized / ukrainian_translation і phrases.ukrainian_translation —
--      app/dictionary/page.tsx, app/actions/translate.ts. Працюють для запитів від 3 символів.
--   2. Індекси для 24 зовнішніх ключів без індексу (Performance Advisor: unindexed_foreign_keys) —
--      швидші з'єднання й видалення/оновлення батьківських рядків.
--   3. 14 політик RLS: `auth.uid()` → `(select auth.uid())` (Performance Advisor: auth_rls_initplan) —
--      функцію рахують один раз на запит, а не на кожен рядок. Через `alter policy`:
--      назва, команда, ролі й зміст правила ті самі, змінюється лише форма виклику.
-- Без `concurrently`: «Apply SQL» запускає файли в одній транзакції; таблиці малі (≈ 7 тис. слів),
-- блокування запису — частки секунди.
-- =====================================================================

-- 1. Пошук: триграмні індекси
create index if not exists idx_lexemes_lemma_trgm
  on public.lexemes using gin (lemma extensions.gin_trgm_ops);
create index if not exists idx_lexemes_normalized_trgm
  on public.lexemes using gin (normalized extensions.gin_trgm_ops);
create index if not exists idx_lexemes_ukrainian_translation_trgm
  on public.lexemes using gin (ukrainian_translation extensions.gin_trgm_ops);
create index if not exists idx_phrases_ukrainian_translation_trgm
  on public.phrases using gin (ukrainian_translation extensions.gin_trgm_ops);

-- 2. Зовнішні ключі
create index if not exists idx_assessment_attempts_assessment_id on public.assessment_attempts (assessment_id);
create index if not exists idx_assessment_items_lesson_id        on public.assessment_items (lesson_id);
create index if not exists idx_assessments_module_id             on public.assessments (module_id);
create index if not exists idx_content_reviews_reviewer_id       on public.content_reviews (reviewer_id);
create index if not exists idx_content_versions_created_by       on public.content_versions (created_by);
create index if not exists idx_conversation_turns_conversation_id on public.conversation_turns (conversation_id);
create index if not exists idx_conversations_lesson_id           on public.conversations (lesson_id);
create index if not exists idx_exercises_lexeme_id               on public.exercises (lexeme_id);
create index if not exists idx_grammar_rules_topic_id            on public.grammar_rules (topic_id);
create index if not exists idx_lesson_grammar_grammar_topic_id   on public.lesson_grammar (grammar_topic_id);
create index if not exists idx_lesson_progress_lesson_id         on public.lesson_progress (lesson_id);
create index if not exists idx_lessons_level_code                on public.lessons (level_code);
create index if not exists idx_lexemes_word_family_id            on public.lexemes (word_family_id);
create index if not exists idx_mediation_attempts_exercise_id    on public.mediation_attempts (exercise_id);
create index if not exists idx_mediation_attempts_lesson_id      on public.mediation_attempts (lesson_id);
create index if not exists idx_reading_progress_text_id          on public.reading_progress (text_id);
create index if not exists idx_speaking_attempts_phrase_id       on public.speaking_attempts (phrase_id);
create index if not exists idx_speaking_sessions_lesson_id       on public.speaking_sessions (lesson_id);
create index if not exists idx_srs_reviews_lexeme_id             on public.srs_reviews (lexeme_id);
create index if not exists idx_user_errors_conversation_id       on public.user_errors (conversation_id);
create index if not exists idx_user_errors_linguistic_error_id   on public.user_errors (linguistic_error_id);
create index if not exists idx_user_progress_lexeme_id           on public.user_progress (lexeme_id);
create index if not exists idx_writing_attempts_exercise_id      on public.writing_attempts (exercise_id);
create index if not exists idx_writing_attempts_lesson_id        on public.writing_attempts (lesson_id);

-- 3. Політики RLS: (select auth.uid()) — те саме правило, рахується раз на запит
alter policy "Users can view own profile" on public.profiles
  using ((select auth.uid()) = id);

alter policy "Users can view own progress" on public.user_progress
  using ((select auth.uid()) = user_id);
alter policy "Users can insert own progress" on public.user_progress
  with check ((select auth.uid()) = user_id);
alter policy "Users can update own progress" on public.user_progress
  using ((select auth.uid()) = user_id);

alter policy "Users can view own reviews" on public.srs_reviews
  using ((select auth.uid()) = user_id);
alter policy "Users can insert own reviews" on public.srs_reviews
  with check ((select auth.uid()) = user_id);

alter policy "Users can manage own skill progress" on public.skill_progress
  using ((select auth.uid()) = user_id);

alter policy "Users can view own ai_messages" on public.ai_messages
  using (exists (select 1 from public.ai_conversations c
                 where c.id = ai_messages.conversation_id and c.user_id = (select auth.uid())));
alter policy "Users can insert own ai_messages" on public.ai_messages
  with check (exists (select 1 from public.ai_conversations c
                      where c.id = ai_messages.conversation_id and c.user_id = (select auth.uid())));

alter policy "Users can view own lesson progress" on public.lesson_progress
  using ((select auth.uid()) = user_id);
alter policy "Users can insert own lesson progress" on public.lesson_progress
  with check ((select auth.uid()) = user_id);
alter policy "Users can update own lesson progress" on public.lesson_progress
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

alter policy "Users can view own analytics events" on public.analytics_events
  using ((select auth.uid()) = user_id);
alter policy "Users can insert own analytics events" on public.analytics_events
  with check ((select auth.uid()) = user_id);

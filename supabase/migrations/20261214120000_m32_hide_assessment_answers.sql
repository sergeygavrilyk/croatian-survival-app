-- =====================================================================
-- M32 · Відповіді перевірок рівня — лише сервер · 2026-12-14
--   * assessment_items: anon / authenticated читають усі колонки, КРІМ correct_index, answer_text,
--     answer_alternatives, explanation_ua, passage_ua (права на колонки; політики RLS не змінюються).
--   * Оцінку робить сервер застосунку службовим ключем (utils/supabase/server-writes.ts, readGradingItems);
--     SQL-пакети контенту йдуть через «Apply SQL» (роль postgres) — для них нічого не змінюється.
--   * Нова колонка assessment_items не видна anon / authenticated, доки її не додати сюди новою міграцією
--     (сторожить supabase/tests/assessment_answers_hidden.test.sql).
--   * Лише права; дані не змінюються. Повторний запуск безпечний.
-- ПЕРЕД запуском: SUPABASE_SERVICE_ROLE_KEY у Vercel (Production) і Redeploy — інакше перевірки рівня
-- й тест рівня в онбордингу не оцінюються («Тест недоступний»).
-- Запуск: workflow «Apply SQL (production)» після мержу й Approve власника.
-- Тест: supabase/tests/assessment_answers_hidden.test.sql → «ALL TESTS PASSED».
-- =====================================================================

revoke select on public.assessment_items from anon, authenticated;

grant select (
  id, assessment_id, order_index, cefr, skill, item_type, prompt_ua, prompt_hr, options,
  weight, status, version, source, created_at, updated_at, area, audio_hr, passage_hr, lesson_id
) on public.assessment_items to anon, authenticated;

select 'Готово: M32 — відповіді перевірок рівня читає лише сервер (5 колонок приховано)' as status;

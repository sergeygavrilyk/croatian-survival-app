-- =====================================================================
-- M31 · Записи, які робить лише сервер, і email профілю · 2026-12-14
--   * ai_conversations (insert, update), ai_messages, ai_usage_events, assessment_attempts (insert):
--     anon / authenticated більше не пишуть їх напряму через API Supabase. Пише лише сервер застосунку
--     службовим ключем (utils/supabase/server-writes.ts): user_id — з сесії, розмова перевірена через RLS.
--     Читання (свої рядки, адміни — усі) не змінюється; політики RLS лишаються.
--   * profiles.email — копія auth.users.email: користувач не змінює її сам (тригер, як profiles_keep_is_test у M30).
--   * Лише права й тригер; дані не змінюються. Повторний запуск безпечний.
-- ПЕРЕД запуском: SUPABASE_SERVICE_ROLE_KEY у Vercel (Production) і Redeploy — інакше ці записи з сайту не пройдуть.
-- Запуск: workflow «Apply SQL (production)» після мержу й Approve власника.
-- Тест: supabase/tests/server_only_writes.test.sql → «ALL TESTS PASSED».
-- =====================================================================

revoke insert, update on public.ai_conversations from anon, authenticated;
revoke insert on public.ai_messages from anon, authenticated;
revoke insert on public.ai_usage_events from anon, authenticated;
revoke insert on public.assessment_attempts from anon, authenticated;

-- email профілю — лише з auth.users (handle_new_user), не від користувача
create or replace function public.profiles_keep_email()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if current_user in ('anon', 'authenticated') then
    new.email := old.email;
  end if;
  return new;
end;
$$;

revoke all on function public.profiles_keep_email() from public;

drop trigger if exists profiles_keep_email on public.profiles;
create trigger profiles_keep_email
  before update on public.profiles
  for each row execute function public.profiles_keep_email();

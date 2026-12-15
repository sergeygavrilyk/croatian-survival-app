-- =====================================================================
-- M34 · Денні підсумки навчання для серії 🔥 і графіка «Останні 7 днів» · 2026-12-15
--   * public.learning_days(p_since, p_events) — по рядку на день, коли людина вчилася: день у часовому поясі профілю,
--     скільки навчальних дій, час останньої. Джерела ті самі, що рахував застосунок: події p_events з analytics_events
--     (перелік — LEARNING_EVENTS у lib/progress.ts) і історія повторень карток srs_reviews.
--   * Навіщо: API Supabase віддає не більше 1 000 рядків за запит, тож із сирих подій довга серія обрізалася б.
--   * Лише читання і лише свої рядки: auth.uid() + чинні політики RLS (security invoker). Вікно — не більше 400 днів.
--   * Немає поясу в профілі — Europe/Zagreb; невідомий пояс — UTC (як у застосунку).
--   Наявні дані й таблиці міграція не змінює. Повторний запуск безпечний.
-- Запуск: workflow «Apply SQL (production)» після мержу й Approve власника.
-- Тест: supabase/tests/learning_days.test.sql → «ALL TESTS PASSED».
-- =====================================================================

create or replace function public.learning_days(p_since timestamptz, p_events text[])
returns table (day date, actions integer, last_at timestamptz)
language plpgsql
stable
security invoker
set search_path = ''
as $$
declare
  v_user  uuid := auth.uid();
  v_since timestamptz := greatest(p_since, now() - interval '400 days');
  v_zone  text;
begin
  if v_user is null then
    return;
  end if;

  select nullif(p.timezone, '') into v_zone from public.profiles p where p.id = v_user;
  v_zone := coalesce(v_zone, 'Europe/Zagreb');
  begin
    perform now() at time zone v_zone;
  exception when invalid_parameter_value then
    v_zone := 'UTC';
  end;

  return query
    select (m.at at time zone v_zone)::date, count(*)::integer, max(m.at)
    from (
      select e.occurred_at as at
      from public.analytics_events e
      where e.user_id = v_user and e.occurred_at >= v_since and e.event_name = any (p_events)
      union all
      select r.created_at
      from public.srs_reviews r
      where r.user_id = v_user and r.created_at >= v_since
    ) m
    group by 1
    order by 1 desc;
end;
$$;

comment on function public.learning_days(timestamptz, text[]) is
  'Дні навчання поточного користувача (день у поясі профілю, кількість дій, час останньої) — для серії 🔥 і графіка тижня. Лише читання своїх рядків.';

revoke all on function public.learning_days(timestamptz, text[]) from public, anon;
grant execute on function public.learning_days(timestamptz, text[]) to authenticated;

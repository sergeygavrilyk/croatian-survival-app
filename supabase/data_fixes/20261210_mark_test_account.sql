-- =====================================================================
-- Позначка службового тестового акаунта (E2E у CI) · 2026-12-10
-- Після M30 (profiles.is_test): акаунт не враховується в ops.analytics_events_real.
-- Лише позначка; прогрес і події акаунта не змінюються й не видаляються.
-- Акаунта немає (локальна база, CI) — нічого не робить. Повторний запуск нічого не змінює.
-- =====================================================================
do $mark$
declare
  v_found int;
  v_changed int;
begin
  select count(*) into v_found
  from public.profiles where id = '4ee06c2b-d71c-410b-80fa-038a76101565';

  update public.profiles set is_test = true
  where id = '4ee06c2b-d71c-410b-80fa-038a76101565' and not is_test;
  get diagnostics v_changed = row_count;

  raise notice 'Готово: тестовий акаунт знайдено — %, позначено зараз — %, усього позначених — %',
    v_found, v_changed, (select count(*) from public.profiles where is_test);
end $mark$;

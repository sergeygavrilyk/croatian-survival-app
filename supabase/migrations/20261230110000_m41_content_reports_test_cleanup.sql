-- =====================================================================
-- M41 · content_reports: повідомлення автотестів старші за 30 днів прибираємо самі · 2026-12-29
-- Адитивна, ідемпотентна. Замінює лише функцію тригера з M40; решта правил (стан, час, ліміт 20 на добу) — без змін.
--
--   * Нове повідомлення автотесту (profiles.is_test) видаляє повідомлення автотестів (is_test), старші за 30 днів.
--     Повідомлень людей не чіпає ніколи: умова is_test, яку ставить сама база. Окремий розклад у базі не потрібен:
--     записи додають лише автотести, тож разом із ними й прибираються.
-- Тест: supabase/tests/content_reports.test.sql → «ALL TESTS PASSED».
-- =====================================================================

create or replace function public.content_reports_before_insert()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.is_test := coalesce((select p.is_test from public.profiles p where p.id = new.user_id), false);
  new.status := 'new';
  new.resolved_at := null;
  new.created_at := now(); -- час із телефона обійшов би добовий ліміт
  if new.is_test then
    delete from public.content_reports r where r.is_test and r.created_at < now() - interval '30 days';
  -- Повтор того самого номера (відповідь сервера загубилась) — хай скаже первинний ключ, а не ліміт
  elsif not exists (select 1 from public.content_reports r where r.id = new.id)
     and (select count(*) from public.content_reports r
           where r.user_id = new.user_id and r.created_at > now() - interval '24 hours') >= 20 then
    raise exception 'report_limit' using errcode = 'PT429';
  end if;
  return new;
end $$;

revoke all on function public.content_reports_before_insert() from public, anon, authenticated;

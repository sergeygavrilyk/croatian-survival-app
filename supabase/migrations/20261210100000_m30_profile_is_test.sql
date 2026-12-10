-- =====================================================================
-- M30 · Позначка тестового акаунта і аналітика без тестових акаунтів · 2026-12-10
--   * profiles.is_test: false (за замовчуванням) — звичайний користувач; true — службовий акаунт
--     (E2E у CI, ручні перевірки). Ставить лише власник БД (пакет у data_fixes/ через «Apply SQL»).
--   * Користувач сам цю позначку не змінює: політика «Users can update own profile» дозволяє оновлювати
--     свій рядок, тож тригер повертає старе значення для ролей anon / authenticated.
--   * ops.analytics_events_real — ті самі події без акаунтів з is_test = true; для метрик і North Star
--     (SQL Editor, лише читання). Схема ops не відкрита через API Supabase; anon / authenticated доступу не мають.
--     Сама таблиця public.analytics_events не змінюється: застосунок і далі пише й читає свої події.
--   * Лише додає; дані не видаляються. Повторний запуск безпечний.
-- Запуск: workflow «Apply SQL (production)» після мержу й Approve власника.
-- Тест: supabase/tests/profile_is_test.test.sql → «ALL TESTS PASSED».
-- =====================================================================

alter table public.profiles add column if not exists is_test boolean not null default false;

comment on column public.profiles.is_test is
  'Службовий тестовий акаунт (E2E, перевірки): true — не враховується в аналітиці (ops.analytics_events_real). Ставить лише власник БД';

-- Користувач не може позначити чи зняти позначку сам (через API Supabase)
create or replace function public.profiles_keep_is_test()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if current_user in ('anon', 'authenticated') then
    new.is_test := old.is_test;
  end if;
  return new;
end;
$$;

revoke all on function public.profiles_keep_is_test() from public;

drop trigger if exists profiles_keep_is_test on public.profiles;
create trigger profiles_keep_is_test
  before update on public.profiles
  for each row execute function public.profiles_keep_is_test();

-- Події для аналітики: без тестових акаунтів
create schema if not exists ops;

create or replace view ops.analytics_events_real as
select e.*
from public.analytics_events e
where not exists (
  select 1 from public.profiles p
  where p.id = e.user_id and p.is_test
);

comment on view ops.analytics_events_real is
  'public.analytics_events без акаунтів з profiles.is_test = true — для метрик і North Star (лише читання)';

revoke all on ops.analytics_events_real from public;
do $$
begin
  if exists (select 1 from pg_roles where rolname = 'anon') then
    revoke all on ops.analytics_events_real from anon;
  end if;
  if exists (select 1 from pg_roles where rolname = 'authenticated') then
    revoke all on ops.analytics_events_real from authenticated;
  end if;
end $$;

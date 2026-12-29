-- =====================================================================
-- M40 · «Повідомити про помилку»: повідомлення людей про вправу, слово, діалог, текст, відповідь AI чи застосунок · 2026-12-29
-- Адитивна, ідемпотентна. Наявних даних не змінює й не видаляє.
--
--   * public.content_reports: про що (target, target_id, lesson_id), причина (reason), коментар до 500 знаків, context — що було
--     на екрані (завдання, правильна відповідь, відповідь людини, адреса), збірка застосунку, стан new / done / dismissed.
--     Переліки target і reason мають збігатися з lib/content-reports.ts (перевіряє lib/content-reports.test.ts).
--   * RLS: людина додає й читає лише свої; читає всі й змінює стан — адміністратор (is_admin()). Видалити через API не можна:
--     повідомлення зникають разом з акаунтом (on delete cascade).
--   * Тригер: не більше 20 повідомлень за добу від людини (PT429 «report_limit»); is_test — за profiles.is_test (автотести:
--     без ліміту, у списку адміністратора їх немає); стан нового — завжди new, час — сервера.
-- Тест: supabase/tests/content_reports.test.sql → «ALL TESTS PASSED».
-- =====================================================================

create table if not exists public.content_reports (
  id          uuid        primary key default gen_random_uuid(),
  user_id     uuid        not null references auth.users (id) on delete cascade,
  target      text        not null check (target in ('exercise', 'word', 'phrase', 'dialogue', 'text', 'grammar', 'assessment', 'mistake', 'ai', 'app')),
  target_id   uuid,
  lesson_id   uuid,
  reason      text        not null check (reason in ('also_correct', 'translation', 'croatian', 'audio', 'ai_wrong', 'ai_harmful', 'broken', 'idea', 'other')),
  comment     text        check (char_length(comment) between 1 and 500),
  context     jsonb       not null default '{}'::jsonb check (jsonb_typeof(context) = 'object' and octet_length(context::text) <= 8000),
  app_version text        check (char_length(app_version) <= 40),
  is_test     boolean     not null default false,
  status      text        not null default 'new' check (status in ('new', 'done', 'dismissed')),
  created_at  timestamptz not null default now(),
  resolved_at timestamptz
);

comment on table public.content_reports is
  '«Повідомити про помилку»: що людина помітила у вправі, слові, діалозі, тексті, відповіді AI чи застосунку — lib/content-reports.ts';

create index if not exists content_reports_status_idx on public.content_reports (status, created_at desc) where not is_test;
create index if not exists content_reports_user_idx on public.content_reports (user_id, created_at);

alter table public.content_reports enable row level security;

revoke all on public.content_reports from anon, authenticated;
grant select, insert on public.content_reports to authenticated;
grant update (status, resolved_at) on public.content_reports to authenticated;

-- Одна політика на дію: дві дозвільні («свої» + «адміністратор») база перевіряла б обидві для кожного рядка
drop policy if exists "Own reports or admin: read" on public.content_reports;
create policy "Own reports or admin: read" on public.content_reports
  for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists "Users can add own reports" on public.content_reports;
create policy "Users can add own reports" on public.content_reports
  for insert to authenticated
  with check (user_id = (select auth.uid()));

drop policy if exists "Admins can set report status" on public.content_reports;
create policy "Admins can set report status" on public.content_reports
  for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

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
  -- Повтор того самого номера (відповідь сервера загубилась) — хай скаже первинний ключ, а не ліміт
  if not new.is_test
     and not exists (select 1 from public.content_reports r where r.id = new.id)
     and (select count(*) from public.content_reports r
           where r.user_id = new.user_id and r.created_at > now() - interval '24 hours') >= 20 then
    raise exception 'report_limit' using errcode = 'PT429';
  end if;
  return new;
end $$;

revoke all on function public.content_reports_before_insert() from public, anon, authenticated;

drop trigger if exists content_reports_before_insert on public.content_reports;
create trigger content_reports_before_insert
  before insert on public.content_reports
  for each row execute function public.content_reports_before_insert();

-- =====================================================================
-- M36 · Вид модуля — modules.track · 2026-12-22
--   * core  — модуль рівня (за замовчуванням; усі наявні модулі);
--   * extra — додатковий: видно всім, але в прогрес рівня не входить;
--   * adult — контент 18+: лише з перемикачем у профілі (profiles.adult_content, M26), у прогрес рівня не входить.
--   * Кого й де показувати — вирішує застосунок; доступ (RLS modules) не змінюється: змінює лише адмін.
--   * Лише додає колонку; дані не видаляються. Повторний запуск безпечний.
-- Запуск: workflow «Apply SQL (production)» після мержу й Approve власника.
-- Тест: supabase/tests/module_track.test.sql → «ALL TESTS PASSED».
-- =====================================================================

alter table public.modules add column if not exists track text not null default 'core';

comment on column public.modules.track is
  'Вид модуля: core — модуль рівня; extra — додатковий, поза прогресом рівня; adult — 18+, лише з profiles.adult_content, поза прогресом рівня';

alter table public.modules drop constraint if exists modules_track_check;
alter table public.modules add constraint modules_track_check check (track in ('core', 'extra', 'adult'));

do $$ begin raise notice 'Готово: 20261222180000_m36_module_track.sql'; end $$;

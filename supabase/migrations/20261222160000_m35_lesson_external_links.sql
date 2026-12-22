-- =====================================================================
-- M35 · Посилання на записи носіїв в уроці — lessons.external_links · 2026-12-22
--   * jsonb-масив (за замовчуванням порожній): [{title_ua, place, hr, ua, url, source, license}], до 6 записів.
--   * Перевірка: усі поля — непорожній текст, url — лише https:// без пробілів, лапок і кутових дужок.
--     Перелік дозволених сайтів — у коді (lib/native-audio.ts): застосунок показує лише їх.
--   * Доступ не змінюється: читають опубліковані уроки всі, змінює лише адмін (наявні політики RLS lessons).
--   * Лише додає; дані не змінюються. Повторний запуск безпечний.
-- Запуск: workflow «Apply SQL (production)» після мержу й Approve власника.
-- Тест: supabase/tests/lesson_external_links.test.sql → «ALL TESTS PASSED».
-- =====================================================================

alter table public.lessons add column if not exists external_links jsonb not null default '[]'::jsonb;

comment on column public.lessons.external_links is
  '«Послухати носія»: [{title_ua, place, hr, ua, url, source, license}] — посилання на записи на сайті правовласника; звук не копіюємо';

alter table public.lessons drop constraint if exists lessons_external_links_check;
alter table public.lessons add constraint lessons_external_links_check check (
  case when jsonb_typeof(external_links) = 'array' then
    jsonb_array_length(external_links) <= 6
    and not jsonb_path_exists(external_links, 'strict $[*] ? (@.type() != "object")')
    and not jsonb_path_exists(external_links, 'lax $[*] ? (
      !(exists(@.title_ua ? (@ like_regex "\\S"))) || !(exists(@.place ? (@ like_regex "\\S")))
      || !(exists(@.hr ? (@ like_regex "\\S"))) || !(exists(@.ua ? (@ like_regex "\\S")))
      || !(exists(@.source ? (@ like_regex "\\S"))) || !(exists(@.license ? (@ like_regex "\\S")))
      || !(exists(@.url ? (@ like_regex "^https://[^\\s\"<>]+$"))))')
  else false end
);

do $$ begin raise notice 'Готово: 20261222160000_m35_lesson_external_links.sql'; end $$;

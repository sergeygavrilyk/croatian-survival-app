-- =====================================================================
-- M37 · Урок з історією й картинами — reading_texts.lesson_id, reading_texts.images · 2026-12-27
--   * lesson_id — урок, який починається з цього тексту; в уроку — не більше одного опублікованого тексту.
--   * images — jsonb-масив (за замовчуванням порожній), до 12 записів двох видів:
--       picture: {kind, file, title_ua, alt_ua, author, source, license[, title_hr, year, exercise]} — малюнок чи картина;
--                file — назва файлу з public/lesson-images, exercise — id вправи, над якою показати той самий малюнок;
--       person:  {kind, name, role_hr, role_ua, years, work_ua[, work_hr]} — картка «Хто є хто».
--     Автор, джерело й ліцензія обов'язкові: картинку без них база не прийме.
--   * Доступ не змінюється: опубліковані тексти читають усі, змінює лише адмін (наявні політики RLS reading_texts).
--   * Лише додає; дані не змінюються. Повторний запуск безпечний.
-- Запуск: workflow «Apply SQL (production)» після мержу й Approve власника.
-- Тест: supabase/tests/story_lessons.test.sql → «ALL TESTS PASSED».
-- =====================================================================

alter table public.reading_texts add column if not exists lesson_id uuid references public.lessons(id) on delete set null;
alter table public.reading_texts add column if not exists images jsonb not null default '[]'::jsonb;

comment on column public.reading_texts.lesson_id is 'Урок, який починається з цього тексту (етап «Історія»)';
comment on column public.reading_texts.images is
  'Малюнки до тексту й картки «Хто є хто»: [{kind: picture|person, …}]; для picture обов''язкові автор, джерело й ліцензія';

create unique index if not exists reading_texts_lesson_id_key on public.reading_texts (lesson_id) where lesson_id is not null and status = 'PUBLISHED';

alter table public.reading_texts drop constraint if exists reading_texts_images_check;
alter table public.reading_texts add constraint reading_texts_images_check check (
  case when jsonb_typeof(images) = 'array' then
    jsonb_array_length(images) <= 12
    and not jsonb_path_exists(images, 'strict $[*] ? (@.type() != "object")')
    and not jsonb_path_exists(images, 'lax $[*] ? (!(@.kind == "picture" || @.kind == "person"))')
    and not jsonb_path_exists(images, 'lax $[*] ? (@.kind == "picture") ? (
      !(exists(@.file ? (@ like_regex "^[a-z0-9-]+\\.(svg|webp|jpg)$")))
      || !(exists(@.title_ua ? (@ like_regex "\\S"))) || !(exists(@.alt_ua ? (@ like_regex "\\S")))
      || !(exists(@.author ? (@ like_regex "\\S"))) || !(exists(@.source ? (@ like_regex "\\S")))
      || !(exists(@.license ? (@ like_regex "\\S"))))')
    and not jsonb_path_exists(images, 'lax $[*] ? (@.kind == "person") ? (
      !(exists(@.name ? (@ like_regex "\\S"))) || !(exists(@.role_hr ? (@ like_regex "\\S")))
      || !(exists(@.role_ua ? (@ like_regex "\\S"))) || !(exists(@.years ? (@ like_regex "\\S")))
      || !(exists(@.work_ua ? (@ like_regex "\\S"))))')
  else false end
);

do $$ begin raise notice 'Готово: 20261227180000_m37_story_lessons.sql'; end $$;

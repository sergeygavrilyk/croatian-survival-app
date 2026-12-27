-- =====================================================================
-- Модулі A0.12 «Робота», A0.13 «Навчання», A0.14 «Документи»: назви уроків без номерів (як у A2.15)
--   * 20 уроків: «Робота 1: Хто є хто на роботі» → «Хто є хто на роботі»; так само хорватська назва («Posao 1: …»).
--   * Змінюються лише назви; порядок (order_index), вміст і прогрес — ті самі. Старі версії — у content_versions.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20270102_extra_lesson_titles.sql — назв 20».
-- =====================================================================

begin;

-- 1. Назви без «Робота N:», «Навчання N:», «Документи N:» і «Posao N:», «Učenje N:», «Dokumenti N:»
do $$
declare v_id uuid;
begin
  for v_id in
    select l.id from public.lessons l join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
     where m.level_code = 'A0' and m.order_index in (12, 13, 14) and m.track = 'extra' and l.title_ua ~ '^(Робота|Навчання|Документи) [0-9]+: '
     order by m.order_index, l.order_index
  loop
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lesson', t.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = t.id), 0) + 1,
           to_jsonb(t), 'extra_titles 20270102: назва без номера — стара версія' from public.lessons t where t.id = v_id;
    update public.lessons set title_ua = regexp_replace(title_ua, '^(Робота|Навчання|Документи) [0-9]+: ', ''),
                              title_hr = regexp_replace(title_hr, '^(Posao|Učenje|Dokumenti) [0-9]+: ', '') where id = v_id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lesson', v_id, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'extra_titles 20270102: назва без номера; вміст уроку не змінено.');
  end loop;
end $$;

-- 2. Самоперевірка: якщо щось не так — усе відкочується
do $$
begin
  if (select count(*) from public.lessons l join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
       where m.level_code = 'A0' and m.order_index in (12, 13, 14) and l.status = 'PUBLISHED' and l.title_ua !~ '[0-9]' and l.title_hr !~ '[0-9]') <> 20 then
    raise exception 'Назви уроків модулів A0.12–A0.14 не ті, що очікувались';
  end if;
  raise notice 'Готово: 20270102_extra_lesson_titles.sql — назв 20';
end $$;

commit;

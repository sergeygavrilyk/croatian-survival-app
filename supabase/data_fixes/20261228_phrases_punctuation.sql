-- =====================================================================
-- Фрази: велика літера й розділовий знак · 2026-12-23
--   * Дві фрази («Покупки», «Основи») були без великої літери й знака в кінці — і хорватською, і в перекладі.
--   * Змінюються text_hr, normalized, ukrainian_translation. Стара версія — у content_versions, запис — у content_reviews.
--     Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261228_phrases_punctuation.sql — змінено фраз: 2».
-- =====================================================================

do $$
declare
  v_data constant jsonb := '[
    {"was": "imate li ovo u drugoj veličini", "hr": "Imate li ovo u drugoj veličini?", "ua": "Чи є це в іншому розмірі?"},
    {"was": "laku noć i sanjajte lijepo", "hr": "Laku noć i sanjajte lijepo.", "ua": "Надобраніч і солодких снів."}
  ]'::jsonb;
  v_missing text;
  v_n int;
begin
  select string_agg(d.was, ', ') into v_missing from jsonb_to_recordset(v_data) as d(was text, hr text)
   where (select count(*) from public.phrases p where p.text_hr in (d.was, d.hr) and p.status = 'PUBLISHED') <> 1;
  if v_missing is not null then raise exception 'Немає рівно однієї опублікованої фрази: % — звірте базу', v_missing; end if;

  with diff as (
    select p.id, to_jsonb(p) as was, p.status, d.hr, d.ua
      from jsonb_to_recordset(v_data) as d(was text, hr text, ua text) join public.phrases p on p.text_hr in (d.was, d.hr) and p.status = 'PUBLISHED'
     where p.text_hr <> d.hr or p.ukrainian_translation <> d.ua or p.normalized <> lower(d.hr)
  ), saved as (
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'phrase', id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'phrase' and v.entity_id = diff.id), 0) + 1, was, 'phrases_punctuation 2026-12-23: без великої літери й розділового знака — стара версія' from diff
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'phrase', id, status, status, 'auto_passed', 'ai', '[]'::jsonb, 'Велика літера й розділовий знак 2026-12-23 (phrases_punctuation). Бета, потрібна перевірка носієм.' from diff
  )
  update public.phrases p set text_hr = diff.hr, normalized = lower(diff.hr), ukrainian_translation = diff.ua, version = coalesce(p.version, 1) + 1, updated_at = now()
    from diff where p.id = diff.id;
  get diagnostics v_n = row_count;

  if (select count(*) from jsonb_to_recordset(v_data) as d(hr text, ua text) join public.phrases p on p.text_hr = d.hr and p.ukrainian_translation = d.ua and p.status = 'PUBLISHED') <> 2 then
    raise exception 'Фрази оновлено не всюди';
  end if;
  raise notice 'Готово: 20261228_phrases_punctuation.sql — змінено фраз: %', v_n;
end $$;

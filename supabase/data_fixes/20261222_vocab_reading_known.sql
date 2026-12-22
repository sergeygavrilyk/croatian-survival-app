-- =====================================================================
-- Тексти для читання: знайомі слова після «A1 — слова до 20» · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_reading_known_a1_to20.py (не редагуйте вручну).
--   * 24 текстів A1 / A2 — нова частка знайомих слів; 22 слів у словничках — позначка «з уроків».
--   * Тексти, переклади й питання не змінюються. Стара версія — у content_versions. Повторний запуск нічого не змінює.
-- Запускати ПІСЛЯ 20261222_vocab_a1_to20_*.sql (порядок — за назвою).
-- Очікуване повідомлення: «Готово: 20261222_vocab_reading_known.sql — …».
-- =====================================================================

do $$
declare
  v_lemmas constant text[] := array['cijev', 'ideja', 'iskaznica', 'išta', 'kupnja', 'luka', 'na primjer', 'napisati', 'odmoriti se', 'online', 'padati', 'palačinka', 'paziti', 'pjesma', 'plaćanje', 'povratak', 'prijevod', 'rečenica', 'roba', 'sjesti', 'sms', 'znanje'];
  v_ratios constant jsonb := '[{"code": "RD-A1-006", "was": 0.922, "now": 0.941}, {"code": "RD-A1-009", "was": 0.923, "now": 1.0}, {"code": "RD-A1-010", "was": 0.914, "now": 0.943}, {"code": "RD-A1-012", "was": 0.955, "now": 0.977}, {"code": "RD-A1-016", "was": 0.977, "now": 1.0}, {"code": "RD-A1-018", "was": 0.935, "now": 0.968}, {"code": "RD-A1-022", "was": 0.904, "now": 0.923}, {"code": "RD-A1-027", "was": 0.923, "now": 0.962}, {"code": "RD-A1-030", "was": 0.92, "now": 0.96}, {"code": "RD-A1-033", "was": 0.9, "now": 0.925}, {"code": "RD-A1-047", "was": 0.953, "now": 0.977}, {"code": "RD-A1-050", "was": 0.97, "now": 1.0}, {"code": "RD-A2-014", "was": 0.92, "now": 0.932}, {"code": "RD-A2-020", "was": 0.937, "now": 0.947}, {"code": "RD-A2-025", "was": 0.936, "now": 0.949}, {"code": "RD-A2-033", "was": 0.987, "now": 1.0}, {"code": "RD-A2-034", "was": 0.95, "now": 0.988}, {"code": "RD-A2-035", "was": 0.924, "now": 0.935}, {"code": "RD-A2-037", "was": 0.94, "now": 0.964}, {"code": "RD-A2-038", "was": 0.946, "now": 0.957}, {"code": "RD-A2-039", "was": 0.946, "now": 0.957}, {"code": "RD-A2-050", "was": 0.949, "now": 0.962}, {"code": "RD-A2-051", "was": 0.95, "now": 0.97}, {"code": "RD-A2-052", "was": 0.968, "now": 0.979}]'::jsonb;
  v_missing text;
  v_n int;
begin
  select string_agg(w, ', ') into v_missing from unnest(v_lemmas) w
   where not exists (select 1 from public.lexemes x join public.lesson_items li on li.item_type = 'lexeme' and li.item_id = x.id
                       join public.lessons l on l.id = li.lesson_id and l.status = 'PUBLISHED' and l.level_code = 'A1'
                      where lower(x.lemma) = w and x.status = 'PUBLISHED');
  if v_missing is not null then raise exception 'Немає в уроках A1: % — спершу 20261222_vocab_a1_to20_*.sql', v_missing; end if;
  if exists (select 1 from jsonb_to_recordset(v_ratios) as g(code text, was numeric, now numeric)
              left join public.reading_texts r on r.code = g.code
             where r.known_ratio is null or r.known_ratio not in (g.was, g.now)) then
    raise exception 'Частка знайомих слів у базі не та, що очікувалась, — звірте базу';
  end if;

  with next as (
    select r.id, coalesce(g.now, r.known_ratio) as known_ratio,
           (select jsonb_agg(case when lower(e ->> 'lemma') = any (v_lemmas) then e || '{"lesson": true}'::jsonb else e end order by i)
              from jsonb_array_elements(r.glossary) with ordinality as x(e, i)) as glossary
      from public.reading_texts r left join jsonb_to_recordset(v_ratios) as g(code text, was numeric, now numeric) on g.code = r.code
     where r.status = 'PUBLISHED'
  ), diff as (
    select n.*, to_jsonb(r) as was, r.status, r.version from next n join public.reading_texts r on r.id = n.id
     where r.glossary is distinct from n.glossary or r.known_ratio is distinct from n.known_ratio
  ), saved as (
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'reading_text', d.id, greatest(d.version, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'reading_text' and v.entity_id = d.id), 0) + 1),
           jsonb_build_object('code', d.was -> 'code', 'glossary', d.was -> 'glossary', 'known_ratio', d.was -> 'known_ratio'), 'vocab_reading_known 2026-12-22: знайомі слова перераховано після «A1 — слова до 20». Тексти й питання не змінено.'
      from diff d
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'reading_text', d.id, d.status, d.status, 'auto_passed', 'script', '[]'::jsonb, 'vocab_reading_known 2026-12-22: знайомі слова перераховано після «A1 — слова до 20». Тексти й питання не змінено.' from diff d
  )
  update public.reading_texts r set glossary = d.glossary, known_ratio = d.known_ratio, version = r.version + 1
    from diff d where d.id = r.id;
  get diagnostics v_n = row_count;

  if exists (select 1 from public.reading_texts r, jsonb_array_elements(r.glossary) e
              where r.status = 'PUBLISHED' and lower(e ->> 'lemma') = any (v_lemmas) and e -> 'lesson' is distinct from 'true'::jsonb)
     or exists (select 1 from jsonb_to_recordset(v_ratios) as g(code text, now numeric) join public.reading_texts r on r.code = g.code where r.known_ratio <> g.now) then
    raise exception 'Словнички чи частки оновлено не всюди';
  end if;
  raise notice 'Готово: 20261222_vocab_reading_known.sql — змінено текстів: %', v_n;
end $$;

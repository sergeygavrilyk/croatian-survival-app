-- =====================================================================
-- Тексти для читання: знайомі слова після базових дієслів A0–A2 · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_core_verbs_a2.py (не редагуйте вручну).
--   * 24 текстів — нова частка знайомих слів; 24 дієслів у словничках — позначка «з уроків».
--   * Тексти, переклади й питання не змінюються. Стара версія — у content_versions. Повторний запуск нічого не змінює.
-- Запускати ПІСЛЯ 20261223_core_verbs_a0_a1.sql і 20261223_core_verbs_a2.sql (порядок — за назвою).
-- Очікуване повідомлення: «Готово: 20261223_core_verbs_reading_known.sql — …».
-- =====================================================================

do $$
declare
  v_lemmas constant text[] := array['davati', 'dobiti', 'dobivati', 'hodati', 'htjeti', 'izabrati', 'iznajmljivati', 'koristiti', 'kupovati', 'morati', 'moći', 'napraviti', 'obavještavati', 'održavati', 'osjetiti', 'otvarati', 'ovisiti', 'popiti', 'pričati', 'rasti', 'saznati', 'shvatiti', 'zamisliti', 'značiti'];
  v_ratios constant jsonb := '[{"code": "RD-A1-002", "was": 0.946, "now": 1.0}, {"code": "RD-A1-024", "was": 0.939, "now": 0.98}, {"code": "RD-A1-032", "was": 0.959, "now": 0.98}, {"code": "RD-A2-002", "was": 0.974, "now": 0.987}, {"code": "RD-A2-003", "was": 0.958, "now": 0.972}, {"code": "RD-A2-004", "was": 0.935, "now": 0.946}, {"code": "RD-A2-005", "was": 0.967, "now": 0.978}, {"code": "RD-A2-014", "was": 0.932, "now": 0.943}, {"code": "RD-A2-016", "was": 0.903, "now": 0.917}, {"code": "RD-A2-020", "was": 0.947, "now": 0.958}, {"code": "RD-A2-021", "was": 0.93, "now": 0.942}, {"code": "RD-A2-023", "was": 0.939, "now": 0.951}, {"code": "RD-A2-024", "was": 0.961, "now": 0.974}, {"code": "RD-A2-027", "was": 0.944, "now": 0.966}, {"code": "RD-A2-028", "was": 0.99, "now": 1.0}, {"code": "RD-A2-032", "was": 0.977, "now": 1.0}, {"code": "RD-A2-037", "was": 0.964, "now": 0.976}, {"code": "RD-A2-039", "was": 0.957, "now": 0.967}, {"code": "RD-A2-041", "was": 0.907, "now": 0.92}, {"code": "RD-A2-045", "was": 0.948, "now": 0.958}, {"code": "RD-A2-046", "was": 0.923, "now": 0.945}, {"code": "RD-A2-054", "was": 0.974, "now": 1.0}, {"code": "RD-A2-055", "was": 0.975, "now": 0.987}, {"code": "RD-A2-056", "was": 0.958, "now": 0.969}]'::jsonb;
  v_missing text;
  v_n int;
begin
  select string_agg(w, ', ') into v_missing from unnest(v_lemmas) w
   where not exists (select 1 from public.lexemes x join public.lesson_items li on li.item_type = 'lexeme' and li.item_id = x.id
                       join public.lessons l on l.id = li.lesson_id and l.status = 'PUBLISHED' and l.level_code in ('A0', 'A1', 'A2')
                      where lower(x.lemma) = w and x.status = 'PUBLISHED');
  if v_missing is not null then raise exception 'Немає в уроках: % — спершу 20261223_core_verbs_a0_a1.sql і 20261223_core_verbs_a2.sql', v_missing; end if;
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
           jsonb_build_object('code', d.was -> 'code', 'glossary', d.was -> 'glossary', 'known_ratio', d.was -> 'known_ratio'), 'core_verbs_reading_known 2026-12-22: знайомі слова перераховано після базових дієслів A0–A2. Тексти й питання не змінено.'
      from diff d
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'reading_text', d.id, d.status, d.status, 'auto_passed', 'script', '[]'::jsonb, 'core_verbs_reading_known 2026-12-22: знайомі слова перераховано після базових дієслів A0–A2. Тексти й питання не змінено.' from diff d
  )
  update public.reading_texts r set glossary = d.glossary, known_ratio = d.known_ratio, version = r.version + 1
    from diff d where d.id = r.id;
  get diagnostics v_n = row_count;

  if exists (select 1 from public.reading_texts r, jsonb_array_elements(r.glossary) e
              where r.status = 'PUBLISHED' and lower(e ->> 'lemma') = any (v_lemmas) and e -> 'lesson' is distinct from 'true'::jsonb)
     or exists (select 1 from jsonb_to_recordset(v_ratios) as g(code text, now numeric) join public.reading_texts r on r.code = g.code where r.known_ratio <> g.now) then
    raise exception 'Словнички чи частки оновлено не всюди';
  end if;
  raise notice 'Готово: 20261223_core_verbs_reading_known.sql — змінено текстів: %', v_n;
end $$;

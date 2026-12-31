-- =====================================================================
-- Тексти для читання: знайомі слова після слів бази в уроках A0 · 2026-12-31
-- Згенеровано: python3 -B scripts/gen_reading_known_base_a0.py (не редагуйте вручну).
--   * 29 текстів — нова частка знайомих слів; 49 слів у словничках — позначка «з уроків» (можна зберегти в тренажер).
--   * Тексти, переклади й питання не змінюються. Стара версія — у content_versions. Повторний запуск нічого не змінює.
-- Запускати ПІСЛЯ 20270109_1_base_words_a0.sql (порядок — за назвою).
-- Очікуване повідомлення: «Готово: 20270109_2_base_words_reading_known.sql — …».
-- =====================================================================

do $$
declare
  v_lemmas constant text[] := array['a', 'bez', 'dio', 'do', 'gledati', 'hitan', 'i', 'internet', 'izlaz', 'jako', 'jeftin', 'jer', 'kad', 'kazati', 'kod', 'li', 'misliti', 'mnogi', 'mnogo', 'moguć', 'moliti', 'na', 'nego', 'neka', 'netko', 'nikad', 'nitko', 'o', 'od', 'oko', 'opet', 'otići', 'pa', 'po', 'pojesti', 'potreban', 'preko', 's', 'se', 'spavati', 'svaki', 'sviđati se', 'tu', 'u', 'za', 'zatvoren', 'zbog', 'često', 'život'];
  v_ratios constant jsonb := '[{"code": "RD-A0-002", "was": 0.889, "now": 1.0}, {"code": "RD-A0-004", "was": 0.556, "now": 0.667}, {"code": "RD-A0-007", "was": 0.7, "now": 0.8}, {"code": "RD-A0-011", "was": 0.9, "now": 1.0}, {"code": "RD-A0-016", "was": 0.818, "now": 0.909}, {"code": "RD-A0-017", "was": 0.714, "now": 0.857}, {"code": "RD-A0-019", "was": 0.6, "now": 0.7}, {"code": "RD-A1-008", "was": 0.929, "now": 0.952}, {"code": "RD-A1-057", "was": 0.951, "now": 0.957}, {"code": "RD-A1-060", "was": 0.934, "now": 0.941}, {"code": "RD-A1-061", "was": 0.926, "now": 0.934}, {"code": "RD-A1-062", "was": 0.933, "now": 0.955}, {"code": "RD-A1-063", "was": 0.959, "now": 0.973}, {"code": "RD-A2-004", "was": 0.946, "now": 0.957}, {"code": "RD-A2-006", "was": 0.953, "now": 0.969}, {"code": "RD-A2-017", "was": 0.945, "now": 0.956}, {"code": "RD-A2-020", "was": 0.958, "now": 0.968}, {"code": "RD-A2-021", "was": 0.942, "now": 0.953}, {"code": "RD-A2-023", "was": 0.951, "now": 0.963}, {"code": "RD-A2-025", "was": 0.949, "now": 0.962}, {"code": "RD-A2-029", "was": 0.944, "now": 0.956}, {"code": "RD-A2-035", "was": 0.935, "now": 0.946}, {"code": "RD-A2-045", "was": 0.958, "now": 0.979}, {"code": "RD-A2-046", "was": 0.945, "now": 0.967}, {"code": "RD-A2-051", "was": 0.97, "now": 0.98}, {"code": "RD-A2-057", "was": 0.931, "now": 0.944}, {"code": "RD-A2-059", "was": 0.93, "now": 0.946}, {"code": "RD-A2-061", "was": 0.945, "now": 0.961}, {"code": "RD-A2-063", "was": 0.951, "now": 0.957}]'::jsonb;
  v_missing text;
  v_n int;
begin
  select string_agg(w, ', ') into v_missing from unnest(v_lemmas) w
   where not exists (select 1 from public.lexemes x join public.lesson_items li on li.item_type = 'lexeme' and li.item_id = x.id
                       join public.lessons l on l.id = li.lesson_id and l.status = 'PUBLISHED' and l.level_code = 'A0'
                      where lower(x.lemma) = w and x.status = 'PUBLISHED');
  if v_missing is not null then raise exception 'Немає в уроках A0: % — спершу 20270109_1_base_words_a0.sql', v_missing; end if;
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
           jsonb_build_object('code', d.was -> 'code', 'glossary', d.was -> 'glossary', 'known_ratio', d.was -> 'known_ratio'), 'base_words_reading_known 2026-12-31: знайомі слова перераховано після слів бази в уроках A0. Тексти й питання не змінено.'
      from diff d
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'reading_text', d.id, d.status, d.status, 'auto_passed', 'script', '[]'::jsonb, 'base_words_reading_known 2026-12-31: знайомі слова перераховано після слів бази в уроках A0. Тексти й питання не змінено.' from diff d
  )
  update public.reading_texts r set glossary = d.glossary, known_ratio = d.known_ratio, version = r.version + 1
    from diff d where d.id = r.id;
  get diagnostics v_n = row_count;

  if exists (select 1 from public.reading_texts r, jsonb_array_elements(r.glossary) e
              where r.status = 'PUBLISHED' and lower(e ->> 'lemma') = any (v_lemmas) and e -> 'lesson' is distinct from 'true'::jsonb)
     or exists (select 1 from jsonb_to_recordset(v_ratios) as g(code text, now numeric) join public.reading_texts r on r.code = g.code where r.known_ratio <> g.now) then
    raise exception 'Словнички чи частки оновлено не всюди';
  end if;
  raise notice 'Готово: 20270109_2_base_words_reading_known.sql — змінено текстів: %', v_n;
end $$;

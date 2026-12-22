-- =====================================================================
-- Словник: приклади-шаблони й приклади з помилками · 2026-12-22
--   * 8 слів мали шаблон «Riječ „…“ često se koristi u rečenicama.» (čim, iako, između, kroz, nasuprot, osim, pokraj, prema),
--     zakon — обірване речення; čarape, kruška, nezaposlen, boca, riječni most — помилка в реченні. Тепер — природні речення.
--   * Змінюється лише examples. Стара версія — у content_versions, запис — у content_reviews. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261222_lexeme_examples_fix.sql — змінено слів: 14».
-- =====================================================================

do $$
declare
  v_data constant jsonb := '[{"lemma": "čim", "example": "Javi mi se čim stigneš kući."}, {"lemma": "iako", "example": "Iako pada kiša, idemo van."}, {"lemma": "između", "example": "Ljekarna je između banke i pošte."}, {"lemma": "kroz", "example": "Vlak prolazi kroz dugi tunel."}, {"lemma": "nasuprot", "example": "Nasuprot školi je mali park."}, {"lemma": "osim", "example": "Svi su došli osim Marka."}, {"lemma": "pokraj", "example": "Sjedni pokraj mene."}, {"lemma": "prema", "example": "Polako hodamo prema moru."}, {"lemma": "zakon", "example": "Od siječnja vrijedi novi zakon."}, {"lemma": "čarape", "example": "Zimi nosim tople čarape."}, {"lemma": "kruška", "example": "Ova kruška je jako slatka."}, {"lemma": "nezaposlen", "example": "Marko je već tri mjeseca nezaposlen."}, {"lemma": "boca", "example": "Kupi bocu vode, molim te."}, {"lemma": "riječni most", "example": "Stari riječni most je zatvoren za promet."}]'::jsonb;
  v_missing text;
  v_n int;
begin
  select string_agg(d.lemma, ', ') into v_missing from jsonb_to_recordset(v_data) as d(lemma text)
   where (select count(*) from public.lexemes x where x.lemma = d.lemma and x.status = 'PUBLISHED') <> 1;
  if v_missing is not null then raise exception 'Немає опублікованих слів: % — звірте базу', v_missing; end if;

  with diff as (
    select x.id, to_jsonb(x) as was, x.status, d.example
      from jsonb_to_recordset(v_data) as d(lemma text, example text) join public.lexemes x on x.lemma = d.lemma and x.status = 'PUBLISHED'
     where x.examples is distinct from jsonb_build_array(d.example)
  ), saved as (
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = diff.id), 0) + 1, was, 'lexeme_examples_fix 2026-12-22: приклад-шаблон або з помилкою — стара версія' from diff
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'lexeme', id, status, status, 'auto_passed', 'ai', '[]'::jsonb, 'Приклад замінено 2026-12-22 (lexeme_examples_fix). Бета, потрібна перевірка носієм.' from diff
  )
  update public.lexemes x set examples = jsonb_build_array(diff.example), version = coalesce(x.version, 1) + 1, updated_at = now() from diff where x.id = diff.id;
  get diagnostics v_n = row_count;

  if exists (select 1 from jsonb_to_recordset(v_data) as d(lemma text, example text) join public.lexemes x on x.lemma = d.lemma and x.status = 'PUBLISHED'
              where x.examples <> jsonb_build_array(d.example)) then
    raise exception 'Приклади оновлено не всюди';
  end if;
  raise notice 'Готово: 20261222_lexeme_examples_fix.sql — змінено слів: %', v_n;
end $$;

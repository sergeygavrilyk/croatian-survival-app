-- =====================================================================
-- Слова: стандартний відповідник для advokat (odvjetnik) і đir (šetnja) · 2026-12-27
--   * Змінюється лише standard_lexeme_id. Стара версія — у content_versions, запис — у content_reviews.
--     Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261230_lexeme_links_advokat_dir.sql — змінено слів: 2».
-- =====================================================================

do $$
declare
  v_data constant jsonb := '[{"k": "advokat", "s": "odvjetnik"}, {"k": "đir", "s": "šetnja"}]'::jsonb;
  v_bad text;
  v_n int;
begin
  select string_agg(d.k || ' → ' || d.s, ', ') into v_bad from jsonb_to_recordset(v_data) as d(k text, s text)
   where (select count(*) from public.lexemes l where l.lemma = d.k and l.status = 'PUBLISHED' and l.register <> 'standard') <> 1
      or (select count(*) from public.lexemes l where l.lemma = d.s and l.status = 'PUBLISHED' and l.register = 'standard' and l.regionality = 'general') <> 1;
  if v_bad is not null then raise exception 'Немає рівно однієї пари «нестандартне → стандартне»: % — звірте базу', v_bad; end if;

  with diff as (
    select l.id, l.status, to_jsonb(l) as was, s.id as std
      from jsonb_to_recordset(v_data) as d(k text, s text)
      join public.lexemes l on l.lemma = d.k and l.status = 'PUBLISHED'
      join public.lexemes s on s.lemma = d.s and s.status = 'PUBLISHED'
     where l.standard_lexeme_id is distinct from s.id
  ), saved as (
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = diff.id), 0) + 1,
           was, 'lexeme_links 2026-12-27: стандартний відповідник — стара версія' from diff
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'lexeme', id, status, status, 'auto_passed', 'ai', '[]'::jsonb, 'Стандартний відповідник 2026-12-27 (lexeme_links). Бета, потрібна перевірка носієм.' from diff
  )
  update public.lexemes l set standard_lexeme_id = diff.std, version = coalesce(l.version, 1) + 1, updated_at = now() from diff where l.id = diff.id;
  get diagnostics v_n = row_count;

  if (select count(*) from jsonb_to_recordset(v_data) as d(k text, s text) join public.lexemes l on l.lemma = d.k and l.status = 'PUBLISHED'
        join public.lexemes s on s.id = l.standard_lexeme_id and s.lemma = d.s) <> 2 then
    raise exception 'Відповідники додано не всюди';
  end if;
  raise notice 'Готово: 20261230_lexeme_links_advokat_dir.sql — змінено слів: %', v_n;
end $$;

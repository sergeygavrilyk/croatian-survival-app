-- =====================================================================
-- Тести: знайомі слова в текстах для читання після слів бази в уроках A0 · 2026-12-31
-- Запускати ПІСЛЯ supabase/data_fixes/20270109_2_base_words_reading_known.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view old as
  select v.entity_id id, v.payload from public.content_versions v
   where v.entity_type = 'reading_text' and v.change_reason like 'base_words_reading_known 2026-12-31:%';

select pg_temp.ok((select count(*) from old) = (select count(distinct id) from old) and (select count(*) from old) >= 29, 'стара версія змінених текстів — у content_versions, без повторів');
select pg_temp.ok((select count(*) from old join public.reading_texts r on r.id = old.id where r.known_ratio > (old.payload ->> 'known_ratio')::numeric) = 29
  and not exists (select 1 from old join public.reading_texts r on r.id = old.id where r.known_ratio < (old.payload ->> 'known_ratio')::numeric or r.known_ratio > 1),
  'нова частка — у 29 текстах, ніде не зменшилась');
select pg_temp.ok(not exists (select 1 from public.reading_texts r, jsonb_array_elements(r.glossary) e
    join public.lexemes x on lower(x.lemma) = lower(e ->> 'lemma') and x.status = 'PUBLISHED' and x.cefr = 'A0' and x.source = 'claude_base_words_a0'
   where r.status = 'PUBLISHED' and e -> 'lesson' is distinct from 'true'::jsonb), 'нові слова A0 у словничках — з позначкою «з уроків»');
select pg_temp.ok(not exists (select 1 from old join public.reading_texts r on r.id = old.id
   where (select jsonb_agg(e - 'lesson' order by i) from jsonb_array_elements(r.glossary) with ordinality x(e, i))
      is distinct from (select jsonb_agg(e - 'lesson' order by i) from jsonb_array_elements(old.payload -> 'glossary') with ordinality x(e, i))),
  'у словничках змінилась лише позначка «з уроків»');

select 'ALL TESTS PASSED' as result;
rollback;

-- =====================================================================
-- Тести: у словнику немає прикладів-шаблонів · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261222_lexeme_examples_fix.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

select pg_temp.ok(not exists (select 1 from public.lexemes x, jsonb_array_elements_text(x.examples) e
   where x.status = 'PUBLISHED' and e ~* '(često se koristi|Važno je .* u ovoj situaciji|dio svakodnevnog života|Primjer rečenice|To je vrlo [a-zčćđšž]+\.|\.\.\.)'),
  'у всьому словнику немає прикладів-шаблонів і обірваних речень');
select pg_temp.ok(not exists (select 1 from public.lexemes x, jsonb_array_elements_text(x.examples) e
   where x.status = 'PUBLISHED' and e ~* '\m(sladk|bureau|pamuk čarape|kamen rijeke most|mineralnog vina)'), 'помилки в прикладах виправлено');
select pg_temp.ok((select count(*) from public.lexemes where status = 'PUBLISHED' and lemma in ('čim', 'iako', 'između', 'kroz', 'nasuprot', 'osim', 'pokraj', 'prema', 'zakon', 'čarape', 'kruška', 'nezaposlen', 'boca', 'riječni most')
    and jsonb_array_length(examples) = 1 and (examples ->> 0) ~ '^[A-ZČĆĐŠŽ].*[.!?]$') = 14, '14 слів — по одному прикладу-реченню');
select pg_temp.ok((select count(distinct entity_id) from public.content_versions where entity_type = 'lexeme' and change_reason = 'lexeme_examples_fix 2026-12-22: приклад-шаблон або з помилкою — стара версія') = 14
  and (select count(*) from public.content_versions where entity_type = 'lexeme' and change_reason = 'lexeme_examples_fix 2026-12-22: приклад-шаблон або з помилкою — стара версія') = 14,
  'стара версія 14 слів — у content_versions, без повторів');

select 'ALL TESTS PASSED' as result;
rollback;

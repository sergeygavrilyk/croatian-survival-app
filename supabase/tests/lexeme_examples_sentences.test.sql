-- =====================================================================
-- Тести: приклади-речення замість словосполучень, smjeh приховано · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261222_lexeme_examples_sentences.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

select pg_temp.ok((select count(distinct entity_id) from public.content_versions where entity_type = 'lexeme' and change_reason = 'lexeme_examples_sentences 2026-12-22: приклад-словосполучення — стара версія') = 345
  and (select count(*) from public.content_versions where entity_type = 'lexeme' and change_reason = 'lexeme_examples_sentences 2026-12-22: приклад-словосполучення — стара версія') = 345,
  'стара версія 345 слів — у content_versions, без повторів');
select pg_temp.ok(not exists (select 1 from public.content_versions v join public.lexemes x on x.id = v.entity_id, jsonb_array_elements_text(x.examples) e
   where v.change_reason = 'lexeme_examples_sentences 2026-12-22: приклад-словосполучення — стара версія' and (x.status <> 'PUBLISHED' or e !~ '^[A-ZČĆĐŠŽ].*[.!?]$' or e ~ '[а-яіїєґА-ЯІЇЄҐ]' or length(e) not between 8 and 110)),
  'усі їхні приклади — речення латиницею, 8–110 символів');
select pg_temp.ok(not exists (select 1 from public.content_versions v join public.lexemes x on x.id = v.entity_id, jsonb_array_elements_text(x.examples) e
   join public.lexemes o on o.status = 'PUBLISHED' and o.examples ? e where v.change_reason = 'lexeme_examples_sentences 2026-12-22: приклад-словосполучення — стара версія' and o.id <> x.id), 'приклад не повторюється в іншого слова');
select pg_temp.ok(not exists (select 1 from public.lexemes x, jsonb_array_elements_text(x.examples) e where x.status = 'PUBLISHED'
   and e in ('Crna kava.', 'Domaća svinja.', 'Moja sestra.', 'Plavo more.', 'Studirati na fakultetu.', 'Nova tipkovnica / tastatura.')), 'словосполучень-зразків більше немає');
select pg_temp.ok((select examples from public.lexemes where lemma = 'tastatura') = '["Tastatura mi ne radi."]'::jsonb, 'tastatura — нове речення');
select pg_temp.ok((select status from public.lexemes where lemma = 'smjeh') = 'DEPRECATED' and (select status from public.lexemes where lemma = 'smijeh') = 'PUBLISHED', 'smjeh приховано, smijeh опубліковано');
select pg_temp.ok((select count(*) from public.content_versions v join public.lexemes x on x.id = v.entity_id where x.lemma = 'smjeh' and v.change_reason like 'lexeme_examples_sentences 2026-12-22%') = 1, 'стара версія smjeh — у content_versions');

select 'ALL TESTS PASSED' as result;
rollback;

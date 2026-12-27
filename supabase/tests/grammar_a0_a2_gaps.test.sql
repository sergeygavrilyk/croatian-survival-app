-- =====================================================================
-- Тести: 16 правил граматики A0–A2 і слова advokat, desno · 2026-12-27
-- Запускати ПІСЛЯ 20261229_grammar_a0_a2_gaps.sql. БЕЗПЕЧНО: одна транзакція, у кінці ROLLBACK.
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view nr as
select g.cefr, g.title_ua topic, r.* from public.content_reviews c
  join public.grammar_rules r on r.id = c.entity_id join public.grammar_topics g on g.id = r.topic_id and g.status = 'PUBLISHED'
 where c.entity_type = 'grammar_rule' and c.notes like 'Бета: правила граматики A0–A2, яких бракувало (2026-12-27)%';

select pg_temp.ok((select array_agg(cefr || ':' || n order by cefr) from (select cefr, count(*) n from nr group by 1) s) = array['A0:2', 'A1:7', 'A2:7'],
  '16 правил: A0 — 2, A1 — 7, A2 — 7, кожне перевірено один раз');
select pg_temp.ok(not exists (select 1 from nr where length(explanation_ua) < 150 or jsonb_array_length(examples) < 4 or coalesce(pattern_hr, '') = ''),
  'у кожному правилі — пояснення ≥ 150 знаків, формула, ≥ 4 приклади');
select pg_temp.ok(not exists (select 1 from nr, jsonb_array_elements(examples) e
  where e ->> 'hr' ~ '[Ѐ-ӿ]' or e ->> 'ua' !~ '[Ѐ-ӿ]' or e ->> 'hr' !~ '[.!?]$'), 'приклади — речення: хорватське без кирилиці, переклад українською');
select pg_temp.ok(not exists (select 1 from public.grammar_rules group by topic_id, order_index having count(*) > 1)
  and not exists (select 1 from public.grammar_rules group by topic_id, title_ua having count(*) > 1), 'місця й назви правил у темі не повторюються');
select pg_temp.ok(not exists (select 1 from nr where not exists (select 1 from public.lesson_items li where li.item_type = 'grammar' and li.item_id = nr.topic_id)),
  'кожне правило — у темі, яка є в уроці');

select pg_temp.ok((select register from public.lexemes where lemma = 'advokat' and status = 'PUBLISHED') = 'colloquial'
  and (select register from public.lexemes where lemma = 'odvjetnik' and status = 'PUBLISHED') = 'standard', 'advokat — розмовне, odvjetnik — стандартне');
select pg_temp.ok((select examples::text not like '%Apoteka%' from public.lexemes where lemma = 'desno' and status = 'PUBLISHED'), 'desno: приклад без apoteka');
select pg_temp.ok((select count(*) from public.content_versions v join public.lexemes x on x.id = v.entity_id where v.entity_type = 'lexeme'
  and x.lemma = 'advokat' and v.change_reason = 'grammar_a0_a2_gaps 2026-12-27: стара версія' and v.payload ->> 'register' = 'standard') = 1,
  'стара версія advokat збережена один раз');

select 'ALL TESTS PASSED' as result;
rollback;

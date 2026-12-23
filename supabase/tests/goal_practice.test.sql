-- =====================================================================
-- Тести: практика під мету — фрази й тексти (A1, A2) · 2026-12-23
-- Запускати ПІСЛЯ 20261226_goal_practice.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK.
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view p as select * from public.phrases where source = 'claude_goal_practice';
create temp view t as select * from public.reading_texts where source = 'claude_goal_practice';

select pg_temp.ok((select jsonb_object_agg(k, n) from (select cefr || ' ' || situation as k, count(*) as n from p where status = 'PUBLISHED' group by 1) x)
  = '{"A1 administration": 10, "A1 bank": 2, "A1 education": 12, "A2 education": 12, "A1 work": 6, "A2 work": 6}'::jsonb, '48 фраз: рівні й ситуації');
select pg_temp.ok(not exists (select 1 from p where text_hr ~ '[Ѐ-ӿ]' or ukrainian_translation !~ '[Ѐ-ӿ]' or text_hr !~ '[.!?]$'
  or normalized <> translate(lower(text_hr), 'čćđšž', 'ccdsz') or (phrase_type = 'question') <> (text_hr like '%?')
  or register <> 'standard' or regionality <> 'general' or usage_tags <> '{}'), 'фрази: мова, normalized, вид, мітки');
select pg_temp.ok((select count(*) from public.phrases a join p on lower(a.text_hr) = lower(p.text_hr) and a.id <> p.id) = 0, 'таких фраз раніше не було');

select pg_temp.ok((select jsonb_object_agg(code, cefr || ' ' || situation || ' ' || module_order) from t where status = 'PUBLISHED')
  = '{"RD-A1-053": "A1 administration 12", "RD-A1-054": "A1 administration 12", "RD-A1-055": "A1 education 12", "RD-A1-056": "A1 education 12",
      "RD-A2-057": "A2 education 2", "RD-A2-058": "A2 education 2"}'::jsonb, '6 текстів: рівень, ситуація, модуль');
select pg_temp.ok(not exists (select 1 from t where known_ratio < 0.9 or jsonb_array_length(questions) <> 3 or body_hr ~ '[Ѐ-ӿ]' or body_ua !~ '[Ѐ-ӿ]'
  or exists (select 1 from jsonb_array_elements(t.questions) x where jsonb_array_length(x -> 'options') <> 3 or not (x -> 'options') ? (x ->> 'answer'))),
  'тексти: ≥ 90 % знайомих, 3 питання по 3 варіанти, правильна відповідь серед них');
select pg_temp.ok(not exists (select 1 from t, regexp_matches(lower(t.body_hr), '[a-zčćđšž]+(?:-[a-zčćđšž]+)*', 'g') w
  where not exists (select 1 from jsonb_array_elements(t.glossary) g where g ->> 'form' = w[1])), 'кожне слово тексту є в словничку');
select pg_temp.ok(not exists (select 1 from public.reading_texts a join t on a.cefr = t.cefr and a.order_index = t.order_index and a.id <> t.id
  where a.status = 'PUBLISHED'), 'порядок текстів рівня не повторюється');
select pg_temp.ok((select count(*) from public.content_reviews c where c.entity_id in (select id from p union all select id from t)
  and c.notes like 'goal_practice 2026-12-23%') = 54, 'журнал перевірки — по запису на фразу й текст');

select 'ALL TESTS PASSED' as result;
rollback;

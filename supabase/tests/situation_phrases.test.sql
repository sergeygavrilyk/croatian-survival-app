-- =====================================================================
-- Тест пакета 20270114_1_situation_phrases.sql: 61 нова фраза в шести малих ситуаціях.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view p as select * from public.phrases where source = 'claude_situation_phrases';

select pg_temp.ok((select jsonb_object_agg(situation, n) from (select situation, count(*) n from p where status = 'PUBLISHED' group by 1) x)
  = '{"bank": 11, "vet": 12, "car_service": 12, "it_work": 10, "border": 8, "travel": 8}'::jsonb, '61 фраза: скільки в кожній ситуації');
select pg_temp.ok(not exists (select 1 from p where purpose is null or cefr not in ('A0', 'A1', 'A2') or register <> 'standard' or regionality <> 'general'
    or usage_tags <> '{}' or text_hr ~ '[Ѐ-ӿ]' or ukrainian_translation !~ '[Ѐ-ӿ]' or right(text_hr, 1) <> right(ukrainian_translation, 1)
    or normalized ~ '[čćđšž]'), 'група, рівень, мітки, мова й розділовий знак — у кожної');
select pg_temp.ok(not exists (select 1 from p join public.phrases o on lower(o.text_hr) = lower(p.text_hr) and o.id <> p.id), 'таких фраз раніше не було');
select pg_temp.ok(not exists (select 1 from p where not exists (select 1 from public.content_reviews c where c.entity_type = 'phrase' and c.entity_id = p.id)),
  'запис про перевірку — у кожної');
select pg_temp.ok((select min(n) from (select count(*) n from public.phrases where status = 'PUBLISHED' and situation in (select situation from p) group by situation) x) >= 8,
  'фраз досить, щоб ділити на групи');

set local role anon;
select pg_temp.ok((select count(*) from public.phrases where source = 'claude_situation_phrases') = 61, 'фрази видно людині');
reset role;

select 'ALL TESTS PASSED' as result;
rollback;

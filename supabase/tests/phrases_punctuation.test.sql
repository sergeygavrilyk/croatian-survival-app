-- =====================================================================
-- Тести: опубліковані фрази — з великої літери й з розділовим знаком · 2026-12-23
-- Запускати ПІСЛЯ supabase/data_fixes/20261228_phrases_punctuation.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

select pg_temp.ok((select count(*) from public.phrases where status = 'PUBLISHED' and text_hr in ('Imate li ovo u drugoj veličini?', 'Laku noć i sanjajte lijepo.')) = 2, 'дві фрази виправлено');
select pg_temp.ok(not exists (select 1 from public.phrases where status = 'PUBLISHED' and (text_hr !~ '^[„"«]?[A-ZČĆĐŠŽ0-9]' or text_hr !~ '[.!?…]["”»]?$')),
  'усі опубліковані фрази — з великої літери й зі знаком у кінці');

select 'ALL TESTS PASSED' as result;
rollback;

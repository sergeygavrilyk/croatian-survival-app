-- =====================================================================
-- Тести: форми слів і дублі в словнику · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261222_lexeme_forms_cleanup.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, лише читання, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view hidden as
  select * from (values ('restoranu', 'restoran'), ('stvari', 'stvar'), ('novom', 'nov'), ('prometna', 'prometan'), ('onom', 'onaj'),
    ('ga', 'on'), ('hoćemo', 'htjeti'), ('je', 'biti'), ('jesi', 'biti'), ('moram', 'morati'), ('trebam', 'trebati'),
    ('vidimo', 'vidjeti'), ('vidio', 'vidjeti'), ('volim', 'voljeti'), ('želim', 'željeti'), ('želiš', 'željeti'), ('znam', 'znati'),
    ('znaš', 'znati'), ('glatak', 'gladak'), ('suvremeni', 'suvremen'), ('prava', 'pravo'), ('budilika', 'budilica'),
    ('glasanje', 'glasovanje')) as v(old, std);

select pg_temp.ok((select count(*) from hidden h join public.lexemes l on lower(l.lemma) = h.old and l.status = 'DEPRECATED') = 23,
  '23 форми й дублі приховано (рядки лишаються)');
select pg_temp.ok(not exists (select 1 from hidden h where not exists
  (select 1 from public.lexemes l where lower(l.lemma) = h.std and l.status = 'PUBLISHED')), 'для кожного є опубліковане правильне слово');
select pg_temp.ok((select count(*) from public.lexemes where status = 'PUBLISHED'
  and lemma in ('neki', 'dalek', 'formalan', 'diplomat', 'talac', 'spis', 'na javi')) = 7, '7 лем виправлено');
select pg_temp.ok(not exists (select 1 from public.lexemes where lower(lemma) in ('neke', 'daleki', 'formalni', 'diplomata', 'taoc', 'spisi', 'java')),
  'старих лем немає');
select pg_temp.ok((select ukrainian_translation from public.lexemes where lemma = 'sam') = 'сам; один', 'sam — «сам; один»');
select pg_temp.ok((select part_of_speech from public.lexemes where lemma = 'na javi') = 'phrase', 'na javi — сталий вираз');
select pg_temp.ok((select forms ->> 'gen' from public.lexemes where lemma = 'talac') = 'taoca', 'talac — родовий taoca');
select pg_temp.ok((select count(distinct v.entity_id) from public.content_versions v
  where v.entity_type = 'lexeme' and v.change_reason like 'lexeme_forms_cleanup 2026-12-22%') = 31, 'стара версія кожного з 31 слова — у content_versions');
select pg_temp.ok((select count(*) from public.content_reviews
  where entity_type = 'lexeme' and notes like 'lexeme_forms_cleanup 2026-12-22%') = 31, '31 запис перевірки, без повторів');

select 'ALL TESTS PASSED' as result;
rollback;

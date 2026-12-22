-- =====================================================================
-- Тести: 7 слів з помилкою в лемі чи перекладі, повтор прикладу koliko / sat · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261222_lexeme_word_fixes.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

select pg_temp.ok(not exists (select 1 from public.lexemes where lemma in ('pijesok', 'naprimjer') and status <> 'DEPRECATED')
  and (select count(*) from public.lexemes where lemma in ('pijesak', 'na primjer') and status = 'PUBLISHED') = 2,
  'pijesok і naprimjer приховано, pijesak і na primjer опубліковано');
select pg_temp.ok(not exists (select 1 from public.lexemes where lemma in ('povrtnjar', 'invalidskim kolicima', 'stalak za kišobrani'))
  and (select count(*) from public.lexemes where status = 'PUBLISHED' and
        (lemma, normalized) in (('povrtnjak', 'povrtnjak'), ('invalidska kolica', 'invalidska kolica'), ('stalak za kišobrane', 'stalak za kisobrane'))) = 3,
  'леми виправлено: povrtnjak, invalidska kolica, stalak za kišobrane');
select pg_temp.ok((select ukrainian_translation from public.lexemes where lemma = 'suhozid') like 'суха кладка%'
  and (select ukrainian_translation from public.lexemes where lemma = 'ribarska mreža') = 'рибальська сітка',
  'переклади suhozid і ribarska mreža виправлено');
select pg_temp.ok(not exists (select 1 from public.lexemes k, jsonb_array_elements_text(k.examples) e, public.lexemes s
   where k.lemma = 'koliko' and s.lemma = 'sat' and s.examples ? e), 'koliko і sat не мають спільного прикладу');
select pg_temp.ok(not exists (select 1 from public.lexemes x, jsonb_array_elements_text(x.examples) e
   where x.lemma in ('koliko', 'povrtnjak', 'invalidska kolica') and (e !~ '^[A-ZČĆĐŠŽ].*[.!?]$' or length(e) not between 8 and 110)),
  'нові приклади — речення');
select pg_temp.ok((select count(distinct entity_id) from public.content_versions where entity_type = 'lexeme' and change_reason like 'lexeme_word_fixes 2026-12-22:%') = 8
  and (select count(*) from public.content_versions where entity_type = 'lexeme' and change_reason like 'lexeme_word_fixes 2026-12-22:%') = 8,
  'стара версія 8 слів — у content_versions, без повторів');

select 'ALL TESTS PASSED' as result;
rollback;

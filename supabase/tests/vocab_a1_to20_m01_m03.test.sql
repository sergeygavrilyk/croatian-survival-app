-- =====================================================================
-- Тести: нові слова в уроках A1.1–A1.3 · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261222_vocab_a1_to20_m01_m03.sql.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view les as
  select l.id, l.estimated_minutes, substring(l.title_ua from '^Урок ([0-9]+):')::int n
    from public.lessons l join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
   where m.level_code = 'A1' and m.order_index between 1 and 3 and l.status = 'PUBLISHED';
create temp view wrd as
  select les.n, x.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'lexeme' join public.lexemes x on x.id = li.item_id;
create temp view exs as
  select les.n, li.required, e.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'exercise' join public.exercises e on e.id = li.item_id;

select pg_temp.ok((select count(*) from les) = 29, 'A1.1–A1.3 — 29 уроків');
select pg_temp.ok(not exists (select 1 from (select n, count(*) c from wrd group by n) t
  where t.c <> case when t.n in (4, 7, 11, 13, 15, 16, 25, 27) then 21 when t.n = 6 then 17 when t.n = 9 then 18 when t.n in (28, 29) then 19 else 20 end),
  'слів в уроці — 20; коротші: 6 (17), 9 (18), 28, 29 (19); 21 — урок 4 і, з базовим дієсловом (20261223), 7, 11, 13, 15, 16, 27; 25 — sredstvo (20270106)');
select pg_temp.ok(not exists (select 1 from wrd group by id having count(*) > 1), 'слова не повторюються між уроками');
select pg_temp.ok(not exists (select 1 from wrd where status <> 'PUBLISHED'), 'усі слова уроків опубліковано');
select pg_temp.ok(not exists (select 1 from wrd join public.lesson_items li on li.item_id = wrd.id and li.item_type = 'lexeme'
    join public.lessons l on l.id = li.lesson_id and l.status = 'PUBLISHED' and l.level_code in ('A0', 'A2')
   where wrd.source = 'claude_vocab_a1_to20'), 'нових слів немає в уроках A0 і A2');
select pg_temp.ok((select count(*) from public.lexemes where source = 'claude_vocab_a1_to20' and status = 'PUBLISHED' and cefr = 'A1'
     and register = 'standard' and regionality = 'general' and usage_tags is not null and normalized = translate(lower(lemma), 'čćđšž', 'ccdsz')
     and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) = 1 and (examples ->> 0) !~ '[Ѐ-ӿ]') >= 90,
  '90 нових слів A1: мітки, normalized, переклад, приклад');
select pg_temp.ok((select count(*) from wrd where lemma in ('odmoriti se', 'prespavati', 'dnevni raspored', 'svejedno', 'u principu', 'kavana', 'kuharica',
     'gostionica', 'pizzerija', 'restoran brze hrane', 'bar', 'neobičan', 'toaletni papir', 'praktičan', 'roba', 'plaćanje', 'kupnja') and cefr = 'A1') = 17,
  '17 наявних слів — в уроках, рівень A1');
select pg_temp.ok(not exists (select 1 from wrd where lemma in ('uzica', 'pekarnica', 'garancija', 'isporuka', 'za ponijeti', 'kantina', 'kasa', 'škamp')),
  'немає слів, які дублюють уже вивчені (povodac, pekara, jamstvo, dostava, za van, menza, blagajna, škampi)');
select pg_temp.ok(not exists (select 1 from les where estimated_minutes <> 15
     or (select count(*) from exs where exs.n = les.n and required and status = 'PUBLISHED') <> 15), 'у кожному уроці 15 обов''язкових вправ і 15 хв');
select pg_temp.ok((select count(*) from exs join public.lexemes x on x.id = exs.lexeme_id
     join public.content_versions v on v.entity_type = 'lesson' and v.change_reason = 'vocab_a1_to20 m01–m03: стара версія'
     join les on les.id = v.entity_id and les.n = exs.n
    where not exists (select 1 from jsonb_array_elements(v.payload -> 'items') i where i ->> 'item_id' = exs.id::text)) = 65, '65 нових вправ на слова (58 + 7 на базові дієслова)');
select pg_temp.ok(not exists (select 1 from exs where exercise_type = 'multiple_choice'
     and (jsonb_array_length(options) <> 4 or not options ? correct_answer or (select count(distinct o) from jsonb_array_elements_text(options) o) <> 4)),
  'вибір: 4 різні варіанти, серед них правильний');
select pg_temp.ok(not exists (select 1 from exs where exercise_type in ('multiple_choice', 'type_answer') and lexeme_id is not null
     and not exists (select 1 from wrd where wrd.n = exs.n and wrd.id = exs.lexeme_id)), 'вправи на слова — лише на слова свого уроку');
select pg_temp.ok((select count(*) from public.content_versions v join les on les.id = v.entity_id
    where v.entity_type = 'lesson' and v.change_reason = 'vocab_a1_to20 m01–m03: стара версія') = 25, 'стара версія 25 уроків — у content_versions, без повторів');
select pg_temp.ok((select count(*) from public.content_versions v, jsonb_array_elements(v.payload -> 'items') i
     join public.exercises e on e.id = (i ->> 'item_id')::uuid and e.status = 'DEPRECATED'
    where v.change_reason = 'vocab_a1_to20 m01–m03: стара версія' and i ->> 'item_type' = 'exercise') = 65, '65 старих вправ — DEPRECATED, не видалено');

select 'ALL TESTS PASSED' as result;
rollback;

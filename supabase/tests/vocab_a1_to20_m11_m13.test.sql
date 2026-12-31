-- =====================================================================
-- Тести: нові слова в уроках A1.11–A1.13 і 85 · 2026-12-22
-- Запускати ПІСЛЯ supabase/data_fixes/20261222_vocab_a1_to20_m11_m13.sql і 20261222_vocab_a2_l65_drugim_rijecima.sql.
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
   where m.level_code = 'A1' and (m.order_index between 11 and 13 or l.title_ua like 'Урок 85:%') and l.status = 'PUBLISHED';
create temp view wrd as
  select les.n, x.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'lexeme' join public.lexemes x on x.id = li.item_id;
create temp view exs as
  select les.n, li.required, e.* from les join public.lesson_items li on li.lesson_id = les.id and li.item_type = 'exercise' join public.exercises e on e.id = li.item_id;

select pg_temp.ok((select count(*) from les) = 19, 'A1.11–A1.13 — 18 уроків, і урок 85');
select pg_temp.ok(not exists (select 1 from (select n, count(*) c from wrd group by n) t
  where t.c <> case when t.n = 108 then 19 when t.n in (85, 102, 111) then 21 when t.n in (99, 100, 103, 105) then 22 when t.n = 101 then 23 else 20 end),
  'слів в уроці — 20; коротший: 108 (19); 85 — 21, 99–101 — 22, 22, 23; з базовими дієсловами (20261223): 102, 111 — 21, 103, 105 — 22');
select pg_temp.ok(not exists (select 1 from wrd group by id having count(*) > 1), 'слова не повторюються між уроками');
select pg_temp.ok(not exists (select 1 from wrd where status <> 'PUBLISHED'), 'усі слова уроків опубліковано');
select pg_temp.ok(not exists (select 1 from wrd join public.lesson_items li on li.item_id = wrd.id and li.item_type = 'lexeme'
    join public.lessons l on l.id = li.lesson_id and l.status = 'PUBLISHED' and l.level_code in ('A0', 'A2')
   where wrd.source = 'claude_vocab_a1_to20_m11_m13'
     and exists (select 1 from public.units cu join public.modules cm on cm.id = cu.module_id where cu.id = l.unit_id and cm.track = 'core')), 'нових слів немає в уроках A0 і A2');
select pg_temp.ok((select count(*) from public.lexemes where source = 'claude_vocab_a1_to20_m11_m13' and status = 'PUBLISHED' and cefr = 'A1'
     and register = 'standard' and regionality = 'general' and usage_tags is not null and normalized = translate(lower(lemma), 'čćđšž', 'ccdsz')
     and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) = 1 and (examples ->> 0) !~ '[Ѐ-ӿ]') >= 45,
  '45 нових слів A1: мітки, normalized, переклад, приклад');
select pg_temp.ok((select count(*) from wrd where lemma in ('arhitektura', 'misa', 'lekcija', 'rečenica', 'prijevod', 'napamet', 'poštar', 'bankovni račun', 'državljanin', 'kreativan', 'roditi se', 'prijateljstvo', 'kultura', 'želja') and cefr = 'A1') = 14,
  '14 наявних слів — в уроках, рівень A1');
select pg_temp.ok(not exists (select 1 from wrd where lemma in ('gradske zidine', 'Badnja večer', 'darovi', 'dječji vrtić', 'odgojitelj', 'poštanski ured', 'poštanska marka', 'ured za strance',
     'osobni dokument', 'društven', 'poteškoća', 'usamljenost', 'čipka', 'primjerice')),
  'немає слів, які дублюють уже вивчені (zidine, Badnjak, dar, vrtić, pošta, marka, druželjubiv, poteškoće, samoća…)');
select pg_temp.ok(not exists (select 1 from les where estimated_minutes <> 15
     or (select count(*) from exs where exs.n = les.n and required and status = 'PUBLISHED') <> 15), 'у кожному уроці 15 обов''язкових вправ і 15 хв');
select pg_temp.ok((select count(*) from exs join public.lexemes x on x.id = exs.lexeme_id
     join public.content_versions v on v.entity_type = 'lesson' and v.change_reason = 'vocab_a1_to20 m11–m13: стара версія'
     join les on les.id = v.entity_id and les.n = exs.n
    where not exists (select 1 from jsonb_array_elements(v.payload -> 'items') i where i ->> 'item_id' = exs.id::text)) = 49, '49 нових вправ на слова (36 + 5 на базові дієслова + 6 про картину в уроках 94 і 97, 20270103, + 1 про фото в уроці 95, 20270104, + 1 в уроці 111, 20270109)');
select pg_temp.ok(not exists (select 1 from exs where exercise_type = 'multiple_choice'
     and (jsonb_array_length(options) <> 4 or not options ? correct_answer or (select count(distinct o) from jsonb_array_elements_text(options) o) <> 4)),
  'вибір: 4 різні варіанти, серед них правильний');
select pg_temp.ok(not exists (select 1 from exs where exercise_type in ('multiple_choice', 'type_answer') and lexeme_id is not null
     and not exists (select 1 from wrd where wrd.n = exs.n and wrd.id = exs.lexeme_id)), 'вправи на слова — лише на слова свого уроку');
select pg_temp.ok((select count(*) from public.content_versions v join les on les.id = v.entity_id
    where v.entity_type = 'lesson' and v.change_reason = 'vocab_a1_to20 m11–m13: стара версія') = 14, 'стара версія 14 уроків — у content_versions, без повторів');
select pg_temp.ok((select count(*) from public.content_versions v, jsonb_array_elements(v.payload -> 'items') i
     join public.exercises e on e.id = (i ->> 'item_id')::uuid and e.status = 'DEPRECATED'
    where v.change_reason = 'vocab_a1_to20 m11–m13: стара версія' and i ->> 'item_type' = 'exercise') = 49, '49 старих вправ — DEPRECATED, не видалено (41 цього пакета + 1 в уроці 95, 20270104, + 1 в уроці 111, 20270109, + 6 в уроках 94 і 97, замінені вправами про картину, 20270103)');

-- ---------------------------------------------------------------- «наприклад»: na primjer — A1, primjerice — лише в словнику
select pg_temp.ok((select n from wrd where lemma = 'na primjer') = 85, '«na primjer» — в уроці 85');
create temp view a65 as select li.order_index, x.lemma from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
 where li.lesson_id = 'd6b9db92-a933-5d45-8f17-f6e911a97ab1' and li.item_type = 'lexeme';
select pg_temp.ok((select count(*) from a65) = 21 and (select order_index from a65 where lemma = 'drugim riječima') = 20
  and not exists (select 1 from a65 where lemma = 'primjerice') and (select status from public.lexemes where lemma = 'primjerice') = 'PUBLISHED',
  'A2 урок 65: 20 слів + tvrditi, «drugim riječima» на місці «primjerice»; «primjerice» лишається в словнику');
select pg_temp.ok((select status from public.exercises where id = '2ab38857-a19a-5293-8a82-ec975fc58055') = 'DEPRECATED'
  and (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
        where li.lesson_id = 'd6b9db92-a933-5d45-8f17-f6e911a97ab1' and li.item_type = 'exercise' and li.required) = 15
  and exists (select 1 from public.lesson_items li join public.exercises e on e.id = li.item_id
        where li.lesson_id = 'd6b9db92-a933-5d45-8f17-f6e911a97ab1' and e.correct_answer = 'drugim riječima'),
  'A2 урок 65: 15 вправ, нова вправа «drugim riječima», стара — DEPRECATED');
select pg_temp.ok((select e.correct_answer = t.hr_text and t.hr_text like '%Na primjer,%'
    and (select array_agg(o order by o) from jsonb_array_elements_text(e.options) o) = (select array_agg(w order by w) from unnest(string_to_array(e.correct_answer, ' ')) w)
    from public.exercises e, public.conversation_turns t
   where e.id = '3db5a050-b7df-50f6-b5a1-eecfadc9e765' and t.id = '92f98c7d-d58d-5524-a626-b4353721b65a'),
  'A2 урок 65: у репліці й у вправі на слух — «Na primjer», плитки складаються у відповідь');

select 'ALL TESTS PASSED' as result;
rollback;

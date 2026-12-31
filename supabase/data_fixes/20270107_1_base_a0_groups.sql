-- =====================================================================
-- База A0: + 25 слів, які вчать цілими групами (lexemes.base_level = 'A0') · 2026-12-31
-- Після 20270106_2_base_a0.sql. Ідемпотентно: повторний запуск нічого не змінює.
--
--   1. Числа 13, 14, 16–19 і десятки 60–90 (10); місяці (12).
--   2. Протилежні до слів, які вже в базі: čist — prljav, brz — spor, težak — lagan (3).
-- Усі 25 слів уже є в основних уроках A0. Поле base_level було порожнє, тож старої версії немає; уроки, вправи
-- і прогрес людей не змінюються. Тест: supabase/tests/base_a0.test.sql → «ALL TESTS PASSED».
-- =====================================================================
begin;

do $base$
declare
  -- слово|частина мови: spor, lagan чи studeni не мають сплутатися з однаковим словом іншої частини мови
  c_words constant text[] := array[
    'trinaest|number', 'četrnaest|number', 'šesnaest|number', 'sedamnaest|number', 'osamnaest|number', 'devetnaest|number',
    'šezdeset|number', 'sedamdeset|number', 'osamdeset|number', 'devedeset|number',
    'siječanj|noun', 'veljača|noun', 'ožujak|noun', 'travanj|noun', 'svibanj|noun', 'lipanj|noun',
    'srpanj|noun', 'kolovoz|noun', 'rujan|noun', 'listopad|noun', 'studeni|noun', 'prosinac|noun',
    'prljav|adjective', 'spor|adjective', 'lagan|adjective'];
  v_bad text; v_new int; v_base int;
begin
  -- Кожне слово — рівно один опублікований рядок, і воно є в основному уроці A0
  select string_agg(w, ', ') into v_bad from unnest(c_words) w
   where (select count(*) from public.lexemes x where x.lemma || '|' || x.part_of_speech = w and x.status = 'PUBLISHED') <> 1;
  if v_bad is not null then raise exception 'Немає слова або їх кілька: %', v_bad; end if;
  select string_agg(w, ', ') into v_bad from unnest(c_words) w
   where not exists (
     select 1 from public.lexemes x
       join public.lesson_items i on i.item_type = 'lexeme' and i.item_id = x.id
       join public.lessons l on l.id = i.lesson_id and l.status = 'PUBLISHED'
       join public.units u on u.id = l.unit_id
       join public.modules m on m.id = u.module_id and m.level_code = 'A0' and m.track = 'core'
      where x.lemma || '|' || x.part_of_speech = w and x.status = 'PUBLISHED');
  if v_bad is not null then raise exception 'Слова немає в основних уроках A0: %', v_bad; end if;

  update public.lexemes set base_level = 'A0'
   where lemma || '|' || part_of_speech = any (c_words) and status = 'PUBLISHED' and base_level is distinct from 'A0';
  get diagnostics v_new = row_count;

  select count(*) into v_base from public.lexemes where base_level = 'A0' and status = 'PUBLISHED';
  if v_base <> 555 then raise exception 'У базі A0 % слів, а не 555', v_base; end if;
  raise notice 'Готово: 20270107_1_base_a0_groups.sql — додано слів: %, база A0: %', v_new, v_base;
end $base$;

commit;

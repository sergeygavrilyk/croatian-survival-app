-- =====================================================================
-- База A0: + 76 виразів, 10 слів-формул і 8 слів уроків 45 і 48 (lexemes.base_level = 'A0') · 2026-12-31
-- Після 20270107_1_base_a0_groups.sql. Ідемпотентно: повторний запуск нічого не змінює.
--
--   1. Вирази, які людина каже чи чує щотижня (kako si, izvolite, koliko to košta), і слова super, je li, zato…
--   2. «Що є в кімнаті?» (ormar, lampa) і «Побутова техніка й поломки» (hladnjak, struja, klima, perilica, pokvaren, popraviti).
-- Усі 94 вже є в основних уроках A0. Поле base_level було порожнє, тож старої версії немає; уроки, вправи
-- і прогрес людей не змінюються. Тест: supabase/tests/base_a0.test.sql → «ALL TESTS PASSED».
-- =====================================================================
begin;

do $base$
declare
  c_words constant text[] := array[
    'dobar dan', 'dobro jutro', 'dobra večer', 'laku noć', 'vidimo se', 'čujemo se', 'do sutra', 'dobro došli', 'kako si', 'kako ste', 'a ti', 'a vi',
    'hvala lijepa', 'nema na čemu', 'molim vas', 'izvolite', 'oprostite', 'žao mi je', 'nema problema', 'u redu', 'može', 'slobodno', 'dobar tek',
    'čestitam', 'sretan rođendan', 'sve najbolje', 'sretan put', 'ne razumijem', 'ne znam', 'što znači', 'kako se kaže', 'kako se piše', 'što je to',
    'možete li ponoviti', 'govorite li engleski', 'zovem se', 'kako se zoveš', 'kako se zovete', 'drago mi je', 'odakle si', 'odakle ste', 'ovo je',
    'čime se bavite', 'koliko imaš godina', 'koliko godina imate', 'boli me glava', 'hladno mi je', 'loše mi je', 'strah me je', 'koliko je sati',
    'u koliko sati', 'svaki dan', 'na vrijeme', 'radno vrijeme', 'koji je danas dan', 'koliko to košta', 'htio bih', 'htjela bih', 'ja bih',
    'još jedan', 'još nešto', 'to je sve', 'molim račun', 'za van', 'kako doći do', 'preko puta', 'u blizini', 'spavaća soba', 'dnevni boravak',
    'trebam pomoć', 'možete li mi pomoći', 'hitna pomoć', 'zovite hitnu', 'zovite policiju', 'upomoć', 'pazi', 'super', 'odlično', 'jasno',
    'nažalost', 'je li', 'zato', 'nekoliko', 'blizu', 'besplatno', 'prvo', 'ormar', 'lampa', 'hladnjak', 'struja', 'klima', 'perilica', 'pokvaren',
    'popraviti'];
  v_bad text; v_new int; v_base int;
begin
  -- Кожне слово — рівно один опублікований рядок, і воно є в основному уроці A0
  select string_agg(w, ', ') into v_bad from unnest(c_words) w
   where (select count(*) from public.lexemes x where x.lemma = w and x.status = 'PUBLISHED') <> 1;
  if v_bad is not null then raise exception 'Немає слова або їх кілька: %', v_bad; end if;
  select string_agg(w, ', ') into v_bad from unnest(c_words) w
   where not exists (
     select 1 from public.lexemes x
       join public.lesson_items i on i.item_type = 'lexeme' and i.item_id = x.id
       join public.lessons l on l.id = i.lesson_id and l.status = 'PUBLISHED'
       join public.units u on u.id = l.unit_id
       join public.modules m on m.id = u.module_id and m.level_code = 'A0' and m.track = 'core'
      where x.lemma = w and x.status = 'PUBLISHED');
  if v_bad is not null then raise exception 'Слова немає в основних уроках A0: %', v_bad; end if;

  update public.lexemes set base_level = 'A0' where lemma = any (c_words) and status = 'PUBLISHED' and base_level is distinct from 'A0';
  get diagnostics v_new = row_count;

  select count(*) into v_base from public.lexemes where base_level = 'A0' and status = 'PUBLISHED';
  if v_base <> 649 then raise exception 'У базі A0 % слів, а не 649', v_base; end if;
  raise notice 'Готово: 20270108_1_base_a0_expressions.sql — додано: %, база A0: %', v_new, v_base;
end $base$;

commit;

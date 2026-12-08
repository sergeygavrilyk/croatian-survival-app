-- =====================================================================
-- Запобіжник ARCH-03 у базі: рівні в базі — ті самі, що в lib/levels.ts (LEVEL_CODES).
-- Застосунок показує рівні за опублікованим контентом (levelsPresent()), а рівень, якого немає в LEVEL_CODES,
-- відкидає мовчки. Тест падає, якщо в базі з'явився рівень (у public.levels, у CHECK чи в опублікованому контенті),
-- якого немає в списку нижче. Список нижче звіряє з LEVEL_CODES тест lib/levels-source.test.ts.
-- Новий рівень: LEVEL_CODES у lib/levels.ts + рядок у public.levels і CHECK (міграцією) + список нижче.
-- БЕЗПЕЧНО для робочої бази: лише читання, одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create or replace function pg_temp.expected() returns text[] language sql immutable as $$
  select array['A0', 'A1', 'A2', 'B1', 'B2']  -- LEVEL_CODES (lib/levels.ts)
$$;

-- 1. Таблиця рівнів: рівно ці рівні й у цьому порядку
select pg_temp.ok(
  (select array_agg(code order by order_index, code) from public.levels) = pg_temp.expected(),
  'public.levels — рівні A0–B2 у порядку LEVEL_CODES (order_index)');

-- 2. Кожне CHECK-обмеження з рівнями перелічує рівно ці рівні (A0–C2 у тексті обмеження)
select pg_temp.ok(count(*) >= 13, 'знайдено CHECK-обмеження з рівнями (' || count(*) || ')')
from pg_constraint c join pg_namespace n on n.oid = c.connamespace
where n.nspname = 'public' and c.contype = 'c' and pg_get_constraintdef(c.oid) ~ '\m[A-C][0-2]\M';

select pg_temp.ok(
  coalesce(string_agg(t.conname, ', '), '') = '',
  'CHECK-обмеження перелічують рівно рівні LEVEL_CODES; інакше: ' || coalesce(string_agg(t.conname, ', '), ''))
from (
  select c.conrelid::regclass || '.' || c.conname as conname
  from pg_constraint c join pg_namespace n on n.oid = c.connamespace
  where n.nspname = 'public' and c.contype = 'c' and pg_get_constraintdef(c.oid) ~ '\m[A-C][0-2]\M'
    and (select array_agg(distinct m[1] order by m[1]) from regexp_matches(pg_get_constraintdef(c.oid), '\m([A-C][0-2])\M', 'g') m)
        is distinct from (select array_agg(e order by e) from unnest(pg_temp.expected()) e)
) t;

-- 3. Опублікований контент — лише рівнів зі списку (інакше застосунок його не покаже)
select pg_temp.ok(
  coalesce(string_agg(bad, ', '), '') = '',
  'опублікований контент — лише рівнів LEVEL_CODES; інакше: ' || coalesce(string_agg(bad, ', '), ''))
from (
  select 'modules=' || level_code as bad from public.modules where status = 'PUBLISHED' and level_code is not null and level_code <> all (pg_temp.expected())
  union select 'lessons=' || level_code from public.lessons where status = 'PUBLISHED' and level_code is not null and level_code <> all (pg_temp.expected())
  union select 'exercises=' || level from public.exercises where status = 'PUBLISHED' and level is not null and level <> all (pg_temp.expected())
  union select 'grammar_topics=' || cefr from public.grammar_topics where status = 'PUBLISHED' and cefr is not null and cefr <> all (pg_temp.expected())
  union select 'lexemes=' || cefr from public.lexemes where status = 'PUBLISHED' and cefr is not null and cefr <> all (pg_temp.expected())
  union select 'phrases=' || cefr from public.phrases where status = 'PUBLISHED' and cefr is not null and cefr <> all (pg_temp.expected())
  union select 'conversations=' || level from public.conversations where status = 'PUBLISHED' and level is not null and level <> all (pg_temp.expected())
  union select 'reading_texts=' || cefr from public.reading_texts where status = 'PUBLISHED' and cefr <> all (pg_temp.expected())
  union select 'assessments=' || cefr from public.assessments where status = 'PUBLISHED' and cefr is not null and cefr <> all (pg_temp.expected())
  union select 'assessment_items=' || cefr from public.assessment_items where status = 'PUBLISHED' and cefr <> all (pg_temp.expected())
  union select 'linguistic_errors=' || cefr from public.linguistic_errors where status = 'PUBLISHED' and cefr <> all (pg_temp.expected())
) b;

-- 4. Рівні з опублікованими модулями мають і опубліковані уроки («Сьогодні» бере рівні з модулів, уроки — з рівня)
select pg_temp.ok(
  coalesce(string_agg(m.level_code, ', '), '') = '',
  'кожен рівень з опублікованими модулями має опубліковані уроки; без уроків: ' || coalesce(string_agg(m.level_code, ', '), ''))
from (select distinct level_code from public.modules where status = 'PUBLISHED') m
where not exists (select 1 from public.lessons l where l.status = 'PUBLISHED' and l.level_code = m.level_code);

select 'ALL TESTS PASSED';
rollback;

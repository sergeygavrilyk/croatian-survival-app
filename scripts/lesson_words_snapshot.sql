-- Знімок слів уроків A0–A1 для перевірки підказок (scripts/hint_checks.py) · лише читання (select).
-- Запуск: python3 -B scripts/hint_checks.py --snapshot (локальна база scripts/dev/curdb.sh) або цей запит у робочій базі
-- (результат — один рядок JSON → scripts/lesson_words_snapshot.json).
-- seq — порядок уроку в курсі: рівень (A0, A1), модуль, юніт, урок; «попередні уроки» — з меншим seq.
select jsonb_pretty(jsonb_object_agg(id, jsonb_build_object('seq', seq, 'level', level_code, 'words', words)))
from (
  select le.id, le.level_code,
         row_number() over (order by le.level_code, m.order_index, u.order_index, le.order_index) as seq,
         (select coalesce(jsonb_agg(w order by li.order_index), '[]'::jsonb)
            from public.lesson_items li
            join public.lexemes x on x.id = li.item_id
            cross join lateral (
              select jsonb_build_object('lemma', x.lemma,
                       'forms', coalesce((select jsonb_agg(v.value #>> '{}') from jsonb_each(coalesce(x.forms, '{}'::jsonb)) v
                                          where jsonb_typeof(v.value) = 'string' and v.key not in ('gender', 'aspect', 'number')
                                            and length(v.value #>> '{}') >= 3), '[]'::jsonb)) as w) wx
           where li.lesson_id = le.id and li.item_type = 'lexeme') as words
  from public.lessons le
  join public.units u on u.id = le.unit_id
  join public.modules m on m.id = u.module_id
  where le.level_code in ('A0', 'A1') and le.status = 'PUBLISHED'
) s;

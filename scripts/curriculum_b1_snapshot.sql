-- Знімок слів уроків A0–A2 для генератора B1 (scripts/curriculum_b1_snapshot.json) · лише читання (select).
-- Виконати в робочій базі (у локальній переклади місцями — заглушки з сидів), результат — масив [лема, переклад, [форми]] —
-- зберегти у файл і записати знімок: python3 -B scripts/gen_curriculum_b1.py --snapshot <файл>. Оновлювати перед кожним пакетом модулів.
select jsonb_agg(jsonb_build_array(w.lemma, w.ua, w.forms) order by w.lemma)
from (
  select distinct on (lower(x.lemma), x.part_of_speech) x.lemma, x.ukrainian_translation as ua,
         coalesce((select jsonb_agg(v.value #>> '{}' order by v.key) from jsonb_each(coalesce(x.forms, '{}'::jsonb)) v
                    where jsonb_typeof(v.value) = 'string' and v.key not in ('gender', 'aspect', 'number')
                      and length(v.value #>> '{}') >= 3), '[]'::jsonb) as forms
    from public.lesson_items li
    join public.lessons l on l.id = li.lesson_id and l.status = 'PUBLISHED' and l.level_code in ('A0', 'A1', 'A2')
    join public.lexemes x on x.id = li.item_id
   where li.item_type = 'lexeme'
   order by lower(x.lemma), x.part_of_speech
) w;

#!/usr/bin/env python3
"""
Уроки з історією й картинами (M37), 8 уроків: A1 94, 97, 99 і A2 66–70.

  python3 -B scripts/gen_story_lessons_places.py              →  supabase/data_fixes/20270103_1_places_story_lessons.sql
  python3 -B scripts/gen_story_lessons_places.py --check      →  лише перевірка даних
  python3 -B scripts/gen_story_lessons_places.py --review F   →  звіт для носія у файл F

Дані — scripts/story_lessons_places_data.py; перевірки й SQL тексту та вправи — з gen_story_lessons_culture.py (той самий формат).
Фото — public/lesson-images/*.webp, до 120 КБ кожне.
"""
from __future__ import annotations

import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import gen_story_lessons_culture as G  # noqa: E402
import story_lessons_places_data as S  # noqa: E402
from full_lessons import q  # noqa: E402
from lexeme_checks import merged_in_main  # noqa: E402
from lexeme_lookup import LOOKUP_SQL  # noqa: E402

NAME = '20270103_1_places_story_lessons.sql'
OUT = G.EU.ROOT / 'supabase' / 'data_fixes' / NAME
G.S = S
S.SHARED = S.COMMON
G.TAG = 'places_story 20270103'
G.SOURCE = 'claude_story_lessons_places'
G.NOTE = G.TAG + ': уроки про міста, свята, винаходи й краї — з історією й картинами. Бета, потрібна перевірка носієм.'


def sql(data: list[dict]) -> str:
    ids = ', '.join(q(r['lesson_id']) for r in data)
    n_ex = sum(len(r['exercises']) for r in data)
    n_pic = sum(1 for r in data for i in r['stored'] if i['kind'] == 'picture')
    head = f"""-- =====================================================================
-- Уроки з історією й картинами: A1 94, 97, 99 і A2 66–70
-- Згенеровано: python3 -B scripts/gen_story_lessons_places.py (не редагуйте вручну).
--   * {len(data)} нових текстів: RD-A1-058…060, RD-A2-063…067; разом {n_pic} картин і фото.
--   * По 3 вправи про картину на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії — у content_versions. Прогрес не змінюється.
--   * Потрібна міграція 20261227180000_m37_story_lessons.sql. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;

{LOOKUP_SQL}"""
    check = f"""-- Самоперевірка: якщо щось не так — усе відкочується
do $$
begin
  if (select count(*) from public.reading_texts where lesson_id in ({ids}) and source = {q(G.SOURCE)} and status = 'PUBLISHED' and jsonb_array_length(images) >= 3) <> {len(data)} then
    raise exception 'Історії уроків не прив’язано';
  end if;
  if exists (select 1 from public.reading_texts t, jsonb_array_elements(t.images) x where t.lesson_id in ({ids}) and x ? 'exercise'
              and not exists (select 1 from public.lesson_items i join public.exercises e on e.id = i.item_id and e.status = 'PUBLISHED'
                               where i.lesson_id = t.lesson_id and i.item_id = (x ->> 'exercise')::uuid)) then
    raise exception 'Картина веде на вправу, якої немає в уроці';
  end if;
  if exists (select 1 from unnest(array[{ids}]::uuid[]) l where (select count(*) from public.lesson_items i join public.exercises e on e.id = i.item_id and e.status = 'PUBLISHED'
              where i.lesson_id = l and i.item_type = 'exercise' and i.required) <> 15) then
    raise exception 'В уроці має бути 15 обов’язкових вправ';
  end if;
  raise notice 'Готово: {NAME} — історій {len(data)}, вправ про картину {n_ex}';
end $$;

commit;
"""
    return '\n'.join([head, *(part for r in data for part in (G.text_sql(r), *(G.exercise_sql(r, slot) for slot in r['exercises']))), check])


def review() -> str:
    body = G.review().split('\n', 3)[3]
    return ('# Уроки з історією й картинами: A1 94, 97, 99 і A2 66–70 — для перегляду (2026-12-28)\n\n'
            'Згенеровано: `python3 -B scripts/gen_story_lessons_places.py --review <файл>`. Бета: після запуску пакета — одразу в застосунку. '
            'Позначте рядок і напишіть, як краще.\n' + body)


if __name__ == '__main__':
    data, errs = G.rows()
    lesson = {}
    for les in G.EU.SNAP['lessons']:
        lesson.setdefault((les['level'], les['module'], les['order']), {w.lower() for w, _ in les['words']})
    for r in data:
        print(r['code'], r['word_count'], 'слів, знайомих', f"{r['known_ratio']:.0%}", list(dict.fromkeys(r['unknown'])))
        own = next(w for w in lesson.values() if {e[5].lower() for e in r['exercises'].values()} <= w) if any({e[5].lower() for e in r['exercises'].values()} <= w for w in lesson.values()) else None
        if own is None:
            errs.append(f"{r['code']}: слова вправ — не з одного уроку")
        errs += [f"{r['code']}: відповідь «{e[3]}» — не слово вправи «{e[5]}»" for e in r['exercises'].values() if e[3] != e[5]]
    if errs:
        raise SystemExit('\n'.join(errs))
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(), encoding='utf-8')
    elif '--check' in sys.argv or merged_in_main(OUT):
        print('Дані правильні; файли не змінено.')
    else:
        OUT.write_text(sql(data), encoding='utf-8')
        print(OUT.relative_to(G.EU.ROOT), OUT.stat().st_size)

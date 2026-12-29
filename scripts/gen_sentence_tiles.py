#!/usr/bin/env python3
"""
«Складіть речення» в уроках A0–A2: плитки без великої літери й крапки + інші правильні порядки слів.

  python3 -B scripts/gen_sentence_tiles.py [--report <файл.md>]  →  supabase/data_fixes/20270105_1_sentence_tiles.sql

Порядки й правила — scripts/sentence_tiles_data.py; речення — знімок scripts/sentence_tiles_snapshot.json (робоча база, лише читання).
Змерджений SQL не перезаписується. Нові уроки беруть sentence_task() одразу в генераторі уроку.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from lexeme_checks import merged_in_main  # noqa: E402
from sentence_tiles_data import ORDERS, check_orders, sentence_task  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
NAME = '20270105_1_sentence_tiles.sql'
OUT = ROOT / 'supabase' / 'data_fixes' / NAME
SNAP = ROOT / 'scripts' / 'sentence_tiles_snapshot.json'

# У перекладі бракувало слова, яке є на плитці: (відповідь, старий переклад, новий)
HINTS = [
    ('Gdje se nalazimo sutra?', 'Складіть: «Де зустрічаємося?»', 'Складіть: «Де зустрічаємося завтра?»'),
    ('Ne slažem se s tobom.', 'Складіть: «Я не погоджуюся.»', 'Складіть: «Я не погоджуюся з тобою.»'),
    ('Ovdje je zabranjeno kupanje.', 'Складіть: «Купатися заборонено.»', 'Складіть: «Тут заборонено купатися.»'),
    ('Uzimajte lijek natašte.', 'Складіть: «Приймайте натщесерце.»', 'Складіть: «Приймайте ліки натщесерце.»'),
]


def q(s: str) -> str:
    return "'" + s.replace("'", "''") + "'"


def build(rows: list[dict]) -> str:
    answers = list(dict.fromkeys(r['answer'] for r in rows))
    data = json.dumps([{'a': a, 't': sentence_task(a)} for a in answers], ensure_ascii=False).replace('}}, {"a"', '}},\n{"a"')
    hints = json.dumps([{'a': a, 'old': o, 'new': n} for a, o, n in HINTS], ensure_ascii=False).replace('}, {', '},\n{')
    n_orders = sum(1 for r in rows if r['answer'] in ORDERS)
    return f"""-- =====================================================================
-- «Складіть речення», A0–A2: плитки без підказок та інші правильні порядки слів
-- Згенеровано: python3 -B scripts/gen_sentence_tiles.py (не редагуйте вручну).
--   * {len(rows)} опублікованих вправ отримують task = {{tiles, orders}} (M39); {n_orders} з них — з іншими порядками.
--   * У {len(HINTS)} перекладах додано пропущене слово. Відповіді й options не змінюються.
--   * Стара версія — у content_versions, запис — у content_reviews. Повторний запуск нічого не змінює.
-- Потрібна міграція 20261229200000_m39_sentence_task.sql.
-- Очікуване повідомлення: «Готово: {NAME} — змінено вправ: {len(rows)}».
-- =====================================================================

do $$
declare
  v_data constant jsonb := {q(data)}::jsonb;
  v_hints constant jsonb := {q(hints)}::jsonb;
  v_n int;
  v_bad text;
begin
  with diff as (
    select e.id, e.status, to_jsonb(e) as was, d.t as task, coalesce(h.new, e.question_text) as question
      from public.exercises e
      join jsonb_to_recordset(v_data) as d(a text, t jsonb) on d.a = e.correct_answer
      left join jsonb_to_recordset(v_hints) as h(a text, old text, new text) on h.a = e.correct_answer and h.old = e.question_text
     where e.exercise_type = 'sentence_builder' and e.status = 'PUBLISHED'
       and (e.task is distinct from d.t or h.new is not null)
  ), saved as (
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'exercise', id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'exercise' and v.entity_id = diff.id), 0) + 1,
           was, 'sentence_tiles: плитки без підказок, інші порядки слів — стара версія' from diff
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'exercise', id, status, status, 'auto_passed', 'ai', '[]'::jsonb, 'Інші порядки слів у «Складіть» (sentence_tiles). Бета, потрібна перевірка носієм.' from diff
  )
  update public.exercises e set task = diff.task, question_text = diff.question from diff where e.id = diff.id;
  get diagnostics v_n = row_count;

  select string_agg(correct_answer, ' | ') into v_bad from public.exercises
   where exercise_type = 'sentence_builder' and status = 'PUBLISHED' and task is null;
  if v_bad is not null then raise exception '«Складіть» без плиток: % — звірте базу', v_bad; end if;
  raise notice 'Готово: {NAME} — змінено вправ: %', v_n;
end $$;
"""


def report(rows: list[dict]) -> str:
    seen: dict[str, dict] = {}
    for r in rows:
        seen.setdefault(r['answer'], r)
    with_orders = [r for r in seen.values() if r['answer'] in ORDERS]
    single = [r for r in seen.values() if r['answer'] not in ORDERS]
    ua = lambda s: s.removeprefix('Складіть: ').strip('«»')
    lines = ['# «Складіть речення» в уроках A0–A2: інші порядки слів — для носія', '',
             '> Згенеровано `scripts/gen_sentence_tiles.py`. Порядки записав Claude — **потрібна перевірка носієм**.', '',
             f'Речень: {len(seen)}; з іншими порядками — {len(with_orders)} (разом {sum(len(ORDERS[r["answer"]]) for r in with_orders)}), лише один порядок — {len(single)}.', '',
             '## Що глянути', '',
             '1. Чи кожен «інший порядок» природний і має те саме значення.',
             '2. Де записано лише один порядок — чи немає ще одного звичного (тоді учневі зарахують помилку несправедливо).',
             '3. Свідомо не записано порядки з наголосом (*Na posao idem.*, *Šapu liže mačka.*) — чи погоджуєтеся.', '']
    for level in ('A0', 'A1', 'A2'):
        lines += [f'## {level}', '', '| Речення | Переклад | Інші порядки |', '|---|---|---|']
        lines += [f"| {r['answer']} | {ua(r['question'])} | {' · '.join(ORDERS[r['answer']])} |" for r in with_orders if r['level'] == level]
        lines += ['', f"**Лише один порядок ({level}):** " + ' · '.join(f"*{r['answer']}*" for r in single if r['level'] == level), '']
    return '\n'.join(lines).rstrip() + '\n'


def main() -> None:
    rows = json.loads(SNAP.read_text(encoding='utf-8'))
    answers = {r['answer'] for r in rows}
    problems = check_orders() + [f'немає такого речення: «{a}»' for a in ORDERS if a not in answers]
    if problems:
        sys.exit('\n'.join(problems))
    if merged_in_main(OUT):
        print(f'{NAME} уже в main — не перезаписую')
    else:
        OUT.write_text(build(rows), encoding='utf-8')
        print(f'{NAME}: {OUT.stat().st_size // 1024} КБ, вправ {len(rows)}')
    if '--report' in sys.argv:
        Path(sys.argv[sys.argv.index('--report') + 1]).write_text(report(rows), encoding='utf-8')


if __name__ == '__main__':
    main()

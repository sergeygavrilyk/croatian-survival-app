#!/usr/bin/env python3
"""
Письмо й переказ, A0–A2: точніші ключі пунктів — протилежна за змістом відповідь більше не проходить.

  python3 -B scripts/gen_writing_keys.py [--check] [--report <файл.md>]  →  supabase/data_fixes/20270109_1_writing_keys.sql

Ключі й приклади відповідей — scripts/writing_keys_data.py; завдання «до» — знімок scripts/writing_keys_snapshot.json (робоча база, лише читання).
Відповіді перевіряє scripts/dev/check_writing_keys.mts кодом застосунку. Змерджений SQL не перезаписується.
"""
from __future__ import annotations

import copy
import json
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from lexeme_checks import merged_in_main  # noqa: E402
from writing_keys_data import FIXES  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
NAME = '20270109_1_writing_keys.sql'
OUT = ROOT / 'supabase' / 'data_fixes' / NAME
SNAP = ROOT / 'scripts' / 'writing_keys_snapshot.json'


def q(s: str) -> str:
    return "'" + s.replace("'", "''") + "'"


def fixed_rows() -> list[dict]:
    rows = {r['id']: r for r in json.loads(SNAP.read_text(encoding='utf-8'))}
    out, problems = [], [f'немає у знімку: {i}' for i in FIXES if i not in rows]
    for ex_id, points in FIXES.items():
        if ex_id not in rows:
            continue
        row = rows[ex_id]
        task = copy.deepcopy(row['task'])
        by_ua = {p['ua']: p for p in task['points']}
        for ua, (keys, good, bad) in points.items():
            if ua not in by_ua:
                problems.append(f'{ex_id}: немає пункту «{ua}»')
                continue
            if len(good) < 3 or not bad:
                problems.append(f'{ex_id} «{ua}»: треба щонайменше 3 добрі відповіді й 1 погану')
            by_ua[ua]['keys'] = keys
        out.append({**row, 'new': task, 'cases': [{'ua': ua, 'good': g, 'bad': b} for ua, (_, g, b) in points.items()]})
    if problems:
        sys.exit('\n'.join(problems))
    return out


def check(rows: list[dict]) -> None:
    res = subprocess.run(['node', '--experimental-strip-types', '--no-warnings', str(ROOT / 'scripts/dev/check_writing_keys.mts')],
                         input=json.dumps(rows, ensure_ascii=False), text=True, capture_output=True, cwd=ROOT)
    print((res.stdout + res.stderr).strip())
    if res.returncode:
        sys.exit(1)


def build(rows: list[dict]) -> str:
    data = json.dumps([{'id': r['id'], 'was': r['task'], 't': r['new']} for r in rows], ensure_ascii=False).replace('}}, {"id"', '}},\n{"id"')
    points = sum(len(p) for p in FIXES.values())
    return f"""-- =====================================================================
-- Письмо й переказ, A0–A2: точніші ключі пунктів
-- Згенеровано: python3 -B scripts/gen_writing_keys.py (не редагуйте вручну).
--   * {len(rows)} вправ, {points} пунктів: «X не працює», «не можна X» тепер вимагають заперечення, а не лише слова X.
--   * Тексти завдань, зразки й підказки не змінюються.
--   * Стара версія — у content_versions, запис — у content_reviews. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — змінено вправ: {len(rows)}».
-- =====================================================================

do $$
declare
  v_data constant jsonb := {q(data)}::jsonb;
  v_n int;
  v_bad text;
begin
  -- Завдання хтось змінив після знімка — не затираємо
  select string_agg(d.id::text, ', ') into v_bad
    from jsonb_to_recordset(v_data) as d(id uuid, was jsonb, t jsonb)
    left join public.exercises e on e.id = d.id
   where e.id is null or (e.task is distinct from d.was and e.task is distinct from d.t);
  if v_bad is not null then raise exception 'Письмо: завдання не такі, як у знімку: % — звірте базу', v_bad; end if;

  with diff as (
    select e.id, e.status, to_jsonb(e) as was, d.t as task
      from public.exercises e
      join jsonb_to_recordset(v_data) as d(id uuid, t jsonb) on d.id = e.id
     where e.task is distinct from d.t
  ), saved as (
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'exercise', id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'exercise' and v.entity_id = diff.id), 0) + 1,
           was, 'writing_keys: точніші ключі пунктів — стара версія' from diff
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'exercise', id, status, status, 'auto_passed', 'ai', '[]'::jsonb, 'Точніші ключі пунктів у письмі й переказі (writing_keys).' from diff
  )
  update public.exercises e set task = diff.task from diff where e.id = diff.id;
  get diagnostics v_n = row_count;
  raise notice 'Готово: {NAME} — змінено вправ: %', v_n;
end $$;
"""


def report(rows: list[dict]) -> str:
    lines = ['# Письмо й переказ: нові ключі — для носія', '', '> Згенеровано `scripts/gen_writing_keys.py`. Відповіді записав Claude — **потрібна перевірка носієм** хорватських рядків.', '',
             f'Вправ: {len(rows)}. Стара перевірка шукала лише головне слово, тому «Bojler radi» проходило як «бойлер не працює».', '', '## Що глянути', '',
             '1. Чи природні хорватські відповіді в колонці «Зараховуємо».', '2. Чи немає ще одного звичного способу сказати те саме — його теж треба додати.', '',
             '| Урок | Пункт | Зараховуємо | Не зараховуємо |', '|---|---|---|---|']
    for r in rows:
        for c in r['cases']:
            lines.append(f"| {r['lesson']} | {c['ua']} | {' · '.join(c['good'])} | {' · '.join(c['bad'])} |")
    return '\n'.join(lines) + '\n'


def main() -> None:
    rows = fixed_rows()
    check(rows)
    if '--report' in sys.argv:
        Path(sys.argv[sys.argv.index('--report') + 1]).write_text(report(rows), encoding='utf-8')
    if '--check' in sys.argv:
        return
    if merged_in_main(OUT):
        print(f'{NAME} уже в main — не перезаписую')
        return
    OUT.write_text(build(rows), encoding='utf-8')
    print(f'{NAME}: {OUT.stat().st_size // 1024} КБ, вправ {len(rows)}')


if __name__ == '__main__':
    main()

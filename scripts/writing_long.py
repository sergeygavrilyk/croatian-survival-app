#!/usr/bin/env python3
"""
Довгий текст B1 (100–150 слів, lib/writing.ts → LongText): перевірка завдання й рядок вправи для генератора уроків.

  python3 -B scripts/writing_long.py --selftest   →  самоперевірка (CI)

Завдання — як «Напишіть повідомлення» (write_message) плюс "long" у exercises.task. Один на модуль, в останньому уроці,
необов'язковий (required = false). Формат даних — scripts/writing_long_sample.json (той самий зразок перевіряє lib/writing.test.ts):
  {situation, points: [[ua, keys], …], hints, models, checklist?}
"""
from __future__ import annotations

import copy
import json
import re
import sys
import uuid
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from gen_writing import CYR, NS, point_done  # noqa: E402

MIN_WORDS, MAX_WORDS = 100, 150
POINTS = (4, 5)
MAX_CHARS = 1500  # MAX_LONG_ANSWER у lib/writing.ts, writing_attempts.text у базі
SAMPLE = Path(__file__).parent / 'writing_long_sample.json'


def count_words(text: str) -> int:
    """Як countWords у lib/writing.ts."""
    return sum(bool(re.search(r'[^\W_]', w)) for w in text.split())


def check_long(spec: dict) -> list[str]:
    e = []
    if not CYR.search(spec.get('situation', '')):
        e.append('ситуація має бути українською')
    points, models = spec.get('points', []), spec.get('models', [])
    if not POINTS[0] <= len(points) <= POINTS[1]:
        e.append(f'пунктів плану {len(points)} (має бути {POINTS[0]}–{POINTS[1]})')
    if any(not ua or not keys or any(not k for k in keys) for ua, keys in points):
        e.append('порожній пункт або ключ')
    if not models:
        e.append('немає зразка')
    for m in models:
        n = count_words(m)
        if not MIN_WORDS <= n <= MAX_WORDS:
            e.append(f'у зразку {n} слів (має бути {MIN_WORDS}–{MAX_WORDS})')
        if len(m) > MAX_CHARS:
            e.append(f'зразок довший за {MAX_CHARS} знаків')
        if CYR.search(m):
            e.append('кирилиця в зразку')
        e += [f'зразок не виконує пункт «{ua}»' for ua, keys in points if not point_done(m, keys, 'hr')]
    if any(CYR.search(h) for h in spec.get('hints', [])):
        e.append('кирилиця в підказці')
    if 'checklist' in spec and not spec['checklist']:
        e.append('порожній чек-лист (немає свого — не додавайте поле)')
    return e


def long_row(lesson: str, level: str, spec: dict) -> dict:
    """Рядок вправи у форматі gen_writing.rows(); у lesson_items — required = false."""
    size = {'min_words': MIN_WORDS, 'max_words': MAX_WORDS}
    if spec.get('checklist'):
        size['checklist'] = spec['checklist']
    task = {'situation_ua': spec['situation'], 'points': [{'ua': ua, 'keys': keys} for ua, keys in spec['points']],
            'hints': spec.get('hints', []), 'models': spec['models'], 'long': size}
    return {'id': str(uuid.uuid5(NS, f'{lesson}/write_long')), 'lesson': lesson, 'type': 'write_message', 'level': level,
            'skill': 'writing', 'question': spec['situation'], 'answer': spec['models'][0][:500], 'task': task}


def load_sample() -> dict:
    return json.loads(SAMPLE.read_text(encoding='utf-8'))


def selftest() -> int:
    good = load_sample()
    cases = {
        'зразок': ({}, None),
        'три пункти': ({'points': good['points'][:3]}, 'пунктів плану 3'),
        'короткий зразок': ({'models': [good['models'][0][:300]]}, 'слів (має бути'),
        'пункт не виконано': ({'points': [*good['points'][:4], ['x', [['zzz']]]]}, 'не виконує пункт «x»'),
        'кирилиця': ({'models': [good['models'][0] + ' так']}, 'кирилиця в зразку'),
        'ситуація хорватською': ({'situation': 'Napiši pismo.'}, 'українською'),
        'порожній чек-лист': ({'checklist': []}, 'порожній чек-лист'),
    }
    bad = 0
    for name, (change, needle) in cases.items():
        errs = check_long({**copy.deepcopy(good), **change})
        if (errs if needle is None else not any(needle in x for x in errs)):
            bad += 1
            print(f'FAIL {name}: {errs}', file=sys.stderr)
    row = long_row('00000000-0000-0000-0000-000000000001', 'B1', good)
    if row['task']['long'] != {'min_words': 100, 'max_words': 150} or row['type'] != 'write_message':
        bad += 1
        print(f'FAIL рядок вправи: {row}', file=sys.stderr)
    print(f'writing_long: {len(cases) + 1 - bad} з {len(cases) + 1} перевірок пройдено')
    return 1 if bad else 0


if __name__ == '__main__':
    if '--selftest' not in sys.argv:
        sys.exit(__doc__)
    sys.exit(selftest())

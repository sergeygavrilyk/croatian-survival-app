#!/usr/bin/env python3
"""
Знайомі слова в текстах для читання після пакета «Слова бази A0 — в уроки A0» · 2026-12-31 (файл 20270109_2).

  python3 -B scripts/gen_reading_known_base_a0.py          →  supabase/data_fixes/20270109_2_base_words_reading_known.sql
  python3 -B scripts/gen_reading_known_base_a0.py --stats  →  тексти, що змінюються: було → стало

63 слова пакета (base_words_a0_data.WORDS) тепер з уроків A0, тож знайомі в текстах усіх рівнів і мають позначку «з уроків».
Чи було слово незнайомим раніше — як рахував генератор самого тексту: gen_reading*.py (через gen_reading_known_a1_to20.tokens) —
разом із базовими дієсловами; пізніші тексти (LATER) — за переліком незнайомих слів, який друкує їхній генератор з --check.
Знімок робочої бази (частка й кількість слів) — scripts/reading_known_base_a0_snapshot.json.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
_argv, sys.argv = sys.argv, [sys.argv[0]]
import base_words_a0_data as D  # noqa: E402
import gen_reading_known_a1_to20 as K  # noqa: E402
from lexeme_checks import merged_in_main  # noqa: E402
from lexeme_lookup import lemma_of, write_sql  # noqa: E402
sys.argv = _argv

NAME = '20270109_2_base_words_reading_known.sql'
OUT = HERE.parent / 'supabase' / 'data_fixes' / NAME
SNAP = json.loads((HERE / 'reading_known_base_a0_snapshot.json').read_text(encoding='utf-8'))
NOTE = 'base_words_reading_known 2026-12-31: знайомі слова перераховано після слів бази в уроках A0. Тексти й питання не змінено.'
WORDS = {lemma_of(w).lower() for ws in D.WORDS.values() for w in ws}

# Тексти, яких немає в gen_reading*.py: слова пакета, які їхній генератор вважав незнайомими (кожне входження)
LATER = {
    'RD-A1-057': ['mnogi'], 'RD-A1-060': ['mnogi'], 'RD-A1-061': ['tu'], 'RD-A1-062': ['pojesti', 'pojesti', 'kazati'],
    'RD-A1-063': ['kazati', 'pojesti'], 'RD-A2-057': ['dio'], 'RD-A2-059': ['mnogi', 'kad'], 'RD-A2-061': ['mnogi', 'mnogo'], 'RD-A2-063': ['kazati'],
}


def fresh() -> dict[str, list[str]]:
    """Код тексту → слова пакета, які досі рахувалися незнайомими."""
    texts = {t['code']: t for t in K.R.ALL_TEXTS if t['code'] not in K.O.NEW} | {t['code']: t for t in K.N.TEXTS} | K.O.NEW
    out = {code: [w.lower() for w, known in K.tokens(code, t) if not known and w.lower() in WORDS and w.lower() not in K.ADDED] for code, t in texts.items()}
    if set(out) & set(LATER):
        raise SystemExit(f'LATER і gen_reading*.py — ті самі тексти: {sorted(set(out) & set(LATER))}')
    return {code: ws for code, ws in sorted((out | LATER).items()) if ws}


def changes() -> list[dict]:
    out = []
    for code, ws in fresh().items():
        was, n = SNAP['texts'][code]
        out.append(dict(code=code, was=was, now=round((round(was * n) + len(ws)) / n, 3)))
        if out[-1]['now'] > 1:
            raise SystemExit(f'{code}: частка понад 100 % — звірте дані')
    return out


def sql(ratios: list[dict]) -> str:
    lemmas = sorted(w for w in WORDS if w in SNAP['lemmas'])
    body = K.sql(ratios, lemmas)
    do = body[body.index('do $$'):]
    for a, b in ((K.NOTE, NOTE), (K.NAME, NAME), ("and l.level_code = 'A1'", "and l.level_code = 'A0'"),
                 ('Немає в уроках A1: % — спершу 20261222_vocab_a1_to20_*.sql', 'Немає в уроках A0: % — спершу 20270109_1_base_words_a0.sql')):
        if a not in do:
            raise SystemExit(f'у зразку SQL немає «{a}»')
        do = do.replace(a, b)
    return f"""-- =====================================================================
-- Тексти для читання: знайомі слова після слів бази в уроках A0 · 2026-12-31
-- Згенеровано: python3 -B scripts/gen_reading_known_base_a0.py (не редагуйте вручну).
--   * {len(ratios)} текстів — нова частка знайомих слів; {len(lemmas)} слів у словничках — позначка «з уроків» (можна зберегти в тренажер).
--   * Тексти, переклади й питання не змінюються. Стара версія — у content_versions. Повторний запуск нічого не змінює.
-- Запускати ПІСЛЯ 20270109_1_base_words_a0.sql (порядок — за назвою).
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

{do}"""


if __name__ == '__main__':
    ratios = changes()
    if '--stats' in sys.argv:
        for r in ratios:
            print(f"{r['code']}  {r['was']:.1%} → {r['now']:.1%}  {fresh()[r['code']]}")
        print(f'{len(ratios)} текстів')
    elif merged_in_main(OUT):
        print('Дані правильні; файл уже в main — не змінено.')
    elif write_sql(OUT, sql(ratios)):
        print(OUT.name, OUT.stat().st_size, f'текстів {len(ratios)}')

#!/usr/bin/env python3
"""
Знайомі слова в текстах для читання після пакетів «A1 — слова до 20» · 2026-12-22.

  python3 -B scripts/gen_reading_known_a1_to20.py          →  supabase/data_fixes/20261222_vocab_reading_known.sql
  python3 -B scripts/gen_reading_known_a1_to20.py --stats  →  тексти, що змінюються: було → стало

Нові слова уроків A1 — з scripts/vocab_a1_to20_*_data.py. Слово тексту, лема якого серед них, тепер знайоме (A1, A2)
і має позначку «з уроків» (його можна зберегти в тренажер). У текстах A0 частка не змінюється: там знайомі лише слова A0.
Решта — як рахують gen_reading.py (A0, A1), gen_reading_a2_old_fix.py (A2 001–020) і gen_reading_a2_v2.py (A2 021–056).
Їхній --known-sync тут не підходить: він повернув би старі словнички текстів A2, які вже переписано.
Знімок робочої бази (частка кожного тексту до пакета) — scripts/reading_known_a1_to20_snapshot.json; «було» звіряється з ним.
"""
from __future__ import annotations

import importlib
import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
_argv, sys.argv = sys.argv, [sys.argv[0]]
import gen_reading as R  # noqa: E402
import gen_reading_a2_old_fix as O  # noqa: E402
import gen_reading_a2_v2 as N  # noqa: E402
from full_lessons import q, qj  # noqa: E402
from lexeme_checks import merged_in_main  # noqa: E402
sys.argv = _argv

NAME = '20261222_vocab_reading_known.sql'
OUT = HERE.parent / 'supabase' / 'data_fixes' / NAME
SNAP = json.loads((HERE / 'reading_known_a1_to20_snapshot.json').read_text(encoding='utf-8'))
RATIO = SNAP['known_ratio']  # код → частка в робочій базі до пакета
NOTE = 'vocab_reading_known 2026-12-22: знайомі слова перераховано після «A1 — слова до 20». Тексти й питання не змінено.'
# слово, яке вчать лише у виразі: лема тексту → вираз уроку
IN_PHRASE = {'primjer': 'na primjer'}

ADDED: set[str] = set()
for _p in ('m01_m03', 'm04_m07', 'm08_m10', 'm11_m13'):
    _d = importlib.import_module(f'vocab_a1_to20_{_p}_data')
    ADDED |= {v[0].lower() for vs in _d.NEW.values() for v in vs} | {w.lower() for ws in _d.EXISTING.values() for w in ws}

# «було» рахуємо за знімком уроків до пакетів: нові слова — без рівня (або як у старому знімку)
for _w in ADDED:
    if _w in SNAP['lexicon_before']:
        R.LEX[_w] = SNAP['lexicon_before'][_w]
    else:
        R.LEX.pop(_w, None)


def tokens(code: str, t: dict) -> list[tuple[str, bool]]:
    """Слова тексту: (лема, чи було знайоме)."""
    out = []
    for tok in R.words(t['hr']):
        if code in O.NEW or code in O.OLD:
            module = O.MODULE[code]
            if code in O.NEW:
                r = N.resolve(dict(t, module=module), tok)
                lemma, base = r['lemma'], (r['lemma'] in N.L.NAMES or N.name_info(tok) is not None and N.name_info(tok)[0] == r['lemma']
                                           or r['lemma'].lower() in R.X.KNOWN or r['lemma'].lower() in N.L.KNOWN)
            else:
                lemma, _ua, was = R.resolve(code, tok)
                key = lemma.lower()
                base = was and not (key in R.LEX and R.LEX[key][2] and key not in R.X.KNOWN)
            known = O.lesson_known(lemma.lower(), module)[1]
            out.append((lemma, base if known is None else known))
        elif code.startswith('RD-A2'):
            r = N.resolve(t, tok)
            out.append((r['lemma'], r['known']))
        else:
            lemma, _ua, was = R.resolve(code, tok)
            out.append((lemma, was))
    return out


def changes() -> tuple[list[dict], list[str]]:
    texts = {t['code']: t for t in R.ALL_TEXTS if t['code'] not in O.NEW} | {t['code']: t for t in N.TEXTS} | O.NEW
    ratios, lemmas = [], set()
    for code, t in sorted(texts.items()):
        toks = tokens(code, t)
        was = round(sum(k for _, k in toks) / len(toks), 3)
        if abs(was - RATIO[code]) > 0.0005:
            raise SystemExit(f'{code}: частка {was}, у робочій базі {RATIO[code]} — звірте дані')
        hit = {w.lower() for w, _ in toks if w.lower() in ADDED}
        lemmas |= hit
        if code.startswith('RD-A0'):
            continue
        now = round(sum(k or w.lower() in ADDED or IN_PHRASE.get(w.lower()) in ADDED for w, k in toks) / len(toks), 3)
        if now != was:
            ratios.append(dict(code=code, was=RATIO[code], now=now))
    return ratios, sorted(lemmas)


def sql(ratios: list[dict], lemmas: list[str]) -> str:
    return f"""-- =====================================================================
-- Тексти для читання: знайомі слова після «A1 — слова до 20» · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_reading_known_a1_to20.py (не редагуйте вручну).
--   * {len(ratios)} текстів A1 / A2 — нова частка знайомих слів; {len(lemmas)} слів у словничках — позначка «з уроків».
--   * Тексти, переклади й питання не змінюються. Стара версія — у content_versions. Повторний запуск нічого не змінює.
-- Запускати ПІСЛЯ 20261222_vocab_a1_to20_*.sql (порядок — за назвою).
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

do $$
declare
  v_lemmas constant text[] := array[{', '.join(q(w) for w in lemmas)}];
  v_ratios constant jsonb := {qj(ratios)};
  v_missing text;
  v_n int;
begin
  select string_agg(w, ', ') into v_missing from unnest(v_lemmas) w
   where not exists (select 1 from public.lexemes x join public.lesson_items li on li.item_type = 'lexeme' and li.item_id = x.id
                       join public.lessons l on l.id = li.lesson_id and l.status = 'PUBLISHED' and l.level_code = 'A1'
                      where lower(x.lemma) = w and x.status = 'PUBLISHED');
  if v_missing is not null then raise exception 'Немає в уроках A1: % — спершу 20261222_vocab_a1_to20_*.sql', v_missing; end if;
  if exists (select 1 from jsonb_to_recordset(v_ratios) as g(code text, was numeric, now numeric)
              left join public.reading_texts r on r.code = g.code
             where r.known_ratio is null or r.known_ratio not in (g.was, g.now)) then
    raise exception 'Частка знайомих слів у базі не та, що очікувалась, — звірте базу';
  end if;

  with next as (
    select r.id, coalesce(g.now, r.known_ratio) as known_ratio,
           (select jsonb_agg(case when lower(e ->> 'lemma') = any (v_lemmas) then e || '{{"lesson": true}}'::jsonb else e end order by i)
              from jsonb_array_elements(r.glossary) with ordinality as x(e, i)) as glossary
      from public.reading_texts r left join jsonb_to_recordset(v_ratios) as g(code text, was numeric, now numeric) on g.code = r.code
     where r.status = 'PUBLISHED'
  ), diff as (
    select n.*, to_jsonb(r) as was, r.status, r.version from next n join public.reading_texts r on r.id = n.id
     where r.glossary is distinct from n.glossary or r.known_ratio is distinct from n.known_ratio
  ), saved as (
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'reading_text', d.id, greatest(d.version, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'reading_text' and v.entity_id = d.id), 0) + 1),
           jsonb_build_object('code', d.was -> 'code', 'glossary', d.was -> 'glossary', 'known_ratio', d.was -> 'known_ratio'), {q(NOTE)}
      from diff d
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'reading_text', d.id, d.status, d.status, 'auto_passed', 'script', '[]'::jsonb, {q(NOTE)} from diff d
  )
  update public.reading_texts r set glossary = d.glossary, known_ratio = d.known_ratio, version = r.version + 1
    from diff d where d.id = r.id;
  get diagnostics v_n = row_count;

  if exists (select 1 from public.reading_texts r, jsonb_array_elements(r.glossary) e
              where r.status = 'PUBLISHED' and lower(e ->> 'lemma') = any (v_lemmas) and e -> 'lesson' is distinct from 'true'::jsonb)
     or exists (select 1 from jsonb_to_recordset(v_ratios) as g(code text, now numeric) join public.reading_texts r on r.code = g.code where r.known_ratio <> g.now) then
    raise exception 'Словнички чи частки оновлено не всюди';
  end if;
  raise notice 'Готово: {NAME} — змінено текстів: %', v_n;
end $$;
"""


if __name__ == '__main__':
    ratios, lemmas = changes()
    if '--stats' in sys.argv:
        for r in ratios:
            print(f"{r['code']}  {r['was']:.1%} → {r['now']:.1%}")
        print(f'{len(ratios)} текстів; слова: {", ".join(lemmas)}')
    elif merged_in_main(OUT):
        print('Дані правильні; файл уже в main — не змінено.')
    else:
        OUT.write_text(sql(ratios, lemmas), encoding='utf-8')
        print(OUT.name, OUT.stat().st_size, f'текстів {len(ratios)}, слів {len(lemmas)}')

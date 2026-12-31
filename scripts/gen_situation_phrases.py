#!/usr/bin/env python3
"""
Фрази шести малих ситуацій: банк, ветеринар, СТО, IT-робота, кордон, подорожі.

  python3 -B scripts/gen_situation_phrases.py           →  supabase/data_fixes/<DATE>_1_situation_phrases.sql
  python3 -B scripts/gen_situation_phrases.py --check   →  лише перевірки

Дані — scripts/situation_phrases_data.py. Лише нові рядки phrases; id сталі, повторний запуск нічого не змінює.
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import situation_phrases_data as D  # noqa: E402
from full_lessons import q, qj, uid  # noqa: E402
from lexeme_checks import check_labels, merged_in_main, normalize  # noqa: E402
from phrase_purpose_data import PURPOSES  # noqa: E402

NAME = f'{D.DATE}_1_situation_phrases.sql'
OUT = HERE.parent / 'supabase' / 'data_fixes' / NAME
SOURCE = 'claude_situation_phrases'
NOTE = 'situation_phrases: фрази для шести малих ситуацій. Бета, потрібна перевірка носієм.'
CYR = re.compile(r'[Ѐ-ӿ]')
SERB = re.compile(r'\b(hiljada|tačno|uopšte|ko|šta|gde|lep|da li|treba da|hleb|nedelja|sedmica)\b', re.I)
SITUATIONS = set(re.findall(r"code: '([a-z_]+)'", (HERE.parent / 'lib' / 'situations.ts').read_text(encoding='utf-8')))


def phrases() -> list[dict]:
    return [dict(id=uid('situation_phrases:phrase', hr), text_hr=hr, normalized=normalize(hr), ua=ua, cefr=lv, situation=sit, purpose=purpose,
                 phrase_type='question' if hr.endswith('?') else 'phrase')
            for sit, groups in D.DATA.items() for purpose, rows in groups.items() for hr, ua, lv in rows]


def validate(rows: list[dict]) -> list[str]:
    err = [f'повторюється: {n}' for n, k in Counter(r['normalized'] for r in rows).items() if k > 1]
    for r in rows:
        hr, ua = r['text_hr'], r['ua']
        if CYR.search(hr) or SERB.search(hr) or hr[-1] not in '.?':
            err.append(f'хорватська: {hr}')
        if not CYR.search(ua) or re.search('[ыэъё]', ua.lower()) or hr[-1] != ua[-1]:
            err.append(f'переклад: {hr} — {ua}')
        if r['situation'] not in SITUATIONS or r['purpose'] not in PURPOSES or r['cefr'] not in ('A0', 'A1', 'A2'):
            err.append(f"ситуація, група чи рівень: {hr}")
        err += [f'{hr}: {e}' for e in check_labels({'lemma': hr, 'register': 'standard', 'regionality': 'general', 'usage_tags': []})[0]]
    return err


def sql(rows: list[dict]) -> str:
    n = len(rows)
    counts = ', '.join(f'{s} {k}' for s, k in Counter(r['situation'] for r in rows).items())
    return f"""-- =====================================================================
-- Фрази шести малих ситуацій
-- Згенеровано: python3 -B scripts/gen_situation_phrases.py (не редагуйте вручну).
--   * {n} нових фраз: {counts}. Наявні фрази не змінюються.
--   * Повторний запуск нічого не змінює. Потрібна міграція M43 (phrases.purpose).
-- Очікуване повідомлення: «Готово: {NAME} — нових фраз: {n}»
-- =====================================================================

do $$
declare
  v_data jsonb := {qj(rows)};
  v_n integer;
  v_dup text;
begin
  select string_agg(p.text_hr, ', ') into v_dup from jsonb_to_recordset(v_data) x(id uuid, text_hr text)
    join public.phrases p on lower(p.text_hr) = lower(x.text_hr) and p.id <> x.id;
  if v_dup is not null then raise exception 'Такі фрази вже є: %', v_dup; end if;

  insert into public.phrases (id, text_hr, normalized, ukrainian_translation, cefr, situation, purpose, phrase_type, examples, status, source,
                              register, regionality, usage_tags, published_at)
  select x.id, x.text_hr, x.normalized, x.ua, x.cefr, x.situation, x.purpose, x.phrase_type, '[]'::jsonb, 'PUBLISHED', {q(SOURCE)},
         'standard', 'general', '{{}}', now()
    from jsonb_to_recordset(v_data) x(id uuid, text_hr text, normalized text, ua text, cefr text, situation text, purpose text, phrase_type text)
  on conflict (id) do nothing;

  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  select 'phrase', p.id, 'AI_GENERATED', 'PUBLISHED', 'auto_passed', 'script', '[]'::jsonb, {q(NOTE)}
    from public.phrases p
   where p.source = {q(SOURCE)}
     and not exists (select 1 from public.content_reviews c where c.entity_type = 'phrase' and c.entity_id = p.id and c.notes = {q(NOTE)});

  select count(*) into v_n from public.phrases where source = {q(SOURCE)} and status = 'PUBLISHED' and purpose is not null;
  if v_n <> {n} then raise exception 'Нових фраз % замість {n}', v_n; end if;
  raise notice 'Готово: {NAME} — нових фраз: %', v_n;
end $$;
"""


if __name__ == '__main__':
    rows = phrases()
    if problems := validate(rows):
        raise SystemExit('\n'.join(problems))
    if '--check' in sys.argv or merged_in_main(OUT):
        print(f'Дані правильні: фраз {len(rows)}' + ('; файл уже в main — не змінено' if merged_in_main(OUT) else ''))
    else:
        OUT.write_text(sql(rows), encoding='utf-8')
        print(OUT.name, len(rows), dict(Counter(r['cefr'] for r in rows)), dict(Counter(r['situation'] for r in rows)))

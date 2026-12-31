#!/usr/bin/env python3
"""Групи фраз ситуацій → SQL. Дані — scripts/phrase_purpose_data.py.
  python3 -B scripts/gen_phrase_purpose.py [--check]  →  supabase/data_fixes/20270110_2_phrase_purpose.sql"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'scripts'))
from lexeme_checks import merged_in_main  # noqa: E402
from phrase_purpose_data import DATA, PURPOSES  # noqa: E402

NAME = '20270110_2_phrase_purpose.sql'
OUT = ROOT / 'supabase' / 'data_fixes' / NAME

rows, seen = [], set()
for situation, groups in DATA.items():
    for purpose, texts in groups.items():
        assert purpose in PURPOSES, purpose
        for text in texts:
            assert (situation, text) not in seen, f'двічі: {situation} · {text}'
            seen.add((situation, text))
            rows.append({'s': situation, 't': text, 'p': purpose})

data = '[' + ',\n'.join(json.dumps(r, ensure_ascii=False) for r in rows).replace("'", "''") + ']'
SQL = f"""-- =====================================================================
-- Фрази ситуацій: група за метою (phrases.purpose)
-- Згенеровано: python3 -B scripts/gen_phrase_purpose.py (не редагуйте вручну). Після міграції M43.
--   * {len(rows)} фраз {len(DATA)} ситуацій. Поле нове й досі порожнє, тож старої версії немає; тексти не змінюються.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — фраз із групою: {len(rows)}» (у копії бази з нуля — менше: частини старих фраз там немає).
-- =====================================================================

do $$
declare
  v_data constant jsonb := '{data}';
  v_bad text;
  v_n integer;
begin
  select string_agg(p.situation || ': ' || p.text_hr, '; ') into v_bad
    from public.phrases p
   where p.status = 'PUBLISHED' and p.situation is not null
     and not exists (select 1 from jsonb_to_recordset(v_data) d(s text, t text, p text) where d.s = p.situation and d.t = p.text_hr);
  if v_bad is not null then raise exception 'Фрази без групи: %', v_bad; end if;

  update public.phrases p set purpose = d.p
    from jsonb_to_recordset(v_data) d(s text, t text, p text)
   where p.status = 'PUBLISHED' and p.situation = d.s and p.text_hr = d.t and p.purpose is distinct from d.p;

  select count(*) into v_n from public.phrases where status = 'PUBLISHED' and situation is not null and purpose is not null;
  raise notice 'Готово: {NAME} — фраз із групою: %', v_n;
end $$;
"""
print(f'Фраз {len(rows)}, ситуацій {len(DATA)}')
if '--check' not in sys.argv:
    if merged_in_main(OUT):
        sys.exit('Файл уже в main — зміни новим пакетом')
    OUT.write_text(SQL, encoding='utf-8')

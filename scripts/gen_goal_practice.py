#!/usr/bin/env python3
"""
Практика під мету: фрази й тексти, без нових слів і уроків · 2026-12-23.

  python3 -B scripts/gen_goal_practice.py                  →  supabase/data_fixes/20261226_goal_practice.sql
  python3 -B scripts/gen_goal_practice.py --check          →  лише перевірки, частка знайомих слів
  python3 -B scripts/gen_goal_practice.py --review ФАЙЛ    →  звіт для носія

Дані — scripts/goal_practice_data.py. Знімок робочої бази (scripts/goal_practice_snapshot.json): словнички наявних текстів для форм,
яких немає в GLOSS, і рівень слів уроків (перший модуль рівня, де слово вчать). Код текстів унікальний, повторний запуск нічого не змінює.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import goal_practice_data as D  # noqa: E402
import reading_lexicon as X  # noqa: E402
from full_lessons import q, qj, uid  # noqa: E402
from lexeme_checks import check_labels, merged_in_main  # noqa: E402

NAME = f'{D.DATE}_goal_practice.sql'
OUT = HERE.parent / 'supabase' / 'data_fixes' / NAME
SOURCE = 'claude_goal_practice'
NOTE = 'goal_practice 2026-12-23: фрази й тексти під мету (Документи, Навчання, Робота). Бета, потрібна перевірка носієм.'
SNAP = json.loads((HERE / 'goal_practice_snapshot.json').read_text(encoding='utf-8'))
WORD = re.compile(r'[A-Za-zČĆĐŠŽčćđšž]+(?:-[A-Za-zČĆĐŠŽčćđšž]+)*')
CYR = re.compile(r'[Ѐ-ӿ]')
SERB = re.compile(r'\b(hiljada|tačno|uopšte|ko|šta|gde|lep|da li|treba da|hleb|nedelja|sedmica)\b', re.I)
SIZE = {'A1': (28, 60), 'A2': (60, 110)}
FOLD = str.maketrans('čćđšž', 'ccdsz')
MODULE = {'A1': 'A1.13', 'A2': 'A2.02'}  # до якого модуля слово вважаємо вивченим (A1 — увесь рівень, як у наявних текстах)


def entry(code: str, form: str) -> dict | None:
    g = D.TEXT_GLOSS.get(code, {}).get(form) or D.GLOSS.get(form)
    if g:
        lemma, pos, gram, ua = g
    elif form in SNAP['glossary']:
        lemma, pos, gram, ua = SNAP['glossary'][form]
    else:
        return None
    e = {'form': form, 'lemma': lemma, 'ua': ua, 'lesson': lemma.lower() in SNAP['lessons'], 'pos': pos}
    if gram:
        e['gram'] = gram
    return e


def known(e: dict, cefr: str) -> bool:
    key = e['lemma'].lower()
    return SNAP['lessons'].get(key, 'Z') <= MODULE[cefr] or key in X.KNOWN or e['pos'].startswith(('ім’я', 'прізвище'))


def reading(t: dict) -> dict:
    toks = [w.lower() for w in WORD.findall(t['hr'])]
    gloss = {w: entry(t['code'], w) for w in dict.fromkeys(toks)}
    ratio = sum(bool(gloss[w]) and known(gloss[w], t['cefr']) for w in toks) / len(toks)
    # порядок варіантів сталий, правильний — не завжди перший
    questions = []
    for i, (text, opts) in enumerate(t['questions']):
        k = (i + t['order']) % len(opts)
        questions.append({'question_ua': text, 'options': opts[k:] + opts[:k], 'answer': opts[0]})
    return dict(gloss=gloss, ratio=round(ratio, 3), words=len(toks), questions=questions)


def phrases() -> list[dict]:
    return [dict(id=uid('goal_practice:phrase', hr), text_hr=hr, normalized=hr.lower().translate(FOLD), ua=ua, cefr=lv, situation=sit,
                 phrase_type='question' if hr.endswith('?') else 'phrase', register='standard', regionality='general', usage_tags=[])
            for (lv, sit), rows in D.PHRASES.items() for hr, ua in rows]


def validate() -> list[str]:
    err = []
    rows = phrases()
    if len({r['normalized'] for r in rows}) != len(rows):
        err.append('фрази повторюються')
    for r in rows:
        if CYR.search(r['text_hr']) or not CYR.search(r['ua']) or re.search('[ыэъё]', r['ua'].lower()) or r['text_hr'][-1] not in '.!?':
            err.append(f"фраза: {r['text_hr']}")
        if ('?' in r['text_hr']) != ('?' in r['ua']) or SERB.search(r['text_hr']):
            err.append(f"фраза (знак питання чи форма): {r['text_hr']}")
        err += [f"{r['text_hr']}: {e}" for e in check_labels({**r, 'lemma': r['text_hr']})[0]]
    for t in D.TEXTS:
        c, x = t['code'], reading(t)
        err += [f'{c}: немає у словничку «{w}»' for w, e in x['gloss'].items() if not e]
        for w, e in x['gloss'].items():
            if e and (not CYR.search(e['ua']) or not CYR.search(e['pos']) or CYR.search(e['lemma']) or w != e['lemma'].lower() and 'gram' not in e):
                err.append(f'{c}: словничок «{w}» — {e}')
        lo, hi = SIZE[t['cefr']]
        if not lo <= x['words'] <= hi:
            err.append(f"{c}: {x['words']} слів")
        if x['ratio'] < 0.9:
            err.append(f"{c}: знайомих {x['ratio']:.0%}")
        if CYR.search(t['hr'] + t['title'][1]) or SERB.search(t['hr']) or re.search('[ыэъё]', (t['ua'] + t['title'][0]).lower()):
            err.append(f'{c}: мова тексту')
        if t['hr'].count('\n') != t['ua'].count('\n') or len(t['questions']) != 3 or any(len(set(o)) != 3 for _, o in t['questions']):
            err.append(f'{c}: рядки чи питання')
    used = {w.lower() for t in D.TEXTS for w in WORD.findall(t['hr'])}
    err += [f'GLOSS: зайве «{w}»' for w in D.GLOSS if w not in used]
    return err


def sql() -> str:
    rows = phrases()
    values = []
    for t in D.TEXTS:
        x = reading(t)
        values.append(f"""insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source, published_at)
values ({q(t['code'])}, {q(t['cefr'])}, {q(t['type'])}, {q(t['situation'])}, {t['module']}, {q(t['title'][0])}, {q(t['title'][1])},
        {q(t['hr'])},
        {q(t['ua'])},
        {qj(list(x['gloss'].values()))},
        {qj(x['questions'])}, {x['words']}, {x['ratio']}, {t['order']}, 'PUBLISHED', {q(SOURCE)}, now())
on conflict (code) do nothing;""")
    body = '\n'.join(values)
    return f"""-- =====================================================================
-- Практика під мету: фрази й тексти · 2026-12-23
-- Згенеровано: python3 -B scripts/gen_goal_practice.py (не редагуйте вручну).
--   * {len(rows)} фраз: «Документи» й «Банк» A1, «Навчання» A1 і A2, «Робота» A1 і A2.
--   * {len(D.TEXTS)} текстів для читання: «Документи» A1 — 2, «Навчання» A1 — 2, A2 — 2. Нових слів і уроків немає.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — фраз {len(rows)}, текстів {len(D.TEXTS)}».
-- =====================================================================
begin;

insert into public.phrases (id, text_hr, normalized, ukrainian_translation, cefr, situation, phrase_type, examples, status, source,
                            register, regionality, usage_tags, published_at)
select x.id, x.text_hr, x.normalized, x.ua, x.cefr, x.situation, x.phrase_type, '[]'::jsonb, 'PUBLISHED', {q(SOURCE)}, 'standard', 'general', '{{}}', now()
  from jsonb_to_recordset({qj([{k: v for k, v in r.items() if k not in ('register', 'regionality', 'usage_tags')} for r in rows])})
    as x(id uuid, text_hr text, normalized text, ua text, cefr text, situation text, phrase_type text)
on conflict do nothing;

{body}

-- Журнал перевірки
insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
select t.kind, t.id, 'AI_GENERATED', 'PUBLISHED', 'auto_passed', 'script', '[]'::jsonb, {q(NOTE)}
  from (select 'phrase' as kind, id from public.phrases where source = {q(SOURCE)}
        union all select 'reading_text', id from public.reading_texts where source = {q(SOURCE)}) t
 where not exists (select 1 from public.content_reviews c where c.entity_type = t.kind and c.entity_id = t.id and c.notes = {q(NOTE)});

do $$
begin
  if (select count(*) from public.phrases where source = {q(SOURCE)} and status = 'PUBLISHED') <> {len(rows)}
     or (select count(*) from public.reading_texts where source = {q(SOURCE)} and status = 'PUBLISHED') <> {len(D.TEXTS)} then
    raise exception 'Фрази чи тексти: не та кількість (такі вже є?)';
  end if;
  raise notice 'Готово: {NAME} — фраз {len(rows)}, текстів {len(D.TEXTS)}';
end $$;

commit;
"""


LABEL = {'administration': 'Документи', 'bank': 'Банк', 'education': 'Навчання', 'work': 'Робота'}


def review() -> str:
    out = ['# Практика під мету: фрази й тексти — для носія мови (2026-12-23)', '',
           'Бета (опубліковано одразу після запуску). Позначте рядок і напишіть, як краще.', '',
           '## Що варто глянути носію', '', *D.ASK, '', '## Фрази', '']
    for (lv, sit), rows in D.PHRASES.items():
        out += [f'**{LABEL[sit]}, {lv}**', '', *[f'- *{hr}* — {ua}' for hr, ua in rows], '']
    out += ['## Тексти', '']
    for t in D.TEXTS:
        x = reading(t)
        new = [e['lemma'] for e in x['gloss'].values() if not known(e, t['cefr'])]
        out += [f"### {t['title'][0]} (*{t['title'][1]}*) · {t['code']}", '',
                f"{x['words']} слів, знайомих {x['ratio']:.0%}" + (f"; нові: *{', '.join(new)}*" if new else '') + '.', '',
                *[f'> {line}  ' for line in t['hr'].split('\n')], '', *[f'> {line}  ' for line in t['ua'].split('\n')], '',
                *[f"- {z['question_ua']} — **{z['answer']}** ({' · '.join(z['options'])})" for z in x['questions']], '']
    return '\n'.join(out).rstrip() + '\n'


if __name__ == '__main__':
    problems = validate()
    if problems:
        raise SystemExit('\n'.join(problems))
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(), encoding='utf-8')
    elif '--check' in sys.argv or merged_in_main(OUT):
        for t in D.TEXTS:
            x = reading(t)
            print(t['code'], x['words'], f"{x['ratio']:.1%}")
        print(f'Дані правильні: фраз {len(phrases())}, текстів {len(D.TEXTS)}' + ('; файл уже в main — не змінено' if merged_in_main(OUT) else ''))
    else:
        OUT.write_text(sql(), encoding='utf-8')
        print(OUT.name, OUT.stat().st_size)

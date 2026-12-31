#!/usr/bin/env python3
"""
Базові дієслова в уроках A0 і A1 · 2026-12-22: 47 дієслів, по 1 вправі на кожне.

  python3 -B scripts/gen_core_verbs_a0_a1.py             →  supabase/data_fixes/20261223_core_verbs_a0_a1.sql
                                                            scripts/dev/seed/seed_core_verbs_a0_a1_supplement.sql (наявні слова — лише локально / CI)
  python3 -B scripts/gen_core_verbs_a0_a1.py --check     →  лише перевірка даних
  python3 -B scripts/gen_core_verbs_a0_a1.py --review F  →  звіт для носія у файл F

Слова — у кінець списку слів уроку; вправа — нова на місці старої того самого виду (стара — DEPRECATED), у вправі на вибір
усі варіанти — дієслова: з цього уроку або з попередніх. Діалоги не змінюються. Знімок робочої бази (лише читання) —
scripts/core_verbs_a0_a1_snapshot.json. SQL уже в main — не перезаписується.
"""
from __future__ import annotations

import json
import random
import re
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
_argv, sys.argv = sys.argv, [sys.argv[0], 'm11_m13']
import gen_vocab_a1_to20 as V  # noqa: E402
sys.argv = _argv
from full_lessons import fold_ua, q, qj, shuffled, typable, uid  # noqa: E402
from lexeme_checks import check_example, check_generated, labels_sql, merged_in_main, normalize  # noqa: E402
from lexeme_lookup import is_new_word  # noqa: E402

ROOT = HERE.parent
NAME = '20261223_core_verbs_a0_a1.sql'
OUT = ROOT / 'supabase' / 'data_fixes' / NAME
SEED = ROOT / 'scripts' / 'dev' / 'seed' / 'seed_core_verbs_a0_a1_supplement.sql'
SNAP = json.loads((HERE / 'core_verbs_a0_a1_snapshot.json').read_text(encoding='utf-8'))
TAG = 'core_verbs a0–a1'
SOURCE = 'claude_core_verbs_a0_a1'
HELPERS = V.HELPERS.replace(V.TAG, TAG).replace('нові слова й вправи на них', 'базові дієслова й вправи на них')

# (рівень, урок) → [(вид вправи, дієслово, лема старої вправи, яку замінюємо)]
PLAN = {
    ('A0', 10): [('meaning', 'značiti', 'Hrvat')],
    ('A0', 24): [('meaning', 'moći', 'vikend'), ('choose', 'morati', 'nedjelja')],
    ('A0', 30): [('choose', 'dobiti', 'vatromet')],
    ('A0', 35): [('meaning', 'pričati', 'škola')],
    ('A0', 47): [('type', 'držati', 'torba')],
    ('A0', 48): [('meaning', 'koristiti', 'račun za struju')],
    ('A0', 53): [('choose', 'popiti', 'limunada')],
    ('A0', 54): [('meaning', 'napraviti', 'svinjetina')],
    ('A0', 57): [('meaning', 'kupovati', 'kartica')],
    ('A0', 62): [('meaning', 'hodati', 'ugao')],
    ('A0', 70): [('meaning', 'dogoditi se', 'brzo')],
    ('A1', 7): [('choose', 'uživati', 'piknik')],
    ('A1', 11): [('choose', 'pripremiti', 'zobene pahuljice')],
    ('A1', 13): [('meaning', 'birati', 'smokva')],
    ('A1', 15): [('choose', 'donositi', 'krafna')],
    ('A1', 16): [('type', 'oprati', 'žličica')],
    ('A1', 18): [('meaning', 'skuhati', 'kockica za juhu')],
    ('A1', 27): [('meaning', 'izabrati', 'različit')],
    ('A1', 34): [('type', 'letjeti', 'ručna prtljaga')],
    ('A1', 40): [('meaning', 'iznajmljivati', 'useljiv')],
    ('A1', 42): [('meaning', 'stavljati', 'stolić')],
    ('A1', 45): [('choose', 'riješiti', 'umivaonik')],
    ('A1', 49): [('meaning', 'otvarati', 'stambena zgrada'), ('choose', 'zatvarati', 'reciklaža')],
    ('A1', 50): [('meaning', 'voditi', 'sobarica'), ('type', 'graditi', 'recepcioner')],
    ('A1', 52): [('meaning', 'pokušati', 'nepuno radno vrijeme')],
    ('A1', 54): [('meaning', 'zaraditi', 'regres'), ('choose', 'zarađivati', 'raditi vikendom')],
    ('A1', 55): [('meaning', 'pokazivati', 'svlačionica')],
    ('A1', 60): [('meaning', 'puniti', 'mikrofon')],
    ('A1', 62): [('choose', 'slati', 'neželjena pošta')],
    ('A1', 68): [('choose', 'osjetiti', 'slabost')],
    ('A1', 72): [('meaning', 'kontrolirati', 'magnetska rezonancija')],
    ('A1', 78): [('type', 'radovati se', 'razočaran')],
    ('A1', 80): [('meaning', 'sresti', 'vidikovac')],
    ('A1', 83): [('meaning', 'zabaviti se', 'balet')],
    ('A1', 88): [('choose', 'posjećivati', 'polupansion')],
    ('A1', 92): [('meaning', 'istražiti', 'nacionalni park')],
    ('A1', 93): [('type', 'skakati', 'poskok')],
    ('A1', 102): [('type', 'rasti', 'odgojiteljica')],
    ('A1', 103): [('type', 'davati', 'učenica')],
    ('A1', 105): [('choose', 'pamtiti', 'početnik'), ('meaning', 'shvatiti', 'test razine')],
    ('A1', 106): [('meaning', 'dobivati', 'preporučeno pismo')],
    ('A1', 111): [('choose', 'očekivati', 'prednost')],
}

# нові слова: лема → (переклад, вид, видова пара, приклад)
NEW = {
    'skuhati': ('зварити; приготувати', 'pfv', 'kuhati', 'Danas ću skuhati pileću juhu.'),
    'stavljati': ('ставити; класти', 'ipfv', 'staviti', 'Ne stavljaj torbu na krevet.'),
    'slati': ('надсилати', 'ipfv', 'poslati', 'Svaki dan šaljem poruke mami.'),
}

# уже є в уроках A1 (56 і 79): в A0 — вперше, в A1 лишаються повторенням разом із темою «Модальні дієслова»
ALSO_A1 = {'moći': 'A1/79', 'morati': 'A1/56'}

# наявні слова: точніший переклад
FIX_UA = {'iznajmljivati': 'здавати; орендувати', 'voditi': 'вести; керувати', 'riješiti': 'вирішити (проблему)'}

# наявні слова: приклад за темою уроку або замість неправильного (pripremiti: було «Pripremam…» — форма pripremati; zabaviti se: «vikendom»)
FIX_EXAMPLES = {
    'dobiti': ['Želim dobiti lijep poklon.', 'Gdje mogu dobiti informaciju?'],
    'pričati': ['Djeca vole pričati o školi.'],
    'držati': ['Držim ključeve u ruci.'],
    'koristiti': ['Ne znam koristiti ovu perilicu.'],
    'hodati': ['Volim hodati uz more.'],
    'pripremiti': ['Moram pripremiti doručak.'],
    'birati': ['Volim birati voće na tržnici.'],
    'donositi': ['Konobar donosi kavu i kolače.'],
    'oprati': ['Moram oprati posuđe.'],
    'otvarati': ['Ne otvaraj vrata nepoznatim ljudima.'],
    'zatvarati': ['Molimo, zatvarajte ulazna vrata.'],
    'voditi': ['Ana vodi mali restoran.'],
    'graditi': ['Zidari grade novu kuću.'],
    'pokazivati': ['Mentor mi pokazuje skladište.'],
    'osjetiti': ['Osjetila sam jaku bol u leđima.'],
    'zabaviti se': ['Lijepo se zabavite!', 'Dobro smo se zabavili na koncertu.'],
    'rasti': ['Djeca brzo rastu.'],
    'davati': ['Učiteljica nam daje puno zadaće.'],
    'pamtiti': ['Teško pamtim nove riječi.'],
    'dobivati': ['Rijetko dobivam prava pisma.'],
    'očekivati': ['Ne očekujem da će biti lako.'],
}

# близькі за змістом: не хибні варіанти
AVOID = {
    'značiti': {'znati'}, 'moći': {'znati', 'smjeti'}, 'morati': {'trebati'}, 'dobiti': {'kupiti', 'naći'}, 'pričati': {'govoriti', 'razgovarati', 'družiti se'},
    'popiti': {'piti'}, 'napraviti': {'raditi', 'kuhati'}, 'kupovati': {'kupiti', 'platiti', 'plaćati'},
    'hodati': {'ići', 'prijeći', 'šetati', 'trčati', 'doći'}, 'uživati': {'opustiti se', 'izležavati se', 'odmoriti se', 'odmarati se'},
    'pripremiti': {'kuhati', 'napraviti'}, 'birati': {'kupiti', 'tražiti'}, 'donositi': {'nositi', 'naručiti'},
    'skuhati': {'kuhati', 'zakuhati', 'prokuhati', 'napraviti', 'pripremiti', 'peći'}, 'izabrati': {'odabrati', 'usporediti'},
    'stavljati': {'staviti', 'sklopiti', 'montirati', 'ostaviti', 'dostaviti'}, 'riješiti': {'popraviti'}, 'otvarati': {'otvoriti', 'otključati'},
    'zatvarati': {'zatvoriti', 'zaključati'}, 'voditi': {'raditi', 'voziti'}, 'pokušati': {'probati', 'raditi'}, 'zaraditi': {'raditi'}, 'zarađivati': {'raditi', 'zaraditi'},
    'pokazivati': {'pokazati', 'objasniti', 'uputiti'}, 'puniti': {'upaliti'}, 'slati': {'poslati', 'proslijediti', 'napisati', 'pisati'},
    'osjetiti': {'svrbjeti', 'znojiti se', 'drhtati', 'boljeti'}, 'kontrolirati': {'mjeriti'}, 'sresti': {'naći se', 'okupiti se', 'upoznati', 'naći'},
    'zabaviti se': {'odmoriti se', 'plesati', 'igrati se', 'družiti se'}, 'posjećivati': {'posjetiti', 'putovati', 'ići'}, 'istražiti': {'tražiti', 'naći', 'posjetiti'},
    'pamtiti': {'zapamtiti', 'naučiti', 'učiti', 'znati'}, 'shvatiti': {'razumjeti', 'znati', 'naučiti', 'učiti', 'objasniti'}, 'dobivati': {'dobiti', 'primiti', 'uzeti'},
    'očekivati': {'nadati se', 'čekati', 'željeti'},
}

LESSONS = {(L['level'], L['n']): L for L in SNAP['lessons']}
EXIST = {v['lemma']: v for v in SNAP['verbs']}
TAKEN = {w.lower(): (w, ua, where) for w, ua, where in SNAP['taken']}
UA = {k: v[1] for k, v in TAKEN.items()} | {w: v['ua'] for w, v in EXIST.items()} | FIX_UA | {w: v[0] for w, v in NEW.items()}
LEVEL = {w: k[0] for k, exs in PLAN.items() for _, w, _ in exs}
KIND = {'meaning': ('multiple_choice', 'Що означає'), 'choose': ('multiple_choice', 'Як хорватською'), 'type': ('type_answer', 'Напишіть')}


def rows() -> list[dict]:
    return [dict(lemma=w, normalized=normalize(w), ukrainian_translation=ua, part_of_speech='verb', cefr=LEVEL[w], vocabulary_type='word',
                 forms={'aspect': aspect, 'pair': pair}, examples=[ex], register='standard', regionality='general', usage_tags=[])
            for w, (ua, aspect, pair, ex) in NEW.items()]


ROWS = rows()


def is_verb(w: str) -> bool:
    base = w[:-3] if w.endswith(' se') else w
    # deveti, sljedeći, isti — не дієслова: переклад має бути інфінітивом
    return ' ' not in base and base.endswith(('ti', 'ći')) and re.search(r'ти(ся)?\b', re.sub(r'\(.*?\)', '', UA[w.lower()])) is not None


def tokens(w: str) -> set[str]:
    return {t for t in fold_ua(UA[w.lower()]).split() if len(t) > 2}


def before(key: tuple[str, int]) -> list[str]:
    """Дієслова з уроків до цього (A0, потім A1)."""
    out = []
    for w, _, where in TAKEN.values():
        first = min((p.split('/')[0], int(p.split('/')[1])) for p in where.split(','))
        if is_verb(w) and first < key:
            out.append(w)
    return sorted(out)


def exercises(key: tuple[str, int]) -> list[dict]:
    L = LESSONS[key]
    out = []
    for kind, word, instead in PLAN[key]:
        etype, prefix = KIND[kind]
        old = [e for e in L['exercises'] if e['type'] == etype and e['question'].startswith(prefix) and e['lemma'] == instead and e['required']]
        if len(old) != 1:
            raise SystemExit(f'{key}: старих вправ {kind} «{instead}» — {len(old)}')
        options = None
        ua = UA[word]
        if etype == 'multiple_choice':
            near = [w for w, _, _ in L['words'] if is_verb(w)]
            far = [w for w in before(key) if w not in near]
            rnd = random.Random(f'{TAG}:{key}:{word}')
            rnd.shuffle(near)
            rnd.shuffle(far)
            wrong: list[str] = []
            for w in near + far:
                if len(wrong) < 3 and w not in AVOID.get(word, ()) and not tokens(w) & tokens(word) and not any(tokens(w) & tokens(o) for o in wrong):
                    wrong.append(w)
            options = shuffled([word, *wrong] if kind == 'choose' else [ua, *[UA[w.lower()] for w in wrong]], f'{TAG}:{key}:{word}')
        question = {'meaning': f'Що означає «{word}»?', 'choose': f'Як хорватською «{ua}»?', 'type': f'Напишіть хорватською: «{ua}»'}[kind]
        out.append(dict(id=uid('exercise_core_verbs', L['id'], word), old=old[0], type=etype, kind=kind, word=word, question=question,
                        answer=ua if kind == 'meaning' else word, options=options))
    return out


def validate() -> list[str]:
    errors, warnings = check_generated(ROWS, merged_in_main(OUT), {k: v[2] for k, v in TAKEN.items()} | {w: 'є' for w in EXIST})
    planned = [w for exs in PLAN.values() for _, w, _ in exs]
    if len(planned) != len(set(planned)) or set(planned) != set(EXIST) | set(NEW):
        errors.append(f'план і словник не збігаються: {set(planned) ^ (set(EXIST) | set(NEW))}')
    errors += [f'«{w}» уже є в уроці {TAKEN[w][2]}' for w in planned if w in TAKEN and TAKEN[w][2] != ALSO_A1.get(w)]
    errors += [f'«{w}»: {v["status"]}, {v["register"]}, {v["regionality"]}' for w, v in EXIST.items()
               if (v['status'], v['register'], v['regionality']) != ('PUBLISHED', 'standard', 'general') or v['tags'] is None]
    seen = SNAP['examples']
    for w, exs in [*FIX_EXAMPLES.items(), *((w, [v[3]]) for w, v in NEW.items())]:
        for s in exs:
            warnings += [f'{w}: {m}' for m in check_example(w, s)]
            if seen.get(s.lower(), w) != w:
                errors.append(f'{w}: приклад уже є в «{seen[s.lower()]}»')
    for key in PLAN:
        L = LESSONS[key]
        if (total := len(L['words']) + len(PLAN[key])) > 25:
            errors.append(f'{key}: {total} слів')
        if sum(e['required'] for e in L['exercises']) != 15:
            errors.append(f'{key}: вправ не 15')
        for e in exercises(key):
            if e['options'] is not None and (len(set(e['options'])) != 4 or e['answer'] not in e['options']):
                errors.append(f'{key}: варіанти «{e["word"]}» {e["options"]}')
            if e['kind'] != 'meaning':
                same = [w for w in UA if w != e['word'] and fold_ua(UA[w]) == fold_ua(UA[e['word']])]
                if same or (e['kind'] == 'type' and not typable(e['word'])):
                    errors.append(f'{key}: «{e["word"]}» — інша правильна відповідь {same} або задовге')
    if errors:
        raise SystemExit('ПОМИЛКИ:\n' + '\n'.join(errors))
    return warnings


def sql() -> str:
    n_words = len(LEVEL)
    out = [f"""-- =====================================================================
-- Базові дієслова в {len(PLAN)} уроках A0 і A1 · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_core_verbs_a0_a1.py (не редагуйте вручну).
--   * {n_words} дієслів: {len(NEW)} нові, {len(EXIST)} — зі словника; слова — у кінець списку уроку, рівень слова — рівень уроку.
--   * {n_words} вправ — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Приклади {len(FIX_EXAMPLES)} дієслів — за темою уроку або виправлено; переклад {len(FIX_UA)} — точніший.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії уроків і слів — у content_versions. Прогрес користувачів не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;
""", HELPERS, '-- 1. Нові слова']
    for r in ROWS:
        cols, vals = labels_sql(r, q)
        out.append('insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source' + cols + ')\n'
                   f"select {q(r['lemma'])}, {q(r['normalized'])}, {q(r['ukrainian_translation'])}, 'verb', {q(r['cefr'])}, 'word', "
                   f"{qj(r['forms'])}, {qj(r['examples'])}, 'PUBLISHED', {q(SOURCE)}{vals}\n"
                   f" where {is_new_word(r)};")
    data = [dict(lemma=w, cefr=LEVEL[w], ua=FIX_UA.get(w), examples=FIX_EXAMPLES.get(w)) for w in sorted(EXIST)]
    out.append(f"""
-- 2. Наявні слова: рівень — як в уроку; переклад і приклади — де потрібно. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset({qj(data)}) as t(lemma text, cefr text, ua text, examples jsonb) loop
    v_id := pg_temp.lexeme(r.lemma);
    if exists (select 1 from public.content_versions where entity_type = 'lexeme' and entity_id = v_id and change_reason = {q(TAG + ': слово — стара версія')}) then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), {q(TAG + ': слово — стара версія')} from public.lexemes l where l.id = v_id;
    update public.lexemes set cefr = r.cefr, ukrainian_translation = coalesce(r.ua, ukrainian_translation),
           examples = case when jsonb_typeof(r.examples) = 'array' then r.examples else examples end, version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;

-- 3. Уроки""")
    for key in PLAN:
        L = LESSONS[key]
        s = ['do $$', f"declare v_lesson constant uuid := {q(L['id'])};", 'begin',
             f"  if not pg_temp.add_words(v_lesson, {q(L['title'])}, array[{', '.join(q(w) for _, w, _ in PLAN[key])}]) then return; end if;"]
        s += [f"  perform pg_temp.swap_ex(v_lesson, {q(e['old']['id'])}, {q(e['id'])}, {q(e['type'])}, {q(e['question'])}, {q(e['answer'])}, "
              f"{'null' if e['options'] is None else qj(e['options'])}, {q(e['word'])});" for e in exercises(key)]
        out.append('\n'.join([*s, 'end $$;', '']))
    counts = ', '.join(f"({q(LESSONS[k]['id'])}::uuid, {len(LESSONS[k]['words']) + len(PLAN[k])})" for k in PLAN)
    out.append(f"""-- 4. Самоперевірка
do $$
begin
  if exists (select 1 from (values {counts}) t(id, n)
              where (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'lexeme') <> t.n
                 or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'exercise' and li.required) <> 15) then
    raise exception 'Кількість слів або вправ в уроках не та, що очікувалась';
  end if;
  raise notice 'Готово: {NAME} — уроків {len(PLAN)}, дієслів {n_words} (нових {len(NEW)}), вправ {n_words}';
end $$;

commit;
""")
    return '\n'.join(out)


def seed_sql() -> str:
    out = ['-- Дієслова робочої бази (2026-12-22): лише для локальної / CI бази, де їх може не бути. Для ' + NAME, '']
    for w, v in sorted(EXIST.items()):
        tags = ', '.join(q(t) for t in v['tags'])
        out.append('insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)\n'
                   f"select {q(v['id'])}, {q(w)}, {q(normalize(w))}, {q(v['ua'])}, 'verb', {q(v['cefr'])}, {q(v['vtype'])}, {qj(v['forms'])}, "
                   f"{qj(v['examples'])}, 'standard', 'general', array[{tags}]::text[], 'PUBLISHED'\n"
                   f" where not exists (select 1 from public.lexemes where lower(lemma) = {q(w)} and part_of_speech = 'verb');")
    return '\n'.join(out) + '\n'


def review() -> str:
    out = ['# Базові дієслова в уроках A0 і A1 — для носія мови (2026-12-22)', '',
           'Згенеровано: `python3 -B scripts/gen_core_verbs_a0_a1.py --review <файл>`. Бета: після запуску слова одразу в застосунку. Позначте рядок і напишіть, як краще.', '',
           f'Уроків — {len(PLAN)}, дієслів — {len(LEVEL)} (нових у словнику — {len(NEW)}), нових вправ — {len(LEVEL)} (замість старих того самого виду).', '',
           '**Що варто глянути:** *pričati* / *razgovarati*; *izabrati* / *odabrati* в одному уроці; *Molimo, zatvarajte ulazna vrata*.', '',
           '## Слова', '', '| Урок | Дієслово | Переклад | Вид | Приклади | Слів |', '|---|---|---|---|---|---|']
    for k in PLAN:
        L = LESSONS[k]
        for _, w, _ in PLAN[k]:
            forms = EXIST[w]['forms'] if w in EXIST else {'aspect': NEW[w][1]}
            exs = [NEW[w][3]] if w in NEW else FIX_EXAMPLES.get(w, EXIST[w]['examples'])
            mark = ' (нове)' if w in NEW else ' (приклад змінено)' if w in FIX_EXAMPLES else ''
            out.append(f"| {k[0]} · {L['title'].removeprefix('Урок ')} | {w}{mark} | {UA[w]} | {forms['aspect']} | {' '.join(exs)} | {len(L['words'])} → {len(L['words']) + len(PLAN[k])} |")
    out += ['', '## Вправи', '', '| Урок | Питання | Відповідь | Варіанти | Замість |', '|---|---|---|---|---|']
    for k in PLAN:
        out += [f"| {k[0]} · {k[1]} | {e['question']} | {e['answer']} | {' · '.join(e['options'] or [])} | {e['old']['question']} |" for e in exercises(k)]
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    for w in validate():
        print('⚠️ ', w)
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(), encoding='utf-8')
    elif '--check' in sys.argv or merged_in_main(OUT):
        print('Дані правильні; файли не змінено.')
    else:
        OUT.write_text(sql(), encoding='utf-8')
        SEED.write_text(seed_sql(), encoding='utf-8')
        print(OUT.relative_to(ROOT), OUT.stat().st_size, SEED.relative_to(ROOT))

#!/usr/bin/env python3
"""
Базові дієслова в уроках A2 і htjeti в A0 (урок 51) · 2026-12-22: 43 дієслова, по 1 вправі на кожне; знайомі слова в текстах.

  python3 -B scripts/gen_core_verbs_a2.py             →  supabase/data_fixes/20261223_core_verbs_a2.sql
                                                         supabase/data_fixes/20261223_core_verbs_reading_known.sql
                                                         scripts/dev/seed/seed_core_verbs_a2_supplement.sql (наявні слова — лише локально / CI)
  python3 -B scripts/gen_core_verbs_a2.py --check     →  лише перевірка даних
  python3 -B scripts/gen_core_verbs_a2.py --stats     →  тексти, де змінюється частка знайомих слів: було → стало
  python3 -B scripts/gen_core_verbs_a2.py --review F  →  звіт для носія у файл F

Правила вправ і перевірки — як у gen_core_verbs_a0_a1.py (той самий код, інші дані). Діалоги не змінюються.
Знайомі слова: дієслова обох пакетів (A0–A1 і A2). Дієслово з A0 знайоме в усіх текстах, з A1 — в A1 і A2, з A2.N — у текстах A2.N і далі.
Знімок робочої бази (лише читання) — scripts/core_verbs_a2_snapshot.json. SQL уже в main — не перезаписується.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
_argv, sys.argv = sys.argv, [sys.argv[0]]
import gen_core_verbs_a0_a1 as M  # noqa: E402
import gen_reading_known_a1_to20 as K  # noqa: E402
sys.argv = _argv
from full_lessons import q, qj  # noqa: E402
from lexeme_checks import merged_in_main  # noqa: E402

ROOT = HERE.parent
FIXES = ROOT / 'supabase' / 'data_fixes'
NAME, NAME_R = '20261223_core_verbs_a2.sql', '20261223_core_verbs_reading_known.sql'
SEED = ROOT / 'scripts' / 'dev' / 'seed' / 'seed_core_verbs_a2_supplement.sql'
SNAP = json.loads((HERE / 'core_verbs_a2_snapshot.json').read_text(encoding='utf-8'))
TAG = 'core_verbs a2'
NOTE = 'core_verbs_reading_known 2026-12-22: знайомі слова перераховано після базових дієслів A0–A2. Тексти й питання не змінено.'
BEFORE = dict(M.LEVEL)  # дієслова пакета A0–A1 → рівень уроку

# (рівень, урок) → [(вид вправи, дієслово, лема старої вправи, яку замінюємо)]
PLAN = {
    ('A0', 51): [('meaning', 'htjeti', 'kroasan')],
    ('A2', 1): [('meaning', 'razmišljati', 'ljetovati')],
    ('A2', 7): [('meaning', 'preporučivati', 'ulaznica s vremenskim terminom')],
    ('A2', 8): [('meaning', 'posuđivati', 'rent-a-car')],
    ('A2', 10): [('meaning', 'ispunjavati', 'redoviti student')],
    ('A2', 19): [('type', 'smanjiti', 'pisati pisma')],
    ('A2', 20): [('meaning', 'ostajati', 'prekretnica')],
    ('A2', 21): [('type', 'primijetiti', 'ispasti')],
    ('A2', 23): [('type', 'lagati', 'vrlina')],
    ('A2', 26): [('meaning', 'opraštati', 'razgovarati iskreno'), ('type', 'šutjeti', 'svađati se')],
    ('A2', 27): [('meaning', 'dokazati', 'opravdan')],
    ('A2', 30): [('meaning', 'dovršiti', 'točka dnevnog reda')],
    ('A2', 31): [('choose', 'kontaktirati', 'potpis')],
    ('A2', 32): [('meaning', 'obavještavati', 'zapisati broj')],
    ('A2', 33): [('meaning', 'dogovarati', 'rodiljni dopust')],
    ('A2', 34): [('type', 'isplatiti', 'putni troškovi')],
    ('A2', 35): [('meaning', 'odbijati', 'sporazumni raskid')],
    ('A2', 36): [('choose', 'upravljati', 'PDV'), ('meaning', 'ulagati', 'poslovni račun')],
    ('A2', 38): [('meaning', 'naplaćivati', 'okrečiti')],
    ('A2', 40): [('type', 'izračunati', 'e-Porezna')],
    ('A2', 43): [('type', 'liječiti', 'oftalmolog')],
    ('A2', 45): [('type', 'izbjeći', 'manje soli')],
    ('A2', 51): [('type', 'kršiti', 'radar')],
    ('A2', 52): [('meaning', 'prelaziti', 'voziti oprezno')],
    ('A2', 56): [('meaning', 'maknuti', 'divlje odlagalište')],
    ('A2', 57): [('type', 'štetiti', 'solarni paneli'), ('meaning', 'spašavati', 'ekološki osviješten')],
    ('A2', 60): [('choose', 'saznati', 'aktualno')],
    ('A2', 61): [('meaning', 'pretpostaviti', 'u dobre ruke')],
    ('A2', 62): [('type', 'opisivati', 'roman')],
    ('A2', 65): [('meaning', 'tvrditi', 'tema')],
    ('A2', 66): [('type', 'proizvoditi', 'tartufi')],
    ('A2', 71): [('meaning', 'održavati', 'papuče za goste')],
    ('A2', 76): [('meaning', 'isporučiti', 'težina paketa')],
    ('A2', 78): [('choose', 'razlikovati se', 'druga domovina')],
    ('A2', 79): [('meaning', 'postizati', 'vozački za motor')],
    ('A2', 80): [('type', 'zamisliti', 'jedriti')],
    ('A2', 81): [('choose', 'predomisliti se', 'nema problema')],
    ('A2', 82): [('meaning', 'dopuštati', 'zatražiti dopuštenje'), ('choose', 'zabraniti', 'propis')],
    ('A2', 83): [('type', 'ovisiti', 'dogovoreno')],
}

# уже є в уроці A1 79: в A0 — вперше, в A1 лишається повторенням разом із темою «Модальні дієслова»
ALSO_A1 = {'htjeti': 'A1/79'}

# точніший переклад
FIX_UA = {'dokazati': 'довести (що це правда)', 'prelaziti': 'переходити; перетинати', 'ovisiti': 'залежати (від чогось)'}

# приклад за темою уроку
FIX_EXAMPLES = {
    'razmišljati': ['Razmišljamo o ljetovanju na otoku.'],
    'preporučivati': ['Vodič preporučuje izlet na Plitvice.'],
    'posuđivati': ['Nikome ne posuđujem svoj auto.'],
    'ispunjavati': ['Ispunjavam prijavu za fakultet.'],
    'smanjiti': ['Tvornica je smanjila broj radnika.'],
    'ostajati': ['Mi odlazimo, a prijatelji ostaju ovdje.'],
    'kontaktirati': ['Za dodatna pitanja slobodno me kontaktirajte.'],
    'obavještavati': ['Obavještavam vas da kolega danas ne radi.'],
    'dogovarati': ['Dogovaramo tko ide na godišnji u srpnju.'],
    'odbijati': ['Poslodavac odbija produžiti ugovor.'],
    'ulagati': ['Moramo ulagati u novu opremu.'],
    'naplaćivati': ['Majstor naplaćuje izlazak na teren.'],
    'izračunati': ['Možete li mi izračunati porez?'],
    'liječiti': ['Dermatolog liječi bolesti kože.'],
    'izbjeći': ['Zdravom prehranom možete izbjeći povišen tlak.'],
    'kršiti': ['Neki vozači stalno krše prometna pravila.'],
    'prelaziti': ['Za sat vremena prelazimo granicu.'],
    'maknuti': ['Moramo maknuti stari kauč iz hodnika.'],
    'štetiti': ['Plastika šteti moru.'],
    'spašavati': ['Volonteri spašavaju ugrožene životinje.'],
    'saznati': ['To sam saznala iz vijesti.'],
    'pretpostaviti': ['Mogu pretpostaviti zašto je cijena tako niska.'],
    'proizvoditi': ['U Istri proizvode odlično maslinovo ulje.'],
    'održavati': ['Naša obitelj održava stare običaje.'],
    'isporučiti': ['Kurir će isporučiti paket sutra.'],
    'razlikovati se': ['Po čemu se razlikuju naše zemlje?'],
    'postizati': ['Korak po korak postižem svoje ciljeve.'],
}

# близькі за змістом: не хибні варіанти
AVOID = {
    'htjeti': {'željeti', 'voljeti', 'trebati', 'poželjeti'}, 'razmišljati': {'misliti', 'planirati', 'odlučiti se', 'raspravljati'},
    'preporučivati': {'preporučiti', 'savjetovati', 'predložiti'}, 'posuđivati': {'posuditi', 'iznajmiti', 'iznajmljivati', 'unajmiti', 'dati', 'davati'},
    'ispunjavati': {'ispuniti', 'popuniti', 'obaviti', 'napisati', 'upisati', 'puniti'}, 'ostajati': {'ostati', 'čekati'},
    'opraštati': {'oprostiti', 'pomiriti se', 'ispričati se'}, 'dokazati': {'uvjeriti', 'pokazati', 'potvrditi', 'objasniti'},
    'dovršiti': {'završiti', 'završavati', 'obaviti'}, 'kontaktirati': {'javiti se', 'obratiti se', 'nazvati', 'zvati', 'pisati', 'spojiti', 'zavezati'},
    'obavještavati': {'obavijestiti', 'javiti', 'javiti se', 'reći', 'prijaviti', 'najaviti'}, 'dogovarati': {'dogovoriti', 'dogovoriti se', 'dogovarati se'},
    'odbijati': {'odbiti', 'odustati', 'otkazati'}, 'upravljati': {'voditi', 'voziti', 'kontrolirati'}, 'ulagati': {'uložiti', 'stavljati', 'staviti', 'uplatiti', 'štedjeti'},
    'naplaćivati': {'naplatiti', 'platiti', 'plaćati', 'uplatiti'}, 'prelaziti': {'prijeći', 'ići', 'proći', 'prolaziti', 'zaobići'},
    'maknuti': {'pomaknuti', 'premjestiti', 'raskrčiti', 'pospremiti', 'očistiti', 'čistiti', 'baciti', 'ukloniti', 'gurati', 'odnijeti'},
    'spašavati': {'spasiti', 'pomoći', 'pomagati', 'čuvati'}, 'saznati': {'pronaći', 'pitati', 'znati', 'provjeriti', 'naučiti', 'čuti', 'shvatiti'},
    'pretpostaviti': {'misliti', 'sumnjati', 'pogoditi'}, 'tvrditi': {'reći', 'govoriti', 'potvrditi', 'zaključiti', 'uvjeriti', 'inzistirati', 'dokazati'},
    'održavati': {'održati', 'čuvati', 'provoditi', 'provesti', 'organizirati'}, 'isporučiti': {'dostaviti', 'poslati', 'slati', 'donijeti', 'donositi', 'predati'},
    'razlikovati se': {'usporediti', 'uspoređivati'}, 'postizati': {'postići', 'ostvariti', 'uspjeti', 'stići'},
    'predomisliti se': {'odustati', 'odlučiti', 'odlučiti se', 'otkazati', 'odgađati', 'odgoditi', 'promijeniti se'},
    'dopuštati': {'dopustiti', 'dozvoliti', 'smjeti', 'odobriti'}, 'zabraniti': {'odbiti', 'odbijati', 'prekinuti', 'smjeti', 'pridržavati se'},
}

# той самий код вправ і перевірок — з даними цього пакета
M.PLAN, M.SNAP, M.TAG, M.NEW, M.ROWS = PLAN, SNAP, TAG, {}, []
M.ALSO_A1, M.FIX_UA, M.FIX_EXAMPLES, M.AVOID, M.NAME = ALSO_A1, FIX_UA, FIX_EXAMPLES, AVOID, NAME
M.LESSONS = {(L['level'], L['n']): L for L in SNAP['lessons']}
M.EXIST = {v['lemma']: v for v in SNAP['verbs']}
M.TAKEN = {w.lower(): (w, ua, where) for w, ua, where in SNAP['taken']}
M.UA = {k: v[1] for k, v in M.TAKEN.items()} | {w: v['ua'] for w, v in M.EXIST.items()} | FIX_UA
M.LEVEL = {w: k[0] for k, exs in PLAN.items() for _, w, _ in exs}
HELPERS = M.V.HELPERS.replace(M.V.TAG, TAG).replace('нові слова й вправи на них', 'базові дієслова й вправи на них')


# ---------------------------------------------------------------- знайомі слова в текстах
def reading() -> tuple[list[dict], list[str]]:
    """(тексти з новою часткою, дієслова обох пакетів, які є в текстах)."""
    first = {w: (lvl, 0) for w, lvl in BEFORE.items()}
    first |= {w: (k[0], M.LESSONS[k]['module'] if k[0] == 'A2' else 0) for k, exs in PLAN.items() for _, w, _ in exs}
    texts = {t['code']: t for t in K.R.ALL_TEXTS if t['code'] not in K.O.NEW} | {t['code']: t for t in K.N.TEXTS} | K.O.NEW
    ratios, lemmas = [], set()
    for code, t in sorted(texts.items()):
        level = code.split('-')[1]
        module = K.O.MODULE.get(code, t['module'])
        toks = [(w.lower(), k or level != 'A0' and (w.lower() in K.ADDED or K.IN_PHRASE.get(w.lower()) in K.ADDED)) for w, k in K.tokens(code, t)]
        was = round(sum(k for _, k in toks) / len(toks), 3)
        if abs(was - SNAP['known_ratio'][code]) > 0.0005:
            raise SystemExit(f'{code}: частка {was}, у робочій базі {SNAP["known_ratio"][code]} — звірте дані')
        lemmas |= {w for w, _ in toks if w in first}
        now = round(sum(k or w in first and (first[w][0] < level or first[w][0] == level and first[w][1] <= module) for w, k in toks) / len(toks), 3)
        if now != was:
            ratios.append(dict(code=code, was=SNAP['known_ratio'][code], now=now))
    return ratios, sorted(lemmas)


def sql_reading() -> str:
    ratios, lemmas = reading()
    body = K.sql(ratios, lemmas)
    do = body[body.index('do $$'):]
    for old, new in ((K.NAME, NAME_R), (K.NOTE, NOTE), ("l.level_code = 'A1'", "l.level_code in ('A0', 'A1', 'A2')"),
                     ('Немає в уроках A1: % — спершу 20261222_vocab_a1_to20_*.sql', f'Немає в уроках: % — спершу 20261223_core_verbs_a0_a1.sql і {NAME}')):
        if old not in do:
            raise SystemExit(f'gen_reading_known_a1_to20.py змінився: немає «{old}»')
        do = do.replace(old, new)
    return f"""-- =====================================================================
-- Тексти для читання: знайомі слова після базових дієслів A0–A2 · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_core_verbs_a2.py (не редагуйте вручну).
--   * {len(ratios)} текстів — нова частка знайомих слів; {len(lemmas)} дієслів у словничках — позначка «з уроків».
--   * Тексти, переклади й питання не змінюються. Стара версія — у content_versions. Повторний запуск нічого не змінює.
-- Запускати ПІСЛЯ 20261223_core_verbs_a0_a1.sql і {NAME} (порядок — за назвою).
-- Очікуване повідомлення: «Готово: {NAME_R} — …».
-- =====================================================================

{do}"""


# ---------------------------------------------------------------- уроки
def sql() -> str:
    M.HELPERS = HELPERS
    body = M.sql()
    n = len(M.LEVEL)
    start = body.index('\nbegin;\n')
    return f"""-- =====================================================================
-- Базові дієслова в {len(PLAN)} уроках: htjeti в A0 (урок 51) і {n - 1} дієслова в A2 · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_core_verbs_a2.py (не редагуйте вручну).
--   * {n} дієслова зі словника, нових немає; слова — у кінець списку уроку, рівень слова — рівень уроку.
--   * {n} вправи — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Приклади {len(FIX_EXAMPLES)} дієслів — за темою уроку; переклад {len(FIX_UA)} — точніший.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії уроків і слів — у content_versions. Прогрес користувачів не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================
{body[start:]}"""


def review() -> str:
    ratios, _ = reading()
    out = ['# Базові дієслова в уроках A2 і *htjeti* в A0 — для носія мови (2026-12-22)', '',
           'Згенеровано: `python3 -B scripts/gen_core_verbs_a2.py --review <файл>`. Бета: після запуску слова одразу в застосунку. Позначте рядок і напишіть, як краще.', '',
           f'Уроків — {len(PLAN)}, дієслів — {len(M.LEVEL)} (усі вже були у словнику), нових вправ — {len(M.LEVEL)} (замість старих того самого виду).', '',
           '**Що варто глянути:** *htjeti* поруч із *htio bih / htjela bih* в уроці «У кафе»; *maknuti*; *naplaćivati*; '
           '*Zdravom prehranom možete izbjeći povišen tlak*; *Dogovaramo tko ide na godišnji u srpnju*.', '',
           '## Слова', '', '| Урок | Дієслово | Переклад | Вид | Приклади | Слів |', '|---|---|---|---|---|---|']
    for k in PLAN:
        L = M.LESSONS[k]
        for _, w, _ in PLAN[k]:
            exs = FIX_EXAMPLES.get(w, M.EXIST[w]['examples'])
            mark = ' (приклад змінено)' if w in FIX_EXAMPLES else ''
            ua = M.UA[w] + (' (переклад змінено)' if w in FIX_UA else '')
            out.append(f"| {k[0]} · {L['title'].removeprefix('Урок ')} | {w}{mark} | {ua} | {M.EXIST[w]['forms']['aspect']} | {' '.join(exs)} | {len(L['words'])} → {len(L['words']) + len(PLAN[k])} |")
    out += ['', '## Вправи', '', '| Урок | Питання | Відповідь | Варіанти | Замість |', '|---|---|---|---|---|']
    for k in PLAN:
        out += [f"| {k[0]} · {k[1]} | {e['question']} | {e['answer']} | {' · '.join(e['options'] or [])} | {e['old']['question']} |" for e in M.exercises(k)]
    pct = lambda x: f'{x * 100:.1f}'.replace('.', ',') + ' %'  # noqa: E731
    out += ['', '## Тексти для читання: частка знайомих слів', '',
            f'Після дієслів A0, A1 і A2 частка змінилась у {len(ratios)} текстах. Самі тексти не змінювались.', '', '| Текст | Було | Стало |', '|---|---|---|']
    out += [f"| {r['code']} | {pct(r['was'])} | {pct(r['now'])} |" for r in ratios]
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    for w in M.validate():
        print('⚠️ ', w)
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(), encoding='utf-8')
    elif '--stats' in sys.argv:
        rs, ls = reading()
        for r in rs:
            print(f"{r['code']}  {r['was']:.1%} → {r['now']:.1%}")
        print(f'{len(rs)} текстів; дієслова: {", ".join(ls)}')
    elif '--check' in sys.argv or merged_in_main(FIXES / NAME):
        print('Дані правильні; файли не змінено.')
    else:
        (FIXES / NAME).write_text(sql(), encoding='utf-8')
        (FIXES / NAME_R).write_text(sql_reading(), encoding='utf-8')
        SEED.write_text(M.seed_sql(), encoding='utf-8')
        print(NAME, (FIXES / NAME).stat().st_size, NAME_R, (FIXES / NAME_R).stat().st_size)

#!/usr/bin/env python3
"""
Модуль A0.13 «Učenje: prvi koraci»: два уроки географії — «Навчання 6: Країни, столиці й народи» і «Навчання 7: Карта: море, гори, річки».

  python3 -B scripts/gen_a0_geography.py              →  supabase/data_fixes/20270101_2_a0_geography.sql
  python3 -B scripts/gen_a0_geography.py --check      →  лише перевірка даних і частка знайомих слів у діалогах
  python3 -B scripts/gen_a0_geography.py --review F   →  звіт для носія у файл F

Дані — scripts/curriculum_a0_geography_data.py; знімок робочої бази (лише читання) — scripts/curriculum_a0_geography_snapshot.json.
Правила уроку, перевірки й SQL — ті самі, що в уроках 1–5 (scripts/gen_a0_study_module.py): тут лише інші дані.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import curriculum_a0_geography_data as D  # noqa: E402
import gen_a0_study_module as G  # noqa: E402
import reading_lexicon as X  # noqa: E402
from full_lessons import CYR, HELPERS_SQL, q, qj  # noqa: E402
from gen_a0_pets_module import HELPER_TASK  # noqa: E402
from lexeme_checks import merged_in_main  # noqa: E402

NAME = '20270101_2_a0_geography.sql'
OUT = G.ROOT / 'supabase' / 'data_fixes' / NAME
SOURCE = 'claude_curriculum_a0_geography'
FIRST = 6
COUNTRIES = ('češka', 'slovačka', 'rumunjska', 'grčka')      # були лише в модулі ЄС (A2.15); тепер уперше — тут, тож рівень A0

SNAP = json.loads((HERE / 'curriculum_a0_geography_snapshot.json').read_text(encoding='utf-8'))
SNAP['lessons'] = {k: v for k, v in SNAP['lessons'].items() if k not in COUNTRIES}

# Ті самі функції, що в уроках 1–5, — з даними цих уроків
D.PHRASES, D.EXAMPLE_FIXES = [], {}
G.D, G.SNAP, G.SOURCE = D, SNAP, SOURCE
G.AFTER = (2, 3, 4, 5, 6, 7, 9)                                # lib/goals.ts → GOAL_TRACKS.study.A0.after
G.NOTE = 'a0_geography 20270101: уроки географії в модулі A0.13 (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.'
G.KEYS = [(G.MOD, n) for n in range(FIRST, FIRST + len(D.LESSONS))]
G.LESSONS = {k: dict(L, words=[v[0] for v in L['vocab']] + list(L['known'])) for k, L in zip(G.KEYS, D.LESSONS)}
G.NEW = {r['lemma'].lower(): r for r in G.new_lexemes()}


def reading_rows() -> tuple[list[dict], list[str]]:
    errors, rows = [], []
    known = G.tokens_of(w for L in SNAP['a0'] for w, _ in L['words']) | {k.lower() for k in X.KNOWN}
    known |= {w.lower() for L in SNAP['a0'] for w, _ in L['words']} | {w.lower() for L in G.LESSONS.values() for w in L['words']}
    in_lessons = set(SNAP['lessons']) | set(G.NEW) | set(SNAP['existing'])
    for t in D.READING:
        toks = [w.lower() for w in G.WORD.findall(t['body_hr'])]
        gl = {g[0]: g for g in t['gloss']}
        errors += [f"{t['code']}: «{x}» — словничок і текст розходяться" for x in set(toks) ^ set(gl)]
        entries = []
        for form in dict.fromkeys(x for x in toks if x in gl):
            _, lemma, pos, gram, ua = gl[form]
            if not CYR.search(ua) or not CYR.search(pos) or (not gram and form != lemma.lower()):
                errors.append(f"{t['code']}: «{form}» — переклад, частина мови чи підказка")
            entries.append({'form': form, 'lemma': lemma, 'ua': ua, 'lesson': lemma.lower() in in_lessons, 'pos': pos, **({'gram': gram} if gram else {})})
        unknown = [x for x in toks if x in gl and gl[x][1].lower() not in known and gl[x][2] != D.NAME and not gl[x][2].startswith('ім’я')]
        ratio = 1 - len(unknown) / len(toks)
        if ratio < 0.85:
            errors.append(f"{t['code']}: знайомих слів {ratio:.0%}: {unknown}")
        for qu, ans, opts in t['questions']:
            if ans not in opts or len(set(opts)) != 3:
                errors.append(f"{t['code']}: питання «{qu}»")
        if len(t['questions']) != 3 or CYR.search(t['body_hr']) or not CYR.search(t['body_ua']):
            errors.append(f"{t['code']}: 3 питання, мова тексту")
        rows.append(dict(t, glossary=entries, word_count=len(toks), known_ratio=ratio, order=int(t['code'][-3:]),
                         questions=[{'question_ua': a, 'options': c, 'answer': b} for a, b, c in t['questions']]))
    return rows, errors


G.reading_rows = reading_rows


def selfcheck_sql() -> str:
    ids = ', '.join(q(G.lesson_id(k)) for k in G.KEYS)
    words = sum(len(L['words']) for L in G.LESSONS.values())
    return f"""-- Самоперевірка: якщо щось не так — усе відкочується
do $$
declare v_words int; v_new int;
begin
  select count(*) into v_new from public.lexemes where source = {q(SOURCE)} and status = 'PUBLISHED';
  select count(*) into v_words from public.lesson_items where lesson_id in ({ids}) and item_type = 'lexeme';
  if v_new <> {len(G.NEW)} or v_words <> {words} then raise exception 'Слів: нових %, в уроках % (очікувалось {len(G.NEW)} і {words})', v_new, v_words; end if;
  if exists (select 1 from unnest(array[{ids}]::uuid[]) l
     where (select count(*) from public.conversations c where c.lesson_id = l and c.status = 'PUBLISHED') <> 2
        or (select count(*) from public.lesson_items li where li.lesson_id = l and li.item_type = 'exercise' and li.required) <> 15
        or (select count(*) from public.lesson_items li where li.lesson_id = l and li.item_type = 'exercise' and not li.required) <> 2)
     or (select count(*) from public.lessons where unit_id = {q(G.UNIT_ID)} and status = 'PUBLISHED') <> {FIRST - 1 + len(G.KEYS)} then
    raise exception 'Уроки географії: неправильний склад';
  end if;
  if (select count(*) from public.reading_texts where source = {q(SOURCE)}) <> {len(D.READING)} then raise exception 'Немає тексту для читання'; end if;
  raise notice 'Готово: {NAME} — уроків {len(G.KEYS)}, слів %, нових %, текстів {len(D.READING)}', v_words, v_new;
end $$;

commit;
"""


def build(c) -> str:
    tasks: dict = {}
    for r in G.GW.rows(G.writing_d()):
        tasks.setdefault(r['lesson'], []).append(r)
    head = f"""-- =====================================================================
-- Модуль A0.13 «Učenje: prvi koraci»: два уроки географії
-- Згенеровано: python3 -B scripts/gen_a0_geography.py (не редагуйте вручну).
--   * «Навчання 6: Країни, столиці й народи», «Навчання 7: Карта: море, гори, річки»; {len(G.NEW)} нових слів, 1 текст.
--   * Češka, Slovačka, Rumunjska, Grčka, ocean, gora, županija — рівень A0 (вперше вчать тут); стара версія — у content_versions.
--   * Інші уроки, їхні номери й перевірки не змінюються; нічого не видаляється. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;
"""
    lex = G.lexemes_sql().replace('a0_study: переклад, приклад чи рівень слова для модуля A0.13', 'a0_geography: переклад чи рівень слова для уроків географії')
    lex = lex.replace('-- 2. Нові', '-- 1. Нові').replace('-- 2а.', '-- 1а.')
    texts = ['-- 3. Текст для читання']
    for r in reading_rows()[0]:
        texts.append(
            'insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)\n'
            f"values ({q(r['code'])}, 'A0', {q(r['type'])}, 'education', {G.MOD}, {q(r['title'][0])}, {q(r['title'][1])},\n"
            f"        {q(r['body_hr'])},\n        {q(r['body_ua'])},\n        {qj(r['glossary'])},\n        {qj(r['questions'])}, "
            f"{r['word_count']}, {r['known_ratio']:.3f}, {r['order']}, 'PUBLISHED', {q(SOURCE)})\non conflict (code) do nothing;")
    texts.append(f"""insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
select 'reading_text', id, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, {q(G.NOTE)} from public.reading_texts t
 where source = {q(SOURCE)} and not exists (select 1 from public.content_reviews c where c.entity_id = t.id and c.notes = {q(G.NOTE)});
""")
    return '\n'.join([head, HELPERS_SQL, HELPER_TASK, lex, '-- 2. Уроки', *(G.lesson_sql(c, k, tasks[G.lesson_id(k)]) for k in G.KEYS), *texts, selfcheck_sql()])


def review(c) -> str:
    lex = G.lex_map()
    out = ['# Уроки географії A0: країни й народи, карта — для носія мови (2026-12-27)', '',
           'Згенеровано: `python3 -B scripts/gen_a0_geography.py --review <файл>`. Бета: після запуску пакета — одразу в застосунку. Позначте рядок і напишіть, як краще.', '',
           '## Що варто глянути носію', '',
           '1. *gora* — «невисока гора, вкрита лісом» поруч із *planina* «гора / гірський масив»: чи так пояснюємо різницю.',
           '2. *zemljopis* як назва уроку (у школі кажуть і *geografija*).',
           '3. *visok je 1831 metar* — узгодження після числа на 1.',
           '4. *Sat zemljopisa* — назва діалогу; *Tko je odakle?* — чи природно.', '']
    for k in G.KEYS:
        L = G.LESSONS[k]
        out += [f"## Навчання {k[1]}: {L['title'][0]} / {L['title'][1]}", '', f"Граматика: {L['grammar']}.", '', '| Слово | Переклад | Приклад |', '|---|---|---|']
        for w in L['words']:
            r = G.NEW.get(w.lower())
            out.append(f"| {w}{'' if r else ' (уже в словнику)'} | {lex[w.lower()][1]} | {r['examples'][0] if r else ''} |")
        for t_ua, t_hr, turns in L['scenes']:
            out += ['', f'### {t_hr} — {t_ua}', '', *(f'- **{sp}:** {hr} — {ua}' for sp, hr, ua in turns)]
        out += ['', '### Вправи', '', '| Тип | Питання | Відповідь | Варіанти |', '|---|---|---|---|']
        out += [f"| {e['type']} | {e['question']} | {e['answer']} | {' · '.join(e['options'] or [])} |" for e in c.lesson_exercises(k)]
        out += ['', f"**Письмо.** {L['write']['situation']} Зразки: {' / '.join(L['write']['models'])}", '',
                f"**Переказ.** «{L['mediation']['source'].replace(chr(10), ' / ')}» → {L['mediation']['models'][0]}", '']
    for r in reading_rows()[0]:
        out += [f"## Текст {r['code']}: {r['title'][0]} / {r['title'][1]}", '', r['body_hr'].replace('\n', '  \n'), '', '> ' + r['body_ua'].replace('\n', '  \n> '), '']
    return '\n'.join(out)


if __name__ == '__main__':
    course = G.build_course()
    errs, warns = G.validate(course)
    for w in warns:
        print('⚠️ ', w)
    if errs:
        raise SystemExit('\n'.join(errs))
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(course), encoding='utf-8')
    elif '--check' in sys.argv or merged_in_main(OUT):
        print('Дані правильні; файли не змінено.')
    else:
        OUT.write_text(build(course), encoding='utf-8')
        print(OUT.relative_to(G.ROOT), OUT.stat().st_size)

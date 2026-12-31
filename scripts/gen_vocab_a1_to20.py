#!/usr/bin/env python3
"""
Нові слова в уроках A1 (до 20 на урок) · 2026-12-22. Пакет P: m01_m03 (A1.1–A1.3), m04_m07 (A1.4–A1.7), m08_m10 (A1.8–A1.10), m11_m13 (A1.11–A1.13 і урок 85).

  python3 -B scripts/gen_vocab_a1_to20.py P            →  supabase/data_fixes/20261222_vocab_a1_to20_P.sql
                                                          scripts/dev/seed/seed_vocab_a1_to20_P.sql (наявні слова робочої бази — лише локально / CI)
  python3 -B scripts/gen_vocab_a1_to20.py P --check    →  лише перевірка даних
  python3 -B scripts/gen_vocab_a1_to20.py P --review F →  звіт для носія у файл F

Дані — scripts/vocab_a1_to20_P_data.py; знімок робочої бази (лише читання) — scripts/vocab_a1_to20_P_snapshot.json.
Слова — у кінець списку слів уроку; друге слово з такою самою лемою — «kod|preposition» (lexeme_lookup.py). 1–4 вправи на слова — нові на місці старих того самого виду (старі — DEPRECATED);
яку саме замінити — третє поле в EX (лема старої вправи; без нього — перша того самого виду); діалоги, решта вправ і їхня кількість (15) — без змін. SQL уже в main — не перезаписується.
"""
from __future__ import annotations

import importlib
import json
import random
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from full_lessons import STOP_UA, fold_ua, q, qj, shuffled, typable, uid  # noqa: E402
from lexeme_checks import check_example, check_generated, labels_sql, merged_in_main, normalize, vocab_type_for  # noqa: E402
from lexeme_lookup import LOOKUP_SQL, is_new_word, lemma_of, with_keys, word_key  # noqa: E402

PACKS = {'m01_m03': 'A1.1–A1.3', 'm04_m07': 'A1.4–A1.7', 'm08_m10': 'A1.8–A1.10', 'm11_m13': 'A1.11–A1.13 і 85'}
PACK = sys.argv[1] if len(sys.argv) > 1 else ''
if PACK not in PACKS:
    raise SystemExit(f'Вкажіть пакет: {", ".join(PACKS)}')
D = importlib.import_module(f'vocab_a1_to20_{PACK}_data')
MODULES = PACKS[PACK]
ROOT = HERE.parent
NAME = f'20261222_vocab_a1_to20_{PACK}.sql'
OUT = ROOT / 'supabase' / 'data_fixes' / NAME
SEED = ROOT / 'scripts' / 'dev' / 'seed' / f'seed_vocab_a1_to20_{PACK}.sql'
SNAP = json.loads((HERE / f'vocab_a1_to20_{PACK}_snapshot.json').read_text(encoding='utf-8'))
TAG = 'vocab_a1_to20 ' + PACK.replace('_', '–')
SOURCE = 'claude_vocab_a1_to20' + ('' if PACK == 'm01_m03' else '_' + PACK)
TARGET = 20
POS = {'n': 'noun', 'v': 'verb', 'adj': 'adjective', 'adv': 'adverb', 'pron': 'pronoun', 'ph': 'phrase',
       'prep': 'preposition', 'conj': 'conjunction', 'part': 'particle', 'num': 'number', 'intj': 'interjection'}
KIND = {'meaning': ('multiple_choice', 'Що означає'), 'choose': ('multiple_choice', 'Як хорватською'), 'type': ('type_answer', 'Напишіть')}

LESSONS = {L['n']: L for L in SNAP['lessons']}
TAKEN = SNAP['taken']
EXIST = {e['lemma']: e for e in SNAP['existing']}


def rows() -> list[dict]:
    out = []
    for vocab in D.NEW.values():
        for v in vocab:
            lemma, ua, pos, code, example = v[:5]
            aspect, _, pair = code.partition(':')
            forms = {} if not code else ({'aspect': aspect, **({'pair': pair} if pair else {})} if pos == 'v' else {'gender': code})
            out.append(dict(lemma=lemma, normalized=normalize(lemma), ukrainian_translation=ua, part_of_speech=POS[pos], cefr='A1',
                            vocabulary_type=vocab_type_for(POS[pos]), forms=forms, examples=[example],
                            register=v[6] if len(v) > 6 else 'standard', regionality='general', usage_tags=list(v[5]) if len(v) > 5 else []))
    return with_keys(out, normalize)


NEW = rows()
UA = {k: v[1] for k, v in TAKEN.items()}
UA |= {e['lemma'].lower(): e['ua'] for e in SNAP['existing']}
UA |= {word_key(r).lower(): r['ukrainian_translation'] for r in NEW}


def added(n: int) -> list[str]:
    return [v[0] for v in D.NEW.get(n, [])] + D.EXISTING.get(n, [])


def tokens(word: str) -> set[str]:
    return {t for t in fold_ua(UA[word.lower()]).split() if t not in STOP_UA and len(t) > 2}


def exercises(n: int) -> list[dict]:
    L = LESSONS[n]
    words = [w for w, _ in L['words']] + added(n)
    left = list(L['exercises'])
    out = []
    for kind, word, *instead in D.EX.get(n, []):
        etype, prefix = KIND[kind]
        old = next((e for e in left if e['type'] == etype and e['question'].startswith(prefix) and (not instead or e['lemma'] == instead[0])), None)
        if old is None:
            raise SystemExit(f'урок {n}: немає старої вправи {kind} {instead}')
        left.remove(old)
        ua, options = UA[word.lower()], None
        if etype == 'multiple_choice':
            pool = [w for w in words if lemma_of(w).lower() != lemma_of(word).lower() and w not in D.AVOID.get(word, ())]
            random.Random(f'{TAG}:{n}:{word}').shuffle(pool)
            wrong: list[str] = []
            for w in pool:
                if len(wrong) < 3 and not tokens(w) & tokens(word) and not any(tokens(w) & tokens(o) for o in wrong):
                    wrong.append(w)
            shown = [lemma_of(w) for w in (word, *wrong)] if kind == 'choose' else [ua, *[UA[w.lower()] for w in wrong]]
            options = shuffled(shown, f'{TAG}:{n}:{word}')
        lemma = lemma_of(word)
        question = {'meaning': f'Що означає «{lemma}»?', 'choose': f'Як хорватською «{ua}»?', 'type': f'Напишіть хорватською: «{ua}»'}[kind]
        out.append(dict(id=uid('exercise_a1to20', L['id'], old['id']), old=old, type=etype, kind=kind, word=word, question=question,
                        answer=ua if kind == 'meaning' else lemma, options=options))
    return out


def validate() -> list[str]:
    errors, warnings = check_generated(NEW, merged_in_main(OUT), {k: v[2] for k, v in TAKEN.items()})
    new_keys = [word_key(r).lower() for r in NEW] + [w for ws in D.EXISTING.values() for w in ws]
    errors += [f'«{w}» уже є в уроці {TAKEN[w][2]}' for w in new_keys if w in TAKEN]
    errors += [f'«{w}» двічі в пакеті' for w in set(new_keys) if new_keys.count(w) > 1]
    if {w for ws in D.EXISTING.values() for w in ws} != set(EXIST):
        errors.append('EXISTING і знімок наявних слів не збігаються')
    # той самий переклад, що в слова з уроку під іншою лемою, — дубль за змістом
    by_ua: dict[str, list[str]] = {}
    for w, (lemma, ua, _where) in TAKEN.items():
        for part in ua.replace(' / ', ';').split(';'):
            by_ua.setdefault(fold_ua(part), []).append(lemma)
    for w in new_keys:
        for part in UA[w].replace(' / ', ';').split(';'):
            if by_ua.get(fold_ua(part)):
                warnings.append(f'{w}: переклад «{part.strip()}» такий самий, як у {by_ua[fold_ua(part)]}')
    for lemma, s in D.FIX_EXAMPLES.items():
        errors += [f'{lemma}: {m}' for m in check_example(lemma, s, strict_lemma=True)]
    for n in sorted(set(D.NEW) | set(D.EXISTING)):
        k, total = len(added(n)), len(LESSONS[n]['words']) + len(added(n))
        if total > getattr(D, 'TARGETS', {}).get(n, TARGET):
            errors.append(f'урок {n}: {total} слів')
        lemmas = [lemma_of(w).lower() for w in [*(w for w, _ in LESSONS[n]['words']), *added(n)]]
        if len(set(lemmas)) != len(lemmas):
            errors.append(f'урок {n}: однакові слова {sorted({w for w in lemmas if lemmas.count(w) > 1})} — рознесіть по уроках')
        exs = exercises(n)
        if not 1 <= len(exs) <= 4 or len(exs) > k:
            errors.append(f'урок {n}: вправ {len(exs)} на {k} слів')
        for e in exs:
            if e['word'] not in added(n):
                errors.append(f'урок {n}: вправа на «{e["word"]}», якого пакет не додає')
            if e['options'] is not None and (len(set(e['options'])) != 4 or e['answer'] not in e['options']):
                errors.append(f'урок {n}: варіанти «{e["word"]}» {e["options"]}')
            if e['kind'] != 'meaning':
                same = [w for w in UA if w != e['word'].lower() and fold_ua(UA[w]) == fold_ua(UA[e['word'].lower()])]
                if same or (e['kind'] == 'type' and not typable(e['answer'])):
                    errors.append(f'урок {n}: «{e["word"]}» — інша правильна відповідь {same} або задовге')
    if errors:
        raise SystemExit('ПОМИЛКИ:\n' + '\n'.join(errors))
    return warnings


HELPERS = LOOKUP_SQL + f"""
-- Допоміжні функції (тимчасові)
-- слова — у кінець уроку; стара версія уроку — у content_versions. false — уже зроблено
create or replace function pg_temp.add_words(p_lesson uuid, p_title text, p_words text[]) returns boolean language plpgsql as $f$
declare w text; v_pos int;
begin
  if not exists (select 1 from public.lessons where id = p_lesson and title_ua = p_title and status = 'PUBLISHED') then
    raise exception 'Немає уроку «%» — звірте базу', p_title;
  end if;
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = p_lesson and change_reason = {q(TAG + ': стара версія')}) then
    return false;
  end if;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         {q(TAG + ': стара версія')}
    from public.lessons l where l.id = p_lesson;
  select max(order_index) into v_pos from public.lesson_items where lesson_id = p_lesson;
  foreach w in array p_words loop
    v_pos := v_pos + 1;
    insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', pg_temp.lexeme(w), v_pos, 'vocabulary');
  end loop;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', p_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb,
          {q(TAG + ': нові слова й вправи на них. Бета, потрібна перевірка носієм.')});
  return true;
end $f$;

-- вправа — нова на місці старої того самого виду; стара — DEPRECATED
create or replace function pg_temp.swap_ex(p_lesson uuid, p_old uuid, p_new uuid, p_type text, p_question text, p_answer text, p_options jsonb, p_lemma text)
returns void language plpgsql as $f$
declare v_n int;
begin
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, lexeme_id)
  select p_new, p_type, p_question, p_answer, p_options, e.level, e.order_index, 'PUBLISHED', pg_temp.lexeme(p_lemma)
    from public.exercises e where e.id = p_old and e.exercise_type = p_type;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Немає вправи % (%) — звірте базу', p_old, p_type; end if;
  update public.lesson_items set item_id = p_new where lesson_id = p_lesson and item_type = 'exercise' and item_id = p_old;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Вправи % немає в уроці — звірте базу', p_old; end if;
  update public.exercises set status = 'DEPRECATED' where id = p_old
     and not exists (select 1 from public.lesson_items x where x.item_type = 'exercise' and x.item_id = p_old);
end $f$;
"""


def lexeme_sql() -> list[str]:
    out = ['-- 1. Нові слова']
    for r in NEW:
        cols, vals = labels_sql(r, q)
        out.append('insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source' + cols + ')\n'
                   f"select {q(r['lemma'])}, {q(r['normalized'])}, {q(r['ukrainian_translation'])}, {q(r['part_of_speech'])}, 'A1', {q(r['vocabulary_type'])}, "
                   f"{qj(r['forms'])}, {qj(r['examples'])}, 'PUBLISHED', {q(SOURCE)}{vals}\n"
                   f" where {is_new_word(r)};")
    data = [dict(lemma=w, example=D.FIX_EXAMPLES.get(w)) for w in EXIST]
    out.append(f"""
-- 2. Наявні слова, які тепер учать в A1: рівень A1; у частини приклад був не реченням. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset({qj(data)}) as t(lemma text, example text) loop
    v_id := pg_temp.lexeme(r.lemma);
    if exists (select 1 from public.lexemes where id = v_id and cefr = 'A1' and (r.example is null or examples = jsonb_build_array(r.example))) then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), {q(TAG + ': рівень A1 / приклад — стара версія')} from public.lexemes l where l.id = v_id;
    update public.lexemes set cefr = 'A1', examples = case when r.example is null then examples else jsonb_build_array(r.example) end,
           version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;
""")
    return out


def sql() -> str:
    ns = sorted(set(D.NEW) | set(D.EXISTING))
    n_ex = sum(len(exercises(n)) for n in ns)
    n_words = sum(len(added(n)) for n in ns)
    out = [f"""-- =====================================================================
-- Нові слова в {len(ns)} уроках {MODULES} (до {TARGET} на урок) · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_vocab_a1_to20.py {PACK} (не редагуйте вручну).
--   * {len(NEW)} нових слів і {len(EXIST)} наявних, яких не було в уроках; слова — у кінець списку уроку.
--   * {n_ex} вправ — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії уроків і слів — у content_versions. Прогрес користувачів не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;
""", HELPERS, *lexeme_sql(), '-- 3. Уроки']
    for n in ns:
        L = LESSONS[n]
        s = ['do $$', f"declare v_lesson constant uuid := {q(L['id'])};", 'begin',
             f"  if not pg_temp.add_words(v_lesson, {q(L['title'])}, array[{', '.join(q(w) for w in added(n))}]) then return; end if;"]
        for e in exercises(n):
            s.append(f"  perform pg_temp.swap_ex(v_lesson, {q(e['old']['id'])}, {q(e['id'])}, {q(e['type'])}, {q(e['question'])}, {q(e['answer'])}, "
                     f"{'null' if e['options'] is None else qj(e['options'])}, {q(e['word'])});")
        out.append('\n'.join([*s, 'end $$;', '']))
    counts = ', '.join(f"({q(LESSONS[n]['id'])}::uuid, {len(LESSONS[n]['words']) + len(added(n))})" for n in ns)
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
  if (select count(*) from public.lexemes where source = {q(SOURCE)} and status = 'PUBLISHED' and cefr = 'A1') < {len(NEW)} then
    raise exception 'Не всі нові слова додано';
  end if;
  raise notice 'Готово: {NAME} — уроків {len(ns)}, слів {n_words} (нових {len(NEW)}), вправ {n_ex}';
end $$;

commit;
""")
    return '\n'.join(out)


def seed_sql() -> str:
    out = ['-- Слова робочої бази (2026-12-22), яких немає в пакетах: лише для локальної / CI бази. Для ' + NAME, '']
    for e in SNAP['existing']:
        tags = ', '.join(q(t) for t in e['tags'])
        out.append('insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)\n'
                   f"select {q(e['id'])}, {q(lemma_of(e['lemma']))}, {q(normalize(lemma_of(e['lemma'])))}, {q(e['ua'])}, {q(e['pos'])}, {q(e['cefr'])}, {q(e['vtype'])}, {qj(e['forms'])}, "
                   f"{qj(e['examples'])}, 'standard', 'general', array[{tags}]::text[], 'PUBLISHED'\n"
                   f" where not exists (select 1 from public.lexemes where lower(lemma) = {q(lemma_of(e['lemma']).lower())} and part_of_speech = {q(e['pos'])});")
    return '\n'.join(out) + '\n'


def review(warnings: list[str]) -> str:
    ns = sorted(set(D.NEW) | set(D.EXISTING))
    by = {word_key(r): r for r in NEW}
    out = [f'# {MODULES}: нові слова в уроках — для носія мови (2026-12-22)', '',
           f'Згенеровано: `python3 -B scripts/gen_vocab_a1_to20.py {PACK} --review <файл>`. Бета: після запуску слова одразу в застосунку. Позначте рядок і напишіть, як краще.', '',
           f'Уроків — {len(ns)}, нових слів — {len(NEW)}, наявних у словнику — {len(EXIST)}, нових вправ — {sum(len(exercises(n)) for n in ns)} (замість старих того самого виду).', '', '## Слова']
    for n in ns:
        L = LESSONS[n]
        out += ['', f"### {L['title']} ({len(L['words'])} → {len(L['words']) + len(added(n))})", '', '| Слово | Переклад | Рід / вид | Приклад | Мітки |', '|---|---|---|---|---|']
        for w in added(n):
            r = by.get(w)
            f = r['forms'] if r else EXIST[w]['forms']
            ex = r['examples'][0] if r else D.FIX_EXAMPLES.get(w, EXIST[w]['examples'][0])
            tags = ([r['register']] if r['register'] != 'standard' else []) + r['usage_tags'] if r else EXIST[w]['tags']
            out.append(f"| {w}{'' if r else ' (уже в словнику)'} | {UA[w.lower()]} | {f.get('gender') or f.get('aspect') or ''} | {ex} | {', '.join(tags)} |")
    out += ['', '## Вправи', '', '| Урок | Питання | Відповідь | Варіанти | Замість |', '|---|---|---|---|---|']
    for n in ns:
        for e in exercises(n):
            out.append(f"| {n} | {e['question']} | {e['answer']} | {' · '.join(e['options'] or [])} | {e['old']['question']} |")
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    warns = validate()
    for w in warns:
        print('⚠️ ', w)
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(warns), encoding='utf-8')
    elif '--check' in sys.argv or merged_in_main(OUT):
        print('Дані правильні; файли не змінено.')
    else:
        OUT.write_text(sql(), encoding='utf-8')
        SEED.write_text(seed_sql(), encoding='utf-8')
        print(OUT.relative_to(ROOT), OUT.stat().st_size, SEED.relative_to(ROOT))

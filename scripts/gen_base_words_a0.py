#!/usr/bin/env python3
"""
Слова бази A0 — в уроки A0 · 2026-12-31 (файл 20270109_1). 63 слова й вирази в 32 уроках; 6 слів, які раніше вчили в A1, у списках A1 замінено новими.

  python3 -B scripts/gen_base_words_a0.py             →  supabase/data_fixes/20270109_1_base_words_a0.sql
  python3 -B scripts/gen_base_words_a0.py --check     →  лише перевірка даних
  python3 -B scripts/gen_base_words_a0.py --review F  →  звіт для носія у файл F

Дані — scripts/base_words_a0_data.py; знімок робочої бази (лише читання) — scripts/base_words_a0_snapshot.json.
Вправ в уроці лишається 15: нові — на місці старих того самого виду (старі — DEPRECATED). Діалоги не змінюються.
SQL уже в main — не перезаписується.
"""
from __future__ import annotations

import json
import random
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import base_words_a0_data as D  # noqa: E402
from full_lessons import STOP_UA, fold_ua, q, qj, shuffled, typable, uid  # noqa: E402
from lexeme_checks import check_example, check_generated, labels_sql, merged_in_main, normalize, vocab_type_for  # noqa: E402
from lexeme_lookup import LOOKUP_SQL, is_new_word, lemma_of, lexeme_ids, with_keys, word_key, write_sql  # noqa: E402

ROOT = HERE.parent
NAME = '20270109_1_base_words_a0.sql'
OUT = ROOT / 'supabase' / 'data_fixes' / NAME
SNAP = json.loads((HERE / 'base_words_a0_snapshot.json').read_text(encoding='utf-8'))
TAG = 'base_words_a0 2026-12-31'
SOURCE = 'claude_base_words_a0'
BASE_BEFORE, BASE_AFTER = 649, 668
MAX_WORDS = 25
# Вирази, які разом із цим пакетом стають базою A0 (решта слів пакета вже позначена)
NEW_BASE = ['treba mi', 'nema veze', 'još jednom', 'samo trenutak', 'imam pitanje', 'pola sata', 'tko je zadnji']
POS = {'n': 'noun', 'v': 'verb', 'adj': 'adjective', 'adv': 'adverb', 'ph': 'phrase', 'prep': 'preposition', 'conj': 'conjunction', 'part': 'particle'}
KIND = {'meaning': ('multiple_choice', 'Що означає'), 'choose': ('multiple_choice', 'Як хорватською'), 'type': ('type_answer', 'Напишіть'),
        'gap': ('fill_in_the_blank', '')}
LESSONS = {(L['lvl'], L['n']): L for L in SNAP['lessons']}


def rows() -> list[dict]:
    out = []
    for level, words in D.NEW.items():
        for lemma, ua, pos, code, example in words:
            aspect, _, pair = code.partition(':')
            forms = {} if not code else {'aspect': aspect, 'pair': pair} if pos == 'v' else {'gender': code}
            out.append(dict(lemma=lemma, normalized=normalize(lemma), ukrainian_translation=ua, part_of_speech=POS[pos], cefr=level,
                            vocabulary_type=vocab_type_for(POS[pos]), forms=forms, examples=[example],
                            register='standard', regionality='general', usage_tags=[]))
    return with_keys(out, normalize)


NEW = rows()
UA = {w: ua for L in SNAP['lessons'] for w, ua in L['words']}
UA |= {w: v[0] for w, v in SNAP['existing'].items()}
UA |= {word_key(r): r['ukrainian_translation'] for r in NEW}


def final_words(key) -> list[str]:
    """Список слів уроку після пакета."""
    level, n = key
    swap = dict(D.REPLACE.get(n, [])) if level == 'A1' else {}
    return [swap.get(w, w) for w, _ in LESSONS[key]['words']] + (D.WORDS.get(n, []) if level == 'A0' else [])


def tokens(word: str) -> set[str]:
    return {t for t in fold_ua(UA[word]).split() if t not in STOP_UA and len(t) > 2}


def exercises(key) -> list[dict]:
    level, n = key
    L = LESSONS[key]
    left, out = list(L['exercises']), []
    for kind, word, instead, *gap in D.EX[level].get(n, []):
        etype, prefix = KIND[kind]
        old = next((e for e in left if e[1] == etype and e[2].startswith(prefix) and e[4] == instead), None)
        if old is None:
            raise SystemExit(f'{level} {n}: немає старої вправи {kind} «{instead}»')
        left.remove(old)
        ua, lemma, options = UA[word], lemma_of(word), None
        question = {'meaning': f'Що означає «{lemma}»?', 'choose': f'Як хорватською «{ua}»?', 'type': f'Напишіть хорватською: «{ua}»'}.get(kind)
        answer = ua if kind == 'meaning' else lemma
        seed = f'{TAG}:{level}:{n}:{word}'
        if kind == 'gap':
            question, choices = gap
            answer, options = choices[0], shuffled(choices, seed)
        elif etype == 'multiple_choice':
            pool = [w for w in final_words(key) if lemma_of(w) != lemma and w not in D.AVOID.get(word, ())]
            random.Random(seed).shuffle(pool)
            wrong: list[str] = []
            for w in pool:
                if len(wrong) < 3 and not tokens(w) & tokens(word) and not any(tokens(w) & tokens(o) for o in wrong):
                    wrong.append(w)
            options = shuffled([lemma_of(w) if kind == 'choose' else UA[w] for w in (word, *wrong)], seed)
        out.append(dict(id=uid('exercise_base_a0', L['id'], old[0]), old=old, type=etype, kind=kind, word=word, question=question, answer=answer, options=options))
    return out


def validate() -> list[str]:
    errors, warnings = check_generated(NEW, merged_in_main(OUT), {})
    added = [w for ws in D.WORDS.values() for w in ws]
    fresh = {w for w in map(word_key, NEW)}
    errors += [f'«{w}» двічі в пакеті' for w in set(added) if added.count(w) > 1]
    if set(added) - fresh != set(SNAP['existing']):
        errors.append('слова пакета і знімок наявних слів не збігаються')
    for w in fresh:
        if lemma_of(w).lower() in SNAP['lexicon'] and '|' not in w:
            errors.append(f'«{w}» уже є в словнику')
    for lemma, examples in D.FIX_EXAMPLES.items():
        errors += [f'{lemma}: {m}' for s in examples for m in check_example(lemma, s, strict_lemma=True)]
    for n, pairs in D.REPLACE.items():
        listed = [w for w, _ in LESSONS['A1', n]['words']]
        errors += [f'A1 {n}: «{old}» немає в списку або не додано в A0' for old, _ in pairs if old not in listed or old not in added]
    for key in LESSONS:
        words, exs = final_words(key), exercises(key)
        if len(words) > MAX_WORDS or len({lemma_of(w).lower() for w in words}) != len(words):
            errors.append(f'{key}: слів {len(words)} або є однакові')
        if not 1 <= len(exs) <= 4:
            errors.append(f'{key}: вправ {len(exs)}')
        for e in exs:
            if e['word'] not in words:
                errors.append(f'{key}: вправа на «{e["word"]}», якого немає в уроці')
            if e['options'] is not None and (len(set(e['options'])) != 4 or e['answer'] not in e['options']):
                errors.append(f'{key}: варіанти «{e["word"]}» {e["options"]}')
            if e['kind'] == 'gap' and e['question'].count('___') != 1:
                errors.append(f'{key}: у реченні має бути один пропуск')
            if e['kind'] == 'choose':
                same = [w for w in words if w != e['word'] and fold_ua(UA[w]) == fold_ua(UA[e['word']]) and lemma_of(w) in e['options']]
                errors += [f'{key}: «{e["word"]}» — інша правильна відповідь {same}'] if same else []
            if e['kind'] == 'type':
                mine = {fold_ua(p) for p in UA[e['word']].replace(' / ', ';').split(';')}
                same = [w for w, ua in SNAP['lexicon'].items() if w != e['word'] and mine & {fold_ua(p) for p in ua.replace(' / ', ';').split(';')}]
                if same or not typable(e['answer']):
                    errors.append(f'{key}: «Напишіть» {e["word"]} — інша правильна відповідь {same} або задовге')
    if errors:
        raise SystemExit('ПОМИЛКИ:\n' + '\n'.join(errors))
    return warnings


HELPERS = LOOKUP_SQL + f"""
-- Допоміжні функції (тимчасові)
-- урок ще не змінено → стара версія в content_versions, копія складу в backup; false — уже зроблено
create or replace function pg_temp.open_lesson(p_lesson uuid, p_title text) returns boolean language plpgsql as $f$
begin
  if not exists (select 1 from public.lessons where id = p_lesson and title_ua = p_title and status = 'PUBLISHED') then
    raise exception 'Немає уроку «%» — звірте базу', p_title;
  end if;
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = p_lesson and change_reason = {q(TAG + ': стара версія')}) then
    return false;
  end if;
  insert into backup.lesson_items_base_words_20270109 select li.* from public.lesson_items li where li.lesson_id = p_lesson on conflict (id) do nothing;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         {q(TAG + ': стара версія')}
    from public.lessons l where l.id = p_lesson;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', p_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, {q(TAG + ': слова бази A0 й вправи на них. Бета, потрібна перевірка носієм.')});
  return true;
end $f$;

-- слова — у кінець уроку
create or replace function pg_temp.add_words(p_lesson uuid, p_words text[]) returns void language plpgsql as $f$
declare v_pos int;
begin
  select max(order_index) into v_pos from public.lesson_items where lesson_id = p_lesson;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill)
  select p_lesson, 'lexeme', pg_temp.lexeme(w), v_pos + i, 'vocabulary' from unnest(p_words) with ordinality as t(w, i);
end $f$;

-- слово — на місці іншого
create or replace function pg_temp.swap_word(p_lesson uuid, p_old text, p_new text) returns void language plpgsql as $f$
declare v_n int;
begin
  update public.lesson_items set item_id = pg_temp.lexeme(p_new) where lesson_id = p_lesson and item_type = 'lexeme' and item_id = pg_temp.lexeme(p_old);
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Слова «%» немає в уроці — звірте базу', p_old; end if;
end $f$;

-- вправа — нова на місці старої того самого виду; стара — DEPRECATED
create or replace function pg_temp.swap_ex(p_lesson uuid, p_old uuid, p_new uuid, p_type text, p_question text, p_answer text, p_options jsonb, p_word text)
returns void language plpgsql as $f$
declare v_n int;
begin
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, lexeme_id)
  select p_new, p_type, p_question, p_answer, p_options, e.level, e.order_index, 'PUBLISHED', pg_temp.lexeme(p_word)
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


def sql() -> str:
    n_words, n_ex = sum(map(len, D.WORDS.values())), sum(len(exercises(k)) for k in LESSONS)
    n_swap = sum(map(len, D.REPLACE.values()))
    n_new = {lv: len(v) for lv, v in D.NEW.items()}
    out = [f"""-- =====================================================================
-- Слова бази A0 — в уроки A0 · 2026-12-31
-- Згенеровано: python3 -B scripts/gen_base_words_a0.py (не редагуйте вручну).
--   * {n_words} слова й вирази (u, na, misliti, treba mi…) — у кінець списків {len(D.WORDS)} уроків A0; з них {n_new['A0']} нових у словнику.
--   * {n_swap} слів, які тепер учать в A0, у списках {len(D.REPLACE)} уроків A1 замінено новими словами за темою (у діалогах вони лишаються).
--   * {n_ex} вправ — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * База A0: {BASE_BEFORE} → {BASE_AFTER}. Рівень слова (cefr) — за першим уроком.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії — у content_versions, склад уроків — у backup. Прогрес людей не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;

create table if not exists backup.lesson_items_base_words_20270109 (like public.lesson_items including defaults);
do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'lesson_items_base_words_20270109_pkey') then
    alter table backup.lesson_items_base_words_20270109 add constraint lesson_items_base_words_20270109_pkey primary key (id);
  end if;
end $$;
revoke all on backup.lesson_items_base_words_20270109 from anon, authenticated;
""", HELPERS, '-- 1. Нові слова']
    for r in NEW:
        cols, vals = labels_sql(r, q)
        base = "'A0'" if r['cefr'] == 'A0' else 'null'
        out.append('insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level' + cols + ')\n'
                   f"select {q(r['lemma'])}, {q(r['normalized'])}, {q(r['ukrainian_translation'])}, {q(r['part_of_speech'])}, {q(r['cefr'])}, {q(r['vocabulary_type'])}, "
                   f"{qj(r['forms'])}, {qj(r['examples'])}, 'PUBLISHED', {q(SOURCE)}, {base}{vals}\n where {is_new_word(r)};")
    data = [dict(word=w, examples=e) for w, e in D.FIX_EXAMPLES.items()]
    out.append(f"""
-- 2. Приклади {len(data)} наявних слів. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset({qj(data)}) as t(word text, examples jsonb) loop
    v_id := pg_temp.lexeme(r.word);
    if exists (select 1 from public.lexemes where id = v_id and examples = r.examples) then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), {q(TAG + ': приклад — стара версія')} from public.lexemes l where l.id = v_id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lexeme', v_id, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, {q(TAG + ': новий приклад. Бета, потрібна перевірка носієм.')});
    update public.lexemes set examples = r.examples, version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;

-- 3. Уроки""")
    for key, L in LESSONS.items():
        level, n = key
        s = ['do $$', f"declare v_lesson constant uuid := {q(L['id'])};", 'begin',
             f"  if not pg_temp.open_lesson(v_lesson, {q(L['title'])}) then return; end if;"]
        if level == 'A0':
            s.append(f"  perform pg_temp.add_words(v_lesson, array[{', '.join(q(w) for w in D.WORDS[n])}]);")
        else:
            s += [f"  perform pg_temp.swap_word(v_lesson, {q(a)}, {q(b)});" for a, b in D.REPLACE[n]]
        for e in exercises(key):
            s.append(f"  perform pg_temp.swap_ex(v_lesson, {q(e['old'][0])}, {q(e['id'])}, {q(e['type'])}, {q(e['question'])}, {q(e['answer'])}, "
                     f"{'null' if e['options'] is None else qj(e['options'])}, {q(e['word'])});")
        out.append('\n'.join([*s, 'end $$;', '']))
    counts = ', '.join(f"({q(L['id'])}::uuid, {len(final_words(k))})" for k, L in LESSONS.items())
    out.append(f"""-- 4. База A0 і рівень слів (за першим уроком; стара версія — у content_versions)
update public.lexemes set base_level = 'A0' where id in ({lexeme_ids(NEW_BASE)}) and base_level is distinct from 'A0';
do $$ begin perform ops.sync_lexeme_levels({q(TAG)}); end $$;

-- 5. Самоперевірка
do $$
declare v_base int;
begin
  if exists (select 1 from (values {counts}) t(id, n)
              where (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'lexeme') <> t.n
                 or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'exercise' and li.required) <> 15) then
    raise exception 'Кількість слів або вправ в уроках не та, що очікувалась';
  end if;
  if exists (select 1 from unnest(array[{', '.join(q(w) for ws in D.WORDS.values() for w in ws)}]) w
              where not exists (select 1 from public.lexemes x where x.id = pg_temp.lexeme(w) and x.cefr = 'A0' and x.base_level = 'A0')) then
    raise exception 'Не всі слова пакета — рівень A0 і база A0';
  end if;
  select count(*) into v_base from public.lexemes where base_level = 'A0' and status = 'PUBLISHED';
  if v_base <> {BASE_AFTER} then raise exception 'У базі A0 % слів, а не {BASE_AFTER}', v_base; end if;
  raise notice 'Готово: {NAME} — уроків {len(LESSONS)}, слів {n_words} + {n_swap} замін (нових у словнику {len(NEW)}), вправ {n_ex}, база A0: %', v_base;
end $$;

commit;
""")
    return '\n'.join(out)


def review() -> str:
    by = {word_key(r): r for r in NEW}
    n_ex = sum(len(exercises(k)) for k in LESSONS)
    out = ['# Слова бази A0 в уроках A0 — для носія мови (2026-12-31)', '',
           'Згенеровано: `python3 -B scripts/gen_base_words_a0.py --review <файл>`. Бета: після запуску слова одразу в застосунку. Позначте рядок і напишіть, як краще.', '',
           f'63 слова й вирази в 32 уроках A0, 6 нових слів у 5 уроках A1, {n_ex} нових вправ на місці старих того самого виду.', '',
           '## Нові слова у словнику (18)', '', '| Слово | Переклад | Приклад |', '|---|---|---|']
    out += [f"| {r['lemma']} | {r['ukrainian_translation']} | {r['examples'][0]} |" for r in NEW]
    out += ['', '## Нові приклади наявних слів', '', '| Слово | Приклад |', '|---|---|'] + [f"| {w} | {' '.join(e)} |" for w, e in D.FIX_EXAMPLES.items()]
    out += ['', '## Уроки', '', '| Урок | Слів | Додано (* — нове у словнику) |', '|---|---:|---|']
    for (level, n), L in LESSONS.items():
        words = [f"*{lemma_of(w)}*{' (*)' if w in by else ''} — {UA[w]}" for w in D.WORDS[n]] if level == 'A0' else [f'*{b}* замість *{a}*' for a, b in D.REPLACE[n]]
        out.append(f"| {level}, {L['title']} | {len(L['words'])} → {len(final_words((level, n)))} | {'; '.join(words)} |")
    out += ['', '## Вправи', '', '| Урок | Питання | Відповідь | Варіанти | Замість |', '|---|---|---|---|---|']
    for (level, n) in LESSONS:
        for e in exercises((level, n)):
            out.append(f"| {level} {n} | {e['question']} | {e['answer']} | {' · '.join(e['options'] or [])} | {e['old'][2]} |")
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    for w in validate():
        print('⚠️ ', w)
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(), encoding='utf-8')
    elif '--check' in sys.argv or merged_in_main(OUT):
        print('Дані правильні; файли не змінено.')
    elif write_sql(OUT, sql()):
        print(OUT.relative_to(ROOT), OUT.stat().st_size)

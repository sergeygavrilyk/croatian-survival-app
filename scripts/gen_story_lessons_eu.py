#!/usr/bin/env python3
"""
Модуль A2.15 «Європейський Союз»: назви уроків без номерів; уроки 3 і 4 — з історією й картинами (M37).

  python3 -B scripts/gen_story_lessons_eu.py              →  supabase/data_fixes/20270101_1_eu_story_lessons.sql
  python3 -B scripts/gen_story_lessons_eu.py --check      →  лише перевірка даних
  python3 -B scripts/gen_story_lessons_eu.py --review F   →  звіт для носія у файл F

Дані — scripts/story_lessons_eu_data.py; уроки, слова й ідентифікатори — з генератора модуля (scripts/gen_a2_eu_module.py).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import gen_a2_eu_module as EU  # noqa: E402
import reading_lexicon as X  # noqa: E402
import story_lessons_eu_data as S  # noqa: E402
from full_lessons import CYR, q, qj, uid  # noqa: E402
from gen_phrases_a2 import SERBIAN  # noqa: E402
from lexeme_checks import merged_in_main  # noqa: E402

NAME = '20270101_1_eu_story_lessons.sql'
OUT = EU.ROOT / 'supabase' / 'data_fixes' / NAME
IMAGES = EU.ROOT / 'public' / 'lesson-images'
TAG = 'eu_story 20270101'
NOTE = TAG + ': назви без номерів; уроки «Історія створення ЄС» і «Цікаві факти про ЄС» — з історією й картинами. Бета, потрібна перевірка носієм.'
KEY = {k[1]: k for k in EU.KEYS}


def ex_id(slot: str) -> str:
    return uid('exercise_a2eu_story', EU.LEVEL, EU.MOD, slot)


def old_exercise(n: int, question: str) -> str:
    """id вправи модуля за питанням (як у gen_a2_eu_module.lesson_sql)."""
    course = EU.build_course()
    found = [i for i, e in enumerate(course.lesson_exercises(KEY[n]), 1) if e['question'] == question and e['type'] == 'multiple_choice']
    if len(found) != 1:
        raise SystemExit(f'урок {n}: вправу «{question}» знайдено {len(found)} разів')
    return uid('exercise_a2eu', EU.LEVEL, EU.MOD, n, found[0])


def rows() -> tuple[list[dict], list[str]]:
    errors, out = [], []
    in_lessons = set(EU.IN_LESSONS) | set(EU.NEW) | set(EU.SNAP['existing'])
    for s in S.STORIES:
        code = s['code']
        known = EU.known_lemmas(s['lesson'])
        known |= EU.tokens_of(known) | {k.lower() for k in X.KNOWN} | {w.lower() for w in X.NAMES}
        toks = [w.lower() for w in EU.WORD.findall(s['body_hr'])]
        gl = {**{f: v for f, v in EU.D.SHARED.items() if f in toks}, **s['gloss']}
        errors += [f'{code}: «{x}» — словничок і текст розходяться' for x in sorted(set(toks) ^ set(gl))]
        entries = []
        for form in dict.fromkeys(x for x in toks if x in gl):
            lemma, pos, gram, ua = gl[form]
            if not CYR.search(ua) or not CYR.search(pos) or (not gram and form != lemma.lower()):
                errors.append(f'{code}: «{form}» — переклад, частина мови чи підказка')
            entries.append({'form': form, 'lemma': lemma, 'ua': ua, 'lesson': lemma.lower() in in_lessons, 'pos': pos, **({'gram': gram} if gram else {})})
        unknown = [x for x in toks if x in gl and gl[x][0].lower() not in known and not re.match(r'ім’я|прізвище|назва місця', gl[x][1])]
        ratio = 1 - len(unknown) / len(toks)
        if ratio < 0.9:
            errors.append(f'{code}: знайомих слів {ratio:.0%}: {unknown}')
        if not 120 <= len(toks) <= 180:
            errors.append(f'{code}: {len(toks)} слів (історія уроку — 120–180)')
        if CYR.search(s['body_hr']) or SERBIAN.search(s['body_hr']) or s['body_hr'].count('\n') != s['body_ua'].count('\n'):
            errors.append(f'{code}: мова чи абзаци')
        for qu, ans, opts in s['questions'] or []:
            if ans not in opts or len(set(opts)) != 3 or not CYR.search(qu):
                errors.append(f'{code}: питання «{qu}»')
        images = []
        for im in s['images']:
            im = dict(im)
            if im['kind'] == 'picture':
                if not (IMAGES / im['file']).is_file():
                    errors.append(f'{code}: немає файлу {im["file"]}')
                if im['exercise'] not in s['exercises']:
                    errors.append(f'{code}: вправи «{im["exercise"]}» немає')
                im['exercise'] = ex_id(im['exercise'])
            images.append(im)
        for slot, (_old, question, answer, others, word) in s['exercises'].items():
            if CYR.search(answer) or any(CYR.search(o) for o in others) or answer in others or len(set(others)) != 3 or not CYR.search(question):
                errors.append(f'{code}: вправа {slot}')
            if word.lower() not in {w.lower() for w in EU.LESSONS[KEY[s['lesson']]]['words']}:
                errors.append(f'{code}: слова «{word}» немає в уроці')
        out.append(dict(s, glossary=entries, word_count=len(toks), known_ratio=ratio, unknown=unknown, stored=images,
                        lesson_id=EU.lesson_id(KEY[s['lesson']]), order=int(code[-3:]),
                        qs=[{'question_ua': a, 'options': c, 'answer': b} for a, b, c in s['questions'] or []]))
    return out, errors


def options_of(answer: str, others: list[str], slot: str) -> list[str]:
    from full_lessons import shuffled
    return shuffled([answer, *others], f'{TAG}:{slot}')


def version_sql(kind: str, table: str, ident: str, reason: str) -> str:
    return (f"  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)\n"
            f"  select {q(kind)}, t.id, coalesce((select max(version) from public.content_versions where entity_type = {q(kind)} and entity_id = t.id), 0) + 1,\n"
            f"         to_jsonb(t), {q(TAG + ': ' + reason)} from public.{table} t where t.id = {ident};\n")


def review_sql(kind: str, ident: str) -> str:
    return ("  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)\n"
            f"  values ({q(kind)}, {ident}, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)});\n")


def sql() -> str:
    data = rows()[0]
    out = [f"""-- =====================================================================
-- Модуль A2.15 «Європейський Союз»: назви уроків без номерів; уроки 3 і 4 — з історією й картинами
-- Згенеровано: python3 -B scripts/gen_story_lessons_eu.py (не редагуйте вручну).
--   * 7 уроків: «ЄС 1: Країни ЄС» → «Країни ЄС» (і хорватська назва).
--   * RD-A2-059 «Як усе почалося» — довша історія уроку 3; RD-A2-061 «Прапор, гімн і монети» — нова, для уроку 4.
--   * По 2 вправи про малюнок на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії — у content_versions. Прогрес не змінюється.
--   * Потрібна міграція 20261227180000_m37_story_lessons.sql. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;

-- 1. Назви уроків без «ЄС N:» / «EU N:»
do $$
declare v_id uuid;
begin
  for v_id in select id from public.lessons where unit_id = {q(EU.UNIT_ID)} and title_ua ~ '^ЄС [1-7]: ' order by order_index loop
{version_sql('lesson', 'lessons', 'v_id', 'назва без номера — стара версія')}    update public.lessons set title_ua = regexp_replace(title_ua, '^ЄС [1-7]: ', ''), title_hr = regexp_replace(title_hr, '^EU [1-7]: ', '') where id = v_id;
{review_sql('lesson', 'v_id')}  end loop;
end $$;
"""]
    for r in data:
        cols = (f"title_ua = {q(r['title'][0])}, title_hr = {q(r['title'][1])},\n         body_hr = {q(r['body_hr'])},\n         body_ua = {q(r['body_ua'])},\n"
                f"         glossary = {qj(r['glossary'])},\n         word_count = {r['word_count']}, known_ratio = {r['known_ratio']:.3f}")
        out.append(f"-- 2. {r['code']} «{r['title'][0]}» — історія уроку {r['lesson']} ({r['word_count']} слів)\ndo $$\ndeclare v_id uuid;\nbegin")
        if r['new']:
            out.append(f"""  if exists (select 1 from public.reading_texts where code = {q(r['code'])}) then return; end if;  -- уже додано
  insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions,
                                    word_count, known_ratio, order_index, status, source, lesson_id, images)
  values ({q(r['code'])}, {q(EU.LEVEL)}, {q(r['type'])}, 'education', {EU.MOD}, {q(r['title'][0])}, {q(r['title'][1])},
          {q(r['body_hr'])},
          {q(r['body_ua'])},
          {qj(r['glossary'])},
          {qj(r['qs'])}, {r['word_count']}, {r['known_ratio']:.3f}, {r['order']}, 'PUBLISHED', 'claude_story_lessons_eu',
          {q(r['lesson_id'])}, {qj(r['stored'])})
  returning id into v_id;""")
        else:
            out.append(f"""  select id into v_id from public.reading_texts where code = {q(r['code'])} and status = 'PUBLISHED';
  if v_id is null then raise exception 'Немає тексту {r['code']}'; end if;
  if exists (select 1 from public.reading_texts where id = v_id and lesson_id is not null) then return; end if;  -- уже змінено
{version_sql('reading_text', 'reading_texts', 'v_id', 'довша історія для уроку — стара версія')}  update public.reading_texts set {cols},
         lesson_id = {q(r['lesson_id'])}, images = {qj(r['stored'])}, version = version + 1 where id = v_id;""")
        out.append(review_sql('reading_text', 'v_id') + 'end $$;\n')
        for slot, (old, question, answer, others, word) in r['exercises'].items():
            out.append(f"""-- Вправа про малюнок замість «{old}»
do $$
declare v_old constant uuid := {q(old_exercise(r['lesson'], old))}; v_new constant uuid := {q(ex_id(slot))}; v_lesson constant uuid := {q(r['lesson_id'])}; v_word uuid;
begin
  if exists (select 1 from public.exercises where id = v_new) then return; end if;  -- уже замінено
  if not exists (select 1 from public.exercises where id = v_old and question_text = {q(old)} and status = 'PUBLISHED') then raise exception 'Немає вправи «{old}»'; end if;
  select id into v_word from public.lexemes where lower(lemma) = {q(word.lower())} and status = 'PUBLISHED';
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, lexeme_id)
  select v_new, exercise_type, {q(question)}, {q(answer)}, {qj(options_of(answer, others, slot))}, level, order_index, 'PUBLISHED', v_word
    from public.exercises where id = v_old;
{version_sql('exercise', 'exercises', 'v_old', 'вправу замінено вправою про малюнок')}  update public.lesson_items set item_id = v_new where lesson_id = v_lesson and item_type = 'exercise' and item_id = v_old;
  update public.exercises set status = 'DEPRECATED' where id = v_old;
{review_sql('exercise', 'v_new')}end $$;
""")
    ids = ', '.join(q(r['lesson_id']) for r in data)
    out.append(f"""-- 3. Самоперевірка: якщо щось не так — усе відкочується
do $$
begin
  if (select count(*) from public.lessons where unit_id = {q(EU.UNIT_ID)} and status = 'PUBLISHED' and title_ua !~ '^ЄС [0-9]' and title_hr !~ '^EU [0-9]') <> 7 then
    raise exception 'Назви уроків модуля A2.15 не ті, що очікувались';
  end if;
  if (select count(*) from public.reading_texts where lesson_id in ({ids}) and status = 'PUBLISHED' and jsonb_array_length(images) >= 4) <> {len(data)} then
    raise exception 'Історії уроків не прив’язано';
  end if;
  if exists (select 1 from public.reading_texts t, jsonb_array_elements(t.images) x where t.lesson_id in ({ids}) and x ? 'exercise'
              and not exists (select 1 from public.lesson_items i join public.exercises e on e.id = i.item_id and e.status = 'PUBLISHED'
                               where i.lesson_id = t.lesson_id and i.item_id = (x ->> 'exercise')::uuid)) then
    raise exception 'Малюнок веде на вправу, якої немає в уроці';
  end if;
  if exists (select 1 from unnest(array[{ids}]::uuid[]) l where (select count(*) from public.lesson_items i join public.exercises e on e.id = i.item_id and e.status = 'PUBLISHED'
              where i.lesson_id = l and i.item_type = 'exercise' and i.required) <> 15) then
    raise exception 'В уроці має бути 15 обов’язкових вправ';
  end if;
  raise notice 'Готово: {NAME} — назв 7, історій {len(data)}, вправ про малюнок {sum(len(r['exercises']) for r in data)}';
end $$;

commit;
""")
    return '\n'.join(out)


def review() -> str:
    data = rows()[0]
    out = ['# Уроки з історією й картинами: «Історія створення ЄС» і «Цікаві факти про ЄС» — для перегляду (2026-12-27)', '',
           'Згенеровано: `python3 -B scripts/gen_story_lessons_eu.py --review <файл>`. Бета: після запуску пакета — одразу в застосунку. '
           'Позначте рядок і напишіть, як краще.']
    for r in data:
        out += ['', f"## {r['title'][0]} / {r['title'][1]} ({r['code']}, {r['word_count']} слів, знайомих {r['known_ratio']:.0%})", '']
        for hr, ua in zip(r['body_hr'].split('\n'), r['body_ua'].split('\n')):
            out += [hr, '', f'> {ua}', '']
        out += [f"Слова, яких ще не вчили: {', '.join(dict.fromkeys(r['unknown'])) or 'немає'}.", '', '### Малюнки', '', '| Файл | Підпис | Автор | Джерело | Ліцензія |', '|---|---|---|---|---|']
        out += [f"| `{i['file']}` | {i['title_ua']} | {i['author']} | {i['source']} | {i['license']} |" for i in r['images'] if i['kind'] == 'picture']
        out += ['', '### Хто є хто', '', '| Ім’я | Хто | Роки | Чим відомий |', '|---|---|---|---|']
        out += [f"| {i['name']} | {i['role_hr']} — {i['role_ua']} | {i['years']} | {i.get('work_hr', '')} {i['work_ua']} |" for i in r['images'] if i['kind'] == 'person']
        out += ['', '### Нові вправи', '', '| Питання | Відповідь | Інші варіанти | Замість |', '|---|---|---|---|']
        out += [f'| {qu} | {a} | {" · ".join(o)} | {old} |' for old, qu, a, o, _w in r['exercises'].values()]
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    data, errs = rows()
    for r in data:
        print(r['code'], r['word_count'], 'слів, знайомих', f"{r['known_ratio']:.0%}", r['unknown'])
    if errs:
        raise SystemExit('\n'.join(errs))
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(), encoding='utf-8')
    elif '--check' in sys.argv or merged_in_main(OUT):
        print('Дані правильні; файли не змінено.')
    else:
        OUT.write_text(sql(), encoding='utf-8')
        print(OUT.relative_to(EU.ROOT), OUT.stat().st_size)

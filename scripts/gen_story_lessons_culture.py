#!/usr/bin/env python3
"""
Уроки з історією й картинами (M37) про культуру: A1 «Казки й легенди» і A2 «Клапа, тамбурица й спадщина ЮНЕСКО».

  python3 -B scripts/gen_story_lessons_culture.py              →  supabase/data_fixes/20270102_1_culture_story_lessons.sql
  python3 -B scripts/gen_story_lessons_culture.py --check      →  лише перевірка даних
  python3 -B scripts/gen_story_lessons_culture.py --review F   →  звіт для носія у файл F

Дані — scripts/story_lessons_culture_data.py. Фото — public/lesson-images/*.webp: не в кеші застосунку наперед, а разом з уроком (lib/pwa-cache.ts).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
from urllib.parse import quote

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from PIL import Image  # noqa: E402

import gen_a2_eu_module as EU  # noqa: E402
import reading_lexicon as X  # noqa: E402
import story_lessons_culture_data as S  # noqa: E402
from full_lessons import CYR, q, qj, shuffled, uid  # noqa: E402
from gen_phrases_a2 import SERBIAN  # noqa: E402
from lexeme_checks import merged_in_main  # noqa: E402

NAME = '20270102_1_culture_story_lessons.sql'
OUT = EU.ROOT / 'supabase' / 'data_fixes' / NAME
IMAGES = EU.ROOT / 'public' / 'lesson-images'
TAG = 'culture_story 20270102'
SOURCE = 'claude_story_lessons_culture'
NOTE = TAG + ': уроки про казки й спадщину — з історією й картинами. Бета, потрібна перевірка носієм.'
MAX_PHOTO = 120 * 1024
LEVELS = {'A0': 0, 'A1': 1, 'A2': 2}
NAMED = re.compile(r'ім’я|прізвище|назва (місця|організації)')


def ex_id(code: str, slot: str) -> str:
    return uid('exercise_story', code, slot)


def lesson_words(level: str, module: int) -> set[str]:
    """Слова уроків основного шляху до цього модуля включно."""
    return {w.lower() for les in EU.SNAP['lessons'] if les['track'] == 'core'
            and (LEVELS[les['level']] < LEVELS[level] or (les['level'] == level and les['module'] <= module)) for w, _ in les['words']}


def own_words(s: dict) -> set[str]:
    return {w.lower() for les in EU.SNAP['lessons'] if les['level'] == s['level'] and les['module'] == s['module'] for w, _ in les['words']}


def picture(im: dict, s: dict, errors: list[str]) -> dict:
    path = IMAGES / im['file']
    if not path.is_file():
        errors.append(f'{s["code"]}: немає файлу {im["file"]}')
        return im
    with Image.open(path) as img:
        im['width'], im['height'] = img.size
    if path.stat().st_size > MAX_PHOTO:
        errors.append(f'{im["file"]}: {path.stat().st_size // 1024} КБ (межа {MAX_PHOTO // 1024})')
    im['source_url'] = quote(im['source_url'], safe=':/(),')
    if im['license'].startswith('CC') and not im.get('license_url'):
        errors.append(f'{im["file"]}: ліцензія CC — без посилання')
    if 'exercise' in im:
        if im['exercise'] not in s['exercises']:
            errors.append(f'{s["code"]}: вправи «{im["exercise"]}» немає')
        im['exercise'] = ex_id(s['code'], im['exercise'])
    return im


def rows() -> tuple[list[dict], list[str]]:
    errors, out = [], []
    in_lessons = {w.lower() for les in EU.SNAP['lessons'] for w, _ in les['words']}
    for s in S.STORIES:
        code = s['code']
        known = lesson_words(s['level'], s['module'])
        known |= EU.tokens_of(known) | {k.lower() for k in X.KNOWN} | {w.lower() for w in X.NAMES}
        toks = [w.lower() for w in EU.WORD.findall(s['body_hr'])]
        gl = {**{f: v for f, v in S.SHARED.items() if f in toks}, **s['gloss']}
        errors += [f'{code}: «{x}» — словничок і текст розходяться' for x in sorted(set(toks) ^ set(gl))]
        entries = []
        for form in dict.fromkeys(x for x in toks if x in gl):
            lemma, pos, gram, ua = gl[form]
            if not CYR.search(ua) or not CYR.search(pos) or (not gram and form != lemma.lower()):
                errors.append(f'{code}: «{form}» — переклад, частина мови чи підказка')
            entries.append({'form': form, 'lemma': lemma, 'ua': ua, 'lesson': lemma.lower() in in_lessons, 'pos': pos, **({'gram': gram} if gram else {})})
        unknown = [x for x in toks if x in gl and gl[x][0].lower() not in known and not NAMED.match(gl[x][1])]
        ratio = 1 - len(unknown) / len(toks)
        if ratio < 0.9:
            errors.append(f'{code}: знайомих слів {ratio:.0%}: {unknown}')
        if not 120 <= len(toks) <= 180:
            errors.append(f'{code}: {len(toks)} слів (історія уроку — 120–180)')
        if CYR.search(s['body_hr']) or SERBIAN.search(s['body_hr']) or s['body_hr'].count('\n') != s['body_ua'].count('\n'):
            errors.append(f'{code}: мова чи абзаци')
        if len(s['questions']) != 3:
            errors.append(f'{code}: має бути 3 питання')
        for qu, ans, opts in s['questions']:
            if ans not in opts or len(set(opts)) != 3 or not CYR.search(qu):
                errors.append(f'{code}: питання «{qu}»')
        images = [picture(dict(im), s, errors) if im['kind'] == 'picture' else dict(im) for im in s['images']]
        if len(images) > 12 or {i.get('exercise') for i in images} - {None} != {ex_id(code, k) for k in s['exercises']}:
            errors.append(f'{code}: картини й вправи розходяться')
        for slot, (_id, _old, question, answer, others, word) in s['exercises'].items():
            if CYR.search(answer) or any(CYR.search(o) for o in others) or answer in others or len(set(others)) != 3 or not CYR.search(question):
                errors.append(f'{code}: вправа {slot}')
            if word.lower() not in own_words(s):
                errors.append(f'{code}: слова «{word}» немає в уроках модуля')
        out.append(dict(s, glossary=entries, word_count=len(toks), known_ratio=ratio, unknown=unknown, stored=images, order=int(code[-3:]),
                        qs=[{'question_ua': a, 'options': c, 'answer': b} for a, b, c in s['questions']]))
    return out, errors


def review_sql(kind: str, ident: str) -> str:
    return ("  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)\n"
            f"  values ({q(kind)}, {ident}, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)});\n")


def text_sql(r: dict) -> str:
    return f"""-- {r['code']} «{r['title'][0]}» — історія уроку «{r['lesson_title']}» ({r['word_count']} слів)
do $$
declare v_id uuid;
begin
  if exists (select 1 from public.reading_texts where code = {q(r['code'])}) then return; end if;  -- уже додано
  if not exists (select 1 from public.lessons where id = {q(r['lesson_id'])} and title_ua = {q(r['lesson_title'])} and status = 'PUBLISHED') then
    raise exception 'Немає уроку «{r['lesson_title']}»';
  end if;
  insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions,
                                    word_count, known_ratio, order_index, status, source, lesson_id, images)
  values ({q(r['code'])}, {q(r['level'])}, {q(r['type'])}, {q(r['situation']) if r['situation'] else 'null'}, {r['module']}, {q(r['title'][0])}, {q(r['title'][1])},
          {q(r['body_hr'])},
          {q(r['body_ua'])},
          {qj(r['glossary'])},
          {qj(r['qs'])}, {r['word_count']}, {r['known_ratio']:.3f}, {r['order']}, 'PUBLISHED', {q(SOURCE)},
          {q(r['lesson_id'])}, {qj(r['stored'])})
  returning id into v_id;
{review_sql('reading_text', 'v_id')}end $$;
"""


def exercise_sql(r: dict, slot: str) -> str:
    old_id, old, question, answer, others, word = r['exercises'][slot]
    return f"""-- Вправа про картину замість «{old}»
do $$
declare v_old constant uuid := {q(old_id)}; v_new constant uuid := {q(ex_id(r['code'], slot))}; v_lesson constant uuid := {q(r['lesson_id'])}; v_word uuid;
begin
  if exists (select 1 from public.exercises where id = v_new) then return; end if;  -- уже замінено
  if not exists (select 1 from public.lesson_items i join public.exercises e on e.id = i.item_id and i.item_type = 'exercise'
                  where i.lesson_id = v_lesson and e.id = v_old and e.exercise_type = 'multiple_choice' and e.question_text = {q(old)} and e.status = 'PUBLISHED') then
    raise exception 'Немає вправи «{old}»';
  end if;
  select id into strict v_word from public.lexemes where lower(lemma) = {q(word.lower())} and status = 'PUBLISHED';
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, lexeme_id)
  select v_new, exercise_type, {q(question)}, {q(answer)}, {qj(shuffled([answer, *others], f'{TAG}:{slot}'))}, level, order_index, 'PUBLISHED', v_word
    from public.exercises where id = v_old;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'exercise', t.id, coalesce((select max(version) from public.content_versions where entity_type = 'exercise' and entity_id = t.id), 0) + 1,
         to_jsonb(t), {q(TAG + ': вправу замінено вправою про картину')} from public.exercises t where t.id = v_old;
  update public.lesson_items set item_id = v_new where lesson_id = v_lesson and item_type = 'exercise' and item_id = v_old;
  update public.exercises set status = 'DEPRECATED' where id = v_old;
{review_sql('exercise', 'v_new')}end $$;
"""


def sql() -> str:
    data = rows()[0]
    ids = ', '.join(q(r['lesson_id']) for r in data)
    n_ex = sum(len(r['exercises']) for r in data)
    out = [f"""-- =====================================================================
-- Уроки з історією й картинами: A1 «Казки й легенди» і A2 «Клапа, тамбурица й спадщина ЮНЕСКО»
-- Згенеровано: python3 -B scripts/gen_story_lessons_culture.py (не редагуйте вручну).
--   * 2 нові тексти: RD-A1-057 «Дракон і королівна», RD-A2-062 «Що береже Хорватія»; разом 9 картин і фото.
--   * По 3 вправи про картину на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії — у content_versions. Прогрес не змінюється.
--   * Потрібна міграція 20261227180000_m37_story_lessons.sql. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;
"""]
    for r in data:
        out.append(text_sql(r))
        out += [exercise_sql(r, slot) for slot in r['exercises']]
    out.append(f"""-- Самоперевірка: якщо щось не так — усе відкочується
do $$
begin
  if (select count(*) from public.reading_texts where lesson_id in ({ids}) and source = {q(SOURCE)} and status = 'PUBLISHED' and jsonb_array_length(images) >= 4) <> {len(data)} then
    raise exception 'Історії уроків не прив’язано';
  end if;
  if exists (select 1 from public.reading_texts t, jsonb_array_elements(t.images) x where t.lesson_id in ({ids}) and x ? 'exercise'
              and not exists (select 1 from public.lesson_items i join public.exercises e on e.id = i.item_id and e.status = 'PUBLISHED'
                               where i.lesson_id = t.lesson_id and i.item_id = (x ->> 'exercise')::uuid)) then
    raise exception 'Картина веде на вправу, якої немає в уроці';
  end if;
  if exists (select 1 from unnest(array[{ids}]::uuid[]) l where (select count(*) from public.lesson_items i join public.exercises e on e.id = i.item_id and e.status = 'PUBLISHED'
              where i.lesson_id = l and i.item_type = 'exercise' and i.required) <> 15) then
    raise exception 'В уроці має бути 15 обов’язкових вправ';
  end if;
  raise notice 'Готово: {NAME} — історій {len(data)}, вправ про картину {n_ex}';
end $$;

commit;
""")
    return '\n'.join(out)


def review() -> str:
    data = rows()[0]
    out = ['# Уроки з історією й картинами: «Казки й легенди» (A1) і «Клапа, тамбурица й спадщина ЮНЕСКО» (A2) — для перегляду (2026-12-27)', '',
           'Згенеровано: `python3 -B scripts/gen_story_lessons_culture.py --review <файл>`. Бета: після запуску пакета — одразу в застосунку. '
           'Позначте рядок і напишіть, як краще.']
    for r in data:
        out += ['', f"## {r['title'][0]} / {r['title'][1]} ({r['code']}, {r['lesson_title']}; {r['word_count']} слів, знайомих {r['known_ratio']:.0%})", '']
        for hr, ua in zip(r['body_hr'].split('\n'), r['body_ua'].split('\n')):
            out += [hr, '', f'> {ua}', '']
        out += [f"Слова, яких ще не вчили: {', '.join(dict.fromkeys(r['unknown'])) or 'немає'}.", '', '### Картини й фото', '', '| Файл | Підпис | Автор | Ліцензія |', '|---|---|---|---|']
        out += [f"| `{i['file']}` | {i.get('title_hr', '')} — {i['title_ua']} | {i['author']} | [{i['license']}]({i['source_url']}) |" for i in r['stored'] if i['kind'] == 'picture']
        people = [i for i in r['stored'] if i['kind'] == 'person']
        if people:
            out += ['', '### Хто є хто', '', '| Ім’я | Хто | Роки | Чим відомий |', '|---|---|---|---|']
            out += [f"| {i['name']} | {i['role_hr']} — {i['role_ua']} | {i['years']} | {i.get('work_hr', '')} {i['work_ua']} |" for i in people]
        out += ['', '### Запитання до тексту', '', '| Питання | Відповідь | Варіанти |', '|---|---|---|']
        out += [f"| {a} | {b} | {' · '.join(c)} |" for a, b, c in r['questions']]
        out += ['', '### Нові вправи', '', '| Питання | Відповідь | Інші варіанти | Замість |', '|---|---|---|---|']
        out += [f'| {qu} | {a} | {" · ".join(o)} | {old} |' for _i, old, qu, a, o, _w in r['exercises'].values()]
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

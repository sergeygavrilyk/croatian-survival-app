#!/usr/bin/env python3
"""
Уроки з історією й картинами (M37), 6 уроків: A1 93, 95, 100; A2 57, 74 і «Хорватія в ЄС» (A2.15).

  python3 -B scripts/gen_story_lessons_nature.py              →  supabase/data_fixes/20270104_1_nature_story_lessons.sql
  python3 -B scripts/gen_story_lessons_nature.py --check      →  лише перевірка даних
  python3 -B scripts/gen_story_lessons_nature.py --review F   →  звіт для носія у файл F

Дані — scripts/story_lessons_nature_data.py; перевірки й SQL тексту та вправ — з gen_story_lessons_culture.py (той самий формат).
«Хорватія в ЄС» — не новий текст: RD-A2-060 отримує новий абзац, назву, фото й урок; стара версія — у content_versions.
Фото — public/lesson-images/*.webp, до 120 КБ кожне.
"""
from __future__ import annotations

import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import gen_story_lessons_culture as G  # noqa: E402
import story_lessons_nature_data as S  # noqa: E402
from full_lessons import CYR, q, qj  # noqa: E402
from lexeme_checks import merged_in_main  # noqa: E402
from lexeme_lookup import LOOKUP_SQL  # noqa: E402

EU = G.EU
NAME = '20270104_1_nature_story_lessons.sql'
OUT = EU.ROOT / 'supabase' / 'data_fixes' / NAME
G.S = S
S.SHARED = S.COMMON
G.TAG = 'nature_story 20270104'
G.SOURCE = 'claude_story_lessons_nature'
G.NOTE = G.TAG + ': уроки про тварин, кухню, карнавал, довкілля, українську громаду й ЄС — з історією й картинами. Бета, потрібна перевірка носієм.'


def with_paragraph(body: str, add: str, before: str) -> str:
    lines = body.split('\n')
    at = next(i for i, line in enumerate(lines) if line.startswith(before))
    return '\n'.join([*lines[:at], add, *lines[at:]])


def updated() -> tuple[dict, list[str]]:
    """RD-A2-060: наявний текст + новий абзац; словничок старих слів — без змін."""
    u, errors = S.UPDATE, []
    old = next(r for r in EU.reading_rows()[0] if r['code'] == u['code'])
    hr, ua = with_paragraph(old['body_hr'], u['add_hr'], u['before_hr']), with_paragraph(old['body_ua'], u['add_ua'], u['before_ua'])
    toks = [w.lower() for w in EU.WORD.findall(hr)]
    have = {g['form']: g for g in old['glossary']}
    if clash := set(have) & set(u['gloss']):
        errors.append(f"{u['code']}: слова вже є у словничку: {sorted(clash)}")
    if gap := set(toks) ^ (set(have) | set(u['gloss'])):
        errors.append(f"{u['code']}: словничок і текст розходяться: {sorted(gap)}")
    known = EU.known_lemmas(5)
    known |= EU.tokens_of(known) | {k.lower() for k in G.X.KNOWN} | {w.lower() for w in G.X.NAMES}
    in_lessons = set(EU.IN_LESSONS) | set(EU.NEW) | set(EU.SNAP['existing'])
    entries, unknown = [], []
    for form in dict.fromkeys(toks):
        if form in u['gloss']:
            lemma, pos, gram, tr = u['gloss'][form]
            if not CYR.search(tr) or not CYR.search(pos) or (not gram and form != lemma.lower()):
                errors.append(f"{u['code']}: «{form}» — переклад, частина мови чи підказка")
            entries.append({'form': form, 'lemma': lemma, 'ua': tr, 'lesson': lemma.lower() in in_lessons, 'pos': pos, **({'gram': gram} if gram else {})})
        else:
            entries.append(have.get(form, {}))
    for x in toks:
        e = next(e for e in entries if e.get('form') == x)
        if e['lemma'].lower() not in known and not G.NAMED.match(e['pos']):
            unknown.append(x)
    ratio = 1 - len(unknown) / len(toks)
    if ratio < 0.9 or not 120 <= len(toks) <= 140 or CYR.search(hr) or G.SERBIAN.search(hr) or hr.count('\n') != ua.count('\n'):
        errors.append(f"{u['code']}: {len(toks)} слів, знайомих {ratio:.0%} — межі, мова чи абзаци")
    images = [G.picture(dict(im), u, errors) for im in u['images']]
    if {i.get('exercise') for i in images} - {None} != {G.ex_id(u['code'], k) for k in u['exercises']}:
        errors.append(f"{u['code']}: картини й вправи розходяться")
    qs = [dict(x) for x in old['questions']]
    qs[1] = {'question_ua': u['question'][0], 'options': u['question'][2], 'answer': u['question'][1]}
    return dict(u, old_hr=old['body_hr'], body_hr=hr, body_ua=ua, glossary=entries, word_count=len(toks), known_ratio=ratio, unknown=unknown, stored=images, order=60,
                qs=qs, questions=[(x['question_ua'], x['answer'], x['options']) for x in qs]), errors


def update_sql(r: dict) -> str:
    return f"""-- {r['code']} «{r['title'][0]}» — наявний текст стає історією уроку «{r['lesson_title']}» ({r['word_count']} слів)
do $$
declare v_id uuid;
begin
  if exists (select 1 from public.reading_texts where code = {q(r['code'])} and title_ua = {q(r['title'][0])}) then return; end if;  -- уже оновлено
  if not exists (select 1 from public.lessons where id = {q(r['lesson_id'])} and title_ua = {q(r['lesson_title'])} and status = 'PUBLISHED') then
    raise exception 'Немає уроку «{r['lesson_title']}»';
  end if;
  select id into v_id from public.reading_texts where code = {q(r['code'])} and status = 'PUBLISHED' and title_ua = {q(r['old_title'])}
     and body_hr = {q(r['old_hr'])};
  if v_id is null then raise exception 'Текст {r['code']} не такий, як очікувалося'; end if;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'reading_text', t.id, t.version, to_jsonb(t), {q(G.TAG + ': новий абзац про Пелєшацький міст, назва, фото й урок')} from public.reading_texts t where t.id = v_id
  on conflict do nothing;
  update public.reading_texts set title_ua = {q(r['title'][0])}, title_hr = {q(r['title'][1])},
         body_hr = {q(r['body_hr'])},
         body_ua = {q(r['body_ua'])},
         glossary = {qj(r['glossary'])},
         questions = {qj(r['qs'])}, word_count = {r['word_count']}, known_ratio = {r['known_ratio']:.3f},
         lesson_id = {q(r['lesson_id'])}, images = {qj(r['stored'])}, version = version + 1, updated_at = now()
   where id = v_id;
{G.review_sql('reading_text', 'v_id')}end $$;
"""


def sql(data: list[dict], upd: dict) -> str:
    every = [*data, upd]
    ids = ', '.join(q(r['lesson_id']) for r in every)
    codes = ', '.join(q(r['code']) for r in every)
    n_ex = sum(len(r['exercises']) for r in every)
    n_pic = sum(len(r['stored']) for r in every)
    head = f"""-- =====================================================================
-- Уроки з історією й картинами: A1 93, 95, 100; A2 57, 74 і «Хорватія в ЄС» (A2.15)
-- Згенеровано: python3 -B scripts/gen_story_lessons_nature.py (не редагуйте вручну).
--   * {len(data)} нових текстів: RD-A1-061…063, RD-A2-068, RD-A2-069; RD-A2-060 — новий абзац, назва, фото й урок. Разом {n_pic} фото.
--   * {n_ex} вправ про фото на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії — у content_versions. Прогрес не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;

{LOOKUP_SQL}"""
    check = f"""-- Самоперевірка: якщо щось не так — усе відкочується
do $$
begin
  if (select count(*) from public.reading_texts where lesson_id in ({ids}) and code in ({codes}) and status = 'PUBLISHED' and jsonb_array_length(images) >= 2) <> {len(every)} then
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
  raise notice 'Готово: {NAME} — історій {len(every)}, вправ про фото {n_ex}';
end $$;

commit;
"""
    ex = lambda r: [G.exercise_sql(r, slot) for slot in r['exercises']]  # noqa: E731
    return '\n'.join([head, *(p for r in data for p in (G.text_sql(r), *ex(r))), update_sql(upd), *ex(upd), check])


def review(data: list[dict], upd: dict) -> str:
    rows = G.rows
    G.rows = lambda: ([*data, upd], [])
    try:
        body = G.review().split('\n', 3)[3]
    finally:
        G.rows = rows
    return ('# Уроки з історією й фото: A1 93, 95, 100; A2 57, 74 і «Хорватія в ЄС» — для перегляду (2026-12-28)\n\n'
            'Згенеровано: `python3 -B scripts/gen_story_lessons_nature.py --review <файл>`. Бета: після запуску пакета — одразу в застосунку. '
            'Позначте рядок і напишіть, як краще.\n' + body)


if __name__ == '__main__':
    data, errs = G.rows()
    upd, more = updated()
    errs += more
    for r in [*data, upd]:
        print(r['code'], r['word_count'], 'слів, знайомих', f"{r['known_ratio']:.0%}", list(dict.fromkeys(r['unknown'])))
        words = {e[5].lower() for e in r['exercises'].values()}
        if not any(words <= {w.lower() for w, _ in les['words']} for les in EU.SNAP['lessons'] if (les['level'], les['module']) == (r['level'], r['module'])) \
                and not any(words <= {v[0].lower() for v in L['vocab']} | {w.lower() for w in L['known']} for L in EU.D.LESSONS):
            errs.append(f"{r['code']}: слова вправ — не з одного уроку: {words}")
        errs += [f"{r['code']}: відповідь «{e[3]}» — не слово вправи «{e[5]}»" for e in r['exercises'].values() if e[3] != e[5]]
        if len(r['exercises']) < 2:
            errs.append(f"{r['code']}: має бути щонайменше 2 вправи про фото")
    if errs:
        raise SystemExit('\n'.join(errs))
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(data, upd), encoding='utf-8')
    elif '--check' in sys.argv or merged_in_main(OUT):
        print('Дані правильні; файли не змінено.')
    else:
        OUT.write_text(sql(data, upd), encoding='utf-8')
        print(OUT.relative_to(EU.ROOT), OUT.stat().st_size)

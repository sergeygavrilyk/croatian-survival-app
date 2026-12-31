#!/usr/bin/env python3
"""
Модуль A2.15 «Europska unija» (Європейський Союз) — поза рівнем (modules.track = 'extra').

  python3 -B scripts/gen_a2_eu_module.py              →  supabase/data_fixes/20261231_a2_eu_module.sql
  python3 -B scripts/gen_a2_eu_module.py --check      →  лише перевірка даних і слова діалогів, яких ще не вчили (приблизно, за основою)
  python3 -B scripts/gen_a2_eu_module.py --review F   →  звіт для носія у файл F

Дані — scripts/curriculum_a2_eu_data.py; знімок робочої бази (лише читання) — scripts/curriculum_a2_eu_snapshot.json:
слова всіх уроків A0–A2 і слова словника, які модуль бере в уроки.
Пакет: модуль і юніт, нові слова, точніші переклади наявних, 7 уроків (2 діалоги, 15 вправ, письмо й переказ), 2 тексти.
Вправи — як в уроках A2 (scripts/gen_curriculum_a2_v2.py, CourseA2). Модулі рівня, їхні уроки й перевірки не змінюються.
Повторний запуск нічого не змінює.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from types import SimpleNamespace

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import curriculum_a2_eu_data as D  # noqa: E402
import gen_writing as GW  # noqa: E402
import reading_lexicon as X  # noqa: E402
from full_lessons import CYR, HELPERS_SQL, Place, q, qj, uid  # noqa: E402
from gen_curriculum_a2_v2 import HELPER_TASK, MEDIATION_SITUATION, POS, SITUATIONS, CourseA2  # noqa: E402
from gen_curriculum_a2_v2 import forms_of as base_forms  # noqa: E402
from gen_phrases_a2 import SERBIAN  # noqa: E402
from lexeme_checks import DEFAULT_LABELS, check_generated, merged_in_main, normalize, vocab_type_for  # noqa: E402
from lexeme_lookup import lexeme_ids, with_keys, word_key  # noqa: E402

ROOT = HERE.parent
NAME = '20261231_a2_eu_module.sql'
OUT = ROOT / 'supabase' / 'data_fixes' / NAME
SNAP = json.loads((HERE / 'curriculum_a2_eu_snapshot.json').read_text(encoding='utf-8'))
LEVEL, MOD, STATUS, MINUTES = 'A2', 15, 'PUBLISHED', 20
AFTER = (1, 2, 3, 4, 6, 8, 12)                                # lib/goals.ts → GOAL_TRACKS.study.A2.after
SOURCE = 'claude_curriculum_a2_eu'
NOTE = ('a2_eu 20261231: модуль A2.15 «Europska unija» (поза рівнем) за схемою уроків A2 (curriculum_a2_v2). '
        'Бета, потрібна перевірка носієм.')
MODULE_ID = uid('module_a2eu', LEVEL, MOD)
UNIT_ID = uid('unit_a2eu', LEVEL, MOD, 1)
WORD = re.compile(r"[A-Za-zČĆĐŠŽčćđšžÀ-ž]+(?:-[A-Za-zČĆĐŠŽčćđšžÀ-ž]+)*")
SEED = 'a2eu'
WORDS = {1: (27, 27)}                                          # «ЄС 1» — усі країни ЄС; решта уроків — 20–25 слів
# Ключ уроку — (після якого модуля рівня відкривається, номер): від першого залежить «на слух» — коротка відповідь лише з A2.8
KEYS = [(AFTER[n - 1], n) for n in range(1, len(D.LESSONS) + 1)]
LESSONS = {k: dict(L, words=[v[0] for v in L['vocab']] + list(L['known'])) for k, L in zip(KEYS, D.LESSONS)}
IN_LESSONS: dict[str, list[str]] = {}
for _L in SNAP['lessons']:
    for _w, _ua in _L['words']:
        IN_LESSONS.setdefault(_w.lower(), []).append(f"{_L['level']}.{_L['module']}.{_L['order']}")


def lesson_id(key) -> str:
    return uid('lesson_a2eu', LEVEL, MOD, LESSONS[key]['slug'])


def forms_of(code: str) -> dict:
    """Як у gen_curriculum_a2_v2; «f@u Belgiji» — ще й форма «де?»: {gender: f, loc: u Belgiji}."""
    head, _, loc = code.partition('@')
    return {**base_forms(head), **({'loc': loc} if loc else {})}


def new_lexemes() -> list[dict]:
    rows = []
    for L in D.LESSONS:
        for v in L['vocab']:
            lemma, ua, pos, forms, ex = v[:5]
            p = POS[pos]
            rows.append(dict(lemma=lemma, normalized=normalize(lemma), ukrainian_translation=ua, part_of_speech=p, cefr=LEVEL,
                             vocabulary_type=vocab_type_for(p), forms=forms_of(forms), examples=[ex],
                             **{**DEFAULT_LABELS, **(v[5] if len(v) > 5 else {})}, **({'proper_noun': True} if p == 'noun' and lemma[0].isupper() else {})))
    return with_keys(rows, normalize)


NEW = {r['lemma'].lower(): r for r in new_lexemes()}
FIRST = [w for w in SNAP['existing'] if w not in IN_LESSONS]     # є в словнику, а в уроці — вперше тут


def lex_map() -> dict:
    lex = {w.lower(): (w, ua) for L in SNAP['lessons'] for w, ua in L['words']}
    lex |= {k: (v[0], v[1]) for k, v in SNAP['existing'].items()}
    lex |= {k: (lex[k][0], ua) for k, (ua, _ex) in D.TRANSLATIONS.items()}
    return lex | {k: (r['lemma'], r['ukrainian_translation']) for k, r in NEW.items()}


class CourseEU(CourseA2):
    """Українська назва з великої (Шенгенська зона, Західна Європа), хоч хорватська лема — з малої."""

    def display_ua(self, word: str) -> str:
        t = self.lex[word.lower()][1]
        return t if re.match(r'(Шенгенська|Центральна|Південна|Західна) ', t) else super().display_ua(word)


def build_course() -> CourseEU:
    pool = [w for L in SNAP['lessons'] for w, _ua in L['words']]
    return CourseEU(level=LEVEL, lessons=LESSONS, place={k: Place(MOD, k[1], k[1]) for k in KEYS}, lex=lex_map(),
                    situations=SITUATIONS, grammar_keys={L['grammar'] for L in D.LESSONS}, seed_prefix=SEED, extra_pool=pool,
                    words_range=(20, 27), vocab_counts=(3, 2, 3))


def writing_d() -> SimpleNamespace:
    out = {}
    for k, L in LESSONS.items():
        med = {'direction': 'ua_hr', 'source': L['mediation']['friend'], **L['mediation']}
        out[lesson_id(k)] = dict(title=f'ЄС {k[1]}: {L["title"][0]}', level=LEVEL, write=L['write'], mediation=med)
    return SimpleNamespace(DATE=D.DATE, TITLE='модуль A2.15 «Europska unija»', LEVELS={LEVEL}, MEDIATION_SITUATION=MEDIATION_SITUATION, LESSONS=out)


# ----------------------------------------------------------------------------- знайомі слова
def known_lemmas(upto: int) -> set[str]:
    """Леми уроків A0, A1, модулів A2 до того, після якого відкривається урок `upto`, і уроків модуля 1…upto."""
    out = {w.lower() for L in SNAP['lessons'] if L['track'] == 'core' and (L['level'] != LEVEL or L['module'] <= AFTER[upto - 1]) for w, _ in L['words']}
    return out | {w.lower() for k in KEYS if k[1] <= upto for w in LESSONS[k]['words']}


def tokens_of(lemmas) -> set[str]:
    return {t.lower() for w in lemmas for t in WORD.findall(w)}


def maybe_unknown(key) -> list[str]:
    """Слова діалогів, основи яких немає серед вивчених (приблизно: перші літери; відмінки з чергуванням теж потрапляють сюди)."""
    known = tokens_of(known_lemmas(key[1])) | {k.lower() for k in X.KNOWN}
    stems = {normalize(k)[:max(3, min(5, len(k) - 2))] for k in known if len(k) >= 4}
    toks = [t for _, _, turns in LESSONS[key]['scenes'] for _, hr, _ in turns for t in WORD.findall(hr)]
    return list(dict.fromkeys(t for t in toks if t.lower() not in known and len(t) > 3 and not any(normalize(t).startswith(s) for s in stems)))


# ----------------------------------------------------------------------------- тексти
def reading_rows() -> tuple[list[dict], list[str]]:
    errors, rows = [], []
    in_lessons = set(IN_LESSONS) | set(NEW) | set(SNAP['existing'])
    for t in D.READING:
        code = t['code']
        known = known_lemmas(t['after'])
        known |= tokens_of(known) | {k.lower() for k in X.KNOWN} | {w.lower() for w in X.NAMES}
        toks = [w.lower() for w in WORD.findall(t['body_hr'])]
        gl = {**{f: v for f, v in D.SHARED.items() if f in toks}, **D.GLOSS[code]}
        errors += [f'{code}: «{x}» — словничок і текст розходяться' for x in set(toks) ^ set(gl)]
        entries, unknown = [], []
        for form in dict.fromkeys(x for x in toks if x in gl):
            lemma, pos, gram, ua = gl[form]
            if not CYR.search(ua) or not CYR.search(pos) or (not gram and form != lemma.lower()):
                errors.append(f'{code}: «{form}» — переклад, частина мови чи підказка')
            entries.append({'form': form, 'lemma': lemma, 'ua': ua, 'lesson': lemma.lower() in in_lessons, 'pos': pos, **({'gram': gram} if gram else {})})
        unknown = [x for x in toks if x in gl and gl[x][0].lower() not in known and not re.match(r'ім’я|прізвище|назва місця', gl[x][1])]
        ratio = 1 - len(unknown) / len(toks)
        if ratio < 0.9:
            errors.append(f'{code}: знайомих слів {ratio:.0%}: {unknown}')
        if not 60 <= len(toks) <= 140:
            errors.append(f'{code}: {len(toks)} слів (60–140)')
        for qu, ans, opts in t['questions']:
            if ans not in opts or len(set(opts)) != 3 or not CYR.search(qu):
                errors.append(f'{code}: питання «{qu}»')
        if len(t['questions']) != 3 or CYR.search(t['body_hr']) or not CYR.search(t['body_ua']):
            errors.append(f'{code}: 3 питання, мова тексту')
        rows.append(dict(t, glossary=entries, word_count=len(toks), known_ratio=ratio, order=int(code[-3:]), unknown=unknown,
                         questions=[{'question_ua': a, 'options': c, 'answer': b} for a, b, c in t['questions']]))
    return rows, errors


# ----------------------------------------------------------------------------- перевірка даних
def validate(c: CourseEU) -> tuple[list[str], list[str]]:
    for k in KEYS:
        c.validate_lesson(k)
        if len(c.lesson_exercises(k)) != 15 or len({e['type'] for e in c.lesson_exercises(k)}) < 7:
            c.errors.append(f'урок {k[1]}: вправи — {[e["type"] for e in c.lesson_exercises(k)]}')
    errors, seen = list(c.errors), {}
    for k in KEYS:
        lo, hi = WORDS.get(k[1], (20, 25))
        if not lo <= len(LESSONS[k]['words']) <= hi:
            errors.append(f'урок {k[1]}: слів {len(LESSONS[k]["words"])} (має бути {lo}–{hi})')
        for w in LESSONS[k]['words']:
            lw = w.lower()
            if lw in seen:
                errors.append(f'урок {k[1]}: «{w}» уже є в уроці {seen[lw]} модуля')
            seen[lw] = k[1]
            if (lw in NEW) == (lw in SNAP['existing']):
                errors.append(f'урок {k[1]}: «{w}» — має бути або новим, або зі словника')
            later = [x for x in IN_LESSONS.get(lw, []) if not x.startswith('A0.')]
            if lw in NEW and lw in IN_LESSONS or later:
                errors.append(f'урок {k[1]}: «{w}» уже є в уроках {IN_LESSONS[lw]}')
    errors += [f'переклад: «{w}» немає серед слів словника' for w in D.TRANSLATIONS if w not in SNAP['existing']]
    e, warnings = check_generated(new_lexemes(), merged_in_main(OUT), existing={k: v[2] for k, v in SNAP['existing'].items()})
    errors += e + GW.validate('a2_eu', writing_d()) + reading_rows()[1]
    hr_texts = [hr for L in D.LESSONS for s in L['scenes'] for _, hr, _ in s[2]] + [m for L in D.LESSONS for key in ('write', 'mediation') for m in L[key]['models']]
    hr_texts += [x for r in new_lexemes() for x in r['examples']] + [x[0] for L in D.LESSONS for x in L['listening']['script']] + [t['body_hr'] for t in D.READING]
    errors += [f'не хорватська норма: {t!r}' for t in hr_texts if SERBIAN.search(t)]
    examples = [x for r in new_lexemes() for x in r['examples']]
    errors += [f'однаковий приклад: {x!r}' for x in set(examples) if examples.count(x) > 1]
    warnings += [f'урок {k[1]}: можливо, ще не вчили: {maybe_unknown(k)}' for k in KEYS]
    warnings += [f'{r["code"]}: знайомих слів {r["known_ratio"]:.0%}, слів {r["word_count"]}, нові: {r["unknown"]}' for r in reading_rows()[0]]
    return errors, warnings


# ----------------------------------------------------------------------------- SQL
def review_sql(kind: str, ident: str) -> str:
    return ('  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)\n'
            f"  values ({q(kind)}, {ident}, null, {q(STATUS)}, 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)});")


def structure_sql() -> str:
    (t_ua, t_hr), (u_ua, u_hr) = D.MODULE['title'], D.MODULE['unit']
    return f"""-- 1. Модуль A2.{MOD} — поза рівнем
do $$
begin
  if exists (select 1 from public.modules where id = {q(MODULE_ID)}) then return; end if;  -- уже створено
  insert into public.modules (id, level_code, title_ua, title_hr, description, order_index, status, track)
  values ({q(MODULE_ID)}, {q(LEVEL)}, {q(f'Модуль A2.{MOD} — {t_ua}')}, {q(f'Modul A2.{MOD} — {t_hr}')}, {q(D.MODULE['description'])}, {MOD}, {q(STATUS)}, 'extra');
  insert into public.units (id, module_id, title_ua, title_hr, objectives, order_index, status)
  values ({q(UNIT_ID)}, {q(MODULE_ID)}, {q(u_ua)}, {q(u_hr)}, {qj(D.MODULE['objectives'])}, 1, {q(STATUS)});
end $$;
"""


def lexemes_sql() -> str:
    data = [{'key': word_key(r)} | {k: r[k] for k in ('lemma', 'normalized', 'ukrainian_translation', 'part_of_speech', 'vocabulary_type', 'forms', 'examples',
                               'register', 'regionality', 'usage_tags')} for r in new_lexemes()]
    fixes = [dict(lemma=k, ua=ua, ex=ex) for k, (ua, ex) in D.TRANSLATIONS.items()]
    return f"""-- 2. Нові слова ({len(data)})
insert into public.lexemes (lemma, normalized, language, part_of_speech, cefr, ukrainian_translation, vocabulary_type, forms, examples,
                            register, regionality, usage_tags, status, source)
select t.lemma, t.normalized, 'hr', t.part_of_speech, {q(LEVEL)}, t.ukrainian_translation, t.vocabulary_type, t.forms, t.examples,
       t.register, t.regionality, t.usage_tags, {q(STATUS)}, {q(SOURCE)}
  from jsonb_to_recordset({qj(data)})
    as t(key text, lemma text, normalized text, ukrainian_translation text, part_of_speech text, vocabulary_type text, forms jsonb, examples jsonb,
         register text, regionality text, usage_tags text[])
 where pg_temp.is_new_word(t.key, t.part_of_speech)
on conflict do nothing;

-- 2а. Слова словника: точніший переклад чи приклад ({len(fixes)}); рівень A2 — словам, які вперше вчать у цьому модулі ({len(FIRST)})
do $$
declare r record; v public.lexemes%rowtype; v_examples jsonb; v_cefr text;
begin
  for r in select x.id, f.ua, f.ex, x.id in ({lexeme_ids(FIRST)}) as first_here
             from public.lexemes x left join (select pg_temp.lexeme(t.lemma) as word_id, t.* from jsonb_to_recordset({qj(fixes)}) as t(lemma text, ua text, ex text)) f on f.word_id = x.id
            where f.word_id is not null or x.id in ({lexeme_ids(FIRST)}) loop
    select * into v from public.lexemes where id = r.id;
    v_examples := case when r.ex is null or v.examples ? r.ex then v.examples else v.examples || to_jsonb(r.ex) end;
    v_cefr := case when r.first_here then {q(LEVEL)} else v.cefr end;
    if coalesce(r.ua, v.ukrainian_translation) = v.ukrainian_translation and v_examples = v.examples and v_cefr is not distinct from v.cefr then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', v.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = v.id), 0) + 1,
            to_jsonb(v), 'a2_eu: переклад, приклад чи рівень слова для модуля A2.15 — стара версія');
    update public.lexemes set ukrainian_translation = coalesce(r.ua, ukrainian_translation), examples = v_examples, cefr = v_cefr,
           version = version + 1 where id = v.id;
  end loop;
end $$;
"""


def lesson_sql(c: CourseEU, key, tasks: list[dict]) -> str:
    L, n, lid = c.lessons[key], key[1], lesson_id(key)
    (t_ua, t_hr), (g_level, g_title) = L['title'], L['grammar']
    s = [f'-- ЄС {n}: {t_ua} — {len(L["words"])} слів', 'do $$', 'declare', f'  v_lesson constant uuid := {q(lid)};',
         '  v_gid uuid;', '  v_pos int := 0;', 'begin',
         '  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено',
         f"  select id into v_gid from public.grammar_topics where cefr = {q(g_level)} and title_ua = {q(g_title)} and status = 'PUBLISHED' order by created_at limit 1;",
         f"  if v_gid is null then raise exception 'Немає теми граматики {g_level} «{g_title}»'; end if;",
         '  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)',
         f"  values (v_lesson, {q(UNIT_ID)}, {q(LEVEL)}, {q(f'ЄС {n}: {t_ua}')}, {q(f'EU {n}: {t_hr}')}, {qj(L['objectives'])}, {MINUTES}, {q(STATUS)}, {n});"]
    s += [f'  v_pos := pg_temp.word(v_lesson, {q(w)}, v_pos);' for w in L['words']]
    s += ['  v_pos := v_pos + 1;',
          "  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');",
          '  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;']
    for i, ex in enumerate(c.lesson_exercises(key), 1):
        eid = uid('exercise_a2eu', LEVEL, MOD, n, i)
        if ex['type'] == 'listening_dialogue':
            s.append(f"  v_pos := pg_temp.ex_task(v_lesson, v_pos, {q(eid)}, 'listening_dialogue', {q(ex['question'])}, {q(ex['answer'])}, "
                     f"{q(LEVEL)}, {q(STATUS)}, {qj(ex['task'])}, true, 'listening');")
            s.append(review_sql('exercise', q(eid)))
            continue
        opts = 'null' if ex['options'] is None else qj(ex['options'])
        s.append(f"  v_pos := pg_temp.ex(v_lesson, v_pos, {q(eid)}, {q(ex['type'])}, {q(ex['question'])}, "
                 f"{q(ex['answer'])}, {opts}, {q(LEVEL)}, {i}, {q(STATUS)}, {q(ex.get('word'))}, {q(ex['skill'])});")
    for r in tasks:
        s.append(f"  v_pos := pg_temp.ex_task(v_lesson, v_pos, {q(r['id'])}, {q(r['type'])}, {q(r['question'])}, {q(r['answer'])}, "
                 f"{q(LEVEL)}, {q(STATUS)}, {qj(r['task'])}, false, {q(r['skill'])});")
        s.append(review_sql('exercise', q(r['id'])))
    for si, (s_ua, s_hr, turns) in enumerate(L['scenes'], 1):
        cid = uid('conversation_a2eu', LEVEL, MOD, n, si)
        s.append('  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)')
        s.append(f"  values ({q(cid)}, v_lesson, {q(s_ua)}, {q(s_hr)}, {6000 + n * 10 + si}, {q(LEVEL)}, {q(L['situation'])}, {q(STATUS)}, {q(SOURCE)});")
        s += [f"  perform pg_temp.turn({q(uid('turn_a2eu', LEVEL, MOD, n, si, i))}, {q(cid)}, {q(sp)}, {q(hr)}, {q(ua)}, {i});"
              for i, (sp, hr, ua) in enumerate(turns, 1)]
    return '\n'.join(s + [review_sql('lesson', 'v_lesson'), 'end $$;', ''])


def reading_sql() -> str:
    out = [f'-- 4. Тексти для читання ({len(D.READING)})']
    for r in reading_rows()[0]:
        out.append(
            'insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)\n'
            f"values ({q(r['code'])}, {q(LEVEL)}, {q(r['type'])}, 'education', {MOD}, {q(r['title'][0])}, {q(r['title'][1])},\n"
            f"        {q(r['body_hr'])},\n        {q(r['body_ua'])},\n        {qj(r['glossary'])},\n        {qj(r['questions'])}, "
            f"{r['word_count']}, {r['known_ratio']:.3f}, {r['order']}, {q(STATUS)}, {q(SOURCE)})\non conflict (code) do nothing;")
    out.append(f"""
insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
select 'reading_text', r.id, null, {q(STATUS)}, 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)}
  from public.reading_texts r where r.source = {q(SOURCE)}
   and not exists (select 1 from public.content_reviews c where c.entity_id = r.id and c.notes = {q(NOTE)});
""")
    return '\n'.join(out)


def selfcheck_sql() -> str:
    words = sum(len(L['words']) for L in LESSONS.values())
    return f"""-- Самоперевірка: якщо щось не так — усе відкочується
do $$
declare v_words int; v_new int; v_bad int;
begin
  select count(*) into v_new from public.lexemes where source = {q(SOURCE)} and status = 'PUBLISHED';
  select count(*) into v_words from public.lesson_items li join public.lessons l on l.id = li.lesson_id
   where l.unit_id = {q(UNIT_ID)} and li.item_type = 'lexeme';
  if v_new <> {len(NEW)} or v_words <> {words} then raise exception 'Слів: нових %, в уроках % (очікувалось {len(NEW)} і {words})', v_new, v_words; end if;
  select count(*) into v_bad from public.lessons l where l.unit_id = {q(UNIT_ID)}
     and ((select count(*) from public.conversations c where c.lesson_id = l.id and c.status = 'PUBLISHED') <> 2
          or (select count(*) from public.lesson_items li where li.lesson_id = l.id and li.item_type = 'exercise' and li.required) <> 15
          or (select count(*) from public.lesson_items li where li.lesson_id = l.id and li.item_type = 'exercise' and not li.required) <> 2);
  if v_bad > 0 or (select count(*) from public.lessons where unit_id = {q(UNIT_ID)} and status = 'PUBLISHED') <> {len(KEYS)} then
    raise exception 'Уроки модуля A2.15: неправильний склад (%)', v_bad;
  end if;
  if (select track from public.modules where id = {q(MODULE_ID)}) <> 'extra' then raise exception 'Модуль A2.15 має бути поза рівнем'; end if;
  if (select count(*) from public.reading_texts where source = {q(SOURCE)}) <> {len(D.READING)} then
    raise exception 'Тексти: не та кількість (такі коди вже є?)';
  end if;
  raise notice 'Готово: {NAME} — уроків {len(KEYS)}, слів %, нових %, текстів {len(D.READING)}', v_words, v_new;
end $$;

commit;
"""


def build(c: CourseEU) -> str:
    tasks: dict = {}
    for r in GW.rows(writing_d()):
        tasks.setdefault(r['lesson'], []).append(r)
    head = f"""-- =====================================================================
-- Модуль A2.{MOD} «Europska unija» (Європейський Союз) — поза рівнем (modules.track = 'extra')
-- Згенеровано: python3 -B scripts/gen_a2_eu_module.py (не редагуйте вручну).
--   * {len(KEYS)} уроків «ЄС 1…{len(KEYS)}», {len(NEW)} нових слів, {len(D.READING)} тексти для читання.
--   * Модулі рівня, їхні уроки й перевірки не змінюються; нічого не видаляється. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;
"""
    return '\n'.join([head, HELPERS_SQL, HELPER_TASK, structure_sql(), lexemes_sql(), '-- 3. Уроки',
                      *(lesson_sql(c, k, tasks[lesson_id(k)]) for k in KEYS), reading_sql(), selfcheck_sql()])


# ----------------------------------------------------------------------------- звіт для носія
def review(c: CourseEU) -> str:
    out = ['# Модуль A2.15 «Europska unija» — для носія мови (2026-12-27)', '',
           'Бета (опубліковано одразу після запуску). Позначте рядок і напишіть, як краще.', '', '## Що варто глянути носію', '', *D.ASK, '']
    for k in KEYS:
        L = LESSONS[k]
        out += [f'## ЄС {k[1]}: {L["title"][0]} (*{L["title"][1]}*)', '', f'Відкривається після A2.{k[0]}. Граматика (нагадування): {L["grammar"][1]} ({L["grammar"][0]}).', '',
                '| Слово | Переклад | Рід / вид | Мітки | Приклад |', '|---|---|---|---|---|']
        for w in L['words']:
            r = NEW.get(w.lower())
            if r:
                f = r['forms']
                out.append(f"| *{w}* | {r['ukrainian_translation']} | {f.get('gender') or ' / '.join(x for x in (f.get('aspect'), f.get('pair')) if x)} "
                           f"| {', '.join([r['register'], *r['usage_tags']])} | {' '.join(r['examples'])} |")
            else:
                out.append(f'| *{w}* | {c.lex[w.lower()][1]} | є в словнику | | {(D.TRANSLATIONS.get(w.lower()) or ("", ""))[1] or ""} |')
        for i, (s_ua, s_hr, turns) in enumerate(L['scenes'], 1):
            out += ['', f'**Діалог {i}: {s_hr}** ({s_ua})', ''] + [f'- **{sp}:** {hr} — {ua}' for sp, hr, ua in turns]
        out += ['', '| Вправа | Завдання | Відповідь | Варіанти |', '|---|---|---|---|']
        for ex in c.lesson_exercises(k):
            opts = ' · '.join(ex['options']) if ex['options'] and ex['type'] not in ('sentence_builder', 'listening') else ''
            out.append(f"| {ex['type']} | {ex['question']} | {ex['answer']} | {opts} |")
        s, w, m = L['listening'], L['write'], L['mediation']
        out += ['', f'**На слух.** {s["situation"]}', '', *(f'- *{x[0]}* — {x[1]}' for x in s['script']), '',
                f'**Письмо.** {w["situation"]} Підказки: {", ".join(f"*{h}*" for h in w["hints"])}', '', *(f'- *{x}*' for x in w['models']), '',
                f'**Переказ хорватською.** Друг просить: «{m["friend"]}»', '', *(f'- *{x}*' for x in m['models']), '']
    out += ['## Тексти', '']
    for r in reading_rows()[0]:
        out += [f'**{r["title"][0]}** (*{r["title"][1]}*), знайомих слів {r["known_ratio"]:.0%}', '', *(f'> {x}  ' for x in r['body_hr'].split('\n')), '',
                *(f'> {x}  ' for x in r['body_ua'].split('\n')), '']
    return '\n'.join(out)


def main():
    c = build_course()
    errors, warnings = validate(c)
    print(*(f'увага: {w}' for w in warnings), sep='\n')
    if errors:
        raise SystemExit('ПОМИЛКИ:\n  ' + '\n  '.join(errors))
    if '--review' in sys.argv:
        Path(sys.argv[sys.argv.index('--review') + 1]).write_text(review(c), encoding='utf-8')
    elif '--check' not in sys.argv:
        if merged_in_main(OUT) and '--force' not in sys.argv:
            raise SystemExit(f'{NAME} уже в main — не перезаписується')
        OUT.write_text(build(c), encoding='utf-8')
        print(f'OK → {OUT.relative_to(ROOT)}: {OUT.stat().st_size // 1024} КБ')


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""
Модуль A0.14 «Dokumenti: prvi koraci» (документи: перші кроки) — поза рівнем (modules.track = 'extra').

  python3 -B scripts/gen_a0_documents_module.py              →  supabase/data_fixes/20261227_a0_documents_module.sql
  python3 -B scripts/gen_a0_documents_module.py --check      →  лише перевірка даних і частка знайомих слів у діалогах
  python3 -B scripts/gen_a0_documents_module.py --review F   →  звіт для носія у файл F

Дані — scripts/curriculum_a0_documents_data.py; знімок робочої бази (лише читання) — scripts/curriculum_a0_documents_snapshot.json:
слова уроків A0, усі уроки A0–A2, де є слово, і переклад та рівень слів, які вже є в словнику.
Пакет: модуль і юніт, нові слова, точніші переклади наявних, 8 уроків (2 діалоги, 15 вправ, письмо й переказ), 18 фраз,
3 тексти; чотирьом текстам про курси — ситуація «Навчання». Модулі рівня, їхні уроки й перевірки не змінюються. Повторний запуск нічого не змінює.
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
import curriculum_a0_documents_data as D  # noqa: E402
import gen_writing as GW  # noqa: E402
import reading_lexicon as X  # noqa: E402
from full_lessons import CYR, HELPERS_SQL, Place, q, qj, uid  # noqa: E402
from gen_a0_pets_module import GRAMMAR_A0, HELPER_TASK, SITUATIONS, CourseA0Pets, forms_of  # noqa: E402
from gen_phrases_a2 import SERBIAN, normalized  # noqa: E402
from lexeme_checks import DEFAULT_LABELS, check_generated, merged_in_main, normalize, vocab_type_for  # noqa: E402
from lexeme_lookup import lexeme_ids, with_keys, word_key  # noqa: E402

ROOT = HERE.parent
NAME = '20261227_a0_documents_module.sql'
OUT = ROOT / 'supabase' / 'data_fixes' / NAME
SNAP = json.loads((HERE / 'curriculum_a0_documents_snapshot.json').read_text(encoding='utf-8'))
LEVEL, MOD, STATUS = 'A0', 14, 'PUBLISHED'
AFTER = (2, 3, 4, 5, 6, 7, 8, 9)                              # lib/goals.ts → GOAL_TRACKS.documents.A0.after
SOURCE = 'claude_curriculum_a0_documents'
NOTE = ('a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). '
        'Бета, потрібна перевірка носієм.')
POS = {'n': 'noun', 'v': 'verb', 'adj': 'adjective', 'adv': 'adverb', 'int': 'interjection', 'ph': 'phrase'}
MODULE_ID = uid('module_a0docs', LEVEL, MOD)
UNIT_ID = uid('unit_a0docs', LEVEL, MOD, 1)
WORD = re.compile(r"[A-Za-zČĆĐŠŽčćđšžÀ-ž]+(?:-[A-Za-zČĆĐŠŽčćđšžÀ-ž]+)*")
SEED = 'a0docs-2'                                              # з ним у кожному уроці вистачає однозначних слів для вправ «напишіть»
NO_VOCAB = {'oib', 'mup'}                                     # відповідь видно в самому перекладі чи це абревіатура
KEYS = [(MOD, n) for n in range(1, len(D.LESSONS) + 1)]
LESSONS = {k: dict(L, words=[v[0] for v in L['vocab']] + list(L['known'])) for k, L in zip(KEYS, D.LESSONS)}


def lesson_id(key) -> str:
    return uid('lesson_a0docs', LEVEL, MOD, LESSONS[key]['slug'])


def new_lexemes() -> list[dict]:
    rows = []
    for L in D.LESSONS:
        for v in L['vocab']:
            lemma, ua, pos, forms, ex = v[:5]
            p = POS[pos]
            vtype = {'phrase': 'chunk' if forms else 'formulaic'}.get(p) or vocab_type_for(p)
            rows.append(dict(lemma=lemma, normalized=normalize(lemma), ukrainian_translation=ua, part_of_speech=p, cefr=LEVEL,
                             vocabulary_type=vtype, forms=forms_of(forms), examples=[ex] if isinstance(ex, str) else list(ex),
                             **{**DEFAULT_LABELS, **(v[5] if len(v) > 5 else {})}))
    return with_keys(rows, normalize)


NEW = {r['lemma'].lower(): r for r in new_lexemes()}


def lex_map() -> dict:
    lex = {w.lower(): (w, ua) for L in SNAP['a0'] for w, ua in L['words']}
    lex |= {k: (v[0], v[1]) for k, v in SNAP['existing'].items()}
    lex |= {k: (lex[k][0], ua) for k, (ua, _ex) in D.TRANSLATIONS.items()}
    return lex | {k: (r['lemma'], r['ukrainian_translation']) for k, r in NEW.items()}


def build_course() -> CourseA0Pets:
    pool = [w for L in SNAP['a0'] for w, _ua in L['words']]
    return CourseA0Pets(level=LEVEL, lessons=LESSONS, place={k: Place(MOD, k[1], k[1]) for k in KEYS}, lex=lex_map(),
                        situations=SITUATIONS, grammar_keys=GRAMMAR_A0,
                        seed_prefix=SEED, extra_pool=pool, words_range=(20, 25), vocab_counts=(3, 2, 3), no_vocab=NO_VOCAB)


def writing_d() -> SimpleNamespace:
    return SimpleNamespace(
        DATE=D.DATE, TITLE='модуль A0.14 «Dokumenti: prvi koraci»', LEVELS={LEVEL},
        MEDIATION_SITUATION='Друг не знає хорватської. Перекажіть йому українською головне.',
        LESSONS={lesson_id(k): dict(title=f'Документи {k[1]}: {L["title"][0]}', level=LEVEL, write=L['write'], mediation=L['mediation'])
                 for k, L in LESSONS.items()})


# ----------------------------------------------------------------------------- частка знайомих слів у діалогах
def tokens_of(lemmas) -> set[str]:
    return {t.lower() for w in lemmas for t in WORD.findall(w)}


def coverage(key) -> tuple[float, list[str]]:
    """Знайоме — слова уроків рівня до AFTER включно, цього й попередніх уроків модуля, службові слова й імена."""
    n = key[1]
    known = tokens_of(w for L in SNAP['a0'] if L['module'] <= AFTER[n - 1] for w, _ in L['words'])
    known |= tokens_of(w for k in KEYS if k[1] <= n for w in LESSONS[k]['words']) | {k.lower() for k in X.KNOWN}
    toks = [t for _, _, turns in LESSONS[key]['scenes'] for _, hr, _ in turns for t in WORD.findall(hr)]
    unknown = [t for t in toks if D.FORMS.get(t.lower(), t.lower()) not in known and D.FORMS.get(t.lower()) != '*']
    return 1 - len(unknown) / len(toks), unknown


# ----------------------------------------------------------------------------- тексти
def reading_rows() -> tuple[list[dict], list[str]]:
    errors, rows = [], []
    known = tokens_of(w for L in SNAP['a0'] for w, _ in L['words']) | {k.lower() for k in X.KNOWN}
    known |= {w.lower() for L in SNAP['a0'] for w, _ in L['words']} | {w.lower() for L in LESSONS.values() for w in L['words']}
    in_lessons = set(SNAP['lessons']) | set(NEW) | set(SNAP['existing'])
    names: set[str] = set()
    for i, t in enumerate(D.READING, 27):
        code = t['code']
        toks = [w.lower() for w in WORD.findall(t['body_hr'])]
        gl = {g[0]: g for g in t['gloss']}
        errors += [f'{code}: «{x}» — словничок і текст розходяться' for x in set(toks) ^ set(gl)]
        entries = []
        for form in dict.fromkeys(x for x in toks if x in gl):
            _, lemma, pos, gram, ua = gl[form]
            if not CYR.search(ua) or not CYR.search(pos) or (not gram and form != lemma.lower()):
                errors.append(f'{code}: «{form}» — переклад, частина мови чи підказка')
            entries.append({'form': form, 'lemma': lemma, 'ua': ua, 'lesson': lemma.lower() in in_lessons, 'pos': pos,
                            **({'gram': gram} if gram else {})})
        unknown = [x for x in toks if x in gl and gl[x][1].lower() not in known and gl[x][1] not in names]
        ratio = 1 - len(unknown) / len(toks)
        if ratio < 0.85:
            errors.append(f'{code}: знайомих слів {ratio:.0%}: {unknown}')
        for qu, ans, opts in t['questions']:
            if ans not in opts or len(set(opts)) != 3:
                errors.append(f'{code}: питання «{qu}»')
        if len(t['questions']) != 3 or CYR.search(t['body_hr']) or not CYR.search(t['body_ua']):
            errors.append(f'{code}: 3 питання, мова тексту')
        rows.append(dict(t, glossary=entries, word_count=len(toks), known_ratio=ratio, order=i,
                         questions=[{'question_ua': a, 'options': c, 'answer': b} for a, b, c in t['questions']]))
    return rows, errors


# ----------------------------------------------------------------------------- перевірка даних
def validate(c: CourseA0Pets) -> tuple[list[str], list[str]]:
    for k in KEYS:
        c.validate_lesson(k)
        c.lesson_exercises(k)
    errors, seen = list(c.errors), {}
    for k in KEYS:
        for w in LESSONS[k]['words']:
            lw = w.lower()
            if lw in seen:
                errors.append(f'урок {k[1]}: «{w}» уже є в уроці {seen[lw]} модуля')
            seen[lw] = k[1]
            if lw in NEW and lw in SNAP['lessons']:
                errors.append(f'урок {k[1]}: нове слово «{w}» уже є в уроках {SNAP["lessons"][lw]}')
            if lw not in NEW and lw not in SNAP['existing']:
                errors.append(f'урок {k[1]}: «{w}» немає ні серед нових, ні в словнику')
            later = any(x.startswith('A0 ') for x in SNAP['lessons'].get(lw, []))
            if later != (w in LESSONS[k]['early']):
                errors.append(f'урок {k[1]}: «{w}» — слово рівня A0 {SNAP["lessons"].get(lw)}: перелік early не збігається')
            if w in LESSONS[k]['early'] and any(lw == x.lower() for m in SNAP['a0'] if m['module'] <= AFTER[k[1] - 1] for x, _ in m['words']):
                errors.append(f'урок {k[1]}: «{w}» — на цей час уже вивчене в рівні')
    e, warnings = check_generated(new_lexemes(), merged_in_main(OUT), existing={k: v[2] for k, v in SNAP['existing'].items()})
    errors += e + GW.validate('a0_documents', writing_d()) + reading_rows()[1]
    for k in KEYS:
        share, unknown = coverage(k)
        (errors if share < 0.9 else warnings).append(f'урок {k[1]}: знайомих слів у діалогах {share:.0%}; нові: {unknown}')
    hr_texts = [hr for L in D.LESSONS for s in L['scenes'] for _, hr, _ in s[2]] + [p[0] for p in D.PHRASES]
    hr_texts += [x for r in new_lexemes() for x in r['examples']] + [m for L in D.LESSONS for m in L['write']['models']]
    errors += [f'не хорватська норма: {t!r}' for t in hr_texts if SERBIAN.search(t)]
    for hr, ua in D.PHRASES:
        if CYR.search(hr) or not CYR.search(ua) or hr[-1] not in '.?!' or hr.endswith('?') != ua.endswith('?'):
            errors.append(f'фраза {hr!r}')
    return errors, warnings


# ----------------------------------------------------------------------------- SQL
def review_sql(kind: str, ident: str, indent: str = '  ') -> str:
    return (f'{indent}insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)\n'
            f"{indent}values ({q(kind)}, {ident}, null, {q(STATUS)}, 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)});")


def structure_sql() -> str:
    (t_ua, t_hr), (u_ua, u_hr) = D.MODULE['title'], D.MODULE['unit']
    return f"""-- 1. Модуль A0.{MOD} — поза рівнем
do $$
begin
  if exists (select 1 from public.modules where id = {q(MODULE_ID)}) then return; end if;  -- уже створено
  insert into public.modules (id, level_code, title_ua, title_hr, description, order_index, status, track)
  values ({q(MODULE_ID)}, {q(LEVEL)}, {q(f'Модуль A0.{MOD} — {t_ua}')}, {q(f'Modul A0.{MOD} — {t_hr}')}, {q(D.MODULE['description'])}, {MOD}, {q(STATUS)}, 'extra');
  insert into public.units (id, module_id, title_ua, title_hr, objectives, order_index, status)
  values ({q(UNIT_ID)}, {q(MODULE_ID)}, {q(u_ua)}, {q(u_hr)}, {qj(D.MODULE['objectives'])}, 1, {q(STATUS)});
end $$;
"""


def lexemes_sql() -> str:
    data = [{'key': word_key(r)} | {k: r[k] for k in ('lemma', 'normalized', 'ukrainian_translation', 'part_of_speech', 'vocabulary_type', 'forms', 'examples',
                               'register', 'regionality', 'usage_tags')} for r in new_lexemes()]
    fixes = [dict(lemma=k, ua=ua, ex=ex) for k, (ua, ex) in D.TRANSLATIONS.items()]
    first = [w for w in SNAP['existing'] if w not in SNAP['lessons']]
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

-- 2а. Слова словника: точніший переклад чи приклад ({len(fixes)}); рівень A0 — словам, які вперше вчать у цьому модулі ({len(first)})
do $$
declare r record; v public.lexemes%rowtype; v_examples jsonb; v_cefr text;
begin
  for r in select x.id, f.ua, f.ex, x.id in ({lexeme_ids(first)}) as first_here
             from public.lexemes x left join (select pg_temp.lexeme(t.lemma) as word_id, t.* from jsonb_to_recordset({qj(fixes)}) as t(lemma text, ua text, ex text)) f on f.word_id = x.id
            where f.word_id is not null or x.id in ({lexeme_ids(first)}) loop
    select * into v from public.lexemes where id = r.id;
    v_examples := case when r.ex is null or v.examples ? r.ex then v.examples else v.examples || to_jsonb(r.ex) end;
    v_cefr := case when r.first_here then 'A0' else v.cefr end;
    if coalesce(r.ua, v.ukrainian_translation) = v.ukrainian_translation and v_examples = v.examples and v_cefr is not distinct from v.cefr then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', v.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = v.id), 0) + 1,
            to_jsonb(v), 'a0_documents: переклад, приклад чи рівень слова для модуля A0.14 — стара версія');
    update public.lexemes set ukrainian_translation = coalesce(r.ua, ukrainian_translation), examples = v_examples, cefr = v_cefr,
           version = version + 1 where id = v.id;
  end loop;
end $$;
"""


def lesson_sql(c: CourseA0Pets, key, tasks: list[dict]) -> str:
    L, n, lid = c.lessons[key], key[1], lesson_id(key)
    t_ua, t_hr = L['title']
    s = [f'-- Документи {n}: {t_ua} — {len(L["words"])} слів', 'do $$', 'declare', f'  v_lesson constant uuid := {q(lid)};',
         '  v_gid uuid;', '  v_pos int := 0;', 'begin',
         '  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено',
         f"  select id into v_gid from public.grammar_topics where cefr = {q(LEVEL)} and title_ua = {q(L['grammar'])} and status = 'PUBLISHED' order by created_at limit 1;",
         f"  if v_gid is null then raise exception 'Немає теми граматики «{L['grammar']}»'; end if;",
         '  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)',
         f"  values (v_lesson, {q(UNIT_ID)}, {q(LEVEL)}, {q(f'Документи {n}: {t_ua}')}, {q(f'Dokumenti {n}: {t_hr}')}, {qj(L['objectives'])}, 15, {q(STATUS)}, {n});"]
    s += [f'  v_pos := pg_temp.word(v_lesson, {q(w)}, v_pos);' for w in L['words']]
    s += ['  v_pos := v_pos + 1;',
          "  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');",
          '  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;']
    for i, ex in enumerate(c.lesson_exercises(key), 1):
        opts = 'null' if ex['options'] is None else qj(ex['options'])
        s.append(f"  v_pos := pg_temp.ex(v_lesson, v_pos, {q(uid('exercise_a0docs', LEVEL, MOD, n, i))}, {q(ex['type'])}, {q(ex['question'])}, "
                 f"{q(ex['answer'])}, {opts}, {q(LEVEL)}, {i}, {q(STATUS)}, {q(ex.get('word'))}, {q(ex['skill'])});")
    for r in tasks:
        s.append(f"  v_pos := pg_temp.ex_task(v_lesson, v_pos, {q(r['id'])}, {q(r['type'])}, {q(r['question'])}, {q(r['answer'])}, "
                 f"{q(LEVEL)}, {q(STATUS)}, {qj(r['task'])}, false, {q(r['skill'])});")
        s.append(review_sql('exercise', q(r['id'])))
    for si, (s_ua, s_hr, turns) in enumerate(L['scenes'], 1):
        cid = uid('conversation_a0docs', LEVEL, MOD, n, si)
        s.append('  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)')
        s.append(f"  values ({q(cid)}, v_lesson, {q(s_ua)}, {q(s_hr)}, {4000 + n * 10 + si}, {q(LEVEL)}, {q(L['situation'])}, {q(STATUS)}, {q(SOURCE)});")
        s += [f"  perform pg_temp.turn({q(uid('turn_a0docs', LEVEL, MOD, n, si, i))}, {q(cid)}, {q(sp)}, {q(hr)}, {q(ua)}, {i});"
              for i, (sp, hr, ua) in enumerate(turns, 1)]
    return '\n'.join(s + [review_sql('lesson', 'v_lesson'), 'end $$;', ''])


def extras_sql() -> str:
    phrases = [dict(id=uid('phrase_a0docs', hr), text_hr=hr, normalized=normalized(hr), ua=ua,
                    phrase_type='question' if hr.endswith('?') else 'phrase') for hr, ua in D.PHRASES]
    out = [f"""-- 4. Фрази для «Ситуацій» → «Документи» ({len(phrases)})
insert into public.phrases (id, text_hr, normalized, ukrainian_translation, cefr, situation, phrase_type, examples, status, source,
                            register, regionality, usage_tags, published_at)
select x.id, x.text_hr, x.normalized, x.ua, {q(LEVEL)}, 'administration', x.phrase_type, '[]'::jsonb, {q(STATUS)}, {q(SOURCE)}, 'standard', 'general', '{{}}', now()
  from jsonb_to_recordset({qj(phrases)}) as x(id uuid, text_hr text, normalized text, ua text, phrase_type text)
on conflict do nothing;

-- 5. Тексти для читання ({len(D.READING)})"""]
    for r in reading_rows()[0]:
        out.append(
            'insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)\n'
            f"values ({q(r['code'])}, {q(LEVEL)}, {q(r['type'])}, 'administration', {MOD}, {q(r['title'][0])}, {q(r['title'][1])},\n"
            f"        {q(r['body_hr'])},\n        {q(r['body_ua'])},\n        {qj(r['glossary'])},\n        {qj(r['questions'])}, "
            f"{r['word_count']}, {r['known_ratio']:.3f}, {r['order']}, {q(STATUS)}, {q(SOURCE)})\non conflict (code) do nothing;")
    out.append(f"""
-- 6. Тексти про курси хорватської ({len(D.EDUCATION_TEXTS)}): ситуація «Навчання» (стара версія — у content_versions)
do $$
declare v public.reading_texts%rowtype;
begin
  for v in select * from public.reading_texts where code in ({', '.join(q(x) for x in D.EDUCATION_TEXTS)}) and status = 'PUBLISHED'
            and situation is distinct from 'education' order by code loop
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('reading_text', v.id, coalesce((select max(version) from public.content_versions where entity_type = 'reading_text' and entity_id = v.id), 0) + 1,
            to_jsonb(v), 'a0_documents: ситуація тексту → education — стара версія');
    update public.reading_texts set situation = 'education', version = version + 1 where id = v.id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('reading_text', v.id, v.status, v.status, 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents: текст про курс хорватської — ситуація «Навчання» замість ' || coalesce(v.situation, 'порожньої'));
  end loop;
end $$;

-- Журнал перевірки фраз і текстів
insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
select t.kind, t.id, null, {q(STATUS)}, 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)}
  from (select 'phrase' as kind, id from public.phrases where source = {q(SOURCE)}
        union all select 'reading_text', id from public.reading_texts where source = {q(SOURCE)}) t
 where not exists (select 1 from public.content_reviews c where c.entity_id = t.id and c.notes = {q(NOTE)});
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
    raise exception 'Уроки модуля A0.14: неправильний склад (%)', v_bad;
  end if;
  if (select track from public.modules where id = {q(MODULE_ID)}) <> 'extra' then raise exception 'Модуль A0.14 має бути поза рівнем'; end if;
  if (select count(*) from public.phrases where source = {q(SOURCE)}) <> {len(D.PHRASES)}
     or (select count(*) from public.reading_texts where source = {q(SOURCE)}) <> {len(D.READING)} then
    raise exception 'Фрази чи тексти: не та кількість (такі вже є з іншим кодом?)';
  end if;
  if (select count(*) from public.reading_texts where situation = 'education' and code in ({', '.join(q(x) for x in D.EDUCATION_TEXTS)})) <> {len(D.EDUCATION_TEXTS)} then
    raise exception 'Тексти про курси: ситуація «Навчання» не в усіх';
  end if;
  raise notice 'Готово: {NAME} — уроків {len(KEYS)}, слів %, нових %, фраз {len(D.PHRASES)}, текстів {len(D.READING)}', v_words, v_new;
end $$;

commit;
"""


def build(c: CourseA0Pets) -> str:
    tasks: dict = {}
    for r in GW.rows(writing_d()):
        tasks.setdefault(r['lesson'], []).append(r)
    head = f"""-- =====================================================================
-- Модуль A0.{MOD} «Dokumenti: prvi koraci» (документи: перші кроки) — поза рівнем (modules.track = 'extra')
-- Згенеровано: python3 -B scripts/gen_a0_documents_module.py (не редагуйте вручну).
--   * {len(KEYS)} уроків «Документи 1…{len(KEYS)}», {len(NEW)} нових слів, {len(D.PHRASES)} фраз, {len(D.READING)} тексти.
--   * {len(D.EDUCATION_TEXTS)} тексти про курси хорватської ({', '.join(D.EDUCATION_TEXTS)}) — ситуація «Навчання».
--   * Модулі рівня, їхні уроки й перевірки не змінюються; нічого не видаляється. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — …».
-- =====================================================================

begin;
"""
    return '\n'.join([head, HELPERS_SQL, HELPER_TASK, structure_sql(), lexemes_sql(), '-- 3. Уроки',
                      *(lesson_sql(c, k, tasks[lesson_id(k)]) for k in KEYS), extras_sql(), selfcheck_sql()])


# ----------------------------------------------------------------------------- звіт для носія
def review(c: CourseA0Pets) -> str:
    out = ['# Модуль A0.14 «Dokumenti: prvi koraci» — для носія мови (2026-12-23)', '',
           'Бета (опубліковано одразу після запуску). Позначте рядок і напишіть, як краще.', '', '## Що варто глянути носію', '', *D.ASK, '']
    for k in KEYS:
        L = LESSONS[k]
        out += [f'## Документи {k[1]}: {L["title"][0]} (*{L["title"][1]}*)', '', f'Граматика: {L["grammar"]}. Знайомих слів у діалогах — {coverage(k)[0]:.0%}.', '',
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
        w, m = L['write'], L['mediation']
        out += ['', f'**Письмо.** {w["situation"]}', '', *(f'- *{x}*' for x in w['models']), '', '**Переказ.** ' + m['friend'], '',
                *(f'> {x}' for x in m['source'].split('\n')), '', *(f'- {x}' for x in m['models']), '']
    out += ['## Фрази', '', *(f'- *{hr}* — {ua}' for hr, ua in D.PHRASES), '', '## Тексти', '']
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

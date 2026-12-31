#!/usr/bin/env python3
"""
Генератор уроків B1 (основні модулі 1–14): дані модуля → перевірки → SQL «слова, уроки, діалоги, вправи».

  python3 -B scripts/gen_curriculum_b1.py 1 [2 3]            →  supabase/data_fixes/<DATE>_curriculum_b1_mNN.sql
  python3 -B scripts/gen_curriculum_b1.py --check [1 2]      →  лише перевірка даних
  python3 -B scripts/gen_curriculum_b1.py --review 1 <тека>  →  звіт для носія
  python3 -B scripts/gen_curriculum_b1.py --snapshot <файл>  →  scripts/curriculum_b1_snapshot.json (запит — curriculum_b1_snapshot.sql)
  python3 -B scripts/gen_curriculum_b1.py --selftest         →  самоперевірка на пробному модулі (CI)
  python3 -B scripts/gen_curriculum_b1.py --trial            →  SQL пробного модуля в stdout; ще --ids — його id і слова (для scripts/dev/b1_trial.sh)

Дані:
  scripts/curriculum_b1_data.py — DATE; PROGRAM = {номер: dict(title=(ua, hr), old=id модуля-чернетки або None, lessons=кількість)};
                                  GRAMMAR = {код: dict(db=id наявної теми або None, title_ua=…)}. Ще немає — буде разом зі структурою B1;
  scripts/curriculum_b1_mNN.py  — LESSONS (формат уроку — curriculum_b1_rules.py, зразок — curriculum_b1_trial.py), HINTS_OK, REVIEW_NOTES.

Структуру (модулі, юніти, теми граматики з правилами) створює окремий пакет: SQL модуля без неї зупиняється.
Чого генератор не робить: уроки з історією, записи носіїв (external_links), тексти для читання, фрази, «Сленг» і «18+».
SQL, який уже в main, не перезаписується.
"""
from __future__ import annotations

import copy
import importlib
import json
import re
import sys
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path
from types import SimpleNamespace

sys.dont_write_bytecode = True
HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
import curriculum_b1_rules as R  # noqa: E402
import gen_curriculum_a2_v2 as A2  # noqa: E402
from full_lessons import Place, fold_ua, q, qj, uid  # noqa: E402
from hint_checks import LessonWords, check_hints, same_word  # noqa: E402
from lexeme_checks import check_generated, merged_in_main, normalize, vocab_type_for  # noqa: E402
from lexeme_lookup import LOOKUP_SQL, lemma_of, with_keys, word_key  # noqa: E402

ROOT = HERE.resolve().parent
FIXES = ROOT / 'supabase' / 'data_fixes'
SNAPSHOT = HERE / 'curriculum_b1_snapshot.json'
LEVEL = R.LEVEL
MINUTES = 25                 # більше за A2 (20): три діалоги й довші вправи — оцінка за хвилинами lib/lesson-flow.ts
STATUS = 'PUBLISHED'         # бета
SOURCE = 'claude_curriculum_b1'
SITUATION_LABELS = dict(re.findall(r"code: '([a-z_]+)', label: ['\"](.+?)['\"], emoji", (ROOT / 'lib' / 'situations.ts').read_text(encoding='utf-8')))
CONVERSATIONS_FROM = 8000    # order_index діалогів: A2 — до 6072
NOTE = 'Бета: урок B1. Потрібна перевірка носієм.'


# ----------------------------------------------------------------------------- програма й дані
@dataclass
class Program:
    program: dict                # номер модуля → title, old, lessons
    grammar: dict                # код теми → db, title_ua
    modules: dict                # номер → модуль Python з LESSONS
    lower: list                  # слова уроків A0–A2: [лема, переклад, [форми]]
    date: str
    prefix: str = 'b1'           # простір id: пробний модуль — свій
    lessons: dict = field(init=False)
    number: dict = field(init=False)

    def __post_init__(self):
        places = [(m, o) for m in sorted(self.program) for o in range(1, self.program[m]['lessons'] + 1)]
        self.number = {k: n for n, k in enumerate(places, 1)}
        self.lessons = {m: {(m, o): R.prepare(L) for o, L in enumerate(mod.LESSONS, 1)} for m, mod in self.modules.items()}

    def id(self, kind: str, *parts) -> str:
        return uid(f'{kind}_{self.prefix}', LEVEL, *parts)

    def module_id(self, m: int) -> str:
        return self.program[m]['old'] or self.id('module', m)

    def unit_id(self, m: int) -> str:
        return self.id('unit', m, 1)

    def topic_id(self, code: str) -> str:
        return self.grammar[code]['db'] or self.id('grammar', code)

    def out(self, m: int) -> Path:
        return FIXES / f'{self.date}_curriculum_b1_m{m:02d}.sql'


def load() -> Program:
    try:
        D = importlib.import_module('curriculum_b1_data')
    except ModuleNotFoundError:
        sys.exit('Немає scripts/curriculum_b1_data.py (програма й теми граматики B1) — спершу пакет структури')
    modules = {m: importlib.import_module(f'curriculum_b1_m{m:02d}') for m in D.PROGRAM if (HERE / f'curriculum_b1_m{m:02d}.py').exists()}
    return Program(D.PROGRAM, D.GRAMMAR, modules, json.loads(SNAPSHOT.read_text(encoding='utf-8')), D.DATE)


def trial() -> Program:
    T = importlib.import_module('curriculum_b1_trial')
    own = {v[0].lower() for L in T.LESSONS for v in L['vocab']}      # слова проби взято з A2 — тут вони «нові»
    lower = [w for w in json.loads(SNAPSHOT.read_text(encoding='utf-8')) if w[0].lower() not in own]
    return Program(T.PROGRAM, T.GRAMMAR, {1: T}, lower, '00000000', prefix='b1trial')


def new_lexemes(P: Program, m: int) -> list[dict]:
    rows = []
    for L in P.lessons[m].values():
        for lemma, ua, pos, forms, example, marks in L['vocab']:
            p = A2.POS[pos]
            rows.append(dict(lemma=lemma, normalized=normalize(lemma), ukrainian_translation=ua, part_of_speech=p, cefr=LEVEL,
                             vocabulary_type=vocab_type_for(p), forms=A2.forms_of(forms), examples=[example], **marks))
    return with_keys(rows, normalize)


def build_course(P: Program, m: int) -> R.CourseB1:
    lessons = P.lessons[m]
    lex = {w[0].lower(): (w[0], w[1]) for w in P.lower}
    earlier = [mm for mm in sorted(P.lessons) if mm <= m]
    lex |= {v[0].lower(): (lemma_of(v[0]), v[1]) for mm in earlier for L in P.lessons[mm].values() for v in L['vocab']}
    before = {mm: [w for L in P.lessons[mm].values() for w in L['words']] for mm in earlier if mm < m}
    c = R.CourseB1(level=LEVEL, lessons=lessons, place={k: Place(k[0], k[1], P.number[k]) for k in lessons}, lex=lex,
                   situations=A2.SITUATIONS, grammar_keys=set(P.grammar), seed_prefix=P.prefix,
                   extra_pool=[w for ws in before.values() for w in ws], extra_module_words=before,
                   words_range=R.WORDS_RANGE, vocab_counts=R.VOCAB_COUNTS)
    c.last = (m, P.program[m]['lessons'])
    c.lower_ua = {}
    for lemma, ua, _ in P.lower:
        for part in ua.split(';'):
            c.lower_ua.setdefault(fold_ua(part), set()).add(lemma.lower())
    return c


# ----------------------------------------------------------------------------- перевірки модуля
def hint_errors(P: Program, m: int) -> list[str]:
    """Підказки письма, переказу й листа — зі слів уроків: нове слово — помилка (hint_checks.py)."""
    forms = lambda L: [[lemma_of(v[0])] for v in L['vocab']] + [[w] for w in L.get('known', [])]
    snap = {'lower': {'seq': 0, 'words': [[w[0], *w[2]] for w in P.lower]}}
    snap |= {k: {'seq': P.number[k], 'words': forms(L)} for mm in sorted(P.lessons) if mm <= m for k, L in P.lessons[mm].items()}
    ok, errors = getattr(P.modules[m], 'HINTS_OK', {}), []
    for k, L in P.lessons[m].items():
        w = f'{LEVEL}.{m} урок {P.number[k]}'
        lw = LessonWords(snap, k, same_word)
        if L.get('write'):
            errors += check_hints(w, 'письмо', L['write'].get('hints', []), lw, ok)[0]
        errors += check_hints(w, 'переказ', L['mediation'].get('hints', []), lw, ok)[0]
        if L.get('letter'):     # лист — підсумок модуля: «з уроку» — слово будь-якого уроку модуля
            snap['module'] = {'seq': P.number[k], 'words': [x for LL in P.lessons[m].values() for x in forms(LL)]}
            errors += check_hints(w, 'лист', [h for s in L['letter']['steps'] for h in s.get('hints', [])], LessonWords(snap, 'module', same_word), ok)[0]
    return errors


def validate(P: Program, m: int) -> tuple[R.CourseB1, list[str]]:
    c = build_course(P, m)
    if len(c.lessons) != P.program[m]['lessons']:
        c.errors.append(f'{LEVEL}.{m}: уроків {len(c.lessons)}, у програмі {P.program[m]["lessons"]}')
    lower = {w[0].lower() for w in P.lower}
    twice = {w for w, n in Counter(w[0].lower() for w in P.lower).items() if n > 1}   # kod «код» і kod «у, біля»
    seen = {w.lower(): k for mm in P.lessons if mm < m for k, L in P.lessons[mm].items() for w in L['words']}
    for key, L in sorted(c.lessons.items()):
        c.validate_lesson(key)
        old = [w for w in L['words'] if w.lower() in lower]
        if len(old) > R.OLD_MAX:
            c.errors.append(f'{c.name(key)}: слів з уроків A0–A2 {len(old)} (не більше {R.OLD_MAX}): {old}')
        for w in L['words']:
            if w.lower() in twice:
                c.errors.append(f'{c.name(key)}: «{w}» — у словнику кілька слів з такою лемою, генератор не знає, яке з них')
            if w.lower() in seen:
                c.errors.append(f'«{w}» є і в уроці {P.number[seen[w.lower()]]}, і в уроці {P.number[key]}')
            seen[w.lower()] = key
    if c.errors:                 # дані ще не повні — далі були б лише похідні помилки
        return c, c.errors
    if len({L['mediation'].get('direction', 'ua_hr') for L in c.lessons.values()}) < 2:
        c.errors.append(f'{LEVEL}.{m}: переказ — в обидва боки (hr_ua і ua_hr), а тут лише в один')
    c.errors += [f'слова: {e}' for e in check_generated(new_lexemes(P, m), merged_in_main(P.out(m)))[0]]
    c.errors += hint_errors(P, m)
    c.errors += R.app_errors([x for key in sorted(c.lessons) for x in c.app_items(key)])
    return c, c.errors


# ----------------------------------------------------------------------------- SQL
HELPERS = LOOKUP_SQL + """
-- Допоміжні функції (тимчасові: зникають після запуску)
create or replace function pg_temp.b1_word(p_lesson uuid, p_lemma text, p_ua text, p_pos int, p_skill text) returns int language plpgsql as $f$
declare v_id constant uuid := pg_temp.lexeme(p_lemma); v_ua constant text := (select ukrainian_translation from public.lexemes where id = v_id);
begin
  if v_ua <> p_ua then raise exception 'Слово «%» уже є з перекладом «%», а в уроці — «%»', p_lemma, v_ua, p_ua; end if;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', v_id, p_pos + 1, p_skill);
  return p_pos + 1;
end $f$;

create or replace function pg_temp.b1_exercise(p_lesson uuid, p_pos int, p_id uuid, p_type text, p_question text, p_answer text, p_options jsonb,
                                               p_task jsonb, p_order int, p_required boolean, p_lemma text, p_skill text) returns int language plpgsql as $f$
begin
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, task, level, order_index, status, lexeme_id)
  values (p_id, p_type, p_question, p_answer, p_options, p_task, @LEVEL@, p_order, @STATUS@,
          case when p_lemma is not null then pg_temp.lexeme(p_lemma) end);
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, required, target_skill)
  values (p_lesson, 'exercise', p_id, p_pos + 1, p_required, p_skill);
  if p_task is not null then
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('exercise', p_id, null, @STATUS@, 'auto_passed', 'ai', '[]'::jsonb, @NOTE@);
  end if;
  return p_pos + 1;
end $f$;

create or replace function pg_temp.b1_turn(p_id uuid, p_conv uuid, p_speaker text, p_hr text, p_ua text, p_order int) returns void language sql as $f$
  insert into public.conversation_turns (id, conversation_id, speaker_name, hr_text, ua_translation, order_index)
  values (p_id, p_conv, p_speaker, p_hr, p_ua, p_order);
$f$;
""".replace('@LEVEL@', q(LEVEL)).replace('@STATUS@', q(STATUS)).replace('@NOTE@', q(NOTE))


def lexemes_sql(P: Program, m: int) -> str:
    rows = new_lexemes(P, m)
    data = [{'key': word_key(r), 'lemma': r['lemma'], 'normalized': r['normalized'], 'pos': r['part_of_speech'], 'ua': r['ukrainian_translation'],
             'vtype': r['vocabulary_type'], 'forms': r['forms'], 'examples': r['examples'], 'register': r['register'],
             'regionality': r['regionality'], 'tags': r['usage_tags']} for r in rows]
    links = {word_key(r): r['standard_lemma'] for r in rows if r.get('standard_lemma')}
    out = f"""-- 1. Слова модуля ({len(rows)}): нові — PUBLISHED (бета); наявні в словнику лишаються (рівень — у кінці)
insert into public.lexemes (lemma, normalized, language, part_of_speech, cefr, ukrainian_translation, vocabulary_type, forms, examples, status, source,
                            register, regionality, usage_tags)
select t.lemma, t.normalized, 'hr', t.pos, {q(LEVEL)}, t.ua, t.vtype, t.forms, t.examples, {q(STATUS)}, {q(SOURCE)},
       t.register, t.regionality, array(select jsonb_array_elements_text(t.tags))
  from jsonb_to_recordset({qj(data)})
    as t(key text, lemma text, normalized text, pos text, ua text, vtype text, forms jsonb, examples jsonb, register text, regionality text, tags jsonb)
 where pg_temp.is_new_word(t.key, t.pos);
"""
    if links:
        out += f"""
-- Стандартні відповідники розмовних слів
do $$
declare r record;
begin
  for r in select * from jsonb_each_text({qj(links)}) loop
    update public.lexemes set standard_lexeme_id = pg_temp.lexeme(r.value) where id = pg_temp.lexeme(r.key) and source = {q(SOURCE)} and standard_lexeme_id is null;
  end loop;
end $$;
"""
    return out


def lesson_sql(P: Program, c: R.CourseB1, key) -> str:
    L, (m, o), n = c.lessons[key], key, P.number[key]
    t_ua, t_hr = L['title']
    s = [f'-- {LEVEL}.{m} · урок {n}: {t_ua}', 'do $$', 'declare', f'  v_lesson constant uuid := {q(P.id("lesson", m, o))};',
         f'  v_unit constant uuid := {q(P.unit_id(m))};', f'  v_topic constant uuid := {q(P.topic_id(L["grammar"]))};', '  v_pos int := 0;', 'begin',
         '  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено',
         f"  if not exists (select 1 from public.grammar_topics where id = v_topic and status = 'PUBLISHED') then raise exception 'Немає теми граматики {L['grammar']}'; end if;",
         '  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)',
         f"  values (v_lesson, v_unit, {q(LEVEL)}, {q(f'Урок {n}: {t_ua}')}, {q(f'Lekcija {n}: {t_hr}')}, {qj(L['objectives'])}, {MINUTES}, {q(STATUS)}, {o});",
         '  -- слова']
    for w in L['words']:
        skill = 'recognition' if w in L.get('recognition', []) else 'vocabulary'
        s.append(f'  v_pos := pg_temp.b1_word(v_lesson, {q(w)}, {q(c.lex[w.lower()][1])}, v_pos, {q(skill)});')
    s += ['  -- граматика', '  v_pos := v_pos + 1;',
          "  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_topic, v_pos, 'grammar');",
          '  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_topic);',
          '  -- вправи: 15 обов’язкових, потім письмо й переказ']
    exercises = [(ex, True) for ex in c.lesson_exercises(key)] + [(ex, False) for ex in c.extra_exercises(key)]
    for i, (ex, required) in enumerate(exercises, 1):
        opts = qj(ex['options']) if ex['options'] is not None else 'null'
        task = qj(ex['task']) if ex.get('task') else 'null'
        s.append(f"  v_pos := pg_temp.b1_exercise(v_lesson, v_pos, {q(P.id('exercise', m, o, i))}, {q(ex['type'])}, {q(ex['question'])}, {q(ex['answer'])}, "
                 f"{opts}, {task}, {i}, {str(required).lower()}, {q(ex.get('word'))}, {q(ex['skill'])});")
    for si, ((s_ua, s_hr, turns), situation) in enumerate(zip(L['scenes'], L['scene_situations'], strict=True), 1):
        cid = P.id('conversation', m, o, si)
        s += [f'  -- діалог {si}', '  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)',
              f"  values ({q(cid)}, v_lesson, {q(s_ua)}, {q(s_hr)}, {CONVERSATIONS_FROM + n * 10 + si}, {q(LEVEL)}, {q(situation)}, {q(STATUS)}, {q(SOURCE)});"]
        s += [f"  perform pg_temp.b1_turn({q(P.id('turn', m, o, si, ti))}, {q(cid)}, {q(sp)}, {q(hr)}, {q(ua)}, {ti});" for ti, (sp, hr, ua) in enumerate(turns, 1)]
    s += ['  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)',
          f"  values ('lesson', v_lesson, null, {q(STATUS)}, 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)});", 'end $$;', '']
    return '\n'.join(s)


def check_sql(P: Program, c: R.CourseB1, m: int) -> str:
    """Самоперевірка пакета: склад кожного уроку — саме той, що зібрав генератор; інакше все відкочується."""
    rows = []
    for key, L in sorted(c.lessons.items()):
        kinds = Counter(ex['type'] for ex in [*c.lesson_exercises(key), *c.extra_exercises(key)])
        rows.append({'id': P.id('lesson', *key), 'title': f'Урок {P.number[key]}: {L["title"][0]}', 'place': key[1], 'words': len(L['words']),
                     'recognition': len(L.get('recognition', [])), 'turns': sum(len(s[2]) for s in L['scenes']),
                     'situations': L['scene_situations'], 'kinds': dict(sorted(kinds.items()))})
    words = sum(r['words'] for r in rows)
    return f"""-- 3. Модуль і юніт — опубліковані
update public.units set status = 'PUBLISHED' where id = {q(P.unit_id(m))} and status <> 'PUBLISHED';
update public.modules set status = 'PUBLISHED' where id = {q(P.module_id(m))} and status <> 'PUBLISHED';

-- Наявні слова, які вперше вчимо тут, — рівень цього уроку (M42)
do $$ begin perform ops.sync_lexeme_levels({q(SOURCE)}); end $$;

-- 4. Самоперевірка: якщо щось не так — усе відкочується
do $$
declare v_bad text; v_twice text;
begin
  select string_agg(t.title, ', ' order by t.place) into v_bad
    from jsonb_to_recordset({qj(rows)}) as t(id uuid, title text, place int, words int, recognition int, turns int, situations jsonb, kinds jsonb)
    left join public.lessons l on l.id = t.id and l.title_ua = t.title and l.order_index = t.place and l.unit_id = {q(P.unit_id(m))} and l.status = {q(STATUS)}
   where l.id is null
      or (select count(*) from public.lesson_items i where i.lesson_id = t.id and i.item_type = 'lexeme') <> t.words
      or (select count(*) from public.lesson_items i where i.lesson_id = t.id and i.item_type = 'lexeme' and i.target_skill = 'recognition') <> t.recognition
      or (select count(*) from public.lesson_items i where i.lesson_id = t.id and i.item_type = 'exercise' and i.required) <> {R.EXERCISES}
      or (select jsonb_object_agg(k, n) from (select e.exercise_type as k, count(*) as n from public.lesson_items i join public.exercises e on e.id = i.item_id
           where i.lesson_id = t.id and i.item_type = 'exercise' and e.status = {q(STATUS)} group by 1) x) is distinct from t.kinds
      or (select count(*) from public.conversations c join public.conversation_turns r on r.conversation_id = c.id
           where c.lesson_id = t.id and c.status = {q(STATUS)}) <> t.turns
      or (select jsonb_agg(c.situation order by c.order_index) from public.conversations c
           where c.lesson_id = t.id and c.status = {q(STATUS)}) is distinct from t.situations;
  if v_bad is not null then raise exception '{LEVEL}.{m}: неправильний склад — %', v_bad; end if;
  select string_agg(distinct x.lemma, ', ') into v_twice from public.lexemes x
   where (select count(*) from public.lesson_items i join public.lessons l on l.id = i.lesson_id and l.status = 'PUBLISHED'
           join public.units u on u.id = l.unit_id join public.modules md on md.id = u.module_id and md.level_code = {q(LEVEL)} and md.track = 'core'
          where i.item_type = 'lexeme' and i.item_id = x.id) > 1;
  if v_twice is not null then raise exception '{LEVEL}: слова в кількох уроках — %', v_twice; end if;
  raise notice 'Готово: модуль {LEVEL}.{m} — уроків {len(rows)}, слів {words}';
end $$;
"""


def module_sql(P: Program, c: R.CourseB1, m: int) -> str:
    """SQL модуля без begin / commit (пробний запуск — у своїй транзакції)."""
    guard = f"""do $$ begin
  if not exists (select 1 from public.units where id = {q(P.unit_id(m))} and module_id = {q(P.module_id(m))}) then
    raise exception 'Немає юніта {LEVEL}.{m} — спершу пакет структури B1';
  end if;
  if not exists (select 1 from pg_constraint where conrelid = 'public.exercises'::regclass and conname = 'exercises_task_check'
                  and pg_get_constraintdef(oid) like '%letter%' and pg_get_constraintdef(oid) like '%sentence_builder%') then
    raise exception 'Спершу потрібні міграції M38 і M39';
  end if;
end $$;
"""
    lessons = '\n'.join(lesson_sql(P, c, key) for key in sorted(c.lessons))
    return '\n'.join([guard, HELPERS, lexemes_sql(P, m), '-- 2. Уроки', lessons, check_sql(P, c, m)])


def package(P: Program, c: R.CourseB1, m: int) -> str:
    keys = sorted(c.lessons)
    first, last = P.number[keys[0]], P.number[keys[-1]]
    return f"""-- =====================================================================
-- Модуль {LEVEL}.{m} «{P.program[m]['title'][0]}»: уроки {first}–{last}
-- Згенеровано: python3 -B scripts/gen_curriculum_b1.py {m} (не редагуйте вручну).
--   * Уроків {len(keys)}, слів {sum(len(c.lessons[k]['words']) for k in keys)}; у кожному — 3 діалоги, {R.EXERCISES} вправ, письмо й переказ;
--     в уроці {last} — довгий запис і лист по кроках.
--   * Модуль і юніт → PUBLISHED (бета). Нічого не видаляє, наявних слів не змінює; повторний запуск нічого не змінює.
-- Потрібен пакет структури B1. Очікуване повідомлення: «Готово: модуль {LEVEL}.{m} — …».
-- =====================================================================

begin;

{module_sql(P, c, m)}
commit;
"""


# ----------------------------------------------------------------------------- звіт для носія
def review(P: Program, c: R.CourseB1, m: int) -> str:
    out = [f'# {LEVEL}.{m} «{P.program[m]["title"][0]}» — для перевірки носієм', '', f'> Згенеровано `scripts/gen_curriculum_b1.py --review {m}`.', '',
           '## Що варто глянути', '', *getattr(P.modules[m], 'REVIEW_NOTES', ['- Усе як звичайно: слова, діалоги, вправи.']), '']
    for key, L in sorted(c.lessons.items()):
        out += [f'## Урок {P.number[key]}: {L["title"][0]} · {L["title"][1]}', '', f'Граматика: «{P.grammar[L["grammar"]]["title_ua"]}».', '',
                '| Слово | Переклад | Приклад | Мітки |', '|---|---|---|---|']
        for lemma, ua, _pos, _forms, example, marks in L['vocab']:
            labels = [x for x in (marks['register'], marks['regionality'], *marks['usage_tags']) if x not in ('standard', 'general')]
            labels += ['лише впізнавати'] if lemma in L.get('recognition', []) else []
            out.append(f'| {lemma_of(lemma)} | {ua} | {example} | {", ".join(labels)} |')
        for (s_ua, s_hr, turns), situation in zip(L['scenes'], L['scene_situations'], strict=True):
            out += ['', f'**Діалог «{s_hr}»** ({s_ua}; у «Ситуаціях» — «{SITUATION_LABELS[situation]}»)', '', *[f'- *{sp}:* {hr} — {ua}' for sp, hr, ua in turns]]
        out += ['', '| Вправа | Завдання | Відповідь | Варіанти чи порядки |', '|---|---|---|---|']
        for ex in c.lesson_exercises(key):
            if ex['type'] not in ('listening_dialogue', 'fix_error'):
                more = ex['options'] if ex['type'] in ('multiple_choice', 'fill_in_the_blank') else (ex.get('task') or {}).get('orders', [])
                out.append(f'| {ex["type"]} | {ex["question"]} | {ex["answer"]} | {" · ".join(more or [])} |')
        f, s = L['fix'], A2.listening_task(L) if not L['listening'].get('long') else R.long_listening_exercise(L)['task']
        out += ['', f'**Виправте помилку:** {f["wrong"]} → **{f["right"]}** — {f["why"]}', '', f'**Прослухайте** ({s["situation_ua"]})', '',
                *[f'- {ln["hr"]} — {ln["ua"]}' for ln in s['script']],
                *[f'- ❓ {x["q_ua"]} → **{x["options"][x["correct"]] if "options" in x else x["answer_text"]}**' for x in s['questions']], '']
        if L.get('letter'):
            out += [f'**Лист: {L["letter"]["title"]}**', '']
            for x in L['letter']['steps']:
                out += [f'- {x["q"]} → *{x["example"]}*', *[f'  - зараховуємо: {a}' for a in x['good']], *[f'  - бракує «{g}»: {a}' for a, g in x['gaps']]]
        else:
            out.append(f'**Напишіть:** {L["write"]["situation"]} → *{L["write"]["models"][0]}*')
        md = L['mediation']
        out += ['', f'**Перекажіть:** «{md["friend"]}» {md.get("source", "")} → *{md["models"][0]}*', '']
    return '\n'.join(out) + '\n'


# ----------------------------------------------------------------------------- самоперевірка
def selftest() -> int:
    bad = 0

    def expect(name: str, needle: str | None, edit=None):
        nonlocal bad
        P = trial()
        lessons = copy.deepcopy(P.modules[1].LESSONS)
        if edit:
            edit(P, lessons)
        P.modules = {1: SimpleNamespace(LESSONS=lessons)}
        P.__post_init__()
        _, errors = validate(P, 1)
        if (errors if needle is None else not any(needle in e for e in errors)):
            bad += 1
            print(f'FAIL {name}: {errors}', file=sys.stderr)

    expect('пробний модуль', None)
    expect('слово у двох уроках', 'є і в уроці 1, і в уроці 2', lambda P, Ls: Ls[1]['vocab'].__setitem__(0, Ls[0]['vocab'][0]))
    expect('слова нижчого рівня', 'слів з уроків A0–A2 3', lambda P, Ls: P.lower.extend([v[0], v[1], []] for v in Ls[0]['vocab'][:3]))
    expect('однакові слова', 'кілька слів з такою лемою', lambda P, Ls: P.lower.extend([Ls[0]['vocab'][0][0], ua, []] for ua in ('код', 'у, біля')))
    def homonym(P, Ls):      # у нижчих рівнях слово вже є; у B1 додаємо інше слово з такою самою лемою
        i, v = next((i, v) for i, v in enumerate(Ls[0]['vocab']) if A2.POS[v[2]] == 'noun')
        P.lower.append([v[0], 'інше значення', []])
        Ls[0]['vocab'][i] = (f'{v[0]}|noun', *v[1:])
        return Ls[0]['vocab'][i][0]
    expect('друге слово з такою самою лемою', None, homonym)
    expect('бракує уроку', 'уроків 1, у програмі 2', lambda P, Ls: Ls.pop(0))
    expect('переказ в один бік', 'в обидва боки', lambda P, Ls: Ls[1].update(mediation=Ls[0]['mediation']))
    expect('нове слово в підказці', '«podmornica» — нові слова', lambda P, Ls: Ls[0]['write']['hints'].append('podmornica'))
    expect('нове слово в підказці листа', 'лист: підказка «podmornica»', lambda P, Ls: Ls[1]['letter']['steps'][0]['hints'].append('podmornica'))
    expect('приклад не речення', 'має бути реченням', lambda P, Ls: Ls[0]['vocab'].__setitem__(0, (*Ls[0]['vocab'][0][:4], 'tečaj za odrasle', Ls[0]['vocab'][0][5])))
    expect('відповідь застосунок не приймає', 'не зараховано', lambda P, Ls: Ls[1]['letter']['steps'][2]['good'].append('Obradovali smo umirovljenike.'))

    P = trial()
    lessons = copy.deepcopy(P.modules[1].LESSONS)
    word = homonym(P, lessons)
    P.modules = {1: SimpleNamespace(LESSONS=lessons)}
    P.__post_init__()
    c, _ = validate(P, 1)
    seen = [t for k in c.lessons for ex in c.lesson_exercises(k) for t in (ex['question'], ex['answer'], *(ex['options'] or []))]
    if any('|' in str(t) for t in seen) or word in review(P, c, 1) or f'"key": "{word}", "lemma": "{lemma_of(word)}"' not in package(P, c, 1):
        bad += 1
        print('FAIL позначку «слово|частина мови» видно людині або її немає в SQL', file=sys.stderr)

    P = trial()
    c, _ = validate(P, 1)
    sql = package(P, c, 1)
    c2, _ = validate(trial(), 1)
    if sql != package(P, c2, 1):
        bad += 1
        print('FAIL однакові дані дають різний SQL', file=sys.stderr)
    if len(review(P, c, 1)) < 5000:
        bad += 1
        print('FAIL звіт для носія порожній', file=sys.stderr)
    print(f'gen_curriculum_b1: {14 - bad} з 14 перевірок пройдено')
    return 1 if bad else 0


def main():
    flags = [a for a in sys.argv[1:] if a.startswith('--')]
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    if '--selftest' in flags:
        sys.exit(selftest())
    if '--trial' in flags:
        P = trial()
        c, errors = validate(P, 1)
        if errors:
            sys.exit('\n'.join(errors))
        if '--ids' in flags:
            words = [w for L in c.lessons.values() for w in L['words']]
            print(json.dumps({'module': P.module_id(1), 'unit': P.unit_id(1), 'grammar': {k: P.topic_id(k) for k in P.grammar}, 'words': words}))
        else:
            print(module_sql(P, c, 1))
        return
    if '--snapshot' in flags:
        words = json.loads(Path(args[0]).read_text(encoding='utf-8'))
        if len(words) < 5000 or not all(len(w) == 3 and w[0] and w[1] for w in words):
            sys.exit('Це не знімок: очікується масив [лема, переклад, [форми]] з усіх уроків A0–A2')
        SNAPSHOT.write_text('[\n' + ',\n'.join(json.dumps(w, ensure_ascii=False) for w in words) + '\n]\n', encoding='utf-8')
        print(f'{SNAPSHOT.relative_to(ROOT)}: слів {len(words)}')
        return
    P = load()
    folder = Path(args.pop()) if '--review' in flags else None
    modules = [int(a) for a in args] or sorted(P.modules)
    done, problems = {}, []
    for m in modules:
        if m not in P.modules:
            sys.exit(f'Немає даних модуля: scripts/curriculum_b1_m{m:02d}.py')
        done[m], errors = validate(P, m)
        problems += errors
        for line in done[m].few_verbs:
            print(f'Виняток із 4 дієслів — {line}')
    if problems:
        sys.exit('Перевірка не пройдена:\n  ' + '\n  '.join(problems))
    for m, c in done.items():
        if folder:
            (folder / f'curriculum_b1_m{m:02d}.md').write_text(review(P, c, m), encoding='utf-8')
        elif '--check' in flags or merged_in_main(P.out(m)):
            print(f'{LEVEL}.{m}: перевірено' + ('' if '--check' in flags else '; SQL уже в main — не перезаписую'))
        else:
            P.out(m).write_text(package(P, c, m), encoding='utf-8')
            print(f'{P.out(m).relative_to(ROOT)}: {P.out(m).stat().st_size // 1024} КБ')


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main()

#!/usr/bin/env python3
"""
Правила уроку B1 (основні модулі 1–14) для генератора scripts/gen_curriculum_b1.py: перевірки й вправи, яких не має A2.

  python3 -B scripts/curriculum_b1_rules.py --selftest   →  самоперевірка (CI): правильний урок проходить, кожне порушення видно

Урок B1 = урок A2 v2 (gen_curriculum_a2_v2.py) плюс:
  * 3 діалоги по 8–10 реплік; ролі — рівно в такому порядку: L['scene_roles'] = ['neutral', 'problem', 'friends'];
  * L['scene_situations'] — код ситуації (lib/situations.ts) кожного діалогу, за тим, про що він сам, а не за темою уроку:
    за цим кодом людина знаходить діалог у «Ситуаціях». Одного коду на весь урок (L['situation']) у B1 немає;
  * L['zivi'] — 1–3 розмовні вирази третього діалогу (між друзями), кожен справді є в його репліках;
  * 20–25 одиниць, з них щонайменше 5 сталих словосполучень (pos 'ph', два слова й більше);
  * щонайменше 4 дієслова окремим словом (pos 'v'; дієслово всередині словосполучення не рахується). Виняток — тема цього
    не дає: L['few_verbs'] = 'причина'; такі уроки збирає CourseB1.few_verbs, а в curriculum_b1_rules.test.sql їх треба вписати;
  * кожне слово — з мітками: (лема, переклад, pos, forms, приклад, {'register', 'regionality', 'usage_tags'[, 'standard_lemma']});
  * L['recognition'] — слова «лише впізнавати»: питаємо їх тільки в «Що означає», без «напишіть / складіть / скажіть»;
  * не більше 2 слів з уроків нижчих рівнів (L['known']);
  * у «Прослухайте» одне запитання — з короткою відповіддю (в усіх модулях B1).

15 обов'язкових вправ: «вставте», 7 на слова (2 «що означає», 2 «як хорватською», 3 «напишіть»), 2 «складіть», «Виправте помилку»,
«прослухайте і складіть», слухання, 2 «скажіть». Ще дві — письмо й переказ. В останньому уроці модуля (CourseB1.last)
слухання — довгий запис, а замість «Напишіть повідомлення» — лист по кроках.

Дані цих вправ (хорватське — без кирилиці; формат на виході — lib/exercise-samples.ts):
  build     = [(підказка, речення, [інші правильні порядки слів])] — порядків може не бути, але список обов'язковий;
  fix       = dict(wrong=речення з помилкою, right=правильне, why=пояснення[, accept=[інші правильні слова]]);
  listening = dict(kind, situation, script, questions) — як в A2; довгий запис — ще long=True, title, а запитання:
              dict(q, options, correct, turn, hr) або dict(q, answer, accept, keys, turn, hr, good=[…], gaps=[неправильні]);
  letter    = dict(title[, intro, reread], steps=[dict(title, q[, note], starters, hints, points=[(пункт, ключі, підказка[, порада])],
              example, good=[≥ 5 природних відповідей], gaps=[(відповідь, чого бракує)])]); порада = dict(keys, ua).
good і gaps — лише для перевірки, у базу не йдуть. Самі вправи перевіряє код застосунку (lib/content-check.ts) через node.
"""
from __future__ import annotations

import copy
import json
import subprocess
import sys
from pathlib import Path
from types import SimpleNamespace

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
import gen_curriculum_a2_v2 as A2  # noqa: E402
import gen_writing as GW  # noqa: E402
from full_lessons import CYR, Place, fold_ua  # noqa: E402
from hint_checks import same_word, tokens as hr_tokens  # noqa: E402
from lexeme_checks import check_labels  # noqa: E402
from lexeme_register import check_register  # noqa: E402
from lexeme_lookup import lemma_of  # noqa: E402
from sentence_tiles_data import check_orders, sentence_task  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LEVEL = 'B1'
WORDS_RANGE = (20, 25)
OLD_MAX = 2
MIN_COLLOCATIONS = 5
MIN_VERBS = 4
SCENE_ROLES = ['neutral', 'problem', 'friends']
ZIVI_RANGE = (1, 3)
EXERCISES = 15
VOCAB_COUNTS = (2, 2, 3)   # «що означає», «як хорватською», «напишіть»: одне «що означає» поступилося «Виправте помилку»
TYPES = {'fill_in_the_blank', 'multiple_choice', 'type_answer', 'sentence_builder', 'fix_error', 'listening', 'listening_dialogue', 'speaking'}
LONG_KINDS = {'announcement', 'voicemail', 'forecast', 'news', 'story', 'report', 'advice'}
# Лист: модулі → (кроків, слів у зразку, чи є початки речень і слова-підказки). B1.14 — одна тема з двох: застосунок ще не вміє
LETTER_PLAN = [(range(1, 7), (5, 5), (40, 65), True), (range(7, 14), (7, 8), (75, 110), False)]
MEDIATION_SITUATION = {'ua_hr': A2.MEDIATION_SITUATION, 'hr_ua': 'Друг не знає хорватської. Перекажіть йому українською головне.'}


def is_collocation(entry) -> bool:
    return entry[2] == 'ph' and len(entry[0].split()) >= 2


def is_verb(entry) -> bool:
    return entry[2] == 'v'


def prepare(raw: dict) -> dict:
    """Урок із даних модуля → урок курсу: перелік слів, «складіть» парами, порядки слів окремо."""
    L = dict(raw)
    L['words'] = [v[0] for v in L['vocab']] + list(L.get('known', []))
    L['orders'] = {b[1]: list(b[2]) if len(b) == 3 else None for b in L['build']}
    L['build'] = [tuple(b[:2]) for b in L['build']]
    return L


def answer_set(spec: dict) -> dict:
    return {'good': spec.get('good', []), 'gaps': [[g] if isinstance(g, str) else list(g) for g in spec.get('gaps', [])]}


# ----------------------------------------------------------------------------- нові вправи: дані уроку → рядок exercises
def fix_exercise(L: dict) -> dict:
    f = L['fix']
    task = {'why_ua': f['why'], **({'accept': f['accept']} if f.get('accept') else {})}
    return dict(type='fix_error', question=f['wrong'], answer=f['right'], options=None, skill='grammar', task=task)


def long_listening_exercise(L: dict) -> dict:
    s = L['listening']
    questions = []
    for x in s['questions']:
        place = {'answer_turn': x['turn'], 'answer_hr': x['hr']}
        if 'options' in x:
            questions.append({'q_ua': x['q'], 'options': x['options'], 'correct': x['correct'], **place})
        else:
            questions.append({'q_ua': x['q'], 'answer_text': x['answer'], 'accept': x.get('accept', []), 'keys': x['keys'], **place})
    task = {'kind': s['kind'], 'long': True, 'situation_ua': s['situation'], 'script': [{'hr': hr, 'ua': ua} for hr, ua in s['script']],
            'questions': questions, 'max_plays': 3}
    return dict(type='listening_dialogue', question=s['title'], answer=A2.listening_answer(task)[:500], options=None, skill='listening',
                task=task, answers=[None if 'options' in x else answer_set(x) for x in s['questions']])


def letter_exercise(L: dict) -> dict:
    spec = L['letter']
    steps = []
    for x in spec['steps']:
        points = [{'ua': p[0], 'keys': p[1], 'tip_ua': p[2], **({'advice': p[3]} if len(p) > 3 else {})} for p in x['points']]
        steps.append({'title_ua': x['title'], 'q_ua': x['q'], **({'note_ua': x['note']} if x.get('note') else {}),
                      'starters': x.get('starters', []), 'hints': x.get('hints', []), 'points': points, 'example': x['example']})
    task = {**{f'{k}_ua': spec[k] for k in ('intro', 'reread') if spec.get(k)}, 'steps': steps}
    return dict(type='letter', question=spec['title'], answer='\n'.join(x['example'] for x in spec['steps'])[:500], options=None,
                skill='writing', task=task, answers=[answer_set(x) for x in spec['steps']])


def writing_exercise(kind: str, spec: dict) -> dict:
    spec = {'direction': 'ua_hr', **spec} if kind == 'mediation' else spec
    task = GW.task_of(SimpleNamespace(MEDIATION_SITUATION=MEDIATION_SITUATION.get(spec.get('direction'))), kind, spec)
    if spec.get('starter'):
        task['starter_ua'] = spec['starter']
    return dict(type=kind, question=task['situation_ua'], answer=task['models'][0][:500], options=None,
                skill='writing' if kind == 'write_message' else 'mediation', task=task)


def app_errors(items: list[dict]) -> list[str]:
    """Вправи — кодом застосунку (lib/content-check.ts). Без node перевірки немає — тоді зупиняємося, а не пропускаємо."""
    rows = [{'where': x['where'], 'exercise_type': x['type'], 'question_text': x['question'], 'correct_answer': x['answer'],
             'options': x['options'], 'task': x.get('task'), 'answers': x.get('answers')} for x in items]
    cmd = ['node', '--experimental-strip-types', '--no-warnings', str(ROOT / 'scripts' / 'dev' / 'check_exercises.mts')]
    try:
        r = subprocess.run(cmd, input=json.dumps(rows, ensure_ascii=False), capture_output=True, text=True, encoding='utf-8')
    except FileNotFoundError:
        sys.exit('Потрібен Node 22.6+: вправи перевіряє код застосунку (scripts/dev/check_exercises.mts)')
    if r.returncode != 0:
        sys.exit(f'scripts/dev/check_exercises.mts не спрацював:\n{r.stderr}')
    return json.loads(r.stdout)


class CourseB1(A2.CourseA2):
    SCENES = 3
    TURNS = (8, 10)
    SHORT_FROM = 1
    last = None              # ключ останнього уроку модуля: довгий запис і лист
    lower_ua: dict = {}      # значення слова нижчого рівня → леми: «напишіть» із двома правильними відповідями не ставимо

    @property
    def few_verbs(self) -> list[str]:
        """Уроки-винятки з правила про дієслова: «урок: скільки є — причина» (показати перед PR)."""
        return [f'{self.name(k)}: {sum(map(is_verb, L["vocab"]))} — {L["few_verbs"]}'
                for k, L in self.lessons.items() if L.get('few_verbs')]

    def can_ask(self, key, kind, word):
        if kind != 'meaning' and word in self.lessons[key].get('recognition', []):
            return False
        if kind == 'type':
            same = {lemma for part in self.display_ua(word).split(';') for lemma in self.lower_ua.get(fold_ua(part), ())}
            return not same - {word.lower()}
        return True

    # ------------------------------------------------------------------ вправи
    def listening_exercise(self, key):
        return long_listening_exercise(self.lessons[key]) if self.lessons[key]['listening'].get('long') else super().listening_exercise(key)

    def lesson_exercises(self, key):
        """15 обов'язкових вправ."""
        cache = self.__dict__.setdefault('_b1_cache', {})
        if key not in cache:
            L, out = self.lessons[key], []
            for ex in super().lesson_exercises(key):
                if ex['type'] == 'sentence_builder':
                    ex = dict(ex, task=sentence_task(ex['answer'], L['orders'][ex['answer']] or []))
                if ex['type'] == 'listening':
                    out.append(fix_exercise(L))
                out.append(ex)
            cache[key] = out
        return cache[key]

    def extra_exercises(self, key):
        """Письмо й переказ; в останньому уроці модуля письмо — лист."""
        L = self.lessons[key]
        return [letter_exercise(L) if L.get('letter') else writing_exercise('write_message', L['write']), writing_exercise('mediation', L['mediation'])]

    def app_items(self, key) -> list[dict]:
        w = self.name(key)
        return [dict(ex, where=f'{w}, вправа {i} ({ex["type"]})')
                for i, ex in enumerate([*self.lesson_exercises(key), *self.extra_exercises(key)], 1)]

    # ------------------------------------------------------------------ перевірки
    def listening_errors(self, key):
        s = self.lessons[key]['listening']
        if not s.get('long'):
            return super().listening_errors(key)
        e = []
        if s['kind'] not in LONG_KINDS:
            e.append(f'вид довгого запису «{s["kind"]}» (має бути {", ".join(sorted(LONG_KINDS))})')
        if not CYR.search(s.get('title', '')):
            e.append('довгий запис без назви українською')
        choice = [x for x in s['questions'] if 'options' in x]
        if any(len(set(x['options'])) != 3 for x in choice):
            e.append('у запитанні з вибором — 3 різні варіанти')
        if len(choice) > 1 and len({x['correct'] for x in choice}) < 2:
            e.append('правильна відповідь завжди на тому самому місці')
        return e

    def letter_errors(self, key) -> list[str]:
        spec, module = self.lessons[key]['letter'], self.place[key].module
        plan = next((p for p in LETTER_PLAN if module in p[0]), None)
        if plan is None:
            return [f'лист модуля {module}: одну тему з двох застосунок ще не вміє']
        _, steps, words, helped = plan
        e, n = [], len(spec['steps'])
        if not CYR.search(spec.get('title', '')):
            e.append('лист без назви українською')
        if not steps[0] <= n <= steps[1]:
            e.append(f'кроків у листі {n} (має бути {steps[0]}–{steps[1]})')
        total = sum(len(x['example'].split()) for x in spec['steps'])
        if not words[0] <= total <= words[1]:
            e.append(f'лист зі зразків — {total} слів (має бути {words[0]}–{words[1]})')
        for i, x in enumerate(spec['steps'], 1):
            if helped and not (x.get('starters') and x.get('hints')):
                e.append(f'крок {i} листа: потрібні початок речення і слова-підказки')
            if not helped and (x.get('starters') or x.get('hints')):
                e.append(f'крок {i} листа: у цьому модулі — лише запитання, без підказок')
        return e

    def situation_errors(self, key) -> list[str]:
        L = self.lessons[key]
        codes = L.get('scene_situations') or []
        e = ['ситуація одна на весь урок — потрібна своя для кожного діалогу (scene_situations)'] if 'situation' in L else []
        if len(codes) != len(L['scenes']):
            e.append(f'ситуацій {len(codes)}, а діалогів {len(L["scenes"])}')
        return e + [f'діалог {i}: невідома ситуація {code!r}' for i, code in enumerate(codes, 1) if code not in self.situations]

    def validate_lesson(self, key):
        super().validate_lesson(key)
        L, w = self.lessons[key], self.name(key)
        if L.get('scene_roles') != SCENE_ROLES:
            self.errors.append(f'{w}: ролі діалогів {L.get("scene_roles")} (має бути {SCENE_ROLES})')
        zivi = L.get('zivi', [])
        if not ZIVI_RANGE[0] <= len(zivi) <= ZIVI_RANGE[1]:
            self.errors.append(f'{w}: виразів «Živi hrvatski» {len(zivi)} (має бути {ZIVI_RANGE[0]}–{ZIVI_RANGE[1]})')
        friends = ' '.join(hr for _, hr, _ in L['scenes'][-1][2]).lower()
        for z in zivi:
            if z.lower() not in friends:
                self.errors.append(f'{w}: виразу «{z}» немає в діалозі між друзями')
        n = sum(is_collocation(v) for v in L['vocab'])
        if n < MIN_COLLOCATIONS:
            self.errors.append(f'{w}: сталих словосполучень {n} (має бути щонайменше {MIN_COLLOCATIONS})')
        n, why = sum(map(is_verb, L['vocab'])), L.get('few_verbs')
        if why is not None and not str(why).strip():
            self.errors.append(f'{w}: few_verbs без причини')
        if n < MIN_VERBS and not why:
            self.errors.append(f'{w}: дієслів окремим словом {n} (має бути щонайменше {MIN_VERBS})')
        if n >= MIN_VERBS and why:
            self.errors.append(f'{w}: виняток few_verbs зайвий, дієслів {n}')
        if len(L.get('known', [])) > OLD_MAX:
            self.errors.append(f'{w}: слів з нижчих рівнів {len(L["known"])} (не більше {OLD_MAX})')
        for v in L['vocab']:
            if len(v) != 6:
                self.errors.append(f'{w}: «{v[0]}»: немає міток')
                continue
            row = {'lemma': lemma_of(v[0]), **v[5]}
            errs = check_labels(row)[0] + check_register(row)[0]
            self.errors += [f'{w}: «{v[0]}»: {e}' for e in errs]
        self.validate_b1_exercises(key, L, w)

    def validate_b1_exercises(self, key, L, w):
        is_last = key == self.last
        where = 'останній урок модуля' if is_last else 'не останній урок модуля'
        if bool(L['listening'].get('long')) != is_last:
            self.errors.append(f'{w}: {where}, а запис {"короткий" if is_last else "довгий"}')
        if bool(L.get('letter')) != is_last or bool(L.get('write')) == is_last:
            self.errors.append(f'{w}: {where} — письмо має бути {"листом по кроках" if is_last else "повідомленням"}')
            return
        for sentence, orders in L['orders'].items():
            if orders is None:
                self.errors.append(f'{w}: «{sentence}» — немає переліку інших порядків слів (порожній — теж рішення)')
        self.errors += [f'{w}: {e}' for e in check_orders({s: o for s, o in L['orders'].items() if o})]
        if not L.get('fix'):
            self.errors.append(f'{w}: немає «Виправте помилку»')
            return
        said = [s for _, s in L['build']] + [hr for _, hr in L['speak']] + [L['fix']['right']]
        for r in L.get('recognition', []):
            if r not in L['words']:
                self.errors.append(f'{w}: «{r}» (лише впізнавати) немає серед слів уроку')
            for s in said:
                if all(any(same_word(t, x) for t in hr_tokens(s)) for x in hr_tokens(r)):
                    self.errors.append(f'{w}: «{r}» лише впізнаємо, а його треба сказати чи скласти: «{s}»')
        if L.get('letter'):
            self.errors += [f'{w}: {e}' for e in self.letter_errors(key)]
        exs = self.lesson_exercises(key)
        if len(exs) != EXERCISES:
            self.errors.append(f'{w}: обов’язкових вправ {len(exs)} (має бути {EXERCISES})')
        if missing := TYPES - {ex['type'] for ex in exs}:
            self.errors.append(f'{w}: немає вправ {", ".join(sorted(missing))}')


# ----------------------------------------------------------------------------- самоперевірка
def _course(L: dict, last: bool) -> CourseB1:
    L = prepare(L)
    lex = {v[0].lower(): (lemma_of(v[0]), v[1]) for v in L['vocab']} | {k: (k, k) for k in map(str.lower, L.get('known', []))}
    c = CourseB1(level=LEVEL, lessons={(1, 1): L}, place={(1, 1): Place(1, 1, 1)}, lex=lex, situations=A2.SITUATIONS,
                 grammar_keys={'VIDN', 'REK'}, seed_prefix='b1', words_range=WORDS_RANGE, vocab_counts=VOCAB_COUNTS)
    c.last = (1, 1) if last else None
    c.lower_ua = {fold_ua('вимова'): {'izgovaranje'}}
    c.validate_lesson((1, 1))
    if not c.errors:
        c.errors += app_errors(c.app_items((1, 1)))
    return c


def selftest() -> int:
    import curriculum_b1_trial as T
    good, final = T.LESSONS
    cases = {'правильний урок': (good, None, False), 'правильний останній урок': (final, None, True)}

    def case(name, needle, **change):
        cases[name] = ({**copy.deepcopy(good), **change}, needle, False)

    def last(name, needle, edit):
        L = copy.deepcopy(final)
        edit(L)
        cases[name] = (L, needle, True)

    case('два діалоги', 'діалогів 2', scenes=good['scenes'][:2])
    case('короткий діалог', '7 реплік', scenes=[(*s[:2], s[2][:7]) for s in good['scenes']])
    case('не ті ролі', 'ролі діалогів', scene_roles=['neutral', 'friends', 'problem'])
    case('немає живих виразів', '«Živi hrvatski» 0', zivi=[])
    case('вираз не з діалогу', 'немає в діалозі між друзями', zivi=['nema frke'])
    case('мало словосполучень', 'сталих словосполучень 0', vocab=[(v[0], v[1], 'n', *v[3:]) for v in good['vocab']])
    verbs = [i for i, v in enumerate(good['vocab']) if is_verb(v)]
    three = [(*v[:2], 'n', *v[3:]) if i in verbs[3:] else v for i, v in enumerate(good['vocab'])]
    case('три дієслова', 'дієслів окремим словом 3', vocab=three)
    case('дієслово лише в словосполученні', 'дієслів окремим словом 3',
         vocab=[(*v[:2], 'ph', *v[3:]) if i in verbs[3:] else v for i, v in enumerate(good['vocab'])])
    case('три дієслова з причиною', None, vocab=three, few_verbs='тема — назви установ')
    case('виняток без причини', 'few_verbs без причини', vocab=three, few_verbs=' ')
    case('зайвий виняток', 'few_verbs зайвий', few_verbs='тема — назви установ')
    case('слово без міток', 'немає міток', vocab=[good['vocab'][0][:5], *good['vocab'][1:]])
    case('невідома мітка', 'register «xxx»',
         vocab=[(*good['vocab'][0][:5], {**good['vocab'][0][5], 'register': 'xxx'}), *good['vocab'][1:]])
    case('забагато знайомих', 'з нижчих рівнів 3', known=['a', 'b', 'c'])
    case('невідома ситуація', 'діалог 2: невідома ситуація', scene_situations=['education', 'nema_takve', 'small_talk'])
    case('ситуація не для кожного діалогу', 'ситуацій 2, а діалогів 3', scene_situations=['education', 'small_talk'])
    case('ситуація на весь урок', 'одна на весь урок', situation='education')
    case('без короткої відповіді', 'коротка відповідь', listening={**good['listening'], 'questions': [
        ('Скільки груп?', ['одна', 'дві', 'три'], 0, 1), ('Коли заняття?', ['у понеділок', 'у четвер', 'у суботу'], 1, 2)]})
    # 15 вправ і нові вправи
    case('немає «Виправте помилку»', 'немає «Виправте помилку»', fix=None)
    case('помилка в двох словах', 'рівно одне слово', fix={**good['fix'], 'wrong': 'Jučer sam dvije sate napisala zadaću.'})
    case('без порядків слів', 'немає переліку інших порядків', build=[b[:2] for b in good['build']])
    case('чужий порядок слів', 'інші слова', build=[(*good['build'][0][:2], ['Tečaj pohađam.']), good['build'][1]])
    case('довгий запис не в останньому уроці', 'не останній урок модуля, а запис довгий', listening=final['listening'])
    case('лист не в останньому уроці', 'письмо має бути повідомленням', letter=final['letter'], write=None)
    case('зразок письма без пункту', 'не має «вечірній»', write={**good['write'], 'models': ['Htjela bih se upisati. Mogu li platiti u ratama?']})
    case('слово лише впізнавати — у «скажіть»', '«večernji tečaj» лише впізнаємо', recognition=['večernji tečaj'])
    last('в останньому уроці короткий запис', 'останній урок модуля, а запис короткий', lambda L: L.update(listening=good['listening']))
    last('в останньому уроці повідомлення', 'письмо має бути листом', lambda L: L.update(letter=None, write=good['write']))
    last('лист і повідомлення разом', 'письмо має бути листом', lambda L: L.update(write=good['write']))
    last('лист із 4 кроків', 'кроків у листі 4', lambda L: L['letter']['steps'].pop(2))
    last('крок без підказок', 'слова-підказки', lambda L: L['letter']['steps'][1].update(hints=[]))
    last('крок не приймає природної відповіді', 'не зараховано', lambda L: L['letter']['steps'][2]['good'].append('Obradovali smo umirovljenike.'))
    last('мало відповідей', 'щонайменше 5 різних', lambda L: L['letter']['steps'][2]['good'].pop())
    last('короткий довгий запис', 'запис ≈', lambda L: L['listening'].update(script=[(hr[:45], ua) for hr, ua in L['listening']['script']]))
    last('відповідь не з репліки', 'не підсвітиться', lambda L: L['listening']['questions'][0].update(hr='u bolnici'))
    last('ключ зараховує хибне', 'неправильну відповідь «hrane» зараховано', lambda L: L['listening']['questions'][2]['keys'].append(['hran']))
    bad = 0
    for name, (lesson, needle, is_last) in cases.items():
        c = _course(lesson, is_last)
        errs = c.errors + ([] if len(c.few_verbs) == ('few_verbs' in lesson) else ['перелік винятків few_verbs неповний'])
        ok = not errs if needle is None else any(needle in e for e in errs)
        if not ok:
            bad += 1
            print(f'FAIL {name}: {errs}', file=sys.stderr)
    # слово, яке на нижчому рівні перекладається так само, і слово «лише впізнавати» — без «напишіть»
    asked = {ex['word'] for ex in _course(good, False).lesson_exercises((1, 1)) if ex['type'] == 'type_answer'}
    if asked & {'izgovor', *good['recognition']}:
        bad += 1
        print(f'FAIL «напишіть» для слів {asked}', file=sys.stderr)
    print(f'curriculum_b1_rules: {len(cases) + 1 - bad} з {len(cases) + 1} перевірок пройдено')
    return 1 if bad else 0


if __name__ == '__main__':
    if '--selftest' not in sys.argv:
        sys.exit(__doc__)
    sys.exit(selftest())

#!/usr/bin/env python3
"""
Правила уроку B1 для генератора (skill level-build-croatia): перевірки, яких не має A2.

  python3 -B scripts/curriculum_b1_rules.py --selftest   →  самоперевірка (CI): правильний урок проходить, кожне порушення видно

Урок B1 = урок A2 v2 (gen_curriculum_a2_v2.py) плюс:
  * 3 діалоги по 8–10 реплік; ролі — рівно в такому порядку: L['scene_roles'] = ['neutral', 'problem', 'friends'];
  * L['zivi'] — 1–3 розмовні вирази третього діалогу (між друзями), кожен справді є в його репліках;
  * 20–25 одиниць, з них щонайменше 5 сталих словосполучень (pos 'ph', два слова й більше);
  * щонайменше 4 дієслова окремим словом (pos 'v'; дієслово всередині словосполучення не рахується). Виняток — тема цього
    не дає: L['few_verbs'] = 'причина'; такі уроки збирає CourseB1.few_verbs, а в curriculum_b1_rules.test.sql їх треба вписати;
  * кожне слово — з мітками: (лема, переклад, pos, forms, приклад, {'register', 'regionality', 'usage_tags'});
  * не більше 2 слів з уроків нижчих рівнів (L['known']);
  * у «Прослухайте» одне запитання — з короткою відповіддю (в усіх модулях B1).
"""
from __future__ import annotations

import copy
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
import gen_curriculum_a2_v2 as A2  # noqa: E402
from full_lessons import Place  # noqa: E402
from lexeme_checks import check_labels  # noqa: E402
from lexeme_register import check_register  # noqa: E402

LEVEL = 'B1'
WORDS_RANGE = (20, 25)
OLD_MAX = 2
MIN_COLLOCATIONS = 5
MIN_VERBS = 4
SCENE_ROLES = ['neutral', 'problem', 'friends']
ZIVI_RANGE = (1, 3)


def is_collocation(entry) -> bool:
    return entry[2] == 'ph' and len(entry[0].split()) >= 2


def is_verb(entry) -> bool:
    return entry[2] == 'v'


class CourseB1(A2.CourseA2):
    SCENES = 3
    TURNS = (8, 10)
    SHORT_FROM = 1

    @property
    def few_verbs(self) -> list[str]:
        """Уроки-винятки з правила про дієслова: «урок: скільки є — причина» (показати перед PR)."""
        return [f'{self.name(k)}: {sum(map(is_verb, L["vocab"]))} — {L["few_verbs"]}'
                for k, L in self.lessons.items() if L.get('few_verbs')]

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
            row = {'lemma': v[0], **v[5]}
            errs = check_labels(row)[0] + check_register(row)[0]
            self.errors += [f'{w}: «{v[0]}»: {e}' for e in errs]


# ----------------------------------------------------------------------------- самоперевірка
MARKS = {'register': 'standard', 'regionality': 'general', 'usage_tags': []}


def _sample() -> dict:
    """Урок у формі B1, складений з готового уроку A2 (лише для перевірки правил; у базу не йде)."""
    L = copy.deepcopy(A2.MODULES[1].LESSONS[0])
    turns = [t for s in L['scenes'] for t in s[2]]
    L['scenes'] = [(L['scenes'][i % 2][0], L['scenes'][i % 2][1], turns[i:i + 8]) for i in range(3)]
    vocab = [(*v, dict(MARKS)) for v in L['vocab']]
    for i, v in enumerate(vocab):       # щонайменше 5 словосполучень: позначаємо наявні вирази
        if ' ' in v[0]:
            vocab[i] = (v[0], v[1], 'ph', *v[3:])
    singles = [i for i, v in enumerate(vocab) if ' ' not in v[0]]
    for i in singles[:max(0, MIN_COLLOCATIONS - sum(map(is_collocation, vocab)))]:
        v = vocab[i]
        vocab[i] = (f'{v[0]} proba', v[1], 'ph', *v[3:])
    others = [i for i, v in enumerate(vocab) if v[2] not in ('v', 'ph')]
    for i in others[:max(0, MIN_VERBS - sum(map(is_verb, vocab)))]:     # щонайменше 4 дієслова
        vocab[i] = (*vocab[i][:2], 'v', *vocab[i][3:])
    L.update(vocab=vocab, scene_roles=list(SCENE_ROLES), zivi=[turns[2][1].split()[0]])
    L['listening']['questions'][1] = ('Скільки євро коштує ніч з людини?', '30', ['trideset'], 2)
    return L


def _course(L: dict) -> CourseB1:
    L = dict(L, words=[v[0] for v in L['vocab']] + list(L.get('known', [])))
    lex = {v[0].lower(): (v[0], v[1]) for v in L['vocab']} | {k: (k, k) for k in map(str.lower, L.get('known', []))}
    c = CourseB1(level=LEVEL, lessons={(1, 1): L}, place={(1, 1): Place(1, 1, 1)}, lex=lex, situations=A2.SITUATIONS,
                 grammar_keys=set(A2.D.GRAMMAR), seed_prefix='b1', words_range=WORDS_RANGE, vocab_counts=(3, 2, 3))
    c.validate_lesson((1, 1))
    return c


def selftest() -> int:
    good = _sample()
    cases = {'правильний урок': (good, None)}

    def case(name, needle, **change):
        cases[name] = ({**copy.deepcopy(good), **change}, needle)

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
    case('невідома мітка', 'register «xxx»', vocab=[(*good['vocab'][0][:5], {**MARKS, 'register': 'xxx'}), *good['vocab'][1:]])
    case('забагато знайомих', 'з нижчих рівнів 3', known=['a', 'b', 'c'])
    case('невідома ситуація', 'невідома ситуація', situation='nema_takve')
    case('без короткої відповіді', 'коротка відповідь', listening=copy.deepcopy(A2.MODULES[1].LESSONS[0]['listening']))
    bad = 0
    for name, (lesson, needle) in cases.items():
        c = _course(lesson)
        errs = c.errors + ([] if len(c.few_verbs) == ('few_verbs' in lesson) else ['перелік винятків few_verbs неповний'])
        ok = not errs if needle is None else any(needle in e for e in errs)
        if not ok:
            bad += 1
            print(f'FAIL {name}: {errs}', file=sys.stderr)
    print(f'curriculum_b1_rules: {len(cases) - bad} з {len(cases)} перевірок пройдено')
    return 1 if bad else 0


if __name__ == '__main__':
    if '--selftest' not in sys.argv:
        sys.exit(__doc__)
    sys.exit(selftest())

#!/usr/bin/env python3
"""
Перевірка підказок до вправ письма й переказу (плитки «Підказки з уроку», §57, §58) · з 2026-11-28.

Підказка має бути зі слів уроку, а не новим словом, якого учень ще не бачив. Для кожної підказки:
  «з уроку»    — у ній є слово уроку (лема чи її форма: основа слова збігається, відмінки й часи — теж);
  «знайоме»    — слова уроку немає, але кожне змістове слово — з цього або попередніх уроків курсу (A0 → A1);
                 службові слова (i, u, za, se, da, li, ću…) не рахуються;
  «нове»       — є змістове слово, якого немає в жодному уроці до цього включно.
Помилка: підказка «нове» або у вправі немає жодної підказки «з уроку». SQL партії вже в main (заморожено) — помилки
стають попередженнями: змерджений SQL не змінюється, виправлення — новим пакетом. Неправильна форма, яку основа не
впізнає, чи слово з діалогу уроку, — у словнику партії HINTS_OK = {'підказка': 'чому можна'}.

Слова уроків — знімок scripts/lesson_words_snapshot.json (A0–A1, лема + форми з forms):
  python3 -B scripts/hint_checks.py --snapshot     # оновити знімок з локальної бази (scripts/dev/curdb.sh)
  python3 -B scripts/hint_checks.py --selftest     # самоперевірка правил
Запит знімка — scripts/lesson_words_snapshot.sql (лише select; так само можна виконати в робочій базі).
2026-11-28 знімок звірено з робочою базою (md5 слів кожного уроку): різниця лише в регістрі леми ukrajina / Ukrajina.
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SNAPSHOT = HERE / 'lesson_words_snapshot.json'
FOLD = str.maketrans('čćđšž', 'ccdsz')
# Службові слова (після normalize): у підказці не рахуються ні як «з уроку», ні як «нове»
STOP = set('''
i a ali pa ili ni te jer da li ne se je su sam si smo ste bio bila bilo bili bih bi bismo biste cu ces ce cemo cete
u na s sa za od do iz o po k ka kod pod pred nad iza ispred pored pokraj bez prema kroz uz preko oko izmedu
mi ti on ona ono mi vi oni one me mene meni te tebe tebi ga ju mu joj nam vam ih ih njih sebe sebi
moj moja moje moji tvoj tvoja tvoje svoj svoja svoje nas nasa nase vas vasa vase
sto tko kako kad kada gdje koliko zasto kamo koji koja koje to ovo ono taj ta ovaj ova
jedan jedna jedno vec jos sve svi samo vrlo jako
necu neces nece necemo necete jesam jesi jest jesmo jeste jesu nisam nisi nije nismo niste nisu budem budes bude
mnom tobom njim njom nama vama njima njega nje njemu
'''.split())
# Неправильні дієслова: основи теперішнього й минулого часу, яких груба основа не дає (normalize, без -ti / -ći)
IRREGULAR = {
    'moci': ['mog', 'moz'], 'ici': ['id', 'isa', 'isl'], 'doci': ['dod', 'dosa', 'dosl'], 'naci': ['nad', 'nasa', 'nasl'],
    'otici': ['odem', 'odes', 'ode', 'otis'], 'stici': ['stig', 'stiz'], 'reci': ['rec', 'rek'], 'peci': ['pec', 'pek'],
    'jesti': ['jed', 'jeo', 'jel'], 'pasti': ['pad', 'pao', 'pal'], 'uzeti': ['uzm', 'uze'], 'dati': ['daj', 'dad', 'dao', 'dal'],
    'zvati': ['zov', 'zva'], 'htjeti': ['hoc', 'htio', 'htjel', 'ces', 'cu'], 'donijeti': ['dones', 'donio', 'donijel'],
    'ponijeti': ['pones', 'ponio', 'ponijel'], 'odnijeti': ['odnes', 'odnio'], 'slagati': ['slaz'], 'pisati': ['pis'],
}
_FLEETING = re.compile(r'^(.*[^aeiou])a([^aeiou]+)$')


def normalize(text: str) -> str:
    """Як normalizeCroatian у lib/srs.ts: нижній регістр, č ć → c, đ → d, š → s, ž → z."""
    return text.strip().lower().translate(FOLD)


def tokens(text: str) -> list[str]:
    t = re.sub(r'\((a|e|o|la|o)\)', '', normalize(text))   # zaljubljen(a) → zaljubljen
    return re.findall(r'[a-z]+', t)


def names(text: str) -> set[str]:
    """Власні назви в підказці: слова з великої літери, крім першого (od Zagreba do Splita → zagreba, splita)."""
    words = re.findall(r'[A-Za-zČĆĐŠŽčćđšž]+', text)
    return {normalize(w) for w in words[1:] if w[0].isupper()}


def content(tokens_: list[str]) -> list[str]:
    return [t for t in tokens_ if t not in STOP]


def stem(word: str) -> str:
    """Груба основа: дієслово без -ti / -ći і кінцевої голосної (vratiti → vrat), іменник і прикметник — без кінцевої
    голосної чи рухомого -an / -en (čaša → čaš, predivan → prediv). Коротке слово (≤ 3 літер) — ціле."""
    w = word
    if len(w) <= 3:
        return w
    if w.endswith(('ti', 'ci')) and len(w) >= 5:
        w = w[:-2]
        if w[-1] in 'aeiou' and len(w) >= 4:
            w = w[:-1]
    elif w.endswith(('an', 'en')) and len(w) >= 6:
        w = w[:-2]
    elif w[-1] in 'aeiou':
        w = w[:-1]
    return w


def stems(word: str) -> list[str]:
    """Основа слова і її варіанти: -jeti (voljeti → vol), -ovati / -ivati (putovati → putuj), k / g / h перед -i
    (orah → ora: orasi), рухоме a (srpanj → srpnj), неправильні дієслова (IRREGULAR)."""
    base = stem(word)
    out = [base] + IRREGULAR.get(word, [])
    if base[-1] in 'kgh' and len(base) >= 4:
        out.append(base[:-1])                                  # struka → stru (po struci), noga → no
    if word.endswith('avati') and len(word) >= 7:
        out.append(word[:-5] + 'aj')                           # prodavati → prodaj (prodajem)
    if word.endswith('jeti') and len(word) >= 6:
        out.append(word[:-4])
    if word.endswith(('ovati', 'ivati')) and len(word) >= 7:
        out.append(word[:-5] + 'uj')
    m = _FLEETING.match(word)
    if m and len(word) >= 5:
        out.append(m.group(1) + m.group(2))
    return [x for x in out if len(x) >= 2]


def token_matches(tok: str, word: str) -> bool:
    if len(word) <= 3 or len(tok) <= 3:
        return tok == word or word in IRREGULAR and any(tok.startswith(x) for x in IRREGULAR[word])
    if any(tok.startswith(x) for x in stems(word)):
        return True
    return len(stem(tok)) >= 4 and word.startswith(stem(tok))


# Закінчення для same_word(): леми й форм (normalize)
_LEMMA_END = set('a o e i ti ci ati iti jeti eti ovati ivati avati an en ak nuti j lj ao io'.split()) | {''}
_FORM_END = set('''
a e i o u m s h ma mo te am as at im is it em es et om og oj ih ima ama eg uj ujem ujes uje ujemo ujete uju ajem aje aju
la lo li le ao io eo ala alo ali ale ila ilo ili ile ela elo eli ele jela jelo jeli jele imo ite amo ate emo ete jem jes je jemo jete ju
iji ija ije iju na no ni ne nu nog nom noj nih nim ovi ova ove ovima evi eva eve evima c ce ca ci cu cima ka ke ku ki kom gla glo gli gle gao
zem zes ze zemo zu t n en ena eno eni ene an ana ano ani ane jen jena jeno jeni nuo nula nulo nuli nem nemo'''.split()) | {''}


def same_word(tok: str, word: str) -> bool:
    """Точніше за token_matches: спільна основа, а далі — лише закінчення. Для великого словника (B1: слова всіх уроків A0–A2),
    де груба основа «впізнає» майже кожне нове слово (naći → nadoknada, podići → podmornica)."""
    if tok == word or word in IRREGULAR and any(tok.startswith(x) and len(tok) - len(x) <= 4 for x in IRREGULAR[word]):
        return True
    if tok.startswith('naj') and len(tok) > 6 and same_word(tok[3:], word):
        return True
    if len(word) <= 3 or len(tok) <= 3:
        return False
    m = _FLEETING.match(word)
    for w in (word, m.group(1) + m.group(2)) if m else (word,):       # potreban → potrebn(i), srpanj → srpnj(a)
        k = 0
        while k < min(len(tok), len(w)) and tok[k] == w[k]:
            k += 1
        if any(tok[i:] in _FORM_END and w[i:] in _LEMMA_END for i in range(k, 2, -1)):
            return True
    return False


def load_snapshot(path: Path = SNAPSHOT) -> dict:
    """{lesson_id: {'seq': n, 'level': 'A1', 'words': [[лема, форма, …], …]}}"""
    return json.loads(path.read_text(encoding='utf-8'))


class LessonWords:
    """Слова уроку й усі слова курсу до нього (для «знайоме»)."""

    def __init__(self, snapshot: dict, lesson_id: str, same=token_matches):
        if lesson_id not in snapshot:
            raise KeyError(lesson_id)
        self.same = same                                                              # B1 — same_word
        me = snapshot[lesson_id]
        self.lesson = [[tokens(v) for v in entry] for entry in me['words']]           # лема й форми — окремо
        self.known = {t for les in snapshot.values() if les['seq'] <= me['seq']
                      for entry in les['words'] for v in entry for t in tokens(v)}

    def from_lesson(self, hint: str) -> bool:
        toks = tokens(hint)
        hc = content(toks)
        for variants in self.lesson:
            for lt in variants:
                lc = content(lt)
                if lc and hc and all(any(self.same(h, w) for h in hc) for w in lc):
                    return True
                if not lc and lt and ' '.join(lt) in ' '.join(toks):                    # лема лише зі службових: kamo, iz
                    return True
        return False

    def unknown(self, hint: str) -> list[str]:
        skip = names(hint)
        return [t for t in content(tokens(hint)) if t not in skip and not any(self.same(t, w) for w in self.known)]


def classify(hint: str, lw: LessonWords) -> tuple[str, list[str]]:
    if lw.from_lesson(hint):
        return 'lesson', []
    unk = lw.unknown(hint)
    return ('new', unk) if unk else ('known', [])


def check_hints(title: str, kind: str, hints: list[str], lw: LessonWords, ok: dict[str, str] | None = None
                ) -> tuple[list[str], list[str]]:
    """Помилки й примітки для підказок однієї вправи (kind — «письмо» / «переказ»)."""
    errors, notes = [], []
    ok = ok or {}
    kinds = []
    for h in hints:
        if h in ok:
            kinds.append('ok')
            continue
        k, unk = classify(h, lw)
        kinds.append(k)
        if k == 'new':
            errors.append(f'{title} / {kind}: підказка «{h}» — нові слова {", ".join(unk)} (немає в цьому й попередніх уроках)')
        elif k == 'known':
            notes.append(f'{title} / {kind}: підказка «{h}» — не з цього уроку, але слова знайомі')
    if hints and 'lesson' not in kinds:
        errors.append(f'{title} / {kind}: жодної підказки зі слів уроку')
    return errors, notes


def build_snapshot() -> dict:
    sql = (HERE / 'lesson_words_snapshot.sql').read_text(encoding='utf-8')
    out = subprocess.run(['psql', '-h', '/tmp', '-p', '5491', '-U', 'postgres', '-tA', '-v', 'ON_ERROR_STOP=1', '-c', sql],
                         capture_output=True, text=True, check=True).stdout
    raw = json.loads(out)
    return {lid: {'seq': v['seq'], 'level': v['level'], 'words': [[w['lemma'], *w['forms']] for w in v['words']]}
            for lid, v in sorted(raw.items())}


def write_snapshot(data: dict, path: Path = SNAPSHOT) -> None:
    """Один урок — один рядок (зручно дивитися зміни в git)."""
    rows = [f'{json.dumps(k)}:{json.dumps(v, ensure_ascii=False, separators=(",", ":"))}' for k, v in sorted(data.items())]
    path.write_text('{\n' + ',\n'.join(rows) + '\n}\n', encoding='utf-8')


def _selftest():
    snap = {
        'L0': {'seq': 1, 'level': 'A0', 'words': [['molim'], ['hvala'], ['kamo']]},
        'L1': {'seq': 2, 'level': 'A1', 'words': [['vratiti'], ['predivan', 'predivna', 'predivno'], ['čaša za vino'],
                                                  ['kava za van'], ['naći se']]},
        'L2': {'seq': 3, 'level': 'A1', 'words': [['bušilica']]},
    }
    lw = LessonWords(snap, 'L1')
    assert classify('vratit ću', lw) == ('lesson', []), classify('vratit ću', lw)
    assert classify('čaše za vino', lw)[0] == 'lesson'
    assert classify('Predivno!', lw)[0] == 'lesson'
    assert classify('kava za van', lw)[0] == 'lesson'
    assert classify('molim te', lw) == ('known', [])                       # з попереднього уроку
    assert classify('kamo?', lw)[0] == 'known'
    assert classify('bušilica', lw) == ('new', ['busilica'])               # з наступного уроку — ще нове
    assert classify('nađimo se', lw)[0] == 'lesson'                        # naći → nađ- (IRREGULAR)
    lw0 = LessonWords({'A': {'seq': 1, 'level': 'A1', 'words': [['moći'], ['voljeti'], ['orah'], ['srpanj'], ['putovati']]}}, 'A')
    lw0.known |= {'struka', 'prodavati'}
    lw0.lesson += [[['struka']], [['prodavati']]]
    for h in ('ne mogu', 'volim', 'orasi', 'u srpnju', 'putujem', 'po struci', 'prodajem'):
        assert classify(h, lw0)[0] == 'lesson', h
    assert classify('idem u Zadar', lw0) == ('new', ['idem'])               # Zadar — власна назва, не рахується
    assert classify('nažalost', lw)[0] == 'new'
    e, n = check_hints('T', 'письмо', ['molim te', 'hvala'], lw)
    assert e == ['T / письмо: жодної підказки зі слів уроку'], e
    e, n = check_hints('T', 'письмо', ['vratit ću', 'nažalost'], lw, {'nažalost': 'слово з діалогу уроку'})
    assert e == [] and n == [], (e, n)
    assert check_hints('T', 'переказ', [], lw) == ([], [])                  # підказок немає — не помилка
    for tok, word in (('kucama', 'kuca'), ('pisem', 'pisati'), ('kupujem', 'kupovati'), ('potrebni', 'potreban'), ('srpnja', 'srpanj'),
                      ('pomogli', 'pomoci'), ('najteze', 'teze'), ('nademo', 'naci'), ('prijateljima', 'prijatelj')):
        assert same_word(tok, word), (tok, word)
    for tok, word in (('nadoknada', 'naci'), ('podmornica', 'podici'), ('svemir', 'sve'), ('ledenjak', 'led'), ('predrasuda', 'predati')):
        assert not same_word(tok, word), (tok, word)
    print('selftest OK')


if __name__ == '__main__':
    if '--selftest' in sys.argv:
        _selftest()
    elif '--snapshot' in sys.argv:
        data = build_snapshot()
        write_snapshot(data)
        print(f'OK → {SNAPSHOT.relative_to(HERE.parent)}: уроків {len(data)}, слів {sum(len(v["words"]) for v in data.values())}')
    else:
        sys.exit(__doc__)

"""Слова бази A0 в уроках A0 (2026-12-31): дані для scripts/gen_base_words_a0.py.

WORDS — урок A0 → слова (у кінець списку уроку). «kod|preposition» — друге слово з такою самою лемою (lexeme_lookup.py).
NEW — слова, яких ще немає у словнику: (лема, переклад, частина мови, рід / вид[:видова пара], приклад).
FIX_EXAMPLES — приклади наявних слів, де самого слова не було або речення неприродне.
REPLACE — урок A1 → [(слово, яке тепер учать в A0, нове слово на його місці)]: у списку A1 стільки ж слів, старе лишається в діалогах.
EX — нові вправи на місці старих того самого виду: (вид, слово, лема старої вправи); вид: meaning («Що означає»),
     choose («Як хорватською»), type («Напишіть»), gap («Вставте слово»: + речення й варіанти, перший — правильний).
AVOID — слова, які не можна давати у варіантах до цього: теж були б правильними або майже такими.
"""

WORDS = {
    3: ['imam pitanje', 'još jednom'],
    4: ['izvoli', 'nema veze'],
    5: ['se', 'a'],
    6: ['netko', 'nitko', 'i'],
    7: ['li', 'jer', 'ništa', 'misliti'],
    8: ['život', 'otići'],
    10: ['kazati', 'o', 'jako'],
    11: ['u', 'na', 'tu', 'izlaz'],
    15: ['za', 's', 'nemati', 'ostali'],
    16: ['samo trenutak', 'opet', 'siguran'],
    17: ['od', 'do'],
    18: ['mnogi'],
    19: ['tko je zadnji', 'pa'],
    20: ['po'],
    21: ['dio', 'mnogo', 'oko|preposition'],
    23: ['jeftin', 'treba mi'],
    25: ['spavati', 'često', 'nikad'],
    26: ['pola sata'],
    27: ['svaki'],
    29: ['kad', 'bez', 'zbog'],
    50: ['pojesti'],
    58: ['sviđati se'],
    59: ['drugačiji'],
    60: ['nego', 'moguć'],
    61: ['gledati'],
    63: ['zatvoren'],
    65: ['preko'],
    66: ['internet'],
    68: ['hitan', 'kod|preposition'],
    69: ['neka'],
    71: ['događati se', 'moliti'],
    73: ['potreban'],
}

NEW = {
    'A0': [
        ('jako', 'дуже; сильно', 'adv', '', 'Govoriš jako dobro hrvatski!'),
        ('tu', 'тут', 'adv', '', 'Tu sam, u kuhinji.'),
        ('ostali', 'решта, інші', 'adj', '', 'Nas je pet, ostali dolaze kasnije.'),
        ('mnogi', 'багато хто; численні', 'adj', '', 'Mnogi ljudi ljeti idu na more.'),
        ('mnogo', 'багато', 'adv', '', 'Danas imam mnogo posla.'),
        ('oko|preposition', 'навколо; близько', 'prep', '', 'Karta košta oko dvadeset eura.'),
        ('kad', 'коли; якщо', 'conj', '', 'Kad pada kiša, idem autobusom.'),
        ('pojesti', "з'їсти", 'v', 'pfv:jesti', 'Želim pojesti nešto toplo.'),
        ('drugačiji', 'інший, не такий', 'adj', '', 'Imate li ovu majicu u drugačijoj boji?'),
        ('nego', 'ніж; а', 'conj', '', 'Ovaj kruh je jeftiniji nego onaj.'),
        ('kod|preposition', 'у (кого), біля', 'prep', '', 'Sutra sam kod liječnika.'),
        ('neka', 'хай, нехай', 'part', '', 'Neka djeca sjede ovdje.'),
    ],
    'A1': [
        ('nekoliko puta', 'кілька разів', 'ph', '', 'Zvao sam te nekoliko puta.'),
        ('perivoj', 'міський парк (доглянутий)', 'n', 'm', 'Navečer šetamo perivojem.'),
        ('medicinska dokumentacija', 'медичні документи', 'ph', '', 'Ponesite svu medicinsku dokumentaciju.'),
        ('bilo kad', 'будь-коли', 'adv', '', 'Možeš me nazvati bilo kad.'),
        ('bilo gdje', 'будь-де', 'adv', '', 'Sjedni bilo gdje.'),
        ('položiti ispit', 'скласти іспит', 'ph', '', 'Sljedeće godine želim položiti ispit iz hrvatskog.'),
    ],
}

FIX_EXAMPLES = {
    'hitan': ['Imam hitan posao.'],
    'ništa': ['Ne vidim ništa.'],
    'po': ['To je dvadeset eura po osobi.', 'Idem po kruh u pekaru.'],
}

REPLACE = {
    3: [('svaki', 'nekoliko puta')],
    41: [('siguran', 'perivoj')],
    66: [('hitan', 'medicinska dokumentacija')],
    84: [('netko', 'bilo kad'), ('ništa', 'bilo gdje')],
    111: [('život', 'položiti ispit')],
}

EX = {
    'A0': {
        3: [('meaning', 'imam pitanje', 'nisam razumio'), ('type', 'još jednom', 'sporije')],
        4: [('meaning', 'nema veze', 'hvala na pomoći'), ('meaning', 'izvoli', 'ljubazan')],
        5: [('gap', 'se', None, 'Kako ___ zoveš?', ['se', 'si', 'te', 'je'])],
        6: [('meaning', 'netko', 'mladić'), ('choose', 'nitko', 'susjeda')],
        7: [('meaning', 'jer', 'koliko dugo'), ('choose', 'ništa', 'odgovoriti')],
        8: [('meaning', 'otići', 'Hrvatska'), ('type', 'život', 'glavni grad')],
        10: [('meaning', 'kazati', 'materinski jezik'), ('choose', 'jako', 'stranac')],
        11: [('meaning', 'izlaz', 'podstanar'), ('meaning', 'tu', 'poštanski broj')],
        15: [('meaning', 'ostali', 'osoba'), ('type', 'nemati', 'trinaest'), ('gap', 'za', None, 'Stol ___ dvanaest osoba, molim.', ['za', 's', 'od', 'u'])],
        16: [('meaning', 'samo trenutak', 'krivi broj'), ('choose', 'opet', 'pozivni broj')],
        17: [('meaning', 'od', 'stotina'), ('gap', 'do', None, 'Od Zagreba ___ Splita je oko četiristo kilometara.', ['do', 'od', 'u', 'iz'])],
        18: [('meaning', 'mnogi', 'bogat')],
        19: [('meaning', 'tko je zadnji', 'šesti')],
        20: [('gap', 'po', None, 'To je dvadeset dva eura ___ osobi.', ['po', 'na', 'u', 'od'])],
        21: [('choose', 'dio', 'trećina'), ('meaning', 'mnogo', 'posto'), ('meaning', 'oko|preposition', 'četvrtina')],
        23: [('meaning', 'treba mi', 'novčanica'), ('choose', 'jeftin', 'cent')],
        25: [('meaning', 'spavati', 'ponoć'), ('choose', 'nikad', 'prekjučer'), ('type', 'često', 'prekosutra')],
        26: [('meaning', 'pola sata', 'dolazak')],
        27: [('type', 'svaki', 'zima')],
        29: [('gap', 'bez', None, 'Danas je sunčano, dan je ___ kiše.', ['bez', 'zbog', 's', 'na']), ('choose', 'zbog', 'oblak')],
        50: [('type', 'pojesti', 'sendvič')],
        58: [('meaning', 'sviđati se', 'izlog')],
        59: [('meaning', 'drugačiji', 'zlatan')],
        60: [('meaning', 'nego', 'spustiti cijenu'), ('type', 'moguć', 'previše')],
        61: [('choose', 'gledati', 'općina')],
        63: [('meaning', 'zatvoren', 'galerija')],
        65: [('meaning', 'preko', 'kazna')],
        66: [('type', 'internet', 'hostel')],
        68: [('meaning', 'hitan', 'glavobolja'), ('choose', 'kod|preposition', 'tekućina')],
        69: [('meaning', 'neka', 'dežurna ljekarna')],
        71: [('meaning', 'događati se', 'džeparoš'), ('choose', 'moliti', 'odjednom')],
        73: [('type', 'potreban', 'uplatiti')],
    },
    'A1': {
        3: [('meaning', 'nekoliko puta', 'povremeno')],
        41: [('meaning', 'perivoj', 'spomenik'), ('type', 'klupa', 'siguran')],
        66: [('meaning', 'medicinska dokumentacija', 'hitan')],
        84: [('choose', 'bilo kad', 'nigdje'), ('meaning', 'bilo gdje', 'bilo tko')],
        111: [('choose', 'položiti ispit', 'uspjeh')],
    },
}

AVOID = {
    'imam pitanje': ('pitanje',),
    'nema veze': ('nema problema', 'u redu', 'slobodno', 'može'),
    'izvoli': ('izvolite', 'molim vas', 'slobodno'),
    'netko': ('svi',),
    'jer': ('zato što', 'zato', 'zašto', 'što', 'što je to', 'je li'),
    'otići': ('doći', 'preseliti se'),
    'jako': ('tečno',),
    'opet': ('još jednom', 'ponoviti'),
    'mnogo': ('nekoliko', 'dovoljno', 'najviše', 'desetak', 'dvadesetak', 'stotinjak'),
    'oko|preposition': ('otprilike', 'barem', 'najviše'),
    'dio': ('par', 'pola', 'četvrtina', 'cijeli'),
    'jeftin': ('jeftino', 'besplatno'),
    'nikad': ('uvijek', 'ponekad'),
    'od': ('do', 'udaljenost'),
    'mnogi': ('bogat',),
    'zbog': ('kad', 'bez'),
    'drugačiji': ('šaren',),
    'nego': ('više', 'manje'),
    'zatvoren': ('poznat',),
    'gledati': ('kino', 'kazalište'),
    'moliti': ('prijaviti',),
    'nekoliko puta': ('dvaput', 'triput', 'jednom', 'svaki put', 'povremeno', 'katkad', 'često'),
    'bilo kad': ('ikad', 'nekad'),
    'bilo gdje': ('igdje', 'negdje', 'svugdje', 'nigdje'),
    'perivoj': ('zelenilo', 'drvored', 'pješačka zona'),
}

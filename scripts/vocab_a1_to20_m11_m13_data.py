"""Слова до 20 в уроках A1.11–A1.13 і «na primjer» в уроці 85 (2026-12-22): дані для scripts/gen_vocab_a1_to20.py m11_m13.

NEW — нові слова: урок → [(лема, переклад, частина мови, рід / вид[:видова пара], приклад[, ознаки[, регістр]])].
EXISTING — слова, що вже є в словнику, але не в уроках. FIX_EXAMPLES — приклад наявного слова був не реченням.
EX — (вид, нове слово, лема старої вправи, яку замінюємо): замінюємо вправи на менш важливі слова уроку.
AVOID — близькі слова: не хибні варіанти. TARGETS — уроки, де слів більше за 20.
"""

TARGETS = {85: 21}

NEW = {
    85: [('na primjer', 'наприклад', 'ph', '', 'Volim stare filmove, na primjer komedije.')],
    94: [('svjetska baština', 'світова спадщина', 'ph', '', 'Dubrovnik je na popisu svjetske baštine.'),
         ('srednji vijek', 'середньовіччя', 'ph', '', 'Ova tvrđava je iz srednjeg vijeka.'),
         ('kralj', 'король', 'n', 'm', 'Tko je bio prvi hrvatski kralj?'),
         ('car', 'імператор', 'n', 'm', 'Car Dioklecijan je živio u Splitu.')],
    95: [('travarica', 'настоянка на травах', 'n', 'f', 'Djed nam je ponudio domaću travaricu.'),
         ('orahnjača', 'горіховий рулет', 'n', 'f', 'Za Božić baka uvijek peče orahnjaču.'),
         ('makovnjača', 'маковий рулет', 'n', 'f', 'Više volim makovnjaču nego čokoladnu tortu.')],
    96: [('pučka fešta', 'народне гуляння', 'ph', '', 'Na trgu je večeras pučka fešta.', ['italianism']),
         ('procesija', 'хресна хода', 'n', 'f', 'Procesija ide od crkve do mora.'),
         ('zaštitnik grada', 'святий покровитель міста', 'ph', '', 'Sveti Vlaho je zaštitnik grada Dubrovnika.'),
         ('praznovjerje', 'забобон', 'n', 'n', 'Crna mačka? To je samo praznovjerje.'),
         ('folklor', 'фольклор', 'n', 'm', 'Moja kći pleše folklor.')],
    97: [('Djed Božićnjak', 'різдвяний дід, Санта-Клаус', 'ph', '', 'Što ti je donio Djed Božićnjak?'),
         ('medenjak', 'медове печиво, медяник', 'n', 'm', 'Za Božić pečemo medenjake.')],
    98: [('mimohod', 'парад, урочистий марш', 'n', 'm', 'Na trgu je danas vojni mimohod.'),
         ('Silvestrovo', 'новорічний вечір (31 грудня)', 'n', 'n', 'Gdje ste bili za Silvestrovo?'),
         ('neovisnost', 'незалежність', 'n', 'f', 'Ukrajina slavi neovisnost u kolovozu.')],
    102: [('priredba', 'дитячий виступ, ранок (у садку, школі)', 'n', 'f', 'U petak je priredba u vrtiću.'),
          ('brojalica', 'лічилка', 'n', 'f', 'Djeca su naučila novu brojalicu.'),
          ('plastelin', 'пластилін', 'n', 'm', 'Radimo životinje od plastelina.'),
          ('bojanka', 'розмальовка', 'n', 'f', 'Kupila sam ti novu bojanku.'),
          ('pješčanik', 'пісочниця', 'n', 'm', 'Djeca se igraju u pješčaniku.'),
          ('crtež', 'малюнок', 'n', 'm', 'Tvoj crtež je jako lijep.')],
    106: [('razglednica', 'листівка (з видом міста, моря)', 'n', 'f', 'Poslala sam mami razglednicu iz Zadra.'),
          ('žig', 'поштовий штемпель', 'n', 'm', 'Na omotnici je žig pošte.'),
          ('poštarina', 'плата за пересилання', 'n', 'f', 'Kolika je poštarina za Ukrajinu?'),
          ('čitljivo', 'розбірливо', 'adv', '', 'Napišite adresu čitljivo.')],
    107: [('poslovnica', 'відділення (банку)', 'n', 'f', 'Gdje je najbliža poslovnica banke?'),
          ('prebaciti', 'переказати (гроші)', 'v', 'pfv:prebacivati', 'Želim prebaciti novac na drugi račun.'),
          ('limit', 'ліміт', 'n', 'm', 'Koliki je dnevni limit na kartici?')],
    108: [('putna isprava', 'проїзний документ', 'ph', '', 'Trebam novu putnu ispravu.'),
          ('svrha boravka', 'мета перебування', 'ph', '', 'Koja je svrha vašeg boravka?'),
          ('spajanje obitelji', 'возз’єднання сім’ї', 'ph', '', 'Muž je podnio zahtjev za spajanje obitelji.')],
    109: [('osobnost', 'особистість', 'n', 'f', 'Daša ima jaku osobnost.'),
          ('vedar', 'життєрадісний', 'adj', '', 'Marko je uvijek vedar i nasmijan.'),
          ('pričljiv', 'балакучий', 'adj', '', 'Moja susjeda je jako pričljiva.'),
          ('šutljiv', 'мовчазний', 'adj', '', 'Brat mi je šutljiv, a ja volim razgovarati.'),
          ('organiziran', 'організований', 'adj', '', 'Na poslu sam vrlo organizirana.'),
          ('optimist', 'оптиміст', 'n', 'm', 'Ja sam optimist, sve će biti dobro.')],
    110: [('zavičaj', 'рідний край', 'n', 'm', 'Često mislim na svoj zavičaj.'),
          ('prvi put', 'уперше', 'ph', '', 'Prvi put sam vidjela more u Zadru.'),
          ('jezična barijera', 'мовний бар’єр', 'ph', '', 'Na početku je jezična barijera bila velika.'),
          ('uklopiti se', 'влитися (в колектив, спільноту)', 'v', 'pfv:uklapati se', 'Brzo sam se uspjela uklopiti u novu ekipu.')],
    111: [('truditi se', 'старатися', 'v', 'ipfv', 'Moram se više truditi ako želim uspjeti.')],
}

EXISTING = {
    94: ['arhitektura'], 97: ['misa'], 105: ['lekcija', 'rečenica', 'prijevod', 'napamet'], 106: ['poštar'], 107: ['bankovni račun'],
    108: ['državljanin'], 109: ['kreativan', 'roditi se'], 110: ['prijateljstvo', 'kultura'], 111: ['želja'],
}

FIX_EXAMPLES = {
    'bankovni račun': 'Trebam otvoriti bankovni račun.',
}

EX = {
    85: [('type', 'na primjer', 'knjiga')],
    94: [('meaning', 'svjetska baština', 'gotički'), ('choose', 'srednji vijek', 'srednjovjekovni'), ('type', 'kralj', 'kameni')],
    95: [('meaning', 'orahnjača', 'brudet'), ('type', 'travarica', 'kulen')],
    96: [('meaning', 'praznovjerje', 'nedjeljni ručak'), ('choose', 'zaštitnik grada', 'gledati u oči'), ('type', 'procesija', 'ljubiti se')],
    97: [('meaning', 'medenjak', 'polnoćka'), ('type', 'misa', 'okititi')],
    98: [('meaning', 'mimohod', 'Dan antifašističke borbe'), ('choose', 'neovisnost', 'Uskrsni ponedjeljak')],
    102: [('meaning', 'priredba', 'skupina'), ('choose', 'pješčanik', 'ravnateljica'), ('type', 'plastelin', 'upis')],
    105: [('meaning', 'napamet', 'napredni'), ('choose', 'rečenica', 'predavanje'), ('type', 'prijevod', 'stipendija')],
    106: [('meaning', 'poštarina', 'brza pošta'), ('choose', 'razglednica', 'vagati'), ('type', 'poštar', 'omotnica')],
    107: [('meaning', 'poslovnica', 'devizni račun'), ('choose', 'prebaciti', 'kamatna stopa')],
    108: [('meaning', 'putna isprava', 'dopuna'), ('choose', 'svrha boravka', 'ovjera'), ('type', 'državljanin', 'sudski tumač')],
    109: [('meaning', 'vedar', 'samouvjeren'), ('meaning', 'šutljiv', 'otvoren'), ('choose', 'roditi se', 'osobina'), ('type', 'kreativan', 'pouzdan')],
    110: [('meaning', 'uklopiti se', 'početak'), ('choose', 'jezična barijera', 'mentalitet'), ('type', 'prijateljstvo', 'nostalgija')],
    111: [('meaning', 'truditi se', 'tečno'), ('type', 'želja', 'savjet')],
}

AVOID = {
    'srednji vijek': {'srednjovjekovni'}, 'kralj': {'car'}, 'orahnjača': {'makovnjača'}, 'zaštitnik grada': {'imendan'},
    'mimohod': {'državni praznik'}, 'neovisnost': {'Dan državnosti'}, 'praznovjerje': {'običaj'}, 'putna isprava': {'dozvola', 'privremeni boravak'},
    'svrha boravka': {'privremeni boravak'}, 'poslovnica': {'bankovni račun'}, 'prebaciti': {'uplata', 'OIB', 'IBAN'}, 'poštarina': {'provizija'},
    'uklopiti se': {'naviknuti se', 'snaći se', 'sprijateljiti se'}, 'truditi se': {'napredovati'}, 'medenjak': {'fritule'},
}

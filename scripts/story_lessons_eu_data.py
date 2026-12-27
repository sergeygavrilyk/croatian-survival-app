"""
Уроки з історією й картинами: «Історія створення ЄС» і «Цікаві факти про ЄС» (модуль A2.15) — дані для scripts/gen_story_lessons_eu.py.
Словничок: форма → (лема, що це за слово, форма в тексті або None, переклад).
"""
from curriculum_a2_eu_data import (ACC1, ADJ, ADV, BE, GEN1, GENM, INS1, INSM, LOC1, MW, NF, NM, NN, NOM, NOMM, NUM, P3, PLACE, PM, PMM, PN,
                                   PREP_NA, PREP_S, VI, VP)
from curriculum_a2_eu_data import GLOSS as EU_GLOSS

P3M = 'теперішній час: вони'
LOCM = 'місцевий відмінок (де? про кого? про що?), множина'
OWN = 'власний малюнок застосунку'
NE = 'Natural Earth (naturalearthdata.com)'
PD = 'дані карти — суспільне надбання'

STORIES = [
    dict(
        code='RD-A2-059', lesson=3, new=False, type='article', title=('Як усе почалося', 'Kako je sve počelo'),
        body_hr=(
            'Poslije Drugog svjetskog rata mnogi gradovi u Europi bili su srušeni. Ljudi su bili umorni od rata i željeli su mir. '
            'Francuski ministar Robert Schuman imao je ideju kako spriječiti novi rat. Devetog svibnja 1950. godine pročitao je svoj plan: '
            'Francuska i Njemačka zajedno će proizvoditi ugljen i čelik. Bez čelika nema oružja, a zajednički posao znači suradnju.\n'
            'Francuskoj i Njemačkoj pridružile su se Italija, Belgija, Nizozemska i Luksemburg. Tih šest zemalja osnovalo je prvu europsku zajednicu: '
            'ugovor je potpisan 1951. godine u Parizu. Stari neprijatelji postali su partneri, a gospodarstvo je raslo.\n'
            'Poslije svakog proširenja zajednica je bila veća. Ime Europska unija ima od 1993. godine, a Hrvatska je postala država članica 2013. godine. '
            'Danas Unija ima dvadeset sedam država. Dan kad je Schuman pročitao svoj plan, 9. svibnja, sada je Dan Europe.'),
        body_ua=(
            'Після Другої світової війни багато міст у Європі було зруйновано. Люди втомилися від війни й хотіли миру. '
            'Французький міністр Робер Шуман мав ідею, як запобігти новій війні. Дев’ятого травня 1950 року він зачитав свій план: '
            'Франція й Німеччина разом вироблятимуть вугілля і сталь. Без сталі немає зброї, а спільна робота означає співпрацю.\n'
            'До Франції й Німеччини приєдналися Італія, Бельгія, Нідерланди й Люксембург. Ці шість країн заснували першу європейську спільноту: '
            'договір підписали 1951 року в Парижі. Давні вороги стали партнерами, а економіка зростала.\n'
            'Після кожного розширення спільнота ставала більшою. Назву «Європейський Союз» вона має з 1993 року, а Хорватія стала державою-членом 2013 року. '
            'Сьогодні в Союзі двадцять сім країн. День, коли Шуман зачитав свій план, 9 травня, тепер — День Європи.'),
        gloss={
            **{k: v for k, v in EU_GLOSS['RD-A2-059'].items() if k not in ('s', 'vremenom', 'zato')},
            'dan': ('dan', NM, 'називний відмінок (хто? що?), однина; «Dan Europe» — День Європи', 'день'),
            'ugovor': ('ugovor', NM, None, 'договір'),
            'potpisan': ('potpisan', 'прикметник (від дієслова potpisati — підписати)', None, 'підписаний'),
            'parizu': ('Pariz', PLACE, LOC1, 'Париж'),
            'svakog': ('svaki', 'займенник «кожен»', GEN1 + ', с. р.', 'кожен'),
            'proširenja': ('proširenje', NN, GEN1, 'розширення'),
            'bila': ('biti', BE, 'минулий час (форма на -l): ж. р., однина', 'бути; є'),
            'hrvatska': ('Hrvatska', PLACE, None, 'Хорватія'),
            'država': ('država', NF, 'називний відмінок однини («država članica») або родовий множини («dvadeset sedam država»)', 'держава, країна'),
            'članica': ('država članica', MW, 'частина сталого виразу «država članica»', 'держава-член'),
            'dvadeset': ('dvadeset', NUM, None, 'двадцять'),
            'sedam': ('sedam', NUM, None, 'сім'),
            'kad': ('kad', 'сполучник (коротка форма від kada)', None, 'коли'),
            'sada': ('sada', ADV, None, 'зараз, тепер'),
        },
        questions=None,   # запитання лишаються ті самі
        images=[
            dict(kind='picture', file='eu-1951.svg', title_hr='Šest zemalja osnivača', title_ua='Шість країн-засновниць, 1951 рік (кордони сучасні)', year='2026',
                 alt_ua='Карта Європи. Синім позначено Францію, Німеччину, Італію, Бельгію, Нідерланди й Люксембург',
                 author=OWN, source=NE, license=PD, exercise='map6'),
            dict(kind='picture', file='eu-27.svg', title_hr='Europska unija danas', title_ua='Європейський Союз сьогодні: 27 країн', year='2026',
                 alt_ua='Карта Європи. Синім позначено двадцять сім країн, серед них Хорватію, Польщу, Іспанію і Швецію',
                 author=OWN, source=NE, license=PD, exercise='map27'),
            dict(kind='person', name='Robert Schuman', role_hr='francuski ministar', role_ua='французький міністр', years='1886–1963',
                 work_hr='Schumanova deklaracija', work_ua='«Декларація Шумана»: план про вугілля і сталь, 1950 рік'),
            dict(kind='person', name='Jean Monnet', role_hr='francuski diplomat', role_ua='французький дипломат', years='1888–1979',
                 work_ua='Підготував план, який зачитав Шуман'),
            dict(kind='person', name='Konrad Adenauer', role_hr='njemački kancelar', role_ua='німецький канцлер', years='1876–1967',
                 work_ua='Погодився на план від імені Німеччини'),
            dict(kind='person', name='Alcide De Gasperi', role_hr='talijanski premijer', role_ua='італійський прем’єр-міністр', years='1881–1954',
                 work_ua='За нього Італія стала країною-засновницею'),
        ],
        # Нова вправа на місці старої того самого виду: ключ → (слово старої вправи, питання, відповідь, інші варіанти, слово)
        exercises={
            'map6': ('Що означає «Drugi svjetski rat»?', 'Що позначено синім на карті?', 'zemlje osnivači',
                     ['susjedi Ukrajine', 'zemlje bez mora', 'zemlje koje su ušle 2013. godine'], 'osnivač'),
            'map27': ('Як хорватською «міністр»?', 'А що позначено синім на цій карті?', 'države članice danas',
                      ['zemlje osnivači', 'susjedi Ukrajine', 'zemlje bez mora'], 'država članica'),
        },
    ),
    dict(
        code='RD-A2-061', lesson=4, new=True, type='article', title=('Прапор, гімн і монети', 'Zastava, himna i kovanice'),
        body_hr=(
            'Europska zastava je plava, a na njoj je krug od dvanaest žutih zvijezda. Mnogi misle da je to broj država, ali nije. '
            'Broj zvijezda uvijek je isti, a krug simbolizira jedinstvo i sklad.\n'
            'Europska himna je melodija „Oda radosti”. Skladatelj Ludwig van Beethoven napisao ju je 1824. godine. Himna nema riječi: glazbu razumiju svi. '
            'Unija ima dvadeset četiri službena jezika i tisuće prevoditelja, a njezino geslo je „Ujedinjeni u raznolikosti”.\n'
            'I kovanice pričaju priču. Jedna strana kovanice svugdje je ista, a drugu bira svaka država. Na hrvatskoj kovanici od jednog eura je kuna, '
            'mala životinja koja živi u šumi. Prije mnogo stoljeća ljudi su njezinim krznom plaćali porez, pa se tako zvao i stari hrvatski novac. '
            'Na najmanjim kovanicama je glagoljica, staro pismo kojim su Hrvati nekada pisali.'),
        body_ua=(
            'Європейський прапор синій, а на ньому коло з дванадцяти жовтих зірок. Багато хто думає, що це кількість країн, але ні. '
            'Кількість зірок завжди та сама, а коло символізує єдність і гармонію.\n'
            'Європейський гімн — це мелодія «Ода до радості». Композитор Людвіг ван Бетховен написав її 1824 року. Гімн не має слів: музику розуміють усі. '
            'Союз має двадцять чотири офіційні мови й тисячі перекладачів, а його гасло — «Єдині в розмаїтті».\n'
            'Монети теж розповідають історію. Один бік монети всюди однаковий, а другий обирає кожна країна. На хорватській монеті в одне євро — куниця, '
            'маленька тварина, яка живе в лісі. Багато століть тому люди платили її хутром податок, тому так називалися й старі хорватські гроші. '
            'На найменших монетах — глаголиця, давнє письмо, яким хорвати колись писали.'),
        gloss={
            'europska': ('europski', ADJ, NOM + ', ж. р.', 'європейський'),
            'zastava': ('zastava', NF, None, 'прапор'),
            'plava': ('plav', ADJ, NOM + ', ж. р.', 'синій; блакитний'),
            'a': ('a', 'сполучник', None, 'а; і'),
            'na': ('na', PREP_NA, None, 'на; в'),
            'njoj': ('ona', 'особовий займенник', LOC1 + ' («na njoj» — на ній)', 'вона'),
            'krug': ('krug', NM, None, 'коло'),
            'od': ('od', 'прийменник + родовий відмінок', None, 'від; з'),
            'dvanaest': ('dvanaest', NUM, None, 'дванадцять'),
            'žutih': ('žut', ADJ, GENM, 'жовтий'),
            'zvijezda': ('zvijezda', NF, GENM, 'зірка'),
            'mnogi': ('mnogi', 'займенник «багато (хто)», множина', None, 'багато (хто)'),
            'misle': ('misliti', VI, P3M, 'думати'),
            'da': ('da', 'сполучник «що» (і частка «так»)', None, 'що; так'),
            'to': ('to', 'вказівний займенник', None, 'це, те'),
            'broj': ('broj', NM, None, 'число; кількість; номер'),
            'država': ('država', NF, NOM + ' або родовий множини («broj država»)', 'держава, країна'),
            'ali': ('ali', 'сполучник', None, 'але'),
            'nije': ('biti', BE, 'заперечення: він / вона / воно не є', 'бути; є'),
            'uvijek': ('uvijek', ADV, None, 'завжди'),
            'isti': ('isti', ADJ, None, 'той самий, однаковий'),
            'simbolizira': ('simbolizirati', 'дієслово, обидва види', P3, 'символізувати'),
            'jedinstvo': ('jedinstvo', NN, None, 'єдність'),
            'sklad': ('sklad', NM, None, 'гармонія, злагода'),
            'himna': ('himna', NF, None, 'гімн'),
            'melodija': ('melodija', NF, None, 'мелодія'),
            'oda': ('oda', NF, None, 'ода'),
            'radosti': ('radost', NF, 'давальний відмінок (кому? чому?), однина; частина назви «Oda radosti»', 'радість'),
            'skladatelj': ('skladatelj', NM, None, 'композитор'),
            'ludwig': ('Ludwig', 'ім’я (чоловіче)', None, 'Людвіг (ім’я)'),
            'van': ('van Beethoven', 'прізвище', 'частина прізвища «van Beethoven»', 'ван Бетховен (прізвище)'),
            'beethoven': ('van Beethoven', 'прізвище', 'частина прізвища «van Beethoven»', 'ван Бетховен (прізвище)'),
            'napisao': ('napisati', VP, PM, 'написати'),
            'ju': ('ona', 'особовий займенник', ACC1 + ' (коротка форма перед je)', 'вона'),
            'nema': ('nema', 'заперечна форма дієслова imati: «немає, не має» (+ родовий: «nema vode»)', None, 'немає'),
            'riječi': ('riječ', NF, GENM, 'слово'),
            'glazbu': ('glazba', NF, ACC1, 'музика'),
            'razumiju': ('razumjeti', VI, P3M, 'розуміти'),
            'svi': ('svi', 'займенник, множина', None, 'усі'),
            'unija': ('unija', NF, None, 'союз'),
            'ima': ('imati', VI, P3, 'мати'),
            'dvadeset': ('dvadeset', NUM, None, 'двадцять'),
            'četiri': ('četiri', NUM, None, 'чотири'),
            'službena': ('službeni jezik', MW, 'форма після числа 4; частина сталого виразу «službeni jezik»', 'офіційна мова'),
            'jezika': ('službeni jezik', MW, 'форма після числа 4; частина сталого виразу «službeni jezik»', 'офіційна мова'),
            'tisuće': ('tisuće prevoditelja', MW, 'частина виразу «tisuće prevoditelja»', 'тисячі перекладачів'),
            'prevoditelja': ('tisuće prevoditelja', MW, 'частина виразу «tisuće prevoditelja»', 'тисячі перекладачів'),
            'njezino': ('njezin', 'присвійний займенник', NOM + ', с. р.', 'її'),
            'geslo': ('geslo', NN, None, 'гасло, девіз'),
            'ujedinjeni': ('ujedinjen', 'прикметник (від дієслова ujediniti — об’єднати)', NOMM + ', ч. р.', 'об’єднаний, єдиний'),
            'raznolikosti': ('raznolikost', NF, LOC1, 'розмаїття, різноманітність'),
            'kovanice': ('kovanica', NF, NOMM + ' або родовий однини («strana kovanice»)', 'монета'),
            'pričaju': ('pričati', VI, P3M, 'розповідати; говорити'),
            'priču': ('priča', NF, ACC1, 'розповідь, історія'),
            'jedna': ('jedan', NUM, NOM + ', ж. р.', 'один'),
            'strana': ('strana kovanice', MW, 'частина виразу «strana kovanice»', 'сторона монети'),
            'svugdje': ('svugdje', ADV, None, 'всюди'),
            'ista': ('isti', ADJ, NOM + ', ж. р.', 'той самий, однаковий'),
            'drugu': ('drugi', 'порядковий числівник', ACC1 + ', ж. р.', 'другий; інший'),
            'bira': ('birati', VI, P3, 'обирати, вибирати'),
            'svaka': ('svaki', 'займенник «кожен»', NOM + ', ж. р.', 'кожен'),
            'hrvatskoj': ('hrvatski', ADJ, LOC1 + ', ж. р.', 'хорватський'),
            'kovanici': ('kovanica', NF, LOC1, 'монета'),
            'jednog': ('jedan', NUM, GEN1 + ', ч. р.', 'один'),
            'eura': ('euro', NM, GEN1, 'євро'),
            'kuna': ('kuna', NF, None, 'куниця; куна (колишня валюта)'),
            'mala': ('mali', ADJ, NOM + ', ж. р.', 'маленький'),
            'životinja': ('životinja', NF, None, 'тварина'),
            'koja': ('koji', 'відносний займенник «який, що»', NOM + ', ж. р.', 'який'),
            'živi': ('živjeti', VI, P3, 'жити'),
            'šumi': ('šuma', NF, LOC1, 'ліс'),
            'prije': ('prije', 'прийменник + родовий: «prije mnogo godina» — багато років тому', None, 'до; тому; раніше'),
            'mnogo': ('mnogo', ADV, None, 'багато'),
            'stoljeća': ('stoljeće', NN, GENM, 'століття'),
            'ljudi': ('ljudi', 'іменник, ч. р., лише множина', None, 'люди'),
            'njezinim': ('njezin', 'присвійний займенник', INS1 + ', с. р.', 'її'),
            'krznom': ('krzno', NN, INS1, 'хутро'),
            'plaćali': ('plaćati', VI, PMM, 'платити'),
            'porez': ('porez', NM, None, 'податок'),
            'pa': ('pa', 'сполучник', None, 'тож, і тому'),
            'tako': ('tako', ADV, None, 'так'),
            'zvao': ('zvati se', VI, PM, 'називатися'),
            'stari': ('star', ADJ, NOM + ', ч. р.', 'старий'),
            'hrvatski': ('hrvatski', ADJ, None, 'хорватський'),
            'novac': ('novac', NM, None, 'гроші'),
            'najmanjim': ('najmanji', 'прикметник, найвищий ступінь від mali', LOCM, 'найменший'),
            'kovanicama': ('kovanica', NF, LOCM, 'монета'),
            'glagoljica': ('glagoljica', NF, None, 'глаголиця'),
            'staro': ('star', ADJ, NOM + ', с. р.', 'старий, давній'),
            'pismo': ('pismo', NN, None, 'письмо, писемність; лист'),
            'kojim': ('koji', 'відносний займенник «який, що»', INS1 + ', с. р. («чим?» — яким)', 'який'),
            'hrvati': ('Hrvat', NM, NOMM, 'хорват'),
            'nekada': ('nekada', ADV, None, 'колись'),
            'pisali': ('pisati', VI, PMM, 'писати'),
        },
        questions=[
            ('Що символізує коло зірок?', 'Єдність і гармонію', ['Кількість країн', 'Єдність і гармонію', 'Кількість мов']),
            ('Чому хорватські гроші називалися «kuna»?', 'Колись хутром куниці платили податок', ['Куниць багато в Загребі', 'Так звали короля', 'Колись хутром куниці платили податок']),
            ('Що таке глаголиця?', 'Давнє письмо', ['Давнє письмо', 'Стара монета', 'Народна пісня']),
        ],
        images=[
            dict(kind='picture', file='zastava-europe.svg', title_hr='Zastava Europe', title_ua='Прапор Європи', year='1955',
                 alt_ua='Синій прапор, на ньому коло з дванадцяти жовтих зірок',
                 author='Рада Європи', source='european-union.europa.eu',
                 license='вільно, якщо не натякати на схвалення ЄС', exercise='flag'),
            dict(kind='picture', file='glagoljica.svg', title_hr='Slova glagoljice', title_ua='Літери глаголиці й відповідні латинські',
                 alt_ua='Вісім давніх літер; під ними — латинські a, b, v, g, d, l, m, o',
                 author=OWN, source='шрифт Noto Sans Glagolitic', license='SIL Open Font License', exercise='letters'),
            dict(kind='person', name='Ludwig van Beethoven', role_hr='njemački skladatelj', role_ua='німецький композитор', years='1770–1827',
                 work_hr='„Oda radosti”', work_ua='«Ода до радості» з Дев’ятої симфонії — мелодія європейського гімну'),
            dict(kind='person', name='Nikola Tesla', role_hr='izumitelj', role_ua='винахідник', years='1856–1943',
                 work_ua='Народився в селі Смілян, у Хорватії; він на монетах у 10, 20 і 50 центів'),
        ],
        exercises={
            'flag': ('Що означає «Dan Europe»?', 'Що символізує коло зірок на прапорі?', 'jedinstvo i sklad',
                     ['broj država', 'broj jezika', 'broj stanovnika'], 'jedinstvo'),
            'letters': ('Як хорватською «офіційна мова»?', 'Що на малюнку?', 'glagoljica', ['kovanice', 'melodija', 'geslo'], 'glagoljica'),
        },
    ),
]

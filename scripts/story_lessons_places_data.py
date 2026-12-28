"""
Уроки з історією й картинами, 8 уроків: A1 94, 97, 99 і A2 66–70 — дані для scripts/gen_story_lessons_places.py.
Тексти власні; «Велетень із Мотовуна» — короткий переказ повісті В. Назора (1908) своїми словами.
Факти (грудень 2026): citywallsdubrovnik.hr, mgz.hr, narodne-novine.nn.hr (NN 53/1991, 102/2000), icty.org (IT-95-13/1), pbs.org/tesla, www.hr.

Словничок — рядок «форма | лема | що це за слово | форма в тексті | переклад»: «-» — форма збігається з лемою;
{GEN1} тощо — підказки з curriculum_a2_eu_data.py. COMMON — слова, які в усіх текстах означають те саме; gloss уроку має перевагу.
"""
import curriculum_a2_eu_data as D

P3M = 'теперішній час: вони'
C = {k: getattr(D, k) for k in ('NM', 'NF', 'NN', 'PLACE', 'VI', 'VP', 'VB', 'ADJ', 'ADV', 'ORD', 'NUM', 'MW', 'BE', 'PREP_U', 'PREP_NA', 'PREP_S', 'SE', 'NOM', 'NOMM',
                                'GEN1', 'GENM', 'DAT1', 'ACC1', 'LOC1', 'INS1', 'INSM', 'P3', 'PM', 'PF', 'PN', 'PMM', 'PFM')}
C.update(P3M=P3M, ACCM='знахідний відмінок (кого? що?), множина', LOCM='місцевий відмінок (де? про кого? про що?), множина', PNM='минулий час (форма на -l): с. р., множина',
         PRON='особовий займенник', DEM='вказівний займенник', POSS='присвійний займенник', CONJ='сполучник', PGEN='прийменник + родовий відмінок',
         PACC='прийменник + знахідний відмінок', PINS='прийменник + орудний відмінок', PLOC='прийменник + місцевий відмінок', PART='частка',
         IMC='ім’я (чоловіче)', IMF='ім’я (жіноче)', SURN='прізвище', NMP='іменник, ч. р., лише множина', NFP='іменник, ж. р., лише множина', PRO='займенник')

COMMONS = 'https://commons.wikimedia.org/wiki/File:'
CC = 'https://creativecommons.org/licenses/'
PD, WM = 'суспільне надбання', 'Wikimedia Commons'


def gloss(text: str) -> dict:
    out = {}
    for line in text.strip().splitlines():
        form, lemma, pos, gram, ua = (x.strip() for x in line.split('|'))
        assert form not in out, form
        out[form] = (lemma, C.get(pos, pos), None if gram == '-' else gram.format_map(C), ua)
    return out


def pic(file, title_hr, title_ua, alt_ua, author, page, license=PD, exercise=None, year=None):
    row = dict(kind='picture', file=file, title_hr=title_hr, title_ua=title_ua, alt_ua=alt_ua, author=author, source=WM, source_url=COMMONS + page.replace(' ', '_'), license=license)
    if license.startswith('CC BY'):
        kind, ver = license[3:].split(' ')
        row['license_url'] = f'{CC}{kind.lower()}/{ver}/'
    return {**row, **({'year': year} if year else {}), **({'exercise': exercise} if exercise else {})}


def person(name, role_hr, role_ua, years, work_ua, work_hr=None):
    return dict(kind='person', name=name, role_hr=role_hr, role_ua=role_ua, years=years, work_ua=work_ua, **({'work_hr': work_hr} if work_hr else {}))


COMMON = gloss('''
u | u | PREP_U | - | у; в
na | na | PREP_NA | - | на
i | i | CONJ | - | і; та
a | a | CONJ | - | а; і
ali | ali | CONJ | - | але
je | biti | BE | теперішній час: він / вона / воно. Також допоміжне в минулому часі («bio je» — він був) | бути; є
su | biti | BE | теперішній час: вони. Також допоміжне в минулому часі («došli su» — вони прийшли) | бути; є
nije | biti | BE | заперечення: він / вона / воно не є; також у минулому часі | бути; є
nisu | biti | BE | заперечення: вони не є; також у минулому часі («nisu plaćali» — не платили) | бути; є
bio | biti | BE | {PM} | бути; є
bilo | biti | BE | {PN} | бути; є
se | se | SE | - | себе; -ся (частка дієслова)
s | s | PREP_S | - | з (разом із); з (звідки)
od | od | PGEN | - | від; з
do | do | PGEN | - | до
iz | iz | PGEN | - | з (звідки)
za | za | PACC | - | для; за
kod | kod | PGEN | - | у, біля (когось)
što | što | PRO | - | що
da | da | CONJ | - | що; щоб
kako | kako | ADV | - | як
koji | koji | відносний займенник «який, що» | - | який
to | to | DEM | - | це, те
ne | ne | PART | - | не; ні
samo | samo | ADV | - | тільки, лише
danas | danas | ADV | - | сьогодні
godine | godina | NF | {GEN1}. «1908. godine» — 1908 року | рік
više | više | ADV | - | більше
gotovo | gotovo | ADV | - | майже
grad | grad | NM | - | місто
grada | grad | NM | {GEN1} | місто
gradu | grad | NM | {LOC1} | місто
ljudi | ljudi | NMP | - | люди
kaže | kazati | VB | {P3} | сказати; казати
ga | on | PRON | {ACC1} (коротка форма) | він
njega | on | PRON | {GEN1} | він
mu | on | PRON | {DAT1} (коротка форма) | він
on | on | PRON | - | він
nekad | nekad | ADV | - | колись
onda | onda | ADV | - | потім; тоді
tada | tada | ADV | - | тоді
poslije | poslije | ADV | - | потім; після
zato | zato | ADV | - | тому
kad | kada | CONJ | коротка форма від «kada» | коли
već | već | ADV | - | вже
još | još | ADV | - | ще
ili | ili | CONJ | - | або, чи
pa | pa | CONJ | - | тож; і
jako | jako | ADV | - | дуже
''')

STORIES = [
    # ================================================================== A1, урок 94
    dict(
        code='RD-A1-058', level='A1', module=11, lesson_id='d9ef1de4-f4db-590e-bafd-474f84c8e03f', lesson_title='Урок 94: Дубровник і Спліт: історія й архітектура',
        type='article', situation=None, title=('Імператор і його палац', 'Car i njegova palača'),
        body_hr=(
            'Rimski car Dioklecijan rođen je u Dalmaciji, blizu grada Salone. Bio je vojnik i vladao je velikim carstvom. Na kraju života želio je mir i more. '
            'Zato je izgradio veliku kamenu palaču i 305. godine došao u nju živjeti.\n'
            'U sedmom stoljeću Avari i Slaveni srušili su Salonu. Ljudi su izgubili dom i sve što su imali. Bježali su prema moru i ušli u staru palaču. '
            'Jake zidine spasile su im život. U carevim sobama napravili su kuće, ulice i trgovine. Tako je nastao Split!\n'
            'Izgubili su grad, ali ne i snagu. Ljudi i danas žive u palači, a careva grobnica sada je katedrala.\n'
            'I Dubrovnik ima svoju priču. Godine 1667. potres je srušio veliki dio grada, ali Dubrovčani su ga obnovili. Na tvrđavi Lovrijenac piše: '
            '„Sloboda se ne prodaje ni za sve zlato svijeta.” Te riječi razumije svatko tko voli svoj dom.'),
        body_ua=(
            'Римський імператор Діоклетіан народився в Далмації, поблизу міста Салона. Він був воїном і правив великою імперією. Наприкінці життя він хотів спокою й моря. '
            'Тому збудував великий кам’яний палац і 305 року приїхав у ньому жити.\n'
            'У сьомому столітті авари й слов’яни зруйнували Салону. Люди втратили дім і все, що мали. Вони тікали до моря й увійшли в старий палац. '
            'Міцні мури врятували їм життя. В імператорських кімнатах вони зробили будинки, вулиці й крамниці. Так виник Спліт!\n'
            'Вони втратили місто, але не силу. Люди й сьогодні живуть у палаці, а гробниця імператора тепер — собор.\n'
            'І Дубровник має свою історію. 1667 року землетрус зруйнував велику частину міста, але дубровчани його відбудували. На фортеці Ловрієнац написано: '
            '«Свобода не продається навіть за все золото світу». Ці слова розуміє кожен, хто любить свій дім.'),
        gloss=gloss('''
rimski | rimski | ADJ | - | римський
car | car | NM | - | імператор; цар
dioklecijan | Dioklecijan | IMC | - | Діоклетіан (ім’я)
rođen | rođen | ADJ | «rođen je» — він народився | народжений
dalmaciji | Dalmacija | PLACE | {LOC1} | Далмація
blizu | blizu | PGEN | - | близько, біля
salone | Salona | PLACE | {GEN1} | Салона (давнє місто біля Спліта)
vojnik | vojnik | NM | - | солдат, воїн
vladao | vladati | VI | {PM} | правити
velikim | velik | ADJ | {INS1}, с. р. | великий
carstvom | carstvo | NN | {INS1} («vladati čime?») | імперія; царство
kraju | kraj | NM | {LOC1}. «na kraju» — наприкінці | кінець
života | život | NM | {GEN1} | життя
želio | željeti | VI | {PM} | хотіти, бажати
mir | mir | NM | - | мир; спокій
more | more | NN | - | море
izgradio | izgraditi | VP | {PM} | побудувати
veliku | velik | ADJ | {ACC1}, ж. р. | великий
kamenu | kameni | ADJ | {ACC1}, ж. р. | кам’яний
palaču | palača | NF | {ACC1} | палац
došao | doći | VP | {PM} | прийти, приїхати
nju | ona | PRON | {ACC1} | вона
živjeti | živjeti | VI | - | жити
sedmom | sedmi | ORD | {LOC1}, с. р. | сьомий
stoljeću | stoljeće | NN | {LOC1} | століття
avari | Avari | назва народу, множина | - | авари
slaveni | Slaveni | назва народу, множина | - | слов’яни
srušili | srušiti | VP | {PMM} | зруйнувати
salonu | Salona | PLACE | {ACC1} | Салона (давнє місто біля Спліта)
izgubili | izgubiti | VP | {PMM} | втратити; загубити
dom | dom | NM | - | дім, домівка
sve | sve | PRO | «sve što» — усе, що; «sve zlato» — усе золото | усе
imali | imati | VI | {PMM} | мати
bježali | bježati | VI | {PMM} | тікати
prema | prema | прийменник + давальний відмінок | - | до, у напрямку
moru | more | NN | {DAT1} | море
ušli | ući | VP | {PMM} | увійти
staru | star | ADJ | {ACC1}, ж. р. | старий
jake | jak | ADJ | {NOMM}, ж. р. | сильний, міцний
zidine | zidine | NFP | - | міські мури
spasile | spasiti | VP | {PFM} | врятувати
im | oni | PRON | {DAT1}, множина (коротка форма) | вони
život | život | NM | - | життя
carevim | carev | ADJ | {LOCM} | імператорський (що належить імператору)
sobama | soba | NF | {LOCM} | кімната
napravili | napraviti | VP | {PMM} | зробити
kuće | kuća | NF | {ACCM} | будинок
ulice | ulica | NF | {ACCM} | вулиця
trgovine | trgovina | NF | {ACCM} | крамниця, магазин
tako | tako | ADV | - | так
nastao | nastati | VP | {PM} | виникнути
split | Split | PLACE | - | Спліт (місто)
snagu | snaga | NF | {ACC1} | сила
žive | živjeti | VI | {P3M} | жити
palači | palača | NF | {LOC1} | палац
careva | carev | ADJ | {NOM}, ж. р. | імператорський (що належить імператору)
grobnica | grobnica | NF | - | гробниця
sada | sada | ADV | - | зараз, тепер
katedrala | katedrala | NF | - | собор
dubrovnik | Dubrovnik | PLACE | - | Дубровник (місто)
ima | imati | VI | {P3} | мати
svoju | svoj | присвійний займенник «свій» | {ACC1}, ж. р. | свій
priču | priča | NF | {ACC1} | розповідь, історія
potres | potres | NM | - | землетрус
srušio | srušiti | VP | {PM} | зруйнувати
veliki | velik | ADJ | {ACC1}, ч. р. (означена форма) | великий
dio | dio | NM | - | частина
dubrovčani | Dubrovčani | мешканці міста, множина | - | дубровчани, мешканці Дубровника
obnovili | obnoviti | VP | {PMM} | відновити, відбудувати
tvrđavi | tvrđava | NF | {LOC1} | фортеця
lovrijenac | Lovrijenac | PLACE | - | Ловрієнац (фортеця в Дубровнику)
piše | pisati | VI | {P3}. «piše» — написано | писати
sloboda | sloboda | NF | - | свобода
prodaje | prodavati | VI | {P3}. «prodaje se» — продається | продавати
ni | ni | PART | - | ні; навіть (не)
zlato | zlato | NN | - | золото
svijeta | svijet | NM | {GEN1} | світ
te | taj | DEM | {ACCM}, ж. р. | той, цей
riječi | riječ | NF | {ACCM} | слово
razumije | razumjeti | VI | {P3} | розуміти
svatko | svatko | PRO | - | кожен
tko | tko | PRO | - | хто
voli | voljeti | VI | {P3} | любити
svoj | svoj | присвійний займенник «свій» | - | свій
'''),
        questions=[
            ('Чому люди оселилися в палаці імператора?', 'Їхнє місто зруйнували', ['Імператор їх запросив', 'Їхнє місто зруйнували', 'Вони купили там кімнати']),
            ('Що тепер на місці гробниці імператора?', 'Собор', ['Музей', 'Крамниця', 'Собор']),
            ('Що написано на фортеці Ловрієнац?', 'Що свобода не продається', ['Що свобода не продається', 'Коли був землетрус', 'Хто збудував місто']),
        ],
        images=[
            pic('palaca-1764.webp', 'Dioklecijanova palača 1764.', 'Палац Діоклетіана на гравюрі з книжки Роберта Адама, 1764 рік',
                'Гравюра: високі стіни й колони старого римського храму, перед ними сидять і працюють люди', 'Robert Adam',
                'Ruins of the Palace of the Emperor Diocletian at Spalatro in Dalamatia MET DP167190.jpg', exercise='ruins', year='1764'),
            pic('split-peristil.webp', 'Peristil u Splitu', 'Перистиль — серце палацу, Спліт, 2021 рік',
                'Фото: площа між рядами давніх римських колон і арок, унизу багато людей', 'TimeTravelRome',
                "Peristyle of Diocletian's Palace - Split - 51388319116.jpg", 'CC BY 2.0', exercise='emperor', year='2021'),
            pic('lovrijenac.webp', 'Tvrđava Lovrijenac', 'Фортеця Ловрієнац і мури Дубровника, 2008 рік',
                'Фото: велика кам’яна споруда з товстими стінами на високій скелі над морем, ліворуч — міський мур', 'Bahnfrend',
                'City walls of Dubrovnik + Fort Lovrijenac, 2008 (01).jpg', 'CC BY-SA 4.0', exercise='fort', year='2008'),
            person('Dioklecijan', 'rimski car', 'римський імператор', '284–305', 'Народився біля Салони; роки — час його правління', 'Dioklecijanova palača'),
            person('Robert Adam', 'škotski arhitekt', 'шотландський архітектор', '1728–1792', '1764 року видав книжку з малюнками палацу, і про нього дізналася Європа'),
        ],
        exercises={
            'ruins': ('7b58dd0a-a491-5b0f-b168-8e29d8303c09', 'Що означає «kip»?', 'Гравюра 1764 року. Що залишилося від давнього палацу?', 'ruševine', ['kip', 'samostan', 'tvrđava'], 'ruševine'),
            'emperor': ('439f7eff-5776-5c27-a6e4-0b081880db71', 'Як хорватською «побудувати»?', 'Хто збудував цей палац?', 'car', ['kralj', 'turistički vodič', 'izumitelj'], 'car'),
            'fort': ('42e5b804-09d9-5efe-bba6-fc4144a29833', 'Що означає «toranj»?', 'Що стоїть на скелі над морем?', 'tvrđava', ['samostan', 'uličica', 'kip'], 'tvrđava'),
        },
    ),
    # ================================================================== A1, урок 97
    dict(
        code='RD-A1-059', level='A1', module=11, lesson_id='f67bd38c-a41c-51df-b9c0-081737600fce', lesson_title='Урок 97: Святкуємо: Різдво, Великдень',
        type='story', situation=None, title=('Дві традиції, один стіл', 'Dvije tradicije, jedan stol'),
        body_hr=(
            'Daša ove godine slavi Božić u Hrvatskoj, kod susjede, bake Marije. Na Svetu Luciju, 13. prosinca, baka je posijala pšenicu u mali tanjur. '
            'Do Božića je pšenica zelena i visoka, a u sredini je svijeća.\n'
            'Na Badnjak svi zajedno kite bor. Daša stavlja kuglice i lampice, a djeca rade jaslice. „Prve jaslice napravio je sveti Franjo u Italiji 1223. godine”, '
            'priča baka. Za večeru jedu bakalar, a u ponoć idu na polnoćku.\n'
            '„Kod nas na Badnju večer imamo dvanaest jela”, govori Daša. „Donesi ih nama!” odgovara baka. Sada su na stolu bakalar i kutja. Dvije tradicije, jedan stol!\n'
            'U proljeće dolazi Uskrs. Baka i Daša zajedno boje jaja. Daša pokazuje ukrajinske pisanke, a baka svoje pisanice. Onda se djeca kucaju jajima. '
            'Pobjeđuje onaj čije je jaje jače!'),
        body_ua=(
            'Цього року Даша святкує Різдво в Хорватії, у сусідки, бабусі Марії. На Святу Луцію, 13 грудня, бабуся посіяла пшеницю в маленьку тарілку. '
            'До Різдва пшениця зелена й висока, а посередині — свічка.\n'
            'На Святвечір усі разом прикрашають ялинку. Даша вішає кульки й гірлянди, а діти роблять вертеп. «Перші ясла зробив святий Франциск в Італії 1223 року», — '
            'розповідає бабуся. На вечерю їдять бакалар, а опівночі йдуть на різдвяну месу.\n'
            '«У нас на Святвечір дванадцять страв», — каже Даша. «Принеси їх нам!» — відповідає бабуся. Тепер на столі бакалар і кутя. Дві традиції, один стіл!\n'
            'Навесні приходить Великдень. Бабуся й Даша разом фарбують яйця. Даша показує українські писанки, а бабуся — свої, хорватські. Потім діти цокаються яйцями. '
            'Перемагає той, чиє яйце міцніше!'),
        gloss=gloss('''
daša | Daša | IMF | - | Даша (ім’я)
ove | ovaj | DEM | {GEN1}, ж. р. «ove godine» — цього року | цей
slavi | slaviti | VI | {P3} | святкувати
božić | Božić | NM | - | Різдво
hrvatskoj | Hrvatska | PLACE | {LOC1} | Хорватія
susjede | susjeda | NF | {GEN1} | сусідка
bake | baka | NF | {GEN1} | бабуся
marije | Marija | IMF | {GEN1} | Марія (ім’я)
svetu | sveti | ADJ | {ACC1}, ж. р. | святий
luciju | Lucija | IMF | {ACC1}. «Sveta Lucija» — свято 13 грудня | Луція (ім’я)
prosinca | prosinac | NM | {GEN1} | грудень
baka | baka | NF | - | бабуся
posijala | posijati | VP | {PF} | посіяти
pšenicu | pšenica | NF | {ACC1} | пшениця
mali | mali | ADJ | - | малий
tanjur | tanjur | NM | - | тарілка
božića | Božić | NM | {GEN1} | Різдво
pšenica | pšenica | NF | - | пшениця
zelena | zelen | ADJ | {NOM}, ж. р. | зелений
visoka | visok | ADJ | {NOM}, ж. р. | високий
sredini | sredina | NF | {LOC1} | середина
svijeća | svijeća | NF | - | свічка
badnjak | Badnjak | NM | - | Святвечір (24 грудня)
svi | svi | PRO | - | усі
zajedno | zajedno | ADV | - | разом
kite | kititi | VI | {P3M} | прикрашати (ялинку)
bor | bor | NM | - | сосна; ялинка на Різдво
stavlja | stavljati | VI | {P3} | класти; вішати
kuglice | kuglica | NF | {ACCM} | кулька
lampice | lampice | NFP | - | гірлянда, вогники
djeca | djeca | іменник «діти» (множина до dijete) | - | діти
rade | raditi | VI | {P3M} | робити; працювати
jaslice | jaslice | NFP | - | вертеп (різдвяна сцена з яслами)
prve | prvi | ORD | {ACCM}, ж. р. | перший
napravio | napraviti | VP | {PM} | зробити
sveti | sveti | ADJ | - | святий
franjo | Franjo | IMC | - | Франциск (ім’я)
italiji | Italija | PLACE | {LOC1} | Італія
priča | pričati | VI | {P3} | розповідати
večeru | večera | NF | {ACC1} | вечеря
jedu | jesti | VI | {P3M} | їсти
bakalar | bakalar | NM | - | бакалар (сушена тріска)
ponoć | ponoć | NF | - | північ (12 година ночі)
idu | ići | VI | {P3M} | іти
polnoćku | polnoćka | NF | {ACC1} | опівнічна різдвяна меса
nas | mi | PRON | {GEN1}, множина. «kod nas» — у нас | ми
badnju | Badnja večer | MW | {ACC1}; частина виразу «Badnja večer» | Святвечір, вечір перед Різдвом
večer | Badnja večer | MW | частина виразу «Badnja večer» | Святвечір, вечір перед Різдвом
imamo | imati | VI | теперішній час: ми | мати
dvanaest | dvanaest | NUM | - | дванадцять
jela | jelo | NN | {GENM} | страва
donesi | donijeti | VP | наказовий спосіб: ти (зроби!) | принести
ih | oni | PRON | {ACCM} (коротка форма) | вони
govori | govoriti | VI | {P3} | говорити
odgovara | odgovarati | VI | {P3} | відповідати
nama | mi | PRON | {DAT1}, множина | ми
sada | sada | ADV | - | зараз, тепер
stolu | stol | NM | {LOC1} | стіл
kutja | kutja | NF | - | кутя
dvije | dva | NUM | ж. р. | два
tradicije | tradicija | NF | {NOMM} | традиція
jedan | jedan | NUM | - | один
stol | stol | NM | - | стіл
proljeće | proljeće | NN | - | весна
dolazi | dolaziti | VI | {P3} | приходити
uskrs | Uskrs | NM | - | Великдень
boje | bojiti | VI | {P3M} | фарбувати
jaja | jaje | NN | {ACCM} | яйце
pokazuje | pokazivati | VI | {P3} | показувати
ukrajinske | ukrajinski | ADJ | {ACCM}, ж. р. | український
pisanke | pisanka | NF | {ACCM} | писанка (українська)
svoje | svoj | присвійний займенник «свій» | {ACCM}, ж. р. | свій
pisanice | pisanica | NF | {ACCM} | писанка (хорватська)
kucaju | kucati se | VI | {P3M} | цокатися (яйцями)
jajima | jaje | NN | {INSM} | яйце
pobjeđuje | pobjeđivati | VI | {P3} | перемагати
onaj | onaj | DEM | - | той
čije | čiji | питальний займенник «чий» | {NOM}, с. р. | чий
jaje | jaje | NN | - | яйце
jače | jak | ADJ | вищий ступінь, с. р.: «jače» — міцніше | сильний, міцний
'''),
        questions=[
            ('Що бабуся посіяла на Святу Луцію?', 'Пшеницю', ['Квіти', 'Пшеницю', 'Цибулю']),
            ('Що Даша принесла на різдвяний стіл?', 'Кутю', ['Бакалар', 'Медяники', 'Кутю']),
            ('Хто перемагає, коли цокаються яйцями?', 'Той, чиє яйце міцніше', ['Той, чиє яйце міцніше', 'Той, чиє яйце більше', 'Той, у кого більше яєць']),
        ],
        images=[
            pic('bozicna-psenica.webp', 'Božićna pšenica', 'Різдвяна пшениця, 2006 рік',
                'Фото: густа зелена пшениця в мисці, перев’язана червоно-біло-синьою стрічкою; посередині — щось високе, червоне, з ґнотом', 'Roberta F.', 'Bozicna psenica.jpg', 'CC BY-SA 3.0', exercise='wheat', year='2006'),
            pic('jaslice-greccio.webp', 'Prve jaslice u Grecciju', 'Перші ясла в Греччо, фреска в Ассізі, близько 1300 року',
                'Фреска: чоловік із німбом став на коліна й нахилився вперед, довкола стоять люди в довгому одязі', 'приписують Джотто',
                'Giotto di Bondone - Legend of St Francis - 13. Institution of the Crib at Greccio - WGA09135.jpg', exercise='crib', year='1300'),
            pic('pisanice.webp', 'Pisanice', 'Великодні писанки в цибулинні, з візерунком від листя, 2010 рік', 'Фото: п’ять коричневих яєць зі світлими візерунками листя й квітів на білій тарілці', 'Fraxinus Croat', 'Pisanice !.JPG', 'CC BY-SA 3.0', exercise='eggs', year='2010'),
            person('Sveti Franjo Asiški', 'svetac', 'святий, засновник ордену францисканців', '1181/1182–1226', '1223 року показав у Греччо перші різдвяні ясла', 'prve jaslice'),
        ],
        exercises={
            'wheat': ('d0b7320f-3461-56ff-bc48-0dffd4fc7c00', 'Що означає «advent»?', 'Що стоїть посередині різдвяної пшениці?', 'svijeća', ['medenjak', 'božićna kuglica', 'pisanica'], 'svijeća'),
            'crib': ('11064ae8-cd30-57e2-b147-db9ef9155595', 'Як хорватською «гірлянда, вогники»?', 'Що вперше зробив святий Франциск 1223 року?', 'jaslice', ['adventski vijenac', 'božićno drvce', 'lampice'], 'jaslice'),
            'eggs': ('66bf016c-1bb5-5edb-a738-63a0aa0a0e11', 'Що означає «bojiti jaja»?', 'Як називається розписане великоднє яйце?', 'pisanica', ['medenjak', 'božićna kuglica', 'svijeća'], 'pisanica'),
        },
    ),
    # ================================================================== A1, урок 99
    dict(
        code='RD-A1-060', level='A1', module=11, lesson_id='5ae02c5f-7ba1-5b59-be71-f744d6e9b169', lesson_title='Урок 99: Символи й винаходи',
        type='article', situation=None, title=('Хустка, олівець і парашут', 'Marama, olovka i padobran'),
        body_hr=(
            'Kravata, olovka i padobran: tri stvari koje poznaje cijeli svijet. A sve tri imaju hrvatsku priču.\n'
            'U 17. stoljeću u Pariz su došli hrvatski vojnici. Oko vrata nosili su lijepe marame. Francuzima su se jako svidjele, pa su i oni počeli vezati marame '
            '„na hrvatski način”. Tako je nastala riječ kravata. Hrvatska zato 18. listopada slavi Dan kravate.\n'
            'Slavoljub Penkala bio je inženjer u Zagrebu. Godine 1906. napravio je tehničku olovku, a poslije i nalivpero. Njegove su olovke kupovali ljudi u mnogim zemljama. '
            'Napravio je i prvi hrvatski avion!\n'
            'Faust Vrančić iz Šibenika živio je prije više od četiristo godina. U njegovoj je knjizi slika: čovjek skače s tornja, a iznad njega je veliko platno. '
            'To je padobran! Vrančić ga je zvao „Homo volans”, čovjek koji leti.\n'
            'Kad sljedeći put vežeš kravatu ili uzmeš olovku, sjeti se ove priče.'),
        body_ua=(
            'Краватка, олівець і парашут: три речі, які знає весь світ. І всі три мають хорватську історію.\n'
            'У 17 столітті до Парижа прийшли хорватські солдати. На шиї вони носили гарні хустки. Французам вони дуже сподобалися, тож і вони почали зав’язувати хустки '
            '«по-хорватськи». Так виникло слово «краватка». Тому 18 жовтня Хорватія святкує День краватки.\n'
            'Славолюб Пенкала був інженером у Загребі. 1906 року він створив механічний олівець, а потім і авторучку. Його олівці купували люди в багатьох країнах. '
            'Він створив і перший хорватський літак!\n'
            'Фауст Вранчич із Шибеника жив понад чотириста років тому. У його книжці є малюнок: чоловік стрибає з вежі, а над ним — велике полотно. '
            'Це парашут! Вранчич назвав його «Homo volans» — людина, що летить.\n'
            'Коли наступного разу зав’язуватимеш краватку чи візьмеш олівець, згадай цю історію.'),
        gloss=gloss('''
kravata | kravata | NF | - | краватка
olovka | olovka | NF | - | олівець; ручка
padobran | padobran | NM | - | парашут
tri | tri | NUM | - | три
stvari | stvar | NF | {NOMM} | річ
koje | koji | відносний займенник «який, що» | {ACCM}, ж. р. | який
poznaje | poznavati | VI | {P3} | знати (когось, щось)
cijeli | cijel | ADJ | {NOM}, ч. р. (означена форма) | цілий, увесь
svijet | svijet | NM | - | світ
sve | sav | PRO | {NOMM}, ж. р. «sve tri» — усі три | увесь
imaju | imati | VI | {P3M} | мати
hrvatsku | hrvatski | ADJ | {ACC1}, ж. р. | хорватський
priču | priča | NF | {ACC1} | розповідь, історія
stoljeću | stoljeće | NN | {LOC1} | століття
pariz | Pariz | PLACE | - | Париж
došli | doći | VP | {PMM} | прийти, приїхати
hrvatski | hrvatski | ADJ | {NOMM} або однина, ч. р. | хорватський
vojnici | vojnik | NM | {NOMM} | солдат
oko | oko | PGEN | - | навколо; близько
vrata | vrat | NM | {GEN1}. «oko vrata» — на шиї | шия
nosili | nositi | VI | {PMM} | носити
lijepe | lijep | ADJ | {ACCM}, ж. р. | гарний
marame | marama | NF | {ACCM} | хустка (на шию, на голову)
francuzima | Francuz | NM | давальний відмінок (кому? чому?), множина | француз
svidjele | svidjeti se | VP | {PFM} | сподобатися
oni | oni | PRON | - | вони
počeli | početi | VP | {PMM} | почати
vezati | vezati | VI | - | зав’язувати
način | način | NM | - | спосіб
tako | tako | ADV | - | так
nastala | nastati | VP | {PF} | виникнути
riječ | riječ | NF | - | слово
hrvatska | Hrvatska | PLACE | - | Хорватія
listopada | listopad | NM | {GEN1} | жовтень
slavi | slaviti | VI | {P3} | святкувати
dan | dan | NM | - | день
kravate | kravata | NF | {GEN1} | краватка
slavoljub | Slavoljub | IMC | - | Славолюб (ім’я)
penkala | Penkala | SURN | - | Пенкала (прізвище)
inženjer | inženjer | NM | - | інженер
zagrebu | Zagreb | PLACE | {LOC1} | Загреб
napravio | napraviti | VP | {PM} | зробити
tehničku | tehnička olovka | MW | {ACC1}; частина виразу «tehnička olovka» | механічний олівець
olovku | olovka | NF | {ACC1} | олівець; ручка
nalivpero | nalivpero | NN | - | авторучка (перова)
njegove | njegov | POSS | {ACCM}, ж. р. | його
olovke | olovka | NF | {ACCM} | олівець; ручка
kupovali | kupovati | VI | {PMM} | купувати
mnogim | mnogi | займенник «багато (хто)», множина | {LOCM} | багато (хто)
zemljama | zemlja | NF | {LOCM} | країна; земля
prvi | prvi | ORD | - | перший
avion | avion | NM | - | літак
faust | Faust | IMC | - | Фауст (ім’я)
vrančić | Vrančić | SURN | - | Вранчич (прізвище)
šibenika | Šibenik | PLACE | {GEN1} | Шибеник (місто)
živio | živjeti | VI | {PM} | жити
prije | prije | PGEN | «prije više od četiristo godina» — понад чотириста років тому | до; тому
četiristo | četiristo | NUM | - | чотириста
godina | godina | NF | {GENM} | рік
njegovoj | njegov | POSS | {LOC1}, ж. р. | його
knjizi | knjiga | NF | {LOC1} | книжка
slika | slika | NF | - | картина, малюнок
čovjek | čovjek | NM | - | людина; чоловік
skače | skakati | VI | {P3} | стрибати
tornja | toranj | NM | {GEN1} | вежа
iznad | iznad | PGEN | - | над
veliko | velik | ADJ | {NOM}, с. р. | великий
platno | platno | NN | - | полотно
zvao | zvati | VI | {PM} | називати; кликати
homo | Homo volans | латинський вираз | частина виразу «Homo volans» | людина, що летить
volans | Homo volans | латинський вираз | частина виразу «Homo volans» | людина, що летить
leti | letjeti | VI | {P3} | летіти, літати
sljedeći | sljedeći | ADJ | «sljedeći put» — наступного разу | наступний
put | put | NM | - | раз; дорога
vežeš | vezati | VI | теперішній час: ти | зав’язувати
kravatu | kravata | NF | {ACC1} | краватка
uzmeš | uzeti | VP | теперішній час: ти | взяти
sjeti | sjetiti se | VP | наказовий спосіб: ти (зроби!) | згадати
ove | ovaj | DEM | {GEN1}, ж. р. | цей
priče | priča | NF | {GEN1} («sjetiti se čega?») | розповідь, історія
'''),
        questions=[
            ('Де французи побачили хорватські хустки?', 'На шиї в солдатів', ['На картині', 'На шиї в солдатів', 'У крамниці']),
            ('Що Пенкала створив 1906 року?', 'Механічний олівець', ['Парашут', 'Краватку', 'Механічний олівець']),
            ('Що намальовано в книжці Вранчича?', 'Чоловік із парашутом', ['Чоловік із парашутом', 'Літак', 'Солдат із хусткою']),
        ],
        images=[
            pic('gundulic-marama.webp', 'Ivan Gundulić', 'Поет Іван Гундулич із хусткою на шиї, портрет 1622–1630 років',
                'Портрет: чоловік із довгим темним волоссям, на шиї — біла хустка, поруч книжки', 'невідомий художник', 'De Gondola.jpg', exercise='scarf', year='1622'),
            pic('penkala.webp', 'Slavoljub Penkala', 'Славолюб Пенкала, 1920 рік', 'Чорно-біле фото: чоловік із вусами, у костюмі й краватці', 'невідомий фотограф',
                'Slavoljub Penkala crop.jpg', exercise='pencil', year='1920'),
            pic('homo-volans.webp', 'Homo volans', '«Людина, що летить», гравюра з книжки Фауста Вранчича, близько 1615 року',
                'Гравюра: чоловік спускається з вежі, прив’язаний мотузками до квадратного полотна', 'Faust Vrančić', 'Homo Volans.jpg', exercise='parachute', year='1615'),
            person('Slavoljub Penkala', 'inženjer i izumitelj', 'інженер і винахідник', '1871–1922', 'Механічний олівець, авторучка, перший хорватський літак', 'tehnička olovka, nalivpero'),
            person('Faust Vrančić', 'izumitelj i pisac', 'винахідник і письменник', '1551–1617', 'Книжка «Нові машини» і словник п’яти мов', '„Machinae novae”'),
            person('Ivan Gundulić', 'pjesnik', 'поет із Дубровника', '1589–1638', 'На портреті — з хусткою, схожою на краватку', '„Osman”'),
        ],
        exercises={
            'scarf': ('147dcc2d-e528-535d-9866-4230cb8ae23b', 'Що означає «crveno-bijeli»?', 'На шиї в поета хустка. На що вона схожа?', 'kravata', ['padobran', 'šahovnica', 'nalivpero'], 'kravata'),
            'pencil': ('0a48776b-42ce-59a5-804b-9125c2a686cb', 'Що означає «tehnička olovka»?', 'Що цей чоловік створив 1906 року?', 'tehnička olovka', ['padobran', 'kravata', 'grb'], 'tehnička olovka'),
            'parachute': ('d851cf20-ce9a-5c50-85d3-48191045449c', 'Як хорватською «відкриття»?', 'З чим чоловік стрибає з вежі?', 'padobran', ['marama', 'kravata', 'dalmatinac'], 'padobran'),
        },
    ),
    # ================================================================== A2, урок 66
    dict(
        code='RD-A2-063', level='A2', module=11, lesson_id='df44c302-d9be-51e9-9c3f-a5faf4ca04a6', lesson_title='Урок 66: Істрія',
        type='story', situation=None, title=('Велетень із Мотовуна', 'Div iz Motovuna'),
        body_hr=(
            'Motovun je stari gradić na brdu u Istri. Ispod njega su dolina rijeke Mirne i velika šuma. Ljudi kažu da su tamo nekad živjeli divovi.\n'
            'Najpoznatiji je Veli Jože. Bio je visok kao zvonik i vrlo jak, ali dobar. Nosio je kamenje i drva i radio za ljude iz Motovuna. '
            'Oni mu nisu plaćali, nego su mu se smijali. Jednog dana Jože se naljutio, uhvatio je zvonik i zatresao ga. Cijeli se grad uplašio. '
            'Tada su ljudi shvatili koliko je jak onaj tko dugo šuti.\n'
            'Priču je 1908. godine napisao Vladimir Nazor. Bio je učitelj u Istri i vidio je kako teško žive seljaci. Zato Jože nije samo lik iz bajke: on želi slobodu za svoj narod.\n'
            'Istra je puna priča. U Puli stoji rimski amfiteatar, star gotovo dvije tisuće godina. Nedaleko od Motovuna je Hum, koji zovu najmanjim gradom na svijetu: '
            'ima nekoliko kamenih kuća i samo tridesetak stanovnika. A navečer, uz vino i tartufe, netko će vam sigurno ispričati priču o divu.'),
        body_ua=(
            'Мотовун — старе містечко на пагорбі в Істрії. Під ним долина річки Мирни й великий ліс. Люди кажуть, що колись там жили велетні.\n'
            'Найвідоміший — Велі Йоже. Він був високий, як дзвіниця, і дуже сильний, але добрий. Він носив каміння й дрова і працював на людей із Мотовуна. '
            'Вони йому не платили, а сміялися з нього. Одного дня Йоже розсердився, схопив дзвіницю й затряс її. Усе місто злякалося. '
            'Тоді люди зрозуміли, який сильний той, хто довго мовчить.\n'
            'Цю повість 1908 року написав Владимир Назор. Він був учителем в Істрії й бачив, як важко живуть селяни. Тому Йоже — не просто герой казки: він хоче свободи для свого народу.\n'
            'Істрія повна історій. У Пулі стоїть римський амфітеатр, якому майже дві тисячі років. Недалеко від Мотовуна — Хум, який називають найменшим містом у світі: '
            'там кілька кам’яних будинків і лише близько тридцяти мешканців. А ввечері, за вином і трюфелями, хтось неодмінно розповість вам історію про велетня.'),
        gloss=gloss('''
motovun | Motovun | PLACE | - | Мотовун (містечко в Істрії)
stari | star | ADJ | {NOM}, ч. р. (означена форма) | старий
gradić | gradić | NM | - | містечко
brdu | brdo | NN | {LOC1} | пагорб, гора
istri | Istra | PLACE | {LOC1} | Істрія
ispod | ispod | PGEN | - | під
dolina | dolina | NF | - | долина
rijeke | rijeka | NF | {GEN1} | річка
mirne | Mirna | PLACE | {GEN1} | Мирна (річка)
velika | velik | ADJ | {NOM}, ж. р. | великий
šuma | šuma | NF | - | ліс
kažu | kazati | VB | {P3M} | казати; сказати
tamo | tamo | ADV | - | там
živjeli | živjeti | VI | {PMM} | жити
divovi | div | NM | {NOMM} | велетень
najpoznatiji | poznat | ADJ | найвищий ступінь: «najpoznatiji» — найвідоміший | відомий
veli | Veli Jože | ім’я героя | частина імені «Veli Jože» («veli» — великий) | Велі Йоже (велетень із повісті)
jože | Veli Jože | ім’я героя | частина імені «Veli Jože» | Велі Йоже (велетень із повісті)
visok | visok | ADJ | - | високий
kao | kao | сполучник «як» | - | як
zvonik | zvonik | NM | - | дзвіниця
vrlo | vrlo | ADV | - | дуже
dobar | dobar | ADJ | - | добрий
nosio | nositi | VI | {PM} | носити
kamenje | kamenje | іменник, с. р., збірний | - | каміння
drva | drva | іменник, лише множина | - | дрова
radio | raditi | VI | {PM} | працювати; робити
ljude | ljudi | NMP | {ACCM} | люди
motovuna | Motovun | PLACE | {GEN1} | Мотовун (містечко в Істрії)
oni | oni | PRON | - | вони
plaćali | plaćati | VI | {PMM} | платити
nego | nego | CONJ | - | а (після заперечення)
smijali | smijati se | VI | {PMM}. «smijati se komu» — сміятися з когось | сміятися
jednog | jedan | NUM | {GEN1}, ч. р. «jednog dana» — одного дня | один
dana | dan | NM | {GEN1}. «jednog dana» — одного дня | день
naljutio | naljutiti se | VP | {PM} | розсердитися
uhvatio | uhvatiti | VP | {PM} | схопити; зловити
zatresao | zatresti | VP | {PM} | затрясти
cijeli | cijel | ADJ | {NOM}, ч. р. (означена форма) | цілий, увесь
uplašio | uplašiti se | VP | {PM} | злякатися
shvatili | shvatiti | VP | {PMM} | зрозуміти, збагнути
koliko | koliko | ADV | - | скільки; наскільки
jak | jak | ADJ | - | сильний
onaj | onaj | DEM | - | той
tko | tko | PRO | - | хто
dugo | dugo | ADV | - | довго
šuti | šutjeti | VI | {P3} | мовчати
priču | priča | NF | {ACC1} | розповідь, історія
napisao | napisati | VP | {PM} | написати
vladimir | Vladimir | IMC | - | Владимир (ім’я)
nazor | Nazor | SURN | - | Назор (прізвище)
učitelj | učitelj | NM | - | учитель
vidio | vidjeti | VB | {PM} | бачити; побачити
teško | teško | ADV | - | важко
žive | živjeti | VI | {P3M} | жити
seljaci | seljak | NM | {NOMM} | селянин
lik | lik | NM | - | герой, персонаж
bajke | bajka | NF | {GEN1} | казка
želi | željeti | VI | {P3} | хотіти, бажати
slobodu | sloboda | NF | {ACC1} | свобода
svoj | svoj | присвійний займенник «свій» | - | свій
narod | narod | NM | - | народ
istra | Istra | PLACE | - | Істрія
puna | pun | ADJ | {NOM}, ж. р. | повний
priča | priča | NF | {GENM} («puna čega?») | розповідь, історія
puli | Pula | PLACE | {LOC1} | Пула (місто)
stoji | stajati | VI | {P3} | стояти
rimski | rimski | ADJ | - | римський
amfiteatar | amfiteatar | NM | - | амфітеатр
star | star | ADJ | - | старий
dvije | dva | NUM | ж. р. | два
tisuće | tisuća | NF | «dvije tisuće» — дві тисячі | тисяча
godina | godina | NF | {GENM} | рік
nedaleko | nedaleko | ADV | «nedaleko od» — недалеко від | недалеко
hum | Hum | PLACE | - | Хум (містечко в Істрії)
zovu | zvati | VI | {P3M} | називати; кликати
najmanjim | malen | ADJ | найвищий ступінь, {INS1}: «najmanjim» — найменшим | маленький
gradom | grad | NM | {INS1} | місто
svijetu | svijet | NM | {LOC1} | світ
ima | imati | VI | {P3} | мати
nekoliko | nekoliko | прислівник «кілька» + родовий | - | кілька
kamenih | kameni | ADJ | {GENM} | кам’яний
kuća | kuća | NF | {GENM} | будинок
tridesetak | tridesetak | NUM | - | близько тридцяти
stanovnika | stanovnik | NM | {GENM} | мешканець
navečer | navečer | ADV | - | увечері
uz | uz | PACC | - | разом із; біля
vino | vino | NN | - | вино
tartufe | tartuf | NM | {ACCM} | трюфель
netko | netko | PRO | - | хтось
će | htjeti | VI | допоміжне в майбутньому часі: він / вона | хотіти; буде (майбутній час)
vam | vi | PRON | {DAT1}, множина (коротка форма) | ви
sigurno | sigurno | ADV | - | напевно; безпечно
ispričati | ispričati | VP | - | розповісти
o | o | PLOC | - | про
divu | div | NM | {LOC1} | велетень
'''),
        questions=[
            ('Чому Йоже розсердився?', 'Люди не платили й сміялися з нього', ['Люди не платили й сміялися з нього', 'Він хотів жити в місті', 'Він загубив каміння']),
            ('Чого хоче Йоже в повісті Назора?', 'Свободи для свого народу', ['Стати королем', 'Свободи для свого народу', 'Поїхати до моря']),
            ('Чим відомий Хум?', 'Його називають найменшим містом у світі', ['Там найстаріший амфітеатр', 'Там жив Назор', 'Його називають найменшим містом у світі']),
        ],
        images=[
            pic('motovun.webp', 'Motovun', 'Мотовун із висоти, 2021 рік', 'Фото згори: червоні дахи, дзвіниця й мури, довкола — зелені схили й долини', 'Ekaterina Polischuk',
                'Aerial view to Motovun.jpg', 'CC BY-SA 4.0', exercise='motovun', year='2021'),
            pic('pula-arena.webp', 'Arena u Puli', 'Арена — римський амфітеатр у Пулі, 2017 рік', 'Фото: величезна кругла кам’яна споруда з рядами арок увечері', 'Diego Delso',
                'Anfiteatro de Pula, Croacia, 2017-04-17, DD 13-18 HDR PAN.jpg', 'CC BY-SA 4.0', exercise='arena', year='2017'),
            pic('hum.webp', 'Hum', 'Хум, 2021 рік', 'Фото: вузький прохід між старими сірими стінами із зеленими віконницями', 'Sheeba Samuel', 'Hum Croatia.jpg', 'CC BY-SA 4.0', exercise='hum', year='2021'),
            person('Vladimir Nazor', 'književnik', 'письменник', '1876–1949', '«Велі Йоже» — повість про велетня, 1908 рік', '„Veli Jože”'),
        ],
        exercises={
            'motovun': ('e606178a-cfc3-511d-ab5c-c66e84ebd8dd', 'Що означає «vinska cesta»?', 'Яке місце на фото?', 'brdski gradić', ['amfiteatar', 'maslinik', 'agroturizam'], 'brdski gradić'),
            'arena': ('21d46b81-6017-5b89-9f7a-dffa891d8c18', 'Що означає «amfiteatar»?', 'Що збудували римляни в Пулі?', 'amfiteatar', ['maslinik', 'brdski gradić', 'vinska cesta'], 'amfiteatar'),
            'hum': ('619bb5ef-5f55-58a8-8893-d59735a8561b', 'Що означає «fuži»?', 'Який будинок типовий для Хума?', 'kamena kuća', ['amfiteatar', 'vinski podrum', 'dvorac'], 'kamena kuća'),
        },
    ),
    # ================================================================== A2, урок 67
    dict(
        code='RD-A2-064', level='A2', module=11, lesson_id='4bd3a563-65f6-596c-8f20-aabce6c7811f', lesson_title='Урок 67: Славонія',
        type='article', situation=None, title=('Вуковар: місто, яке пам’ятає', 'Vukovar: grad koji pamti'),
        body_hr=(
            'Na istoku Hrvatske, uz Dunav, leži Vukovar. Blizu grada su 1938. godine našli malu glinenu pticu, staru gotovo pet tisuća godina. Zovu je vučedolska golubica.\n'
            'Godine 1991. Hrvatska je proglasila neovisnost. Srbija i Jugoslavenska narodna armija napale su je, a najteže je bilo u Vukovaru. '
            'Tenkovi i avioni rušili su grad 87 dana. Branitelja je bilo malo, ali nisu htjeli otići. Ljudi su živjeli u podrumima, bez vode i struje, a liječnici su i tamo operirali ranjene. '
            'Novinar Siniša Glavašević na radiju je pričao o svom gradu i o hrabrim ljudima.\n'
            'Grad je pao 18. studenoga. Iz bolnice su odveli ranjene, medicinske sestre i druge. Srpske snage ubile su na Ovčari dvjesto ljudi, a jedan od njih bio je Siniša. '
            'Vukovar se 1998. godine mirno vratio Hrvatskoj.\n'
            'Vodotoranj je pogođen više od šesto puta, ali nije pao. Danas je simbol grada. Svake godine 18. studenoga tisuće ljudi u tišini hodaju ulicama i nose svijeće.\n'
            'Slavonija pamti, ali i živi: žitna polja su zlatna, tamburaši sviraju, a u Đakovu trče bijeli lipicanci.'),
        body_ua=(
            'На сході Хорватії, біля Дунаю, лежить Вуковар. 1938 року поблизу міста знайшли маленьку глиняну пташку, якій майже п’ять тисяч років. Її називають вучедольською голубкою.\n'
            '1991 року Хорватія проголосила незалежність. Сербія та Югославська народна армія напали на неї, а найважче було у Вуковарі. '
            'Танки й літаки руйнували місто 87 днів. Захисників було мало, але вони не хотіли йти. Люди жили в підвалах, без води й світла, і лікарі там теж оперували поранених. '
            'Журналіст Синиша Главашевич розповідав по радіо про своє місто і про сміливих людей.\n'
            'Місто впало 18 листопада. З лікарні вивели поранених, медсестер та інших. Сербські сили вбили на Овчарі двісті людей, і одним із них був Синиша. '
            '1998 року Вуковар мирно повернувся до Хорватії.\n'
            'У водонапірну вежу влучили понад шістсот разів, але вона не впала. Сьогодні це символ міста. Щороку 18 листопада тисячі людей мовчки йдуть вулицями й несуть свічки.\n'
            'Славонія пам’ятає, але й живе: хлібні поля золоті, грають тамбураші, а в Джякові бігають білі ліпіцанери.'),
        gloss=gloss('''
istoku | istok | NM | {LOC1} | схід
hrvatske | Hrvatska | PLACE | {GEN1} | Хорватія
uz | uz | PACC | - | біля; уздовж
dunav | Dunav | PLACE | - | Дунай
leži | ležati | VI | {P3} | лежати
vukovar | Vukovar | PLACE | - | Вуковар (місто)
blizu | blizu | PGEN | - | близько, біля
našli | naći | VP | {PMM} | знайти
malu | mali | ADJ | {ACC1}, ж. р. | малий
glinenu | glinen | ADJ | {ACC1}, ж. р. | глиняний
pticu | ptica | NF | {ACC1} | птах
staru | star | ADJ | {ACC1}, ж. р. | старий
pet | pet | NUM | - | п’ять
tisuća | tisuća | NF | {GENM} | тисяча
godina | godina | NF | {GENM} | рік
zovu | zvati | VI | {P3M} | називати; кликати
je | biti | BE | теперішній час: він / вона / воно; допоміжне в минулому часі. А в «zovu je», «napale su je» je — це «її» (від ona) | бути; є
vučedolska | vučedolski | ADJ | {NOM}, ж. р. | вучедольський (з Вучедола)
golubica | golubica | NF | - | голубка
hrvatska | Hrvatska | PLACE | - | Хорватія
proglasila | proglasiti | VP | {PF} | проголосити
neovisnost | neovisnost | NF | - | незалежність
srbija | Srbija | PLACE | - | Сербія
jugoslavenska | Jugoslavenska narodna armija | назва організації | частина назви «Jugoslavenska narodna armija» (JNA) | Югославська народна армія
narodna | Jugoslavenska narodna armija | назва організації | частина назви «Jugoslavenska narodna armija» (JNA) | Югославська народна армія
armija | Jugoslavenska narodna armija | назва організації | частина назви «Jugoslavenska narodna armija» (JNA) | Югославська народна армія
napale | napasti | VP | {PFM} | напасти
najteže | teško | ADV | найвищий ступінь: «najteže» — найважче | важко
vukovaru | Vukovar | PLACE | {LOC1} | Вуковар (місто)
tenkovi | tenk | NM | {NOMM} | танк
avioni | avion | NM | {NOMM} | літак
rušili | rušiti | VI | {PMM} | руйнувати
dana | dan | NM | {GENM} | день
branitelja | branitelj | NM | {GENM} | захисник
malo | malo | ADV | - | мало; трохи
htjeli | htjeti | VI | {PMM} | хотіти
otići | otići | VP | - | піти, поїхати
bez | bez | PGEN | - | без
vode | voda | NF | {GEN1} | вода
struje | struja | NF | {GEN1} | струм, електрика
novinar | novinar | NM | - | журналіст
siniša | Siniša | IMC | - | Синиша (ім’я)
glavašević | Glavašević | SURN | - | Главашевич (прізвище)
radiju | radio | NM | {LOC1}. «na radiju» — на радіо | радіо
pričao | pričati | VI | {PM} | розповідати
o | o | PLOC | - | про
svom | svoj | присвійний займенник «свій» | {LOC1}, ч. р. | свій
hrabrim | hrabar | ADJ | {LOCM} | сміливий
ljudima | ljudi | NMP | {LOCM} | люди
medicinske | medicinska sestra | MW | {ACCM}; частина виразу «medicinska sestra» | медсестра
sestre | medicinska sestra | MW | {ACCM}; частина виразу «medicinska sestra» | медсестра
jedan | jedan | NUM | - | один
živjeli | živjeti | VI | {PMM} | жити
podrumima | podrum | NM | {LOCM} | підвал; льох
liječnici | liječnik | NM | {NOMM} | лікар
tamo | tamo | ADV | - | там
operirali | operirati | VB | {PMM} | оперувати
ranjene | ranjen | ADJ | {ACCM} | поранений
pao | pasti | VP | {PM} | впасти
studenoga | studeni | NM | {GEN1} | листопад
bolnice | bolnica | NF | {GEN1} | лікарня
odveli | odvesti | VP | {PMM} | вивести, відвезти
druge | drugi | ADJ | {ACCM} | інший; другий
ovčari | Ovčara | PLACE | {LOC1} | Овчара (місце біля Вуковара)
srpske | srpski | ADJ | {NOMM}, ж. р. | сербський
snage | snaga | NF | {NOMM}. «snage» — військові сили | сила
ubile | ubiti | VP | {PFM} | убити
dvjesto | dvjesto | NUM | - | двісті
njih | oni | PRON | {GENM} | вони
mirno | mirno | ADV | - | мирно; спокійно
vratio | vratiti se | VP | {PM} | повернутися
hrvatskoj | Hrvatska | PLACE | {DAT1} | Хорватія
vodotoranj | vodotoranj | NM | - | водонапірна вежа
pogođen | pogođen | дієприкметник від pogoditi | - | той, у який влучили
šesto | šesto | NUM | - | шістсот
puta | put | NM | {GENM} | раз; дорога
simbol | simbol | NM | - | символ
svake | svaki | займенник «кожен» | {GEN1}, ж. р. «svake godine» — щороку | кожен
tisuće | tisuća | NF | {NOMM} | тисяча
tišini | tišina | NF | {LOC1}. «u tišini» — мовчки | тиша
hodaju | hodati | VI | {P3M} | ходити, іти
ulicama | ulica | NF | {INSM} | вулиця
nose | nositi | VI | {P3M} | нести; носити
svijeće | svijeća | NF | {ACCM} | свічка
slavonija | Slavonija | PLACE | - | Славонія
pamti | pamtiti | VI | {P3} | пам’ятати
živi | živjeti | VI | {P3} | жити
žitna | žitna polja | MW | частина виразу «žitna polja» | хлібні поля
polja | žitna polja | MW | частина виразу «žitna polja» | хлібні поля
zlatna | zlatan | ADJ | {NOMM}, с. р. | золотий
tamburaši | tamburaši | іменник, ч. р., множина | - | тамбураші (музиканти)
sviraju | svirati | VI | {P3M} | грати (на інструменті)
đakovu | Đakovo | PLACE | {LOC1} | Джяково (місто)
trče | trčati | VI | {P3M} | бігати
bijeli | bijel | ADJ | {NOMM} | білий
lipicanci | lipicanac | NM | {NOMM} | ліпіцанер (порода коней)
'''),
        questions=[
            ('Що сталося 1991 року, коли Хорватія проголосила незалежність?', 'На неї напали Сербія та Югославська народна армія',
             ['На неї напали Сербія та Югославська народна армія', 'У Вуковарі збудували водонапірну вежу', 'Знайшли вучедольську голубку']),
            ('Скільки днів тривала облога Вуковара?', '87', ['18', '87', '600']),
            ('Чому водонапірна вежа стала символом міста?', 'У неї влучали сотні разів, але вона не впала', ['Вона найвища в Хорватії', 'Там знайшли голубку', 'У неї влучали сотні разів, але вона не впала']),
        ],
        images=[
            pic('vucedolska-golubica.webp', 'Vučedolska golubica', 'Вучедольська голубка — глиняна посудина, 2800–2500 роки до н. е.',
                'Фото: темна глиняна посудина у формі пташки з білим візерунком із ліній', 'Zeljko', 'Golubica.jpg', 'CC BY-SA 4.0', exercise='dove', year='2008'),
            pic('vukovar-vodotoranj.webp', 'Vukovarski vodotoranj', 'Водонапірна вежа у Вуковарі до відновлення, 2012 рік',
                'Фото: висока вежа з бетону й цегли, у стінах — великі діри від снарядів, угорі — хорватський прапор', 'Pudelek (Marcin Szala)', 'Vukovar water tower (by Pudelek).JPG', 'CC BY-SA 3.0', exercise='tower', year='2012'),
            pic('lipicanac.webp', 'Lipicanac', 'Ліпіцанер, картина 18 століття. У Джякові коней розводять з 1506 року, а 1972-го подивитися на них приїхала королева Єлизавета II',
                'Картина: білий кінь у вуздечці стоїть у залі з кам’яною підлогою', 'Philipp Ferdinand de Hamilton', 'Ein Lipizzanerhengst - Hamilton.png', exercise='horse'),
            person('Siniša Glavašević', 'novinar', 'журналіст Радіо Вуковар', '1960–1991', 'Розповідав про місто до останнього дня облоги; убитий на Овчарі'),
            person('Vesna Bosanac', 'liječnica', 'лікарка', '1949–2022', 'Керувала лікарнею Вуковара під час облоги'),
        ],
        exercises={
            'dove': ('d4000a6f-d93a-5339-9bd1-28f1d52cfe0f', 'Як хорватською «бабусин»?', 'Цю посудину знайшли біля Вуковара. Над якою річкою стоїть місто?', 'Dunav', ['Sava', 'Mirna', 'Neretva'], 'Dunav'),
            'tower': ('e405b29e-120b-5c90-a24a-bf269add262c', 'Що означає «ravničarski»?', 'Який це vodotoranj (водонапірна вежа)?', 'vukovarski', ['osječki', 'zagrebački', 'zadarski'], 'vukovarski'),
            'horse': ('bf24f052-288a-5ebc-a9a7-52c949dd50f4', 'Що означає «salaš»?', 'Хто на картині?', 'lipicanac', ['smeđi medvjed', 'tamburaši', 'suncokret'], 'lipicanac'),
        },
    ),
    # ================================================================== A2, урок 68
    dict(
        code='RD-A2-065', level='A2', module=11, lesson_id='ab060253-8099-5e7d-bfaa-1b1a7655c229', lesson_title='Урок 68: Ліка й Горський Котар',
        type='story', situation=None, title=('Хлопчик зі Смиляна', 'Dječak iz Smiljana'),
        body_hr=(
            'Nikola Tesla rođen je 1856. godine u Smiljanu, malom selu u Lici. Zime su tamo oštre, a oko sela su planine, šume i krš.\n'
            'Nikola je imao najboljeg prijatelja: mačka po imenu Mačak. Jedne hladne večeri gladio ga je po leđima i vidio male iskre. „Što je to?” pitao je. '
            '„To je elektricitet”, odgovorio je otac, „isto što i munja u oluji.” Dječak je počeo razmišljati: je li priroda onda jedna velika mačka? I tko je gladi?\n'
            'U školi u Karlovcu računao je tako brzo da su učitelji mislili da vara. Poslije je otišao u Ameriku i postao jedan od najpoznatijih izumitelja na svijetu. '
            'Izmjenična struja, koju danas imamo u svakoj kući, velikim je dijelom njegovo djelo.\n'
            'Lika je i danas rijetko naseljena, a priroda je netaknuta. Na Plitvičkim jezerima voda pada preko stijena, a u Kuterevu ljudi brinu o medvjedićima koji su ostali bez majke. '
            'U Smiljanu možete posjetiti muzej i obnovljenu kuću dječaka koji je volio svog mačka.'),
        body_ua=(
            'Нікола Тесла народився 1856 року в Смиляні, маленькому селі в Ліці. Зими там суворі, а довкола села — гори, ліси й карст.\n'
            'Нікола мав найкращого друга — кота на ім’я Мачак. Одного холодного вечора він гладив його по спині й побачив маленькі іскри. «Що це?» — спитав він. '
            '«Це електрика, — відповів батько, — те саме, що й блискавка в бурю». Хлопчик почав думати: то природа — це одна велика кішка? І хто її гладить?\n'
            'У школі в Карловаці він рахував так швидко, що вчителі думали, ніби він шахраює. Потім він поїхав до Америки й став одним із найвідоміших винахідників у світі. '
            'Змінний струм, який сьогодні є в кожному домі, — великою мірою його заслуга.\n'
            'Ліка й сьогодні малонаселена, а природа незаймана. На Плитвицьких озерах вода спадає через скелі, а в Кутереві люди дбають про ведмежат, які лишилися без матері. '
            'У Смиляні можна відвідати музей і відновлений будинок хлопчика, який любив свого кота.'),
        gloss=gloss('''
nikola | Nikola | IMC | - | Нікола (ім’я)
tesla | Tesla | SURN | - | Тесла (прізвище)
rođen | rođen | ADJ | «rođen je» — він народився | народжений
smiljanu | Smiljan | PLACE | {LOC1} | Смилян (село в Ліці)
malom | mali | ADJ | {LOC1}, с. р. | малий
selu | selo | NN | {LOC1} | село
lici | Lika | PLACE | {LOC1} | Ліка
zime | zima | NF | {NOMM} | зима
tamo | tamo | ADV | - | там
oštre | oštar | ADJ | {NOMM}, ж. р. | суворий; гострий
oko | oko | PGEN | - | навколо; близько
sela | selo | NN | {GEN1} | село
planine | planina | NF | {NOMM} | гора
šume | šuma | NF | {NOMM} | ліс
krš | krš | NM | - | карст
imao | imati | VI | {PM} | мати
najboljeg | dobar | ADJ | найвищий ступінь, {ACC1}: «najboljeg» — найкращого | добрий; гарний
prijatelja | prijatelj | NM | {ACC1} | друг
mačka | mačak | NM | {ACC1}. А «velika mačka» — кішка (ж. р.) | кіт
po | po | PLOC | - | по
imenu | ime | NN | {LOC1}. «po imenu» — на ім’я | ім’я
mačak | Mačak | ім’я кота (mačak — кіт) | - | Мачак (ім’я кота)
jedne | jedan | NUM | {GEN1}, ж. р. «jedne večeri» — одного вечора | один
hladne | hladan | ADJ | {GEN1}, ж. р. | холодний
večeri | večer | NF | {GEN1} | вечір
gladio | gladiti | VI | {PM} | гладити
leđima | leđa | іменник, с. р., лише множина | {LOCM} | спина
vidio | vidjeti | VB | {PM} | бачити; побачити
male | mali | ADJ | {ACCM}, ж. р. | малий
iskre | iskra | NF | {ACCM} | іскра
pitao | pitati | VI | {PM} | питати
elektricitet | elektricitet | NM | - | електрика
odgovorio | odgovoriti | VP | {PM} | відповісти
otac | otac | NM | - | батько
isto | isto | ADV | «isto što i» — те саме, що й | так само; те саме
munja | munja | NF | - | блискавка
oluji | oluja | NF | {LOC1} | буря
dječak | dječak | NM | - | хлопчик
počeo | početi | VP | {PM} | почати
razmišljati | razmišljati | VI | - | думати, міркувати
li | li | PART | - | чи (частка питання)
priroda | priroda | NF | - | природа
jedna | jedan | NUM | ж. р. | один
velika | velik | ADJ | {NOM}, ж. р. | великий
tko | tko | PRO | - | хто
je | biti | BE | теперішній час: він / вона / воно; допоміжне в минулому часі. А в «tko je gladi» je — це «її» (від ona) | бути; є
gladi | gladiti | VI | {P3} | гладити
školi | škola | NF | {LOC1} | школа
karlovcu | Karlovac | PLACE | {LOC1} | Карловац (місто)
računao | računati | VI | {PM} | рахувати
tako | tako | ADV | - | так
brzo | brzo | ADV | - | швидко
učitelji | učitelj | NM | {NOMM} | учитель
mislili | misliti | VI | {PMM} | думати
vara | varati | VI | {P3} | обманювати, шахраювати
otišao | otići | VP | {PM} | піти, поїхати
ameriku | Amerika | PLACE | {ACC1} | Америка
postao | postati | VP | {PM} | стати (кимось)
jedan | jedan | NUM | - | один
najpoznatijih | poznat | ADJ | найвищий ступінь, {GENM}: «najpoznatijih» — найвідоміших | відомий
izumitelja | izumitelj | NM | {GENM} | винахідник
svijetu | svijet | NM | {LOC1} | світ
izmjenična | izmjenična struja | MW | частина виразу «izmjenična struja» | змінний струм
struja | izmjenična struja | MW | частина виразу «izmjenična struja»; «struja» — струм, електрика | змінний струм
koju | koji | відносний займенник «який, що» | {ACC1}, ж. р. | який
imamo | imati | VI | теперішній час: ми | мати
svakoj | svaki | займенник «кожен» | {LOC1}, ж. р. | кожен
kući | kuća | NF | {LOC1} | будинок; дім
velikim | velik | ADJ | «velikim dijelom» — великою мірою | великий
dijelom | dio | NM | {INS1}. «velikim dijelom» — великою мірою | частина
njegovo | njegov | POSS | {NOM}, с. р. | його
djelo | djelo | NN | - | твір; справа, заслуга
lika | Lika | PLACE | - | Ліка
rijetko | rijetko naseljen | MW | частина виразу «rijetko naseljen» | малонаселений
naseljena | rijetko naseljen | MW | {NOM}, ж. р.; частина виразу «rijetko naseljen» | малонаселений
netaknuta | netaknut | ADJ | {NOM}, ж. р. | незайманий
plitvičkim | plitvički | ADJ | {LOCM}. «Plitvička jezera» — Плитвицькі озера | плитвицький
jezerima | jezero | NN | {LOCM} | озеро
voda | voda | NF | - | вода
pada | padati | VI | {P3} | падати
preko | preko | PGEN | - | через; понад
stijena | stijena | NF | {GENM} | скеля
kuterevu | Kuterevo | PLACE | {LOC1} | Кутерево (село в Ліці)
brinu | brinuti se | VI | {P3M} | дбати, турбуватися
o | o | PLOC | - | про
medvjedićima | medvjedić | NM | {LOCM} | ведмежа
ostali | ostati | VP | {PMM} | лишитися
bez | bez | PGEN | - | без
majke | majka | NF | {GEN1} | мати
možete | moći | VI | теперішній час: ви | могти
posjetiti | posjetiti | VP | - | відвідати
muzej | muzej | NM | - | музей
obnovljenu | obnovljen | ADJ | {ACC1}, ж. р. | відновлений
kuću | kuća | NF | {ACC1} | будинок; дім
dječaka | dječak | NM | {GEN1} | хлопчик
volio | voljeti | VI | {PM} | любити
svog | svoj | присвійний займенник «свій» | {ACC1}, ч. р. | свій
'''),
        questions=[
            ('Що побачив Нікола, коли гладив кота?', 'Іскри', ['Блискавку', 'Іскри', 'Сніг']),
            ('Чому вчителі думали, що він шахраює?', 'Він дуже швидко рахував', ['Він не ходив до школи', 'Він мовчав', 'Він дуже швидко рахував']),
            ('Про кого дбають у Кутереві?', 'Про ведмежат без матері', ['Про ведмежат без матері', 'Про коней', 'Про котів']),
        ],
        images=[
            pic('tesla-1890.webp', 'Nikola Tesla', 'Нікола Тесла, близько 1890 року', 'Чорно-біле фото: молодий чоловік із темним волоссям і вусами, у костюмі', 'Napoleon Sarony',
                'Nikola Tesla (1890).jpg', exercise='tesla', year='1890'),
            pic('plitvice.webp', 'Plitvička jezera', 'Плитвицькі озера, 2023 рік', 'Фото: високі водоспади падають зі скель, навколо — дерева', 'OrionCro',
                'Waterfalls at Plitvice Lakes.jpg', 'CC BY-SA 4.0', exercise='nature', year='2023'),
            pic('medvjed-kuterevo.webp', 'Smeđi medvjed u Kuterevu', 'Бурий ведмідь у притулку в Кутереві, 2022 рік', 'Фото: великий звір із густою коричневою шерстю стоїть на сонці біля лісу', 'Anil Öztas',
                'Ursus arctos, Kuterevo (HR) -- 2022 -- 0166.jpg', 'CC BY-SA 4.0', exercise='bear', year='2022'),
            person('Nikola Tesla', 'izumitelj', 'винахідник', '1856–1943', 'Двигун і системи на змінному струмі', 'izmjenična struja'),
        ],
        exercises={
            'tesla': ('f929d9a8-3357-5b74-99de-4edfcf3b9e0d', 'Що означає «lički»?', 'Нікола Тесла народився в Ліці. Який він був хлопчик?', 'lički', ['goranski', 'istarski', 'slavonski'], 'lički'),
            'nature': ('86933219-7135-53e1-bed5-c9b965246f47', 'Як хорватською «снігові замети»?', 'Що приваблює людей на Плитвицькі озера?', 'netaknuta priroda', ['snježni nanosi', 'iseljavanje', 'skijalište'], 'netaknuta priroda'),
            'bear': ('31e2e2a6-ab27-5a29-9971-2eab968166b7', 'Що означає «jelova šuma»?', 'Хто живе в притулку в Кутереві?', 'smeđi medvjed', ['lipicanac', 'planinarski vodič', 'tamburaši'], 'smeđi medvjed'),
        },
    ),
    # ================================================================== A2, урок 69
    dict(
        code='RD-A2-066', level='A2', module=11, lesson_id='a312ce34-22d7-56e3-a38e-106205ee21c0', lesson_title='Урок 69: Загреб і Загор’є',
        type='story', situation=None, title=('Гармата опівдні', 'Top u podne'),
        body_hr=(
            'Svaki dan točno u podne u Zagrebu se čuje glasan zvuk. Turisti se uplaše, a Zagrepčani samo pogledaju na sat. To je Grički top u kuli Lotrščak na Gornjem gradu.\n'
            'On ima i svoju legendu. Prije više od četiristo godina turska je vojska stajala uz Savu i htjela uzeti Zagreb. Paša je upravo čekao ručak, pečenog pijetla. '
            'Tada se čuo top i kugla je pogodila pijetla na tanjuru! „Ako su tako dobri, što će sutra biti s nama?” rekao je, i cijela je vojska otišla.\n'
            'A istina? Top je prvi put označio podne 1. siječnja 1877. godine, da bi sve crkve u gradu zvonile u isto vrijeme.\n'
            'Do kule možete doći uspinjačom. Vozi od 1890. godine, a pruga je duga samo 66 metara. Vožnja traje manje od jedne minute!\n'
            'Na sjeveru, iza grada, počinje Zagorje, kraj zelenih brežuljaka i starih dvoraca. Jedan od najpoznatijih je Veliki Tabor. I on, naravno, ima svoju legendu, ali to je već druga priča.'),
        body_ua=(
            'Щодня рівно опівдні в Загребі чути гучний звук. Туристи лякаються, а загребчани лише дивляться на годинник. Це Гричська гармата у вежі Лотршчак у Верхньому місті.\n'
            'Вона має і свою легенду. Понад чотириста років тому турецьке військо стояло біля Сави й хотіло взяти Загреб. Паша саме чекав на обід — печеного півня. '
            'Тоді почувся постріл гармати, і ядро влучило в півня на тарілці! «Якщо вони такі вправні, що завтра буде з нами?» — сказав він, і все військо пішло.\n'
            'А правда? Гармата вперше позначила полудень 1 січня 1877 року, щоб усі церкви в місті дзвонили в один час.\n'
            'До вежі можна дістатися фунікулером. Він їздить із 1890 року, а колія має завдовжки лише 66 метрів. Поїздка триває менше хвилини!\n'
            'На півночі, за містом, починається Загор’є — край зелених пагорбів і старих замків. Один із найвідоміших — Великий Табор. І в нього, звісно, є своя легенда, але це вже інша історія.'),
        gloss=gloss('''
svaki | svaki | займенник «кожен» | «svaki dan» — щодня | кожен
dan | dan | NM | - | день
točno | točno | ADV | - | точно, рівно
podne | podne | іменник, с. р. | «u podne» — опівдні | полудень
zagrebu | Zagreb | PLACE | {LOC1} | Загреб
čuje | čuti | VB | {P3}. «čuje se» — чути | чути; почути
glasan | glasan | ADJ | - | гучний
zvuk | zvuk | NM | - | звук
turisti | turist | NM | {NOMM} | турист
uplaše | uplašiti se | VP | {P3M} | злякатися
zagrepčani | Zagrepčani | мешканці міста, множина | - | загребчани, мешканці Загреба
pogledaju | pogledati | VP | {P3M} | подивитися
sat | sat | NM | - | годинник; година
grički | grički | ADJ | - | гричський (з пагорба Грич у Загребі)
top | top | NM | - | гармата
kuli | kula | NF | {LOC1} | вежа
lotrščak | Lotrščak | PLACE | - | Лотршчак (вежа в Загребі)
gornjem | Gornji grad | MW | {LOC1}; частина назви «Gornji grad» | Верхнє місто (Загреб)
prije | prije | PGEN | «prije četiristo godina» — чотириста років тому | до; тому
četiristo | četiristo | NUM | - | чотириста
godina | godina | NF | {GENM} | рік
turska | turski | ADJ | {NOM}, ж. р. | турецький
vojska | vojska | NF | - | військо
stajala | stajati | VI | {PF} | стояти
uz | uz | PACC | - | біля; уздовж
savu | Sava | PLACE | {ACC1} | Сава (річка)
htjela | htjeti | VI | {PF} | хотіти
uzeti | uzeti | VP | - | взяти
zagreb | Zagreb | PLACE | - | Загреб
paša | paša | іменник, ч. р. (на -a) | - | паша (турецький воєначальник)
upravo | upravo | ADV | - | саме, щойно
čekao | čekati | VI | {PM} | чекати
ručak | ručak | NM | - | обід
pečenog | pečen | ADJ | {ACC1}, ч. р. | печений, смажений
pijetla | pijetao | NM | {ACC1} | півень
čuo | čuti | VB | {PM}. «čuo se top» — почувся постріл гармати | чути; почути
kugla | kugla | NF | - | куля; ядро
pogodila | pogoditi | VP | {PF} | влучити; вгадати
tanjuru | tanjur | NM | {LOC1} | тарілка
ako | ako | CONJ | - | якщо
tako | tako | ADV | - | так
dobri | dobar | ADJ | {NOMM} | добрий; гарний
sutra | sutra | ADV | - | завтра
cijela | cijel | ADJ | {NOM}, ж. р. | цілий, увесь
će | htjeti | VI | допоміжне в майбутньому часі: він / вона / воно | хотіти; буде (майбутній час)
biti | biti | BE | - | бути; є
nama | mi | PRON | {INS1}, множина («s nama» — з нами) | ми
rekao | reći | VP | {PM} | сказати
otišla | otići | VP | {PF} | піти, поїхати
istina | istina | NF | - | правда
prvi | prvi | ORD | «prvi put» — уперше | перший
put | put | NM | - | раз; дорога
označio | označiti | VP | {PM} | позначити
siječnja | siječanj | NM | {GEN1} | січень
bi | biti | BE | «da bi» — щоб | бути; є
sve | sav | PRO | {NOMM}, ж. р. | увесь
crkve | crkva | NF | {NOMM} | церква
zvonile | zvoniti | VI | {PFM} | дзвонити
isto | isti | ADJ | {ACC1}, с. р. «u isto vrijeme» — в один час | той самий
vrijeme | vrijeme | NN | - | час; погода
kule | kula | NF | {GEN1} | вежа
možete | moći | VI | теперішній час: ви | могти
doći | doći | VP | - | прийти, дістатися
uspinjačom | uspinjača | NF | {INS1} | фунікулер
vozi | voziti | VI | {P3} | їздити; возити
pruga | pruga | NF | - | колія
duga | dug | ADJ | {NOM}, ж. р. | довгий
metara | metar | NM | {GENM} | метр
vožnja | vožnja | NF | - | поїздка
traje | trajati | VI | {P3} | тривати
manje | manje | ADV | - | менше
jedne | jedan | NUM | {GEN1}, ж. р. | один
minute | minuta | NF | {GEN1} | хвилина
sjeveru | sjever | NM | {LOC1} | північ
iza | iza | PGEN | - | за, позаду
počinje | počinjati | VI | {P3} | починатися
zagorje | Zagorje | PLACE | - | Загор’є (край на північ від Загреба)
kraj | kraj | NM | - | край; кінець
zelenih | zelen | ADJ | {GENM} | зелений
brežuljaka | brežuljak | NM | {GENM} | пагорб
starih | star | ADJ | {GENM} | старий
dvoraca | dvorac | NM | {GENM} | замок, палац
jedan | jedan | NUM | - | один
najpoznatijih | poznat | ADJ | найвищий ступінь, {GENM}: «najpoznatijih» — найвідоміших | відомий
veliki | Veliki Tabor | назва місця | частина назви «Veliki Tabor» | Великий Табор (замок)
tabor | Veliki Tabor | назва місця | частина назви «Veliki Tabor» | Великий Табор (замок)
naravno | naravno | ADV | - | звісно
ima | imati | VI | {P3} | мати
svoju | svoj | присвійний займенник «свій» | {ACC1}, ж. р. | свій
legendu | legenda | NF | {ACC1} | легенда
druga | drugi | ADJ | {NOM}, ж. р. | інший; другий
priča | priča | NF | - | розповідь, історія
'''),
        questions=[
            ('Що сталося в легенді?', 'Ядро влучило в обід паші', ['Ядро влучило в обід паші', 'Паша захопив місто', 'Гармата не вистрілила']),
            ('Навіщо гармата стріляє з 1877 року?', 'Щоб усі знали, коли полудень', ['Щоб лякати туристів', 'Щоб усі знали, коли полудень', 'Щоб відкривати ярмарок']),
            ('Скільки триває поїздка фунікулером?', 'Менше хвилини', ['Пів години', '66 хвилин', 'Менше хвилини']),
        ],
        images=[
            pic('kula-lotrscak.webp', 'Kula Lotrščak', 'Вежа Лотршчак, 2019 рік', 'Фото: верх білої вежі з червоним дахом, балконом і зеленою надбудовою з вікнами', 'Bernard Gagnon',
                'Lotrščak Tower, Zagreb.jpg', 'CC BY-SA 4.0', exercise='tower', year='2019'),
            pic('uspinjaca.webp', 'Zagrebačka uspinjača', 'Загребський фунікулер, 2018 рік', 'Фото: синій вагон із пасажирами піднімається схилом біля сходів', 'Fred Romero',
                'Zagreb - Uspinjača (30594980327).jpg', 'CC BY 2.0', exercise='funicular', year='2018'),
            pic('veliki-tabor.webp', 'Veliki Tabor', 'Замок Великий Табор у Загор’ї, 2017 рік', 'Фото: велика біла споруда з круглими вежами й червоними дахами', 'Miroslav.vajdic',
                'Dvor Veliki Tabor - Hum Košnički 10.jpg', 'CC BY-SA 4.0', exercise='castle', year='2017'),
        ],
        exercises={
            'tower': ('13323b4c-13a2-5e7f-a1c5-362dbf32e091', 'Що означає «Donji grad»?', 'У якій частині Загреба стоїть ця вежа?', 'Gornji grad', ['Donji grad', 'tržnica Dolac', 'Teslina ulica'], 'Gornji grad'),
            'funicular': ('b6560272-6f12-593f-8b13-6a6a40fbd1da', 'Що означає «termalna voda»?', 'Чим можна піднятися до вежі?', 'uspinjača', ['izletnički brod', 'dvorac', 'brežuljak'], 'uspinjača'),
            'castle': ('ffca3bde-b433-5a5c-b7a2-306800084411', 'Що означає «dvorac»?', 'Що стоїть на пагорбі в Загор’ї?', 'dvorac', ['uspinjača', 'tržnica Dolac', 'topličko kupalište'], 'dvorac'),
        },
    ),
    # ================================================================== A2, урок 70
    dict(
        code='RD-A2-067', level='A2', module=11, lesson_id='185cee8e-46a7-58b2-bc82-166ba74dc272', lesson_title='Урок 70: Далмація: Задар і околиці',
        type='article', situation=None, title=('Найгарніший захід сонця', 'Najljepši zalazak sunca'),
        body_hr=(
            'U svibnju 1964. godine u Zadar je došao slavni redatelj Alfred Hitchcock. Navečer je s prozora hotela gledao kako sunce tone u more. '
            'Priča se da je poslije rekao: ovo je najljepši zalazak sunca na svijetu!\n'
            'Riva je tada bila samo betonski zid. Arhitekt Nikola Bašić želio je ljudima vratiti more i 2005. godine napravio je morske orgulje. '
            'Ispod kamenih stepenica nalazi se 35 cijevi. Kad dođe val, zrak prolazi kroz cijevi i more svira. Melodija nikad nije ista.\n'
            'Zadar je grad stare povijesti. Okrugla crkva svetog Donata stara je više od tisuću godina. Gradili su je od kamena s rimskog foruma, a oko nje i danas stoje stari stupovi.\n'
            'Nedaleko je Nin, grad starih hrvatskih kraljeva. Tamo je mala crkvica svetog Križa, a u solani ljudi još uvijek ručno skupljaju morsku sol.\n'
            'Dođite izvan sezone: nema gužve, tempo života je spor, a zalazak sunca je besplatan.'),
        body_ua=(
            'У травні 1964 року до Задара приїхав славетний режисер Альфред Гічкок. Увечері він дивився з вікна готелю, як сонце тоне в морі. '
            'Кажуть, що потім він сказав: це найгарніший захід сонця у світі!\n'
            'Набережна тоді була лише бетонною стіною. Архітектор Нікола Башич хотів повернути людям море і 2005 року створив морський орган. '
            'Під кам’яними сходами — 35 труб. Коли приходить хвиля, повітря проходить крізь труби, і море грає. Мелодія ніколи не буває однаковою.\n'
            'Задар — місто з давньою історією. Круглій церкві святого Доната понад тисячу років. Її будували з каменю римського форуму, а навколо неї й сьогодні стоять старі колони.\n'
            'Недалеко — Нін, місто давніх хорватських королів. Там стоїть маленька церковця Святого Хреста, а в солеварні люди й досі вручну збирають морську сіль.\n'
            'Приїжджайте поза сезоном: немає натовпу, темп життя повільний, а захід сонця — безкоштовний.'),
        gloss=gloss('''
svibnju | svibanj | NM | {LOC1} | травень
zadar | Zadar | PLACE | - | Задар (місто)
došao | doći | VP | {PM} | прийти, приїхати
slavni | slavan | ADJ | {NOM}, ч. р. (означена форма) | славетний
redatelj | redatelj | NM | - | режисер
alfred | Alfred | IMC | - | Альфред (ім’я)
hitchcock | Hitchcock | SURN | - | Гічкок (прізвище)
navečer | navečer | ADV | - | увечері
prozora | prozor | NM | {GEN1} | вікно
hotela | hotel | NM | {GEN1} | готель
gledao | gledati | VI | {PM} | дивитися
sunce | sunce | NN | - | сонце
tone | tonuti | VI | {P3} | тонути
more | more | NN | - | море
priča | pričati | VI | {P3}. «priča se» — кажуть | розповідати
rekao | reći | VP | {PM} | сказати
ovo | ovo | DEM | - | це
najljepši | lijep | ADJ | найвищий ступінь: «najljepši» — найгарніший | гарний
zalazak | zalazak sunca | MW | частина виразу «zalazak sunca» | захід сонця
sunca | zalazak sunca | MW | частина виразу «zalazak sunca» | захід сонця
svijetu | svijet | NM | {LOC1} | світ
riva | riva | NF | - | набережна (у Далмації)
bila | biti | BE | {PF} | бути; є
betonski | betonski | ADJ | - | бетонний
zid | zid | NM | - | стіна
arhitekt | arhitekt | NM | - | архітектор
nikola | Nikola | IMC | - | Нікола (ім’я)
bašić | Bašić | SURN | - | Башич (прізвище)
želio | željeti | VI | {PM} | хотіти, бажати
ljudima | ljudi | NMP | давальний відмінок (кому? чому?), множина | люди
vratiti | vratiti | VP | - | повернути
napravio | napraviti | VP | {PM} | зробити
morske | morski | ADJ | {ACCM}, ж. р. | морський
orgulje | orgulje | NFP | - | орган (музичний інструмент)
ispod | ispod | PGEN | - | під
kamenih | kameni | ADJ | {GENM} | кам’яний
stepenica | stepenice | NFP | {GENM} | сходи
nalazi | nalaziti se | VI | {P3} | бути, розташовуватися
cijevi | cijev | NF | {GENM} або {ACCM} | труба
dođe | doći | VP | {P3} | прийти
val | val | NM | - | хвиля
zrak | zrak | NM | - | повітря
prolazi | prolaziti | VI | {P3} | проходити
kroz | kroz | PACC | - | крізь, через
svira | svirati | VI | {P3} | грати (на інструменті)
melodija | melodija | NF | - | мелодія
nikad | nikad | ADV | - | ніколи
ista | isti | ADJ | {NOM}, ж. р. | той самий, однаковий
stare | star | ADJ | {GEN1}, ж. р. | старий
povijesti | povijest | NF | {GEN1} | історія
okrugla | okrugao | ADJ | {NOM}, ж. р. | круглий
crkva | crkva | NF | - | церква
svetog | sveti | ADJ | {GEN1}, ч. р. | святий
donata | Donat | IMC | {GEN1} | Донат (ім’я)
stara | star | ADJ | {NOM}, ж. р. | старий
tisuću | tisuća | NF | {ACC1} | тисяча
godina | godina | NF | {GENM} | рік
gradili | graditi | VI | {PMM} | будувати
kamena | kamen | NM | {GEN1} | камінь
rimskog | rimski | ADJ | {GEN1}, ч. р. | римський
foruma | forum | NM | {GEN1} | форум (головна площа римського міста)
oko | oko | PGEN | - | навколо; близько
nje | ona | PRON | {GEN1} | вона
stoje | stajati | VI | {P3M} | стояти
stari | star | ADJ | {NOMM} | старий
stupovi | stup | NM | {NOMM} | колона, стовп
nedaleko | nedaleko | ADV | - | недалеко
nin | Nin | PLACE | - | Нін (місто біля Задара)
starih | star | ADJ | {GENM} | старий
hrvatskih | hrvatski | ADJ | {GENM} | хорватський
kraljeva | kralj | NM | {GENM} | король
tamo | tamo | ADV | - | там
mala | mali | ADJ | {NOM}, ж. р. | малий
crkvica | crkvica | NF | - | церковця, маленька церква
križa | križ | NM | {GEN1} | хрест
solani | solana | NF | {LOC1} | солеварня
uvijek | uvijek | ADV | «još uvijek» — досі | завжди
ručno | ručno | ADV | - | вручну
skupljaju | skupljati | VI | {P3M} | збирати
morsku | morska sol | MW | {ACC1}; частина виразу «morska sol» | морська сіль
sol | morska sol | MW | частина виразу «morska sol» | морська сіль
dođite | doći | VP | наказовий спосіб: ви (зробіть!) | прийти, приїхати
izvan | izvan sezone | MW | частина виразу «izvan sezone» | поза сезоном
sezone | izvan sezone | MW | частина виразу «izvan sezone» | поза сезоном
nema | nema | дієслово | - | немає (+ родовий відмінок)
gužve | gužva | NF | {GEN1} | натовп, тиснява
tempo | tempo života | MW | частина виразу «tempo života» | темп життя
života | tempo života | MW | частина виразу «tempo života» | темп життя
spor | spor | ADJ | - | повільний
besplatan | besplatan | ADJ | - | безкоштовний
je | biti | BE | теперішній час: він / вона / воно; допоміжне в минулому часі. А в «gradili su je» je — це «її» (від ona) | бути; є
'''),
        questions=[
            ('Що так сподобалося Гічкоку в Задарі?', 'Захід сонця', ['Захід сонця', 'Морський орган', 'Римський форум']),
            ('Хто «грає» на морському органі?', 'Хвилі', ['Музиканти', 'Хвилі', 'Туристи']),
            ('З чого будували церкву святого Доната?', 'З каменю римського форуму', ['З бетону', 'З морської солі', 'З каменю римського форуму']),
        ],
        images=[
            pic('zadar-zalazak.webp', 'Zalazak sunca kraj morskih orgulja', 'Захід сонця біля морського органа в Задарі, 2008 рік',
                'Фото: люди сидять і гуляють на кам’яних сходах біля моря, низько над водою — яскраве сонце', 'PJL', 'Sunset in Zadar (Sea organ).jpg', 'CC BY 2.5', exercise='season', year='2008'),
            pic('sveti-donat.webp', 'Crkva svetog Donata', 'Церква святого Доната в Задарі, 2017 рік', 'Фото: висока кругла кам’яна церква, перед нею — старі колони, праворуч — дзвіниця',
                'Martin Falbisoner', 'Church of Saint Donatus, Zadar - September 2017.jpg', 'CC BY-SA 4.0', exercise='donat', year='2017'),
            pic('nin-sveti-kriz.webp', 'Crkva svetog Križa u Ninu', 'Церква Святого Хреста в Ніні, 2022 рік', 'Фото: маленька біла кам’яна споруда з куполом серед трави й давніх мурів', 'Paula Borkovic',
                'Church of the Holy Cross, Nin.jpg', 'CC BY-SA 4.0', exercise='chapel', year='2022'),
            person('Alfred Hitchcock', 'filmski redatelj', 'кінорежисер', '1899–1980', 'Приїздив до Задара 1964 року; фільми «Птахи», «Психо»'),
            person('Nikola Bašić', 'arhitekt', 'архітектор', 'нар. 1946', 'Морський орган і «Вітання сонцю» на набережній Задара', 'Morske orgulje, Pozdrav suncu'),
        ],
        exercises={
            'season': ('08232038-4f32-59b7-bc5c-e34313c1cb5c', 'Як хорватською «скелелаз»?', 'Серпень, на набережній багато людей. Який це час?', 'turistička sezona', ['izvan sezone', 'sezonski posao', 'cjelodnevni izlet'], 'turistička sezona'),
            'donat': ('1bec5516-ac47-5f8d-9bda-3f2b4aa4b590', 'Що означає «arheološko nalazište»?', 'Ця кругла церква — символ міста. Який це символ?', 'zadarski', ['zagrebački', 'osječki', 'pulski'], 'zadarski'),
            'chapel': ('fa697873-81f9-5441-b312-7eda79693cc2', 'Що означає «ljekovito blato»?', 'Як назвати таку маленьку церкву?', 'crkvica', ['marina', 'solana', 'stijena'], 'crkvica'),
        },
    ),
]

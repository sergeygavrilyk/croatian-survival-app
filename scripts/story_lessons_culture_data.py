"""
Уроки з історією й картинами: A1 «Казки й легенди» і A2 «Клапа, тамбурица й спадщина ЮНЕСКО» — дані для scripts/gen_story_lessons_culture.py.
Словничок: форма → (лема, що це за слово, форма в тексті або None, переклад).
Казка «Дракон і королівна» — власний текст. Факти другого уроку — списки ЮНЕСКО (ich.unesco.org) на грудень 2026 року.
"""
from curriculum_a2_eu_data import (ACC1, ADJ, ADV, BE, DAT1, GEN1, GENM, INS1, INSM, LOC1, MW, NF, NM, NN, NOM, NOMM, NUM, P3, PF, PLACE, PM, PMM,
                                   PN, PREP_NA, PREP_S, PREP_U, SE, VB, VI, VP)

P3M = 'теперішній час: вони'
ACCM = 'знахідний відмінок (кого? що?), множина'
LOCM = 'місцевий відмінок (де? про кого? про що?), множина'
PRON = 'особовий займенник'
DEM = 'вказівний займенник'
CONJ = 'сполучник'
PREP_GEN = 'прийменник + родовий відмінок'
IME = 'ім’я (жіноче)'

COMMONS = 'https://commons.wikimedia.org/wiki/File:'
CC = 'https://creativecommons.org/licenses/'
PD = 'суспільне надбання'
WM = 'Wikimedia Commons'

# Слова, які в обох текстах означають те саме
SHARED = {
    'u': ('u', PREP_U, None, 'у; в'),
    'i': ('i', CONJ, None, 'і; та'),
    'je': ('biti', BE, 'теперішній час: він / вона / воно. Також допоміжне в минулому часі («rekla je» — вона сказала)', 'бути; є'),
    'su': ('biti', BE, 'теперішній час: вони. Також допоміжне в минулому часі («vratili su se» — вони повернулися)', 'бути; є'),
    'nije': ('biti', BE, 'заперечення: він / вона / воно не є', 'бути; є'),
    'se': ('se', SE, None, 'себе; -ся (частка дієслова)'),
    'na': ('na', PREP_NA, None, 'на'),
    's': ('s', PREP_S, None, 'з (разом із)'),
    'od': ('od', PREP_GEN, None, 'від; з'),
    'a': ('a', CONJ, None, 'а; і'),
    'ali': ('ali', CONJ, None, 'але'),
    'to': ('to', DEM, None, 'це, те'),
    'samo': ('samo', ADV, None, 'тільки, лише'),
    'godine': ('godina', NF, GEN1 + '. «1916. godine» — 1916 року', 'рік'),
    'danas': ('danas', ADV, None, 'сьогодні'),
    'svoju': ('svoj', 'присвійний займенник «свій»', ACC1 + ', ж. р.', 'свій'),
}

STORIES = [
    # ------------------------------------------------------------------ A1, модуль 11
    dict(
        code='RD-A1-057', level='A1', module=11, lesson_id='8bb4331d-c7c0-5039-acf9-756684424039', lesson_title='Урок 101: Казки й легенди',
        type='story', situation=None, title=('Дракон і королівна', 'Zmaj i kraljevna'),
        body_hr=(
            'Bilo jednom jedno malo kraljevstvo. U njemu je živjela dobra kraljevna Mara. Jednog dana došao je zmaj, oteo kraljevnu i odletio '
            's njom u svoju spilju.\n'
            'Svi su se bojali zmaja, samo hrabri junak Ivan nije. Stavio je u torbu kruh i sir i krenuo na put. U šumi je sreo diva. '
            'Div je bio velik kao kuća, ali gladan i tužan. Ivan mu je dao kruh i sir, a div mu je pokazao put do spilje.\n'
            'Kraj jezera Ivan je vidio vilu. „Taj zmaj nije zao”, rekla je vila. „Začarala ga je vještica. Uzmi ovaj čarobni prsten!”\n'
            'Ivan je ušao u spilju i pokazao zmaju prsten. Čarolija je nestala, a zmaj se pretvorio u kraljevića. Bio je to brat kraljevne Mare! '
            'Svi su se sretno vratili kući. A pouka? Dobrota je jača od zla.\n'
            'Vile, divovi i zmajevi žive u mnogim hrvatskim bajkama. Najpoznatija je knjiga „Priče iz davnine”. '
            'Ivana Brlić-Mažuranić napisala ju je 1916. godine, a djeca je vole i danas.'),
        body_ua=(
            'Було собі колись одне маленьке королівство. У ньому жила добра королівна Мара. Одного дня прилетів дракон, викрав королівну й полетів '
            'з нею до своєї печери.\n'
            'Усі боялися дракона, лише сміливий герой Іван — ні. Він поклав у торбу хліб і сир та вирушив у дорогу. У лісі він зустрів велетня. '
            'Велетень був великий, як будинок, але голодний і сумний. Іван дав йому хліб і сир, а велетень показав йому дорогу до печери.\n'
            'Біля озера Іван побачив вілу — лісову фею. «Той дракон не злий, — сказала віла. — Його зачарувала відьма. Візьми цей чарівний перстень!»\n'
            'Іван увійшов до печери й показав драконові перстень. Чари зникли, а дракон перетворився на королевича. Це був брат королівни Мари! '
            'Усі щасливо повернулися додому. А мораль? Доброта сильніша за зло.\n'
            'Віли, велетні й дракони живуть у багатьох хорватських казках. Найвідоміша книжка — «Казки з давнини». '
            'Івана Брлич-Мажуранич написала її 1916 року, а діти люблять її й сьогодні.'),
        gloss={
            'bilo': ('bilo jednom', MW, 'частина виразу «bilo jednom» — так починається казка', 'колись давно; жили-були'),
            'jednom': ('bilo jednom', MW, 'частина виразу «bilo jednom» — так починається казка', 'колись давно; жили-були'),
            'jedno': ('jedan', NUM, NOM + ', с. р.', 'один'),
            'malo': ('mali', ADJ, NOM + ', с. р. («malo kraljevstvo»)', 'малий, маленький'),
            'kraljevstvo': ('kraljevstvo', NN, None, 'королівство'),
            'njemu': ('ono', PRON, LOC1 + ' («u njemu» — у ньому)', 'воно'),
            'živjela': ('živjeti', VI, PF, 'жити'),
            'dobra': ('dobar', ADJ, NOM + ', ж. р.', 'добрий; гарний'),
            'kraljevna': ('kraljevna', NF, None, 'королівна, принцеса'),
            'mara': ('Mara', IME, None, 'Мара (ім’я)'),
            'jednog': ('jedan', NUM, GEN1 + ', ч. р. «jednog dana» — одного дня', 'один'),
            'dana': ('dan', NM, GEN1 + '. «jednog dana» — одного дня', 'день'),
            'došao': ('doći', VP, PM, 'прийти'),
            'zmaj': ('zmaj', NM, None, 'дракон'),
            'oteo': ('oteti', VP, PM, 'викрасти, відібрати'),
            'kraljevnu': ('kraljevna', NF, ACC1, 'королівна, принцеса'),
            'odletio': ('odletjeti', VP, PM, 'полетіти (геть)'),
            'njom': ('ona', PRON, INS1 + ' («s njom» — з нею)', 'вона'),
            'spilju': ('spilja', NF, ACC1, 'печера'),
            'svi': ('svi', 'займенник, множина', None, 'усі'),
            'bojali': ('bojati se', VI, PMM, 'боятися'),
            'zmaja': ('zmaj', NM, GEN1 + ' («bojati se koga?»)', 'дракон'),
            'hrabri': ('hrabar', ADJ, NOM + ', ч. р. (означена форма)', 'сміливий, хоробрий'),
            'junak': ('junak', NM, None, 'герой'),
            'ivan': ('Ivan', 'ім’я (чоловіче)', None, 'Іван (ім’я)'),
            'stavio': ('staviti', VP, PM, 'покласти; поставити'),
            'torbu': ('torba', NF, ACC1, 'сумка, торба'),
            'kruh': ('kruh', NM, None, 'хліб'),
            'sir': ('sir', NM, None, 'сир'),
            'krenuo': ('krenuti', VP, PM, 'рушити, вирушити'),
            'put': ('put', NM, None, 'дорога, шлях'),
            'šumi': ('šuma', NF, LOC1, 'ліс'),
            'sreo': ('sresti', VP, PM, 'зустріти'),
            'diva': ('div', NM, ACC1, 'велетень'),
            'div': ('div', NM, None, 'велетень'),
            'bio': ('biti', BE, PM, 'бути; є'),
            'velik': ('velik', ADJ, None, 'великий'),
            'kao': ('kao', 'сполучник «як»', None, 'як'),
            'kuća': ('kuća', NF, None, 'будинок; дім'),
            'gladan': ('gladan', ADJ, None, 'голодний'),
            'tužan': ('tužan', ADJ, None, 'сумний'),
            'mu': ('on', PRON, DAT1 + ' («dao mu je» — дав йому)', 'він'),
            'dao': ('dati', VP, PM, 'дати'),
            'pokazao': ('pokazati', VP, PM, 'показати'),
            'do': ('do', PREP_GEN, None, 'до'),
            'spilje': ('spilja', NF, GEN1, 'печера'),
            'kraj': ('kraj', 'прийменник + родовий відмінок (також іменник «кінець»)', None, 'біля; кінець'),
            'jezera': ('jezero', NN, GEN1, 'озеро'),
            'vidio': ('vidjeti', VB, PM, 'бачити; побачити'),
            'vilu': ('vila', NF, ACC1, 'віла, фея'),
            'taj': ('taj', DEM, None, 'той, цей'),
            'zao': ('zao', ADJ, None, 'злий'),
            'rekla': ('reći', VP, PF, 'сказати'),
            'vila': ('vila', NF, None, 'віла, фея'),
            'začarala': ('začarati', VP, PF, 'зачарувати'),
            'ga': ('on', PRON, ACC1 + ' (коротка форма)', 'він'),
            'vještica': ('vještica', NF, None, 'відьма'),
            'uzmi': ('uzeti', VP, 'наказовий спосіб: ти (зроби!)', 'взяти'),
            'ovaj': ('ovaj', DEM, None, 'цей'),
            'čarobni': ('čarobni', ADJ, None, 'чарівний, магічний'),
            'prsten': ('prsten', NM, None, 'перстень, каблучка'),
            'ušao': ('ući', VP, PM, 'увійти'),
            'zmaju': ('zmaj', NM, DAT1, 'дракон'),
            'čarolija': ('čarolija', NF, None, 'чари, заклинання'),
            'nestala': ('nestati', VP, PF, 'зникнути'),
            'pretvorio': ('pretvoriti se', VP, PM, 'перетворитися'),
            'kraljevića': ('kraljević', NM, ACC1 + ' («pretvoriti se u koga?»)', 'королевич, принц'),
            'brat': ('brat', NM, None, 'брат'),
            'kraljevne': ('kraljevna', NF, GEN1, 'королівна, принцеса'),
            'mare': ('Mara', IME, GEN1, 'Мара (ім’я)'),
            'sretno': ('sretno', ADV, None, 'щасливо'),
            'vratili': ('vratiti se', VP, PMM, 'повернутися'),
            'kući': ('kuća', NF, '«vratiti se kući» — повернутися додому', 'будинок; дім'),
            'pouka': ('pouka', NF, None, 'мораль, повчання (казки)'),
            'dobrota': ('dobrota', NF, None, 'доброта'),
            'jača': ('jak', ADJ, 'вищий ступінь: «jača od» — сильніша за, ж. р.', 'сильний'),
            'zla': ('zlo', NN, GEN1, 'зло'),
            'vile': ('vila', NF, NOMM, 'віла, фея'),
            'divovi': ('div', NM, NOMM, 'велетень'),
            'zmajevi': ('zmaj', NM, NOMM, 'дракон'),
            'žive': ('živjeti', VI, P3M, 'жити'),
            'mnogim': ('mnogi', 'займенник «багато (хто)», множина', LOCM + ', ж. р.', 'багато (хто)'),
            'hrvatskim': ('hrvatski', ADJ, LOCM, 'хорватський'),
            'bajkama': ('bajka', NF, LOCM, 'казка'),
            'najpoznatija': ('poznat', ADJ, 'найвищий ступінь: «najpoznatija» — найвідоміша, ж. р.', 'відомий'),
            'knjiga': ('knjiga', NF, None, 'книжка'),
            'priče': ('priča', NF, NOMM + '; частина назви «Priče iz davnine»', 'розповідь, історія'),
            'iz': ('iz', PREP_GEN, None, 'з (звідки)'),
            'davnine': ('davnina', NF, GEN1, 'давнина'),
            'ivana': ('Ivana', IME, None, 'Івана (ім’я)'),
            'brlić-mažuranić': ('Brlić-Mažuranić', 'прізвище', 'прізвище; у жінок не відмінюється', 'Брлич-Мажуранич (прізвище)'),
            'napisala': ('napisati', VP, PF, 'написати'),
            'ju': ('ona', PRON, ACC1 + ' (коротка форма перед je)', 'вона'),
            'djeca': ('djeca', 'іменник «діти» (множина до dijete)', None, 'діти'),
            'vole': ('voljeti', VI, P3M, 'любити, подобатися'),
            'je': ('biti', BE, 'теперішній час: він / вона / воно; допоміжне в минулому часі. А в «djeca je vole» je — це «її» (від ona)', 'бути; є'),
        },
        questions=[
            ('Кому Іван дав хліб і сир?', 'Велетневі', ['Драконові', 'Велетневі', 'Королівні']),
            ('Чому дракон поводився погано?', 'Його зачарувала відьма', ['Він був голодний', 'Він боявся Івана', 'Його зачарувала відьма']),
            ('Ким насправді був дракон?', 'Братом королівни', ['Братом королівни', 'Братом Івана', 'Братом велетня']),
        ],
        images=[
            dict(kind='picture', file='zmaj-uccello.webp', title_hr='Sveti Juraj i zmaj', title_ua='«Святий Юрій і дракон», близько 1470 року, Лондон', year='1470',
                 alt_ua='Картина: біля печери стоїть дівчина в короні й рожевій сукні, поруч — зелений дракон; лицар на білому коні б’є його списом',
                 author='Paolo Uccello', source=WM, source_url=COMMONS + 'Saint_George_and_the_Dragon_by_Paolo_Uccello_(London)_01.jpg', license=PD, exercise='princess'),
            dict(kind='picture', file='gundulicev-san.webp', title_hr='Gundulićev san', title_ua='«Сон Гундулича», 1894 рік, Загреб', year='1894',
                 alt_ua='Картина: чоловік у червоному плащі сидить під деревом біля води, а навколо в тумані — легкі жіночі постаті',
                 author='Vlaho Bukovac', source=WM, source_url=COMMONS + 'Gundulićev_san.jpg', license=PD, exercise='fairies'),
            dict(kind='picture', file='vjestica-rackham.webp', title_hr='Ivica i Marica kod vještice', title_ua='Гензель і Гретель біля хатинки відьми, 1909 рік', year='1909',
                 alt_ua='Малюнок: стара згорблена жінка в гострому капелюсі, з палицею, вийшла з хатинки в лісі; перед нею — хлопчик і дівчинка',
                 author='Arthur Rackham', source=WM, source_url=COMMONS + 'Hansel-and-gretel-rackham.jpg', license=PD, exercise='witch'),
            dict(kind='picture', file='div-rackham.webp', title_hr='Div u selu', title_ua='Велетень Корморан з англійської казки, 1918 рік', year='1918',
                 alt_ua='Малюнок: велетень, вищий за будинки, несе на плечах худобу, а люди ховаються',
                 author='Arthur Rackham', source=WM, source_url=COMMONS + 'Cormoran_-_Project_Gutenberg_eText_17034.jpg', license=PD),
            dict(kind='person', name='Ivana Brlić-Mažuranić', role_hr='spisateljica', role_ua='письменниця', years='1874–1938',
                 work_hr='„Priče iz davnine”', work_ua='«Казки з давнини» — найвідоміші хорватські казки, 1916 рік'),
            dict(kind='person', name='Vlaho Bukovac', role_hr='slikar', role_ua='художник', years='1855–1922',
                 work_hr='„Gundulićev san”', work_ua='«Сон Гундулича»: поетові сняться віли'),
            dict(kind='person', name='Ivan Gundulić', role_hr='pjesnik', role_ua='поет', years='1589–1638',
                 work_hr='„Dubravka”, „Osman”', work_ua='Поет із Дубровника; його бачимо на картині Буковаца'),
            dict(kind='person', name='Arthur Rackham', role_hr='engleski ilustrator', role_ua='англійський ілюстратор', years='1867–1939',
                 work_ua='Намалював відьму й велетня до казок'),
        ],
        # Нова вправа на місці старої того самого виду: ключ → (id старої, її питання, питання, відповідь, інші варіанти, слово)
        exercises={
            'princess': ('3c5a853f-eb59-5fc4-89b5-2e288e5dde83', 'Що означає «dobrota»?', 'Хто на картині стоїть поруч із драконом?', 'kraljevna',
                         ['vještica', 'patuljak', 'div'], 'kraljevna'),
            'fairies': ('1d41a596-12a3-5ffc-9254-452244d53a83', 'Як хорватською «легенда»?', 'Поет заснув біля води. Хто йому сниться?', 'vile',
                        ['zmajevi', 'divovi', 'patuljci'], 'vila'),
            'witch': ('ad6b6855-e689-5955-b7ca-41ccdee7d2e7', 'Як хорватською «відьма»?', 'Кого діти зустріли в лісі?', 'vješticu',
                      ['zmaja', 'diva', 'kraljevića'], 'vještica'),
        },
    ),
    # ------------------------------------------------------------------ A2, модуль 11
    dict(
        code='RD-A2-062', level='A2', module=11, lesson_id='c71597ab-1dac-5b9d-a304-b389f93a420a',
        lesson_title='Урок 72: Клапа, тамбурица й спадщина ЮНЕСКО', type='article', situation=None, title=('Що береже Хорватія', 'Što Hrvatska čuva'),
        body_hr=(
            'Ljetna je večer u Splitu. Na malom trgu pjeva klapa: prijatelji pjevaju a cappella, bez instrumenata. Od 2012. godine klapsko pjevanje '
            'je na popisu nematerijalne baštine UNESCO-a. Takva baština nije zgrada ni slika. To su pjesme, plesovi, znanje i običaji koje ljudi '
            'prenose s koljena na koljeno.\n'
            'Na tom su popisu i paška čipka i Sinjska alka. Na otoku Pagu žene već stoljećima rade čipku. To je ručni rad: treba samo igla, konac '
            'i puno strpljenja. U Sinju se svakog kolovoza održava viteški turnir. Jahač na konju mora kopljem pogoditi mali željezni prsten.\n'
            'Na sjeveru Hrvatske majstori rade licitare, najčešće crvena srca od slatkog tijesta. Takvo je srce lijep poklon. U Slavoniji se uz '
            'tamburicu pjeva bećarac, a folklorne skupine u narodnim nošnjama plešu kolo.\n'
            'Svijet se brzo mijenja, ali mladi i danas uče stare pjesme i plesove. Tako Hrvatska čuva svoju kulturnu baštinu.'),
        body_ua=(
            'Літній вечір у Спліті. На маленькій площі співає клапа: друзі співають а капела, без інструментів. З 2012 року спів клапи — '
            'у списку нематеріальної спадщини ЮНЕСКО. Така спадщина — не будівля й не картина. Це пісні, танці, знання і звичаї, які люди '
            'передають із покоління в покоління.\n'
            'У цьому списку також пазьке мереживо й Сіньська алка. На острові Паг жінки вже століттями плетуть мереживо. Це ручна робота: потрібні '
            'лише голка, нитка й багато терпіння. У Сіні щороку в серпні відбувається лицарський турнір. Вершник на коні має влучити списом у маленьке залізне кільце.\n'
            'На півночі Хорватії майстри роблять ліцитари — найчастіше червоні серця із солодкого тіста. Таке серце — гарний подарунок. У Славонії '
            'під тамбурицю співають бечарац, а фольклорні ансамблі в народних костюмах танцюють коло.\n'
            'Світ швидко змінюється, але молодь і сьогодні вчить давні пісні й танці. Так Хорватія береже свою культурну спадщину.'),
        gloss={
            'a': ('a', 'сполучник «а; і»; також частина виразу «a cappella» (без інструментів)', None, 'а; і'),
            'ljetna': ('ljetni', ADJ, NOM + ', ж. р.', 'літній'),
            'večer': ('večer', NF, None, 'вечір'),
            'splitu': ('Split', PLACE, LOC1, 'Спліт (місто)'),
            'malom': ('mali', ADJ, LOC1 + ', ч. р.', 'малий'),
            'trgu': ('trg', NM, LOC1, 'площа'),
            'pjeva': ('pjevati', VI, P3 + '. «pjeva se» — співають', 'співати'),
            'klapa': ('klapa', NF, None, 'клапа (далматинський чоловічий спів)'),
            'prijatelji': ('prijatelj', NM, NOMM, 'друг'),
            'pjevaju': ('pjevati', VI, P3M, 'співати'),
            'cappella': ('a cappella', MW, 'частина виразу «a cappella»', 'а капела (без інструментів)'),
            'bez': ('bez', PREP_GEN, None, 'без'),
            'instrumenata': ('instrument', NM, GENM, 'інструмент'),
            'klapsko': ('klapsko pjevanje', MW, 'частина виразу «klapsko pjevanje»', 'спів клапи'),
            'pjevanje': ('klapsko pjevanje', MW, 'частина виразу «klapsko pjevanje»', 'спів клапи'),
            'popisu': ('popis', NM, LOC1, 'список'),
            'nematerijalne': ('nematerijalna baština', MW, GEN1 + '; частина виразу «nematerijalna baština»', 'нематеріальна спадщина'),
            'baštine': ('nematerijalna baština', MW, GEN1 + '; частина виразу «nematerijalna baština»', 'нематеріальна спадщина'),
            'unesco-a': ('UNESCO', 'назва організації', GEN1, 'ЮНЕСКО'),
            'takva': ('takav', 'займенник «такий»', NOM + ', ж. р.', 'такий'),
            'baština': ('baština', NF, None, 'спадщина'),
            'zgrada': ('zgrada', NF, None, 'будівля'),
            'ni': ('ni', 'частка «ні; навіть (не)»', None, 'ні; навіть (не)'),
            'slika': ('slika', NF, None, 'картина; фотографія'),
            'pjesme': ('pjesma', NF, NOMM + ' або знахідний («uče pjesme»)', 'пісня; вірш'),
            'plesovi': ('ples', NM, NOMM, 'танець'),
            'znanje': ('znanje', NN, None, 'знання'),
            'običaji': ('običaj', NM, NOMM, 'звичай'),
            'koje': ('koji', 'відносний займенник «який, що»', ACCM, 'який'),
            'ljudi': ('ljudi', 'іменник, ч. р., лише множина', None, 'люди'),
            'prenose': ('prenositi s koljena na koljeno', MW, P3M + '; частина виразу «prenositi s koljena na koljeno»', 'передавати з покоління в покоління'),
            'koljena': ('prenositi s koljena na koljeno', MW, 'частина виразу «s koljena na koljeno» — з покоління в покоління', 'передавати з покоління в покоління'),
            'koljeno': ('prenositi s koljena na koljeno', MW, 'частина виразу «s koljena na koljeno» — з покоління в покоління', 'передавати з покоління в покоління'),
            'tom': ('taj', DEM, LOC1 + ', ч. р.', 'той, цей'),
            'paška': ('paška čipka', MW, 'частина виразу «paška čipka»', 'пазьке мереживо'),
            'čipka': ('paška čipka', MW, 'частина виразу «paška čipka»', 'пазьке мереживо'),
            'sinjska': ('sinjska alka', MW, 'частина виразу «Sinjska alka»', 'Сіньська алка (лицарський турнір)'),
            'alka': ('sinjska alka', MW, 'частина виразу «Sinjska alka»', 'Сіньська алка (лицарський турнір)'),
            'otoku': ('otok', NM, LOC1, 'острів'),
            'pagu': ('Pag', PLACE, LOC1, 'Паг (острів)'),
            'žene': ('žena', NF, NOMM, 'жінка'),
            'već': ('već', ADV, None, 'вже'),
            'stoljećima': ('stoljeće', NN, INSM + ' — «століттями»', 'століття'),
            'rade': ('raditi', VI, P3M, 'працювати; робити'),
            'čipku': ('čipka', NF, ACC1, 'мереживо'),
            'ručni': ('ručni rad', MW, 'частина виразу «ručni rad»', 'ручна робота'),
            'rad': ('ručni rad', MW, 'частина виразу «ručni rad»', 'ручна робота'),
            'treba': ('trebati', VI, P3 + ': «treba igla» — потрібна голка', 'потребувати; бути потрібним'),
            'igla': ('igla', NF, None, 'голка'),
            'konac': ('konac', NM, None, 'нитка'),
            'puno': ('puno', 'прислівник «багато» + родовий', None, 'багато'),
            'strpljenja': ('strpljenje', NN, GEN1, 'терпіння'),
            'sinju': ('Sinj', PLACE, LOC1, 'Сінь (місто в Далмації)'),
            'svakog': ('svaki', 'займенник «кожен»', GEN1 + ', ч. р. «svakog kolovoza» — щороку в серпні', 'кожен'),
            'kolovoza': ('kolovoz', NM, GEN1, 'серпень'),
            'održava': ('održavati', VI, P3 + '. «održava se» — відбувається', 'проводити; підтримувати'),
            'viteški': ('viteški turnir', MW, 'частина виразу «viteški turnir»', 'лицарський турнір'),
            'turnir': ('viteški turnir', MW, 'частина виразу «viteški turnir»', 'лицарський турнір'),
            'jahač': ('jahač', NM, None, 'вершник'),
            'konju': ('konj', NM, LOC1, 'кінь'),
            'mora': ('morati', VI, P3, 'мусити, бути зобов’язаним'),
            'kopljem': ('koplje', NN, INS1, 'спис'),
            'pogoditi': ('pogoditi', VP, None, 'влучити; вгадати'),
            'mali': ('mali', ADJ, None, 'малий'),
            'željezni': ('željezni', ADJ, None, 'залізний'),
            'prsten': ('prsten', NM, None, 'кільце; каблучка'),
            'sjeveru': ('sjever', NM, LOC1, 'північ'),
            'hrvatske': ('Hrvatska', PLACE, GEN1, 'Хорватія'),
            'majstori': ('majstor', NM, NOMM, 'майстер'),
            'licitare': ('licitar', NM, ACCM, 'ліцитар (розписаний медяник)'),
            'najčešće': ('često', ADV, 'найвищий ступінь: «najčešće» — найчастіше', 'часто'),
            'crvena': ('crven', ADJ, ACCM + ', с. р.', 'червоний'),
            'srca': ('srce', NN, ACCM, 'серце'),
            'slatkog': ('sladak', ADJ, GEN1 + ', с. р.', 'солодкий'),
            'tijesta': ('tijesto', NN, GEN1, 'тісто'),
            'takvo': ('takav', 'займенник «такий»', NOM + ', с. р.', 'такий'),
            'srce': ('srce', NN, None, 'серце'),
            'lijep': ('lijep', ADJ, None, 'гарний, красивий'),
            'poklon': ('poklon', NM, None, 'подарунок'),
            'slavoniji': ('Slavonija', PLACE, LOC1, 'Славонія'),
            'uz': ('uz', 'прийменник + знахідний відмінок', None, 'разом із; біля; уздовж'),
            'tamburicu': ('tamburica', NF, ACC1 + '. «uz tamburicu» — під тамбурицю', 'тамбуриця (струнний інструмент)'),
            'bećarac': ('bećarac', NM, None, 'бечарац (славонська пісня-жарт)'),
            'folklorne': ('folklorna skupina', MW, NOMM + '; частина виразу «folklorna skupina»', 'фольклорний ансамбль'),
            'skupine': ('folklorna skupina', MW, NOMM + '; частина виразу «folklorna skupina»', 'фольклорний ансамбль'),
            'narodnim': ('narodna nošnja', MW, LOCM + '; частина виразу «narodna nošnja»', 'народний костюм'),
            'nošnjama': ('narodna nošnja', MW, LOCM + '; частина виразу «narodna nošnja»', 'народний костюм'),
            'plešu': ('plesati', VI, P3M, 'танцювати'),
            'kolo': ('kolo', NN, None, 'коло (народний танець)'),
            'svijet': ('svijet', NM, None, 'світ'),
            'brzo': ('brzo', ADV, None, 'швидко'),
            'mijenja': ('mijenjati se', VI, P3, 'змінюватися'),
            'mladi': ('mladi', 'іменник, лише множина', None, 'молодь, молоді люди'),
            'uče': ('učiti', VI, P3M, 'вчити; вчитися'),
            'stare': ('star', ADJ, ACCM, 'старий, давній'),
            'plesove': ('ples', NM, ACCM, 'танець'),
            'tako': ('tako', ADV, None, 'так'),
            'hrvatska': ('Hrvatska', PLACE, None, 'Хорватія'),
            'čuva': ('čuvati', VI, P3, 'берегти'),
            'kulturnu': ('kulturna baština', MW, ACC1 + '; частина виразу «kulturna baština»', 'культурна спадщина'),
            'baštinu': ('kulturna baština', MW, ACC1 + '; частина виразу «kulturna baština»', 'культурна спадщина'),
        },
        questions=[
            ('Що таке нематеріальна спадщина?', 'Пісні, танці, знання і звичаї', ['Старі будівлі', 'Пісні, танці, знання і звичаї', 'Картини в музеї']),
            ('Що має зробити вершник на турнірі в Сіні?', 'Влучити списом у кільце', ['Приїхати першим', 'Перестрибнути стіну', 'Влучити списом у кільце']),
            ('Під який інструмент співають бечарац?', 'Під тамбурицю', ['Під тамбурицю', 'Під гітару', 'Без інструмента']),
        ],
        images=[
            dict(kind='picture', file='klapa-split.webp', title_hr='Klapa Žrnovnica u Splitu', title_ua='Клапа «Жрновниця» співає у Спліті, 2012 рік', year='2012',
                 alt_ua='Фото: чоловіки в темних костюмах стоять колом біля старої кам’яної стіни й співають; один тримає аркуш',
                 author='Silverije', source=WM, source_url=COMMONS + 'Klapa_Žrnovnica_u_Vestibulu,_Split_(Croatia).JPG',
                 license='CC BY-SA 3.0', license_url=CC + 'by-sa/3.0/', exercise='klapa'),
            dict(kind='picture', file='paska-cipka.webp', title_hr='Paška čipka', title_ua='Пазьке мереживо', year='2008',
                 alt_ua='Фото: кругла біла ажурна серветка з тонких ниток, візерунок — кола й трикутники',
                 author='SpeedyGonsales', source=WM, source_url=COMMONS + 'Paška_čipka.JPG',
                 license='CC BY-SA 3.0', license_url=CC + 'by-sa/3.0/', exercise='lace'),
            dict(kind='picture', file='sinjska-alka.webp', title_hr='Sinjska alka', title_ua='Сіньська алка, 2008 рік', year='2008',
                 alt_ua='Фото: вершник у давньому одязі скаче вулицею зі списом, обабіч стоять глядачі',
                 author='PJL', source=WM, source_url=COMMONS + 'Akar_1.jpg', license='CC BY 2.5', license_url=CC + 'by/2.5/'),
            dict(kind='picture', file='licitari.webp', title_hr='Licitarska srca i drugi licitari', title_ua='Ліцитарські серця та інші ліцитари, Етнографічний музей у Загребі', year='2009',
                 alt_ua='Фото: червоні фігурки з білими й жовтими візерунками — серця, вершник, чобіток, лялька — і намисто',
                 author='Roberta F.', source=WM, source_url=COMMONS + 'Licitarska_srca_Medvednica_Samobor_EMZ_300109.jpg',
                 license='CC BY-SA 3.0', license_url=CC + 'by-sa/3.0/', exercise='licitar'),
            dict(kind='picture', file='tamburica.webp', title_hr='Tamburice', title_ua='Тамбуриці: мала і велика', year='2019',
                 alt_ua='Фото: малий струнний інструмент із дерев’яним корпусом лежить на більшому',
                 author='Dejan Krsmanovic', source=WM, source_url=COMMONS + 'Tamburica_and_Cello_Tamburica_(2019-02-08_19.56.29_by_Dejan_Krsmanovic).jpg',
                 license='CC BY 2.0', license_url=CC + 'by/2.0/'),
        ],
        exercises={
            'klapa': ('f2fad734-fcce-5a69-9a3c-45cfeb319b2f', 'Як хорватською «а капела (без інструментів)»?', 'Подивіться на фото. Як співають ці чоловіки?', 'a cappella',
                      ['uz tamburicu', 'uz gitaru', 'uz klavir'], 'a cappella'),
            'lace': ('4fe89d3d-2bfb-581b-b482-1297a51eea7a', 'Що означає «ručni rad»?', 'Який ручний виріб на фото?', 'paška čipka',
                     ['licitar', 'narodna nošnja', 'tamburica'], 'paška čipka'),
            'licitar': ('06518c7c-cbf3-51e6-b537-da2647fe4cfb', 'Що означає «folklorna skupina»?', 'Що роблять із солодкого тіста й дарують?', 'licitar',
                        ['paška čipka', 'bećarac', 'tamburica'], 'licitar'),
        },
    ),
]

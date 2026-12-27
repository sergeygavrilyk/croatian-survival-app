"""
Модуль A0.13 «Učenje: prvi koraci»: два уроки географії — дані для scripts/gen_a0_geography.py.

Формат — як у scripts/curriculum_a0_study_data.py: vocab — нові слова (лема, переклад, частина мови, рід / вид, приклад);
known — слова, які вже є в словнику (переклад — зі знімка робочої бази чи TRANSLATIONS).
"""

DATE = '20270101'

# Точніший переклад слова зі словника (стара версія — у content_versions)
TRANSLATIONS = {
    'gora': ('гора (невисока, вкрита лісом)', None),
}

LESSONS = [
    dict(
        slug='countries', title=('Країни, столиці й народи', 'Zemlje, glavni gradovi i narodi'), situation='education',
        grammar='Особові займенники та дієслово BITI',
        objectives=['Сказати, хто звідки: Ona je Talijanka, iz Rima', 'Назвати країни Європи та їхні столиці', 'Назвати сусідні країни Хорватії'],
        vocab=[
            ('Turska', 'Туреччина', 'n', 'f', 'Ankara je glavni grad Turske.'),
            ('Švicarska', 'Швейцарія', 'n', 'f', 'Švicarska nema more, ali ima lijepa jezera.'),
            ('Velika Britanija', 'Велика Британія', 'ph', 'f', 'London je glavni grad Velike Britanije.'),
            ('Sjedinjene Američke Države', 'Сполучені Штати Америки', 'ph', 'f_pl', 'Moj brat živi u Sjedinjenim Američkim Državama.'),
            ('Crna Gora', 'Чорногорія', 'ph', 'f', 'Crna Gora je južno od Dubrovnika.'),
            ('Nijemac', 'німець', 'n', 'm', 'Naš susjed je Nijemac, iz Berlina.'),
            ('Njemica', 'німкеня', 'n', 'f', 'Moja kolegica je Njemica.'),
            ('Talijan', 'італієць', 'n', 'm', 'Marco je Talijan i dobro kuha.'),
            ('Talijanka', 'італійка', 'n', 'f', 'Ova Talijanka uči hrvatski.'),
            ('Poljak', 'поляк', 'n', 'm', 'Taj Poljak svako ljeto dolazi u Zadar.'),
            ('Poljakinja', 'полька', 'n', 'f', 'Moja prijateljica je Poljakinja, iz Krakova.'),
            ('Slovenac', 'словенець', 'n', 'm', 'Njezin muž je Slovenac.'),
            ('Slovenka', 'словенка', 'n', 'f', 'Slovenka iz Ljubljane radi u našem uredu.'),
            ('Englez', 'англієць', 'n', 'm', 'Je li on Englez ili Amerikanac?'),
            ('Engleskinja', 'англійка', 'n', 'f', 'Naša učiteljica je Engleskinja.'),
            ('Amerikanac', 'американець', 'n', 'm', 'Moj šef je Amerikanac.'),
            ('Amerikanka', 'американка', 'n', 'f', 'Amerikanka iz New Yorka stanuje pored nas.'),
            ('Europljanin', 'європеєць', 'n', 'm', 'Svaki Hrvat je i Europljanin.'),
            ('Europljanka', 'європейка', 'n', 'f', 'Ja sam Ukrajinka i Europljanka.'),
            ('susjedna zemlja', 'сусідня країна', 'ph', 'f', 'Slovenija je susjedna zemlja Hrvatske.'),
        ],
        known=['Češka', 'Slovačka', 'Rumunjska', 'Grčka'],
        scenes=[
            ('Хто звідки?', 'Tko je odakle?', [
                ('Daša', 'Bok! Ja sam Daša, Ukrajinka. Jesi li ti Nijemac?', 'Привіт! Я Даша, українка. Ти німець?'),
                ('Thomas', 'Nisam. Ja sam Englez, iz Velike Britanije. Moja žena je Njemica.', 'Ні. Я англієць, із Великої Британії. Моя дружина — німкеня.'),
                ('Daša', 'A tko je ona djevojka?', 'А хто та дівчина?'),
                ('Thomas', 'To je Giulia. Ona je Talijanka, iz Rima.', 'Це Джулія. Вона італійка, з Рима.'),
                ('Daša', 'Je li Piotr Poljak?', 'Пьотр — поляк?'),
                ('Thomas', 'Da, iz Varšave. Vi ste susjedi!', 'Так, із Варшави. Ви сусіди!'),
                ('Daša', 'Točno! Poljska je naša susjedna zemlja. A odakle je Ann?', 'Точно! Польща — наша сусідня країна. А звідки Енн?'),
                ('Thomas', 'Ona je Amerikanka, iz New Yorka.', 'Вона американка, з Нью-Йорка.'),
            ]),
            ('Гра «Столиці»', 'Igra „Glavni gradovi”', [
                ('Luka', 'Darja, koji je glavni grad Austrije?', 'Дар’є, яка столиця Австрії?'),
                ('Darja', 'Beč. A koji je glavni grad Grčke?', 'Відень. А яка столиця Греції?'),
                ('Luka', 'Atena! Koji je glavni grad Turske?', 'Афіни! Яка столиця Туреччини?'),
                ('Darja', 'Istanbul?', 'Стамбул?'),
                ('Luka', 'Nije. To je Ankara!', 'Ні. Це Анкара!'),
                ('Darja', 'Dobro. A koje su susjedne zemlje Hrvatske?', 'Добре. А які країни сусідні з Хорватією?'),
                ('Luka', 'Slovenija, Mađarska, Srbija, Bosna i Hercegovina i Crna Gora.', 'Словенія, Угорщина, Сербія, Боснія і Герцеговина й Чорногорія.'),
                ('Darja', 'Odlično, sve znaš!', 'Чудово, ти все знаєш!'),
            ]),
        ],
        fill=('Moja susjeda je ___, iz Berlina.', 'Njemica', ['Nijemac', 'Njemačka', 'Talijanka']),
        build=[('Чехія — сусідня країна Польщі.', 'Češka je susjedna zemlja Poljske.'), ('Ми з Великої Британії.', 'Mi smo iz Velike Britanije.')],
        listen=['A tko je ona djevojka?', 'Koji je glavni grad Turske?'],
        speak=[('Мій сусід — італієць.', 'Moj susjed je Talijan.'), ('Яка столиця Греції?', 'Koji je glavni grad Grčke?')],
        write=dict(
            situation='Подруга Ана питає, хто вчиться у вашій групі. Напишіть їй: хто ви, хто ще в групі (німець, полька, італієць…) і звідки ця людина.',
            points=[
                ('хто ви', [['ja sam'], ['ukrajin']]),
                ('хто ще в групі', [['nijem'], ['njemic'], ['talijan'], ['poljak'], ['sloven'], ['engle'], ['amerikan'], ['hrvat']]),
                ('звідки ця людина', [['iz=']]),
            ],
            hints=['ja sam Ukrajinka', 'ona je Poljakinja', 'on je Nijemac', 'iz Berlina'],
            models=['Bok, Ana! Ja sam Ukrajinka, a moja kolegica je Poljakinja, iz Krakova.',
                    'Bok! U grupi smo ja i Thomas. Ja sam Ukrajinac, a on je Nijemac, iz Berlina.'],
        ),
        mediation=dict(
            source='Dobro došli na tečaj!\nU grupi su Nijemac, Talijanka i dvije Poljakinje.\nUčiteljica je Hrvatica, iz Zadra.\nPrvi sat je u ponedjeljak u 18 sati.',
            friend='Що пишуть про мою нову групу? Хто там буде й коли перше заняття?',
            points=[('хто в групі', [['нім', 'італі', 'польк'], ['нім', 'італі', 'поляч']]), ('учителька — хорватка', [['хорват']]), ('перше заняття — понеділок, 18:00', [['понеділ']])],
            models=['У групі німець, італійка і дві польки. Учителька — хорватка із Задара. Перше заняття — у понеділок о 18:00.'],
        ),
    ),
    dict(
        slug='map', title=('Карта: море, гори, річки', 'Karta: more, gore i rijeke'), situation='education',
        grammar='Дешевше чи дорожче? Порівняння',
        objectives=['Показати на карті моря, гори й річки', 'Сказати, що найдовше й найвище: najduža rijeka, najviši vrh', 'Розповісти головне про Хорватію: річка, вершина, жупанії'],
        vocab=[
            ('zemljopis', 'географія', 'n', 'm', 'Danas u školi imamo zemljopis.'),
            ('karta svijeta', 'карта світу', 'ph', 'f', 'Na zidu je velika karta svijeta.'),
            ('globus', 'глобус', 'n', 'm', 'Djeca traže Hrvatsku na globusu.'),
            ('Jadransko more', 'Адріатичне море', 'ph', 'n', 'Zadar je grad na Jadranskom moru.'),
            ('zaljev', 'затока', 'n', 'm', 'Brod je u zaljevu.'),
            ('ušće', 'гирло (річки)', 'n', 'n', 'Ušće rijeke Neretve je na jugu Hrvatske.'),
            ('pustinja', 'пустеля', 'n', 'f', 'U pustinji je danju jako vruće.'),
            ('vulkan', 'вулкан', 'n', 'm', 'Etna je vulkan u Italiji.'),
            ('pokrajina', 'край, область (частина країни)', 'n', 'f', 'Slavonija je pokrajina na istoku Hrvatske.'),
            ('republika', 'республіка', 'n', 'f', 'Hrvatska je republika.'),
            ('površina', 'площа; поверхня', 'n', 'f', 'Površina otoka Paga je gotovo tristo kvadratnih kilometara.'),
            ('broj stanovnika', 'кількість населення', 'ph', 'm', 'Koliki je broj stanovnika Splita?'),
            ('ekvator', 'екватор', 'n', 'm', 'Na ekvatoru nema zime.'),
            ('najduža rijeka', 'найдовша річка', 'ph', 'f', 'Dunav je najduža rijeka u Europskoj uniji.'),
            ('najviši vrh', 'найвища вершина', 'ph', 'm', 'Hoverla je najviši vrh u Ukrajini.'),
        ],
        known=['ocean', 'gora', 'vrh', 'izvor', 'županija'],
        scenes=[
            ('Урок географії', 'Sat zemljopisa', [
                ('Učiteljica', 'Ovo je karta svijeta. Gdje je Hrvatska?', 'Це карта світу. Де Хорватія?'),
                ('Daša', 'Ovdje, u Europi. A ovo je Jadransko more.', 'Тут, у Європі. А це Адріатичне море.'),
                ('Učiteljica', 'Točno! Koji je ocean između Europe i Amerike?', 'Точно! Який океан між Європою й Америкою?'),
                ('Daša', 'Atlantski ocean.', 'Атлантичний океан.'),
                ('Učiteljica', 'Odlično. A gdje je ekvator?', 'Чудово. А де екватор?'),
                ('Daša', 'Na sredini. Vidim ga na globusu.', 'Посередині. Я бачу його на глобусі.'),
                ('Učiteljica', 'Kako se zove velika pustinja u Africi?', 'Як називається велика пустеля в Африці?'),
                ('Daša', 'Sahara. Volim zemljopis!', 'Сахара. Я люблю географію!'),
            ]),
            ('Найдовша й найвища', 'Najduža i najviši', [
                ('Daša', 'Marko, koja je najduža rijeka u Hrvatskoj?', 'Марку, яка найдовша річка в Хорватії?'),
                ('Marko', 'Sava. Izvor je u Sloveniji, a ušće u Srbiji.', 'Сава. Джерело — у Словенії, а гирло — у Сербії.'),
                ('Daša', 'A najviši vrh?', 'А найвища вершина?'),
                ('Marko', 'Dinara. Taj vrh je na granici, visok je 1831 metar.', 'Динара. Ця вершина на кордоні, її висота — 1831 метр.'),
                ('Daša', 'Koliko županija ima Hrvatska?', 'Скільки жупаній у Хорватії?'),
                ('Marko', 'Dvadeset, i još grad Zagreb.', 'Двадцять, і ще місто Загреб.'),
                ('Daša', 'A broj stanovnika?', 'А кількість населення?'),
                ('Marko', 'Gotovo četiri milijuna.', 'Майже чотири мільйони.'),
            ]),
        ],
        fill=('Sava je ___ rijeka u Hrvatskoj.', 'najduža', ['najduži', 'najduže', 'dug']),
        build=[('Де на карті Адріатичне море?', 'Gdje je na karti Jadransko more?'), ('Яка найвища вершина в Україні?', 'Koji je najviši vrh u Ukrajini?')],
        listen=['Vidim ga na globusu.', 'Koliko županija ima Hrvatska?'],
        speak=[('Це карта світу.', 'Ovo je karta svijeta.'), ('Яка найдовша річка в Хорватії?', 'Koja je najduža rijeka u Hrvatskoj?')],
        write=dict(
            situation='Даша готує розповідь про Україну. Напишіть їй головне: яка річка найдовша чи велика, яка вершина найвища і яке там море.',
            points=[
                ('річка', [['rijek'], ['dnjep']]),
                ('вершина', [['vrh'], ['hoverl']]),
                ('море', [['more'], ['moru'], ['mora']]),
            ],
            hints=['velika rijeka je Dnjepar', 'najviši vrh je Hoverla', 'Crno more', 'na jugu'],
            models=['Bok, Dašo! U Ukrajini je velika rijeka Dnjepar. Najviši vrh je Hoverla. Na jugu je Crno more.'],
        ),
        mediation=dict(
            source='Zadaća iz zemljopisa:\n1. Na karti svijeta nađite tri oceana.\n2. Napišite najdužu rijeku i najviši vrh u Hrvatskoj.\nRok je petak. Donesite globus!',
            friend='Це домашнє завдання мого сина? Що він має зробити й на коли?',
            points=[('знайти три океани на карті', [['океан']]), ('річка й вершина', [['річк', 'вершин'], ['річк', 'гор']]), ('п’ятниця', [['п’ятниц'], ["п'ятниц"]])],
            models=['Це завдання з географії. Треба знайти на карті світу три океани й написати, яка річка найдовша, а яка вершина найвища в Хорватії. Здати до п’ятниці й принести глобус.'],
        ),
    ),
]

N, V, NAME = 'іменник', 'дієслово', 'назва місця'
LOC, ACC = 'місцевий відмінок (де?), однина', 'знахідний відмінок (куди?), однина'
READING = [
    dict(
        code='RD-A0-030', type='message', title=('Листівка з дороги', 'Razglednica s puta'),
        body_hr=('Draga Darja!\nDanas sam u Beču. To je glavni grad Austrije.\nSutra idem u Budimpeštu, u Mađarsku. Tamo je rijeka Dunav.\n'
                 'U petak sam u Rimu. Italija ima more, planine i vulkane.\nMoj prijatelj Marco je Talijan, a njegova žena je Slovenka.\n'
                 'Vidimo se u nedjelju u Zagrebu!\nPozdrav, Maksim'),
        body_ua=('Дорога Дар’є!\nСьогодні я у Відні. Це столиця Австрії.\nЗавтра їду до Будапешта, в Угорщину. Там річка Дунай.\n'
                 'У п’ятницю я в Римі. В Італії є море, гори й вулкани.\nМій друг Марко — італієць, а його дружина — словенка.\n'
                 'Побачимося в неділю в Загребі!\nВітаю, Максим'),
        questions=[
            ('Де Максим сьогодні?', 'У Відні', ['У Відні', 'У Римі', 'У Загребі']),
            ('Хто Марко?', 'Італієць', ['Словенець', 'Італієць', 'Угорець']),
            ('Коли Максим буде в Загребі?', 'У неділю', ['Завтра', 'У п’ятницю', 'У неділю']),
        ],
        gloss=[
            ('draga', 'drag', 'прикметник', 'називний відмінок, жіночий рід (звертання)', 'дорогий; милий'),
            ('darja', 'Darja', 'ім’я (жіноче)', None, 'Дар’я'),
            ('danas', 'danas', 'прислівник', None, 'сьогодні'),
            ('sam', 'biti', V, 'теперішній час: я', 'бути; є'),
            ('u', 'u', 'прийменник: де? («u Beču») або куди? («u Mađarsku»)', None, 'у; в'),
            ('beču', 'Beč', NAME, LOC, 'Відень'),
            ('to', 'to', 'вказівний займенник', None, 'це, те'),
            ('je', 'biti', V, 'теперішній час: він / вона / воно', 'бути; є'),
            ('glavni', 'glavni grad', 'сталий вираз', 'частина виразу «glavni grad»', 'столиця'),
            ('grad', 'glavni grad', 'сталий вираз', 'частина виразу «glavni grad»', 'столиця'),
            ('austrije', 'Austrija', NAME, 'родовий відмінок (чого?), однина', 'Австрія'),
            ('sutra', 'sutra', 'прислівник', None, 'завтра'),
            ('idem', 'ići', f'{V}, недоконаний вид (що робити?)', 'теперішній час: я', 'іти; їхати'),
            ('budimpeštu', 'Budimpešta', NAME, ACC, 'Будапешт'),
            ('mađarsku', 'Mađarska', NAME, ACC, 'Угорщина'),
            ('tamo', 'tamo', 'прислівник', None, 'там; туди'),
            ('rijeka', 'rijeka', f'{N}, жіночий рід', None, 'річка'),
            ('dunav', 'Dunav', NAME, None, 'Дунай'),
            ('petak', 'petak', f'{N}, чоловічий рід', None, 'п’ятниця'),
            ('rimu', 'Rim', NAME, LOC, 'Рим'),
            ('italija', 'Italija', NAME, None, 'Італія'),
            ('ima', 'imati', V, 'теперішній час: він / вона / воно', 'мати'),
            ('more', 'more', f'{N}, середній рід', None, 'море'),
            ('planine', 'planina', f'{N}, жіночий рід', 'знахідний відмінок (що?), множина', 'гора'),
            ('i', 'i', 'сполучник', None, 'і; та'),
            ('vulkane', 'vulkan', f'{N}, чоловічий рід', 'знахідний відмінок (що?), множина', 'вулкан'),
            ('moj', 'moj', 'присвійний займенник', None, 'мій'),
            ('prijatelj', 'prijatelj', f'{N}, чоловічий рід', None, 'друг'),
            ('marco', 'Marco', 'ім’я (чоловіче)', None, 'Марко'),
            ('talijan', 'Talijan', f'{N}, чоловічий рід', None, 'італієць'),
            ('a', 'a', 'сполучник', None, 'а; і'),
            ('njegova', 'njegov', 'присвійний займенник', 'називний відмінок, жіночий рід', 'його'),
            ('žena', 'žena', f'{N}, жіночий рід', None, 'жінка; дружина'),
            ('slovenka', 'Slovenka', f'{N}, жіночий рід', None, 'словенка'),
            ('vidimo', 'vidimo se', 'сталий вираз', 'частина виразу «vidimo se»', 'побачимося'),
            ('se', 'vidimo se', 'сталий вираз', 'частина виразу «vidimo se»', 'побачимося'),
            ('nedjelju', 'nedjelja', f'{N}, жіночий рід', 'знахідний відмінок (коли? — u nedjelju), однина', 'неділя'),
            ('zagrebu', 'Zagreb', NAME, LOC, 'Загреб'),
            ('pozdrav', 'pozdrav', f'{N}, чоловічий рід', None, 'вітання'),
            ('maksim', 'Maksim', 'ім’я (чоловіче)', None, 'Максим'),
        ],
    ),
]

# Форма слова в діалозі → слово, яке вже вчили («*» — ім'я чи назва міста, вчити не треба)
FORMS = {
    **dict.fromkeys(('daša', 'darja', 'marko', 'thomas', 'giulia', 'piotr', 'ann', 'rima', 'varšave', 'new', 'yorka', 'beč', 'atena', 'ankara', 'istanbul',
                     'sahara', 'atlantski', 'sava', 'dinara', 'zagreb'), '*'),
    'sam': 'biti', 'jesi': 'biti', 'nisam': 'biti', 'je': 'biti', 'nije': 'biti', 'ste': 'biti', 'su': 'biti', 'velike': 'velika', 'britanije': 'britanija',
    'moja': 'moj', 'naša': 'naš', 'susjedi': 'susjed', 'austrije': 'austrija', 'grčke': 'grčka', 'turske': 'turska', 'koje': 'koji', 'koja': 'koji',
    'susjedne': 'susjedna', 'zemlje': 'zemlja', 'hrvatske': 'hrvatska', 'hrvatskoj': 'hrvatska', 'znaš': 'znati', 'europi': 'europa', 'europe': 'europa',
    'amerike': 'amerika', 'africi': 'afrika', 'sredini': 'sredina', 'vidim': 'vidjeti', 'ga': 'on', 'globusu': 'globus', 'zove': 'zvati', 'velika': 'velik',
    'volim': 'voljeti', 'sloveniji': 'slovenija', 'srbiji': 'srbija', 'granici': 'granica', 'taj': 'to', 'visok': 'visok', 'ima': 'imati',
    'županija': 'županija', 'milijuna': 'milijun', 'stanovnika': 'stanovnik',
}

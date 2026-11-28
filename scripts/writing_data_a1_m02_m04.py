"""
Письмо й переказ (§57, §58) у модулях A1.2–A1.4 · 2026-11-28 — по 2 вправи на урок (29 уроків).

Рішення власника 2026-11-07: «пілот підходить, додавай письмо й переказ у решту модулів A0 і A1».
Переказ до A1.10 — хорватське → українське (рішення 2026-11-05). Слова підказок — зі слів уроку.
Формат — як у партіях A0 (scripts/writing_data_a0_m02_m05.py). Генератор: python3 -B scripts/gen_writing.py a1_m02_m04.
"""

DATE = '20261128'
TITLE = 'модулі A1.2–A1.4'
LEVELS = {'A1'}
MEDIATION_SITUATION = 'Друг не знає хорватської. Перекажіть йому українською головне.'

REVIEW_NOTES = [
    'Урок 31: *presjedni na četvorku* — розмовне «четвірка» (трамвай № 4) природне для Загреба?',
    'Урок 30: *Ulaz za posjetitelje je straga* — *straga* чи краще *sa stražnje strane*?',
    'Урок 13: *Molim Vas kilogram trešanja* — природно в повідомленні продавчині на ринку?',
]

LESSONS = {
    # ------------------------------------------------------------------ A1.2 Їжа й кухня
    'bb7bc159-cb40-5a8a-91b7-c6da05c6342a': dict(
        title='A1 урок 11 Що на сніданок?', level='A1',
        write=dict(
            situation='Ви ночуєте в Даші. Вона питає, що приготувати вам на сніданок. Напишіть, що ви хочете їсти і що пити.',
            points=[('що їсте', [['kajgan'], ['jaj'], ['zoben'], ['pahuljic'], ['tost'], ['zitaric'], ['namaz'], ['pekmez'], ['keks']]),
                    ('що п’єте', [['sok'], ['kav'], ['caj'], ['mlijek']])],
            hints=['kajgana', 'zobene pahuljice', 'tost s pekmezom', 'sok od naranče', 'molim te'],
            models=['Može kajgana i tost s pekmezom, molim te. I sok od naranče, ako imaš.',
                    'Ujutro jedem zobene pahuljice s jogurtom. Za piće — kava s mlijekom.']),
        mediation=dict(
            source='Doručak: 7 – 10 h\nKuhano jaje ili kajgana, tost, sirni namaz, žitarice.\nSok od naranče — 2 €.',
            friend='Що дають на сніданок? Сік безкоштовний?',
            points=[('яйце чи яєчня, тост, сирна паста, пластівці', [['яй'], ['яєчн'], ['тост']]),
                    ('сік — окремо, 2 €', [['2']])],
            models=['Сніданок з 7 до 10: варене яйце або яєчня, тост, сирна паста й пластівці. Апельсиновий сік — окремо, 2 євро.'])),
    '0c19643d-57ff-5030-820f-ba330833ea88': dict(
        title='A1 урок 12 Список покупок у супермаркеті', level='A1',
        write=dict(
            situation='Даша йде в супермаркет і питає, що купити для вас. Напишіть короткий список: борошно, олія, сіль і дві консерви.',
            points=[('борошно', [['brasn']]), ('олія', [['ulj']]), ('сіль', [['sol']]), ('консерви', [['konzerv']])],
            hints=['popis za kupovinu', 'brašno', 'ulje', 'sol', 'konzerva', 'tegla'],
            models=['Popis za kupovinu: brašno, ulje, sol i dvije konzerve tune. Hvala!']),
        mediation=dict(
            source='Odjel mliječnih proizvoda je na kraju, pored smrznute hrane.\nKolica su ispred ulaza, za kovanicu od 1 €.',
            friend='Де тут молочне? І де взяти візок?',
            points=[('молочне — у кінці, біля замороженого', [['кінц'], ['кінець']]),
                    ('візки — перед входом, за монету', [['вход'], ['монет']])],
            models=['Молочний відділ у кінці, біля замороженої їжі. Візки — перед входом, треба монета в 1 євро.'])),
    '46a89cf5-41e0-50a2-99b1-f4e66a5ff146': dict(
        title='A1 урок 13 Ринок на тиждень: скільки чого?', level='A1',
        write=dict(
            situation='Продавчиня з ринку приймає замовлення в месенджері. Напишіть їй: хочете кілограм черешень, одну диню '
                      'і пучок петрушки.',
            points=[('черешні', [['tresanj'], ['tresnj']]), ('диня', [['dinj']]), ('петрушка', [['persin']]),
                    ('скільки', [['kil'], ['vezic'], ['jedn']])],
            hints=['kilogram', 'trešnje', 'jedna dinja', 'vezica peršina', 'sezonsko voće'],
            models=['Dobar dan! Molim Vas kilogram trešanja, jednu dinju i vezicu peršina. Doći ću u subotu ujutro.']),
        mediation=dict(
            source='Domaće smokve — 4 €/kg\nTikvice i patlidžani — 2 €/kg\nPeršin: vezica 1 €',
            friend='Почім інжир? А кабачки?',
            points=[('інжир — 4 € за кг', [['інжир', '4']]), ('кабачки — 2 € за кг', [['кабач', '2']])],
            models=['Домашній інжир — 4 євро за кілограм, а кабачки й баклажани — по 2 євро.'])),
    'ae33e31a-f937-5305-908e-3d957df15f6a': dict(
        title='A1 урок 14 У м’ясника й на рибному ринку', level='A1',
        write=dict(
            situation='Ви хочете на вихідні рибу. Напишіть у рибний магазин: чи є сьогодні свіжа дорада, і попросіть її почистити.',
            points=[('дорада', [['orad']]), ('свіжа', [['svjez']]), ('почистити', [['ocist']])],
            hints=['svjež', 'orada', 'brancin', 'očistiti', 'file'],
            models=['Dobar dan! Imate li danas svježe orade? Molim dvije, i možete li ih očistiti?']),
        mediation=dict(
            source='Danas svježe: srdele 5 €/kg, lignje 14 €/kg.\nPileća prsa — akcija 7 €/kg.',
            friend='Що сьогодні свіже? Курка по акції?',
            points=[('свіжі сардини й кальмари', [['сардин'], ['кальмар']]),
                    ('куряче філе — акція, 7 € за кг', [['7']])],
            models=['Сьогодні свіжі сардини по 5 євро і кальмари по 14 за кілограм. Куряче філе — по акції, 7 євро.'])),
    '1e8c2d0e-28f6-5873-aa9f-5d0ad2567fb8': dict(
        title='A1 урок 15 У кафе й пекарні', level='A1',
        write=dict(
            situation='Ви в пекарні біля роботи. Напишіть колезі: що берете собі, і спитайте, що взяти їй — може, каву з собою?',
            points=[('що берете собі', [['burek'], ['kifl'], ['pit'], ['krafn'], ['strudl'], ['perec']]),
                    ('кава з собою', [['kav', 'van']]),
                    ('що взяти їй', [['tebi'], ['ti=']])],
            hints=['burek sa sirom', 'kifla', 'kava za van', 'što da uzmem tebi?'],
            models=['Uzimam burek sa sirom. Što da uzmem tebi? Kavu za van?']),
        mediation=dict(
            source='Kava za van — 1,50 €\nTopla čokolada — 2,50 €\nPopust 10 % prije 9 sati',
            friend='Скільки коштує кава з собою? Є знижки?',
            points=[('кава з собою — 1,50 €', [['1', '50'], ['півтора']]),
                    ('до 9:00 знижка 10 %', [['знижк', '9'], ['знижк', 'дев']])],
            models=['Кава з собою — 1,50 євро. До 9-ї ранку — знижка 10 %.'])),
    '213ab10f-63a4-5e1c-8b2e-156c433de874': dict(
        title='A1 урок 16 Посуд і сервірування', level='A1',
        write=dict(
            situation='У вас будуть гості, і Даша питає, що принести. Напишіть: потрібні келихи для вина й серветки, '
                      'а стіл ви накриєте самі.',
            points=[('келихи для вина', [['cas']]), ('серветки', [['salvet']]), ('стіл накриєте ви', [['postav']])],
            hints=['čaše za vino', 'salvete', 'stolnjak', 'postaviti stol', 'pribor za jelo'],
            models=['Trebaju mi čaše za vino i salvete. Stol ću postaviti ja.']),
        mediation=dict(
            source='Molimo goste da nakon jela odnesu pladanj i posuđe na pult.',
            friend='Що написано на стіні в їдальні?',
            points=[('після їжі віднести піднос і посуд', [['піднос'], ['таці'], ['тацю']]),
                    ('на стійку', [['стійк'], ['прилав']])],
            models=['Просять після їжі віднести піднос і посуд на стійку.'])),
    '3e652232-866b-5edf-ac05-d61ee7a325fe': dict(
        title='A1 урок 17 Готуємо вдома: рецепт', level='A1',
        write=dict(
            situation='Подруга просить ваш рецепт смаженої картоплі. Напишіть 2–3 кроки: почисти, наріж, посоли, смаж на олії.',
            points=[('почистити', [['ogul']]), ('нарізати', [['narez'], ['rez'], ['nasjeck']]), ('посолити', [['posol']]),
                    ('смажити', [['prz']])],
            hints=['oguliti', 'narezati', 'posoliti', 'pržiti', 'maslinovo ulje', 'zatim'],
            models=['Oguli krumpir i nareži ga na kockice. Zatim ga posoli i prži na maslinovom ulju.']),
        mediation=dict(
            source='Pećnicu zagrijte na 180 °C. Kolač pecite 40 minuta.',
            friend='На скільки градусів нагріти духовку і скільки пекти?',
            points=[('180 градусів', [['180']]), ('40 хвилин', [['40']])],
            models=['Нагріти духовку до 180 градусів і пекти 40 хвилин.'])),
    '17fcd38a-e295-5849-9ba3-1ef240c6be78': dict(
        title='A1 урок 18 Готуємо суп', level='A1',
        write=dict(
            situation='Ви зварили суп для сусідки по квартирі, яка захворіла. Напишіть їй: суп у каструлі в холодильнику, '
                      'перед їжею його треба закип’ятити.',
            points=[('суп', [['juh']]), ('у каструлі', [['lonc'], ['lonac']]),
                    ('закип’ятити', [['zakuh'], ['prokuh'], ['zagrij'], ['podgrij']])],
            hints=['juha', 'lonac', 'poklopac', 'zakuhati', 'rezanci'],
            models=['Juha s rezancima je u loncu u hladnjaku. Samo je zakuhaj prije jela.']),
        mediation=dict(
            source='Kockicu za juhu otopite u 1 l vruće vode. Kuhajte 5 minuta.',
            friend='Як зробити цей бульйон?',
            points=[('кубик — в 1 л гарячої води', [['1', 'вод'], ['літр']]), ('варити 5 хвилин', [['5']])],
            models=['Кубик розчинити в 1 л гарячої води й варити 5 хвилин.'])),
    '5e4a1c56-3931-58bb-81af-cb598966da77': dict(
        title='A1 урок 19 Столик на двох: бронювання', level='A1',
        write=dict(
            situation='Напишіть у ресторан: хочете забронювати столик на чотирьох у суботу на 20:00, якщо можна — біля вікна, '
                      'на ваше прізвище.',
            points=[('на чотирьох', [['cetvero'], ['cetiri'], ['4']]), ('субота', [['subot']]), ('20:00', [['20'], ['osam']]),
                    ('на ваше прізвище', [['ime']])],
            hints=['rezervirati', 'stol za četvero', 'uz prozor', 'na ime', 'u subotu'],
            models=['Dobar dan, možete li rezervirati stol za četvero za subotu u 20 sati? Ako može, stol uz prozor. '
                    'Na ime Kovalenko.']),
        mediation=dict(
            source='Poštovani, vaša rezervacija za petak u 19 h je potvrđena. Molimo javite ako kasnite više od 15 minuta.',
            friend='Що відповів ресторан?',
            points=[('бронювання на п’ятницю на 19:00 підтвердили', [['19']]),
                    ('попередити, якщо запізнимося більш ніж на 15 хв', [['15'], ['запізн']])],
            models=['Бронювання на п’ятницю на 19:00 підтвердили. Просять попередити, якщо запізнимося більше ніж на 15 хвилин.'])),
    '6af82dd3-beb1-54cf-9c1b-44ec3cb12a35': dict(
        title='A1 урок 20 Алергія і смаки', level='A1',
        write=dict(
            situation='Колега кличе вас на день народження. Напишіть їй заздалегідь: у вас алергія на горіхи і ви не переносите '
                      'лактозу.',
            points=[('алергія', [['alergi']]), ('горіхи', [['orah'], ['oras'], ['kikiriki']]), ('лактоза', [['laktoz']])],
            hints=['alergija na', 'orasi', 'kikiriki', 'ne podnosim', 'laktoza', 'bez glutena'],
            models=['Bok! Samo da znaš — alergična sam na orahe i ne podnosim laktozu.',
                    'Imam alergiju na orahe i kikiriki, a ne podnosim ni laktozu.']),
        mediation=dict(
            source='Sastav: brašno, šećer, jaja, maslac, lješnjaci.\nMože sadržavati tragove kikirikija.',
            friend='У мене алергія на арахіс. Мені можна це печиво?',
            points=[('там фундук', [['фундук'], ['горіх']]), ('можуть бути сліди арахісу', [['слід', 'арахіс']])],
            models=['Краще не треба: там фундук, і можуть бути сліди арахісу.'])),
    '2c192d05-f259-53b6-a6ec-55ebfb25ec01': dict(
        title='A1 урок 21 Обід на роботі', level='A1',
        write=dict(
            situation='Об 11:30 ви йдете обідати. Напишіть колезі: ідете на обід у їдальню, сьогодні рагу — спитайте, '
                      'чи піде вона з вами.',
            points=[('обід', [['gablec'], ['marend'], ['ruc']]), ('їдальня', [['menz']]),
                    ('чи піде з вами', [['ides li'], ['hoces li'], ['sa mnom'], ['s nama']])],
            hints=['gablec', 'menza', 'varivo', 'pauza za ručak', 'ideš li sa mnom?'],
            models=['Idem na gablec u menzu. Danas je varivo od graha. Ideš li sa mnom?']),
        mediation=dict(
            source='Dnevni meni — 8 €\nPohana piletina, pire krumpir, mahune\nDostava hrane do 14 h',
            friend='Що сьогодні в обідньому меню і скільки коштує?',
            points=[('8 €', [['8']]), ('курка в паніровці, пюре, стручкова квасоля', [['пюре'], ['кур']])],
            models=['Обід дня — 8 євро: курка в паніровці, картопляне пюре і стручкова квасоля.'])),

    # ------------------------------------------------------------------ A1.3 Покупки
    '9a979d32-2f4b-5127-bc22-7292763c7de4': dict(
        title='A1 урок 22 Подобається чи ні?', level='A1',
        write=dict(
            situation='Даша надіслала фото нової сукні й питає: «Sviđa li ti se?» Відповідайте: подобається чи ні і чому.',
            points=[('подобається чи ні', [['svid'], ['obozav']]),
                    ('чому', [['jer'], ['stil'], ['elegant'], ['moder'], ['staromod'], ['lezer'], ['boj'], ['uzor'], ['prediv'],
                              ['groz'], ['ruz']])],
            hints=['sviđa mi se', 'ne sviđa mi se', 'elegantan', 'moderan', 'staromodan', 'stil'],
            models=['Jako mi se sviđa! Elegantna je, a boja ti super stoji.',
                    'Iskreno, ne sviđa mi se baš. Malo je staromodna.']),
        mediation=dict(
            source='Predivna fotografija! Obožavam tvoj stil, a kaput ti odlično stoji.',
            friend='Що вона написала під моїм фото?',
            points=[('їй дуже подобається твій стиль', [['стил']]), ('пальто дуже пасує', [['пальт']])],
            models=['Пише, що фото чудове, їй дуже подобається твій стиль, а пальто тобі дуже пасує.'])),
    'c8297811-44ed-55a2-8cb5-d1bd9b8a6a73': dict(
        title='A1 урок 23 Одяг на сезон', level='A1',
        write=dict(
            situation='Даша питає, що взяти на зимові вихідні в горах. Напишіть: візьми шапку, рукавиці, шарф і зимові чоботи.',
            points=[('шапка', [['kap']]), ('рукавиці', [['rukavic']]), ('чоботи', [['cizm']])],
            hints=['kapa', 'rukavice', 'šal', 'zimske čizme', 'ponesi'],
            models=['Ponesi kapu, rukavice, šal i zimske čizme. Tamo je jako hladno!']),
        mediation=dict(
            source='Sutra kiša cijeli dan. Djeca neka ponesu kabanicu i nepromočive čizme.',
            friend='Що написала вчителька в чат класу?',
            points=[('завтра цілий день дощ', [['дощ']]), ('дітям — дощовик і непромокальні чоботи', [['дощовик'], ['плащ']])],
            models=['Завтра цілий день дощ. Дітям треба дати дощовик і непромокальні чоботи.'])),
    '7fb1b6e5-93b4-5776-b82b-25e7769fd32d': dict(
        title='A1 урок 24 У приміряльні: розмір і фасон', level='A1',
        write=dict(
            situation='Нові штани задовгі. Напишіть кравчині: штани задовгі, попросіть їх укоротити і спитайте, коли буде готово.',
            points=[('штани', [['hlac'], ['nogavic']]), ('вкоротити', [['skrat']]), ('коли готово', [['kada'], ['kad'], ['gotov']])],
            hints=['hlače', 'preduge', 'skratiti', 'nogavice', 'kada će biti gotove?'],
            models=['Dobar dan! Hlače su mi preduge. Možete li ih skratiti? Kada će biti gotove?']),
        mediation=dict(
            source='Ova jakna je tijesna u ramenima. Probajte veći broj — L.',
            friend='Що каже продавчиня?',
            points=[('куртка тісна в плечах', [['тісн']]), ('приміряти більший розмір L', [['l='], ['більш']])],
            models=['Каже, що куртка тісна в плечах, і радить приміряти більший розмір — L.'])),
    '9ba8e62a-83fd-5b08-9e01-760bc0f7219f': dict(
        title='A1 урок 25 Дрогерія й косметика', level='A1',
        write=dict(
            situation='Партнер іде в дрогерію. Напишіть йому список: шампунь, гель для душу, крем від сонця і пральний засіб.',
            points=[('шампунь', [['sampon']]), ('гель для душу', [['gel']]), ('крем від сонця', [['krem', 'sun']]),
                    ('пральний засіб', [['deterdzent']])],
            hints=['šampon', 'gel za tuširanje', 'krema za sunčanje', 'deterdžent', 'omekšivač'],
            models=['Kupi mi, molim te, šampon, gel za tuširanje, kremu za sunčanje i deterdžent.']),
        mediation=dict(
            source='Krema za osjetljivu i suhu kožu. Ne nanositi oko očiju.',
            friend='Цей крем мені підійде? У мене суха шкіра.',
            points=[('для чутливої й сухої шкіри', [['сух']]), ('не наносити навколо очей', [['оч']])],
            models=['Так, це крем для чутливої й сухої шкіри. Тільки не наноси навколо очей.'])),
    '86d268a5-7193-53c5-955b-cf6cc69116f1': dict(
        title='A1 урок 26 Прикраси й подарунки', level='A1',
        write=dict(
            situation='У Даші день народження, і колеги скидаються на подарунок. Напишіть у чат: пропонуєте купити срібний браслет '
                      'або подарунковий сертифікат.',
            points=[('браслет або сертифікат', [['narukvic'], ['poklon bon']]), ('срібний', [['srebr']]),
                    ('пропозиція', [['predlaz'], ['sto kazete'], ['moze']])],
            hints=['poklon', 'srebrna narukvica', 'poklon bon', 'predlažem', 'zamotati'],
            models=['Predlažem da Daši kupimo srebrnu narukvicu ili poklon bon. Što kažete?']),
        mediation=dict(
            source='Poklon možemo besplatno zamotati. Zamjena moguća 14 dana uz račun.',
            friend='Що каже продавець? А якщо їй не сподобається?',
            points=[('безкоштовно запакують', [['безкошт']]), ('обміняти — 14 днів з чеком', [['14']])],
            models=['Подарунок безкоштовно запакують. Якщо не сподобається, обміняти можна протягом 14 днів з чеком.'])),
    '7042ff57-9a20-514a-ab80-71b6f63579f7': dict(
        title='A1 урок 27 Яка краща? Порівнюємо товари', level='A1',
        write=dict(
            situation='Друг вибирає між двома куртками й питає вашої поради. Напишіть: перша дешевша, але друга якісніша й міцніша; '
                      'ви б узяли другу.',
            points=[('дешевша', [['jeftinij']]), ('якісніша / міцніша', [['kvalitetnij'], ['trajnij'], ['bolj']]),
                    ('яку б узяли', [['uzel'], ['uzeo'], ['kupil'], ['kupio'], ['odabr']])],
            hints=['jeftiniji', 'kvalitetniji', 'trajniji', 'bolji', 'ja bih uzeo / uzela'],
            models=['Prva je jeftinija, ali druga je kvalitetnija i trajnija. Ja bih uzela drugu.']),
        mediation=dict(
            source='Model A: 79 €, jamstvo 1 godina.\nModel B: 99 €, jamstvo 3 godine, tiši.',
            friend='Яка різниця між цими двома?',
            points=[('A — 79 €, гарантія рік', [['79']]), ('B — 99 €, гарантія 3 роки', [['99']]), ('B тихіша', [['тихіш']])],
            models=['Модель A коштує 79 євро, гарантія рік. Модель B — 99 євро, але гарантія 3 роки, і вона тихіша.'])),
    '6a7b0f42-510b-521e-9cc0-f77b2659d838': dict(
        title='A1 урок 28 Повернення товару', level='A1',
        write=dict(
            situation='Чайник, який ви купили минулого тижня, не працює. Напишіть у магазин: він несправний, чек є; '
                      'хочете заміну або повернення грошей.',
            points=[('не працює', [['ne radi'], ['neisprav'], ['pokvar']]), ('чек є', [['racun']]),
                    ('заміна або гроші', [['zamjen'], ['povrat'], ['novac'], ['novca']])],
            hints=['neispravan', 'pokvario se', 'račun', 'zamjena', 'povrat novca', 'originalno pakiranje'],
            models=['Poštovani, prošli tjedan sam kupio kuhalo za vodu, ali ne radi. Imam račun. '
                    'Mogu li dobiti zamjenu ili povrat novca?']),
        mediation=dict(
            source='Povrat robe: 30 dana, u originalnom pakiranju, s etiketom i računom.',
            friend='Можна повернути сукню? Я вже зрізала бирку…',
            points=[('30 днів', [['30']]), ('потрібні упаковка, бирка й чек', [['бирк'], ['етикет']])],
            models=['Повернути можна протягом 30 днів, але тільки в упаковці, з биркою й чеком. Без бирки, мабуть, не приймуть.'])),
    '91d4c9b3-c9a8-5e94-8691-6683835c375b': dict(
        title='A1 урок 29 Покупки в інтернеті', level='A1',
        write=dict(
            situation='Ваше замовлення № 4521 досі не прийшло. Напишіть у службу підтримки інтернет-магазину: замовлення не прийшло, '
                      'спитайте, де посилка.',
            points=[('замовлення', [['narudzb']]), ('не прийшло', [['nije', 'stig'], ['nisam', 'prim'], ['jos', 'nije']]),
                    ('де посилка', [['gdje'], ['posiljk']])],
            hints=['narudžba', 'pošiljka', 'još nije stigla', 'praćenje pošiljke', 'paketomat'],
            models=['Poštovani, moja narudžba br. 4521 još nije stigla. Možete li provjeriti gdje je pošiljka?']),
        mediation=dict(
            source='Vaša pošiljka je u paketomatu na Trgu bana Jelačića. Kod za otvaranje: 7319. Rok preuzimanja: 3 dana.',
            friend='Що прийшло в SMS? Де моя посилка?',
            points=[('у поштоматі на площі Бана Єлачича', [['поштомат'], ['пакетомат'], ['єлачич']]), ('код 7319', [['7319']]),
                    ('забрати за 3 дні', [['3']])],
            models=['Посилка в поштоматі на площі Бана Єлачича. Код — 7319, забрати треба протягом 3 днів.'])),

    # ------------------------------------------------------------------ A1.4 Транспорт
    '12012395-7359-503b-89c9-ee1807f89d6b': dict(
        title='A1 урок 30 Куди йдемо? Kamo чи gdje?', level='A1',
        write=dict(
            situation='Даша пише: «Gdje si? Kamo ideš poslije?» Відповідайте: де ви зараз і куди йдете потім.',
            points=[('де ви зараз', [['sam u'], ['sam na'], ['sam kod'], ['na poslu'], ['u gradu'], ['kod kuce']]),
                    ('куди йдете', [['idem'], ['idemo'], ['svratit'], ['otic']])],
            hints=['kamo', 'gdje', 'idem u / na', 'svratiti', 'poslije'],
            models=['Sad sam u trgovini, a poslije idem kući.',
                    'Na poslu sam. Poslije ću svratiti do pekare pa idem kući.']),
        mediation=dict(
            source='Ulaz za posjetitelje je straga. Ne ulazite kroz garažu!',
            friend='Куди нам заходити?',
            points=[('вхід для відвідувачів — ззаду', [['ззаду'], ['позаду'], ['з іншого бок']]),
                    ('не через гараж', [['гараж']])],
            models=['Вхід для відвідувачів — ззаду. Через гараж заходити не можна.'])),
    '0ef458c5-53cf-530a-99cf-4ccd6e0132e5': dict(
        title='A1 урок 31 У трамваї й автобусі: проїзний', level='A1',
        write=dict(
            situation='Друг уперше їде до вас трамваєм. Напишіть: сідай на трамвай 6, на Головному вокзалі пересядь, '
                      'не забудь прокомпостувати квиток.',
            points=[('трамвай 6', [['6']]), ('пересісти', [['presjed']]), ('прокомпостувати квиток', [['ponist']])],
            hints=['tramvaj broj', 'presjesti', 'poništiti kartu', 'dnevna karta', 'aplikacija'],
            models=['Uđi u tramvaj broj 6, na Glavnom kolodvoru presjedni na četvorku i ne zaboravi poništiti kartu.']),
        mediation=dict(
            source='Kartu poništite odmah nakon ulaska.\nMjesta za starije osobe i trudnice.',
            friend='Що написано біля дверей у трамваї?',
            points=[('квиток компостувати одразу після входу', [['компост'], ['одразу']]),
                    ('місця для літніх і вагітних', [['вагітн'], ['літн'], ['старш']])],
            models=['Квиток треба прокомпостувати одразу після входу. А ці місця — для літніх людей і вагітних.'])),
    'cae7a47d-7fb4-5b03-a8cc-5a0df2ccd92f': dict(
        title='A1 урок 32 Розклад поїздів', level='A1',
        write=dict(
            situation='Ви купили квитки до Спліта. Напишіть Даші: поїзд швидкий, відправляється о 7:10 з другої колії, вагон 3.',
            points=[('поїзд', [['vlak']]), ('о 7:10', [['7']]), ('колія', [['kolosije']]), ('вагон', [['vagon']])],
            hints=['brzi vlak', 'polazi u', 'kolosijek', 'vagon', 'rezervacija sjedala'],
            models=['Kupila sam karte za brzi vlak za Split. Polazi u 7:10 s drugog kolosijeka, vagon 3.']),
        mediation=dict(
            source='Obavijest: vlak za Rijeku polazi s kašnjenjem od 20 minuta, s kolosijeka 4.',
            friend='Що оголосили? Це про наш поїзд на Рієку?',
            points=[('запізнюється на 20 хв', [['20']]), ('з 4-ї колії', [['4']])],
            models=['Так, поїзд на Рієку відправляється із запізненням на 20 хвилин, з 4-ї колії.'])),
    'c1b32b15-8f3c-5f75-bba9-e831d544ec7b': dict(
        title='A1 урок 33 Міжміський автобус', level='A1',
        write=dict(
            situation='Напишіть автобусній компанії: чи є прямий автобус Загреб – Задар, скільки триває поїздка і чи можна взяти '
                      'велику валізу.',
            points=[('прямий автобус', [['izravn']]), ('скільки триває', [['traj']]), ('валіза', [['kofer'], ['prtljag']])],
            hints=['izravan', 'koliko traje', 'prtljažni prostor', 'kofer', 'presjedanje'],
            models=['Dobar dan, ima li izravni autobus Zagreb – Zadar? Koliko traje vožnja i mogu li ponijeti veliki kofer?']),
        mediation=dict(
            source='Autobus staje 15 minuta na odmorištu kod Gospića.\nPrtljaga u prtljažnom prostoru — 2 € po komadu.',
            friend='Буде зупинка? І за багаж треба платити?',
            points=[('зупинка 15 хв біля Госпича', [['15']]), ('багаж — 2 € за штуку', [['2']])],
            models=['Буде зупинка на 15 хвилин біля Госпича. За багаж у відсіку — 2 євро за кожну валізу.'])),
    '69ec0776-4f69-5f86-afac-6652234a7da5': dict(
        title='A1 урок 34 В аеропорту', level='A1',
        write=dict(
            situation='Друг везе вас в аеропорт. Напишіть йому: рейс о 6:30, у аеропорту треба бути о 4:30 через реєстрацію й багаж.',
            points=[('рейс', [['let'], ['avion']]), ('бути о 4:30', [['4']]), ('чому так рано', [['prijav'], ['prtljag']])],
            hints=['let', 'zračna luka', 'prijava za let', 'prtljaga', 'terminal'],
            models=['Let mi je u 6:30, pa moram biti u zračnoj luci već u 4:30 zbog prijave i prtljage.']),
        mediation=dict(
            source='Let za Varšavu kasni 2 sata. Izlaz za ukrcaj: B5.',
            friend='Що з нашим рейсом на Варшаву?',
            points=[('затримка на 2 години', [['2'], ['дві']]), ('вихід на посадку B5', [['b5']])],
            models=['Рейс на Варшаву затримується на 2 години. Вихід на посадку — B5.'])),
    '458ee6ec-31d1-5758-adef-03612626088a': dict(
        title='A1 урок 35 Таксі: адреса й багаж', level='A1',
        write=dict(
            situation='Напишіть у службу таксі: потрібне таксі завтра на 5:00 з адреси Ilica 25 в аеропорт, у вас дві великі валізи.',
            points=[('адреса', [['ilic']]), ('о 5:00', [['5']]), ('в аеропорт', [['zracn'], ['aerodrom']]),
                    ('валізи', [['kofer'], ['prtljag']])],
            hints=['naručiti taksi', 'kućni broj', 'zračna luka', 'kofer', 'prtljažnik'],
            models=['Trebam taksi sutra u 5 sati, Ilica 25, do zračne luke. Imam dva velika kofera.']),
        mediation=dict(
            source='Vozač stiže za 7 minuta. Bijela Škoda, ZG 1234-AB. Cijena vožnje: oko 25 €.',
            friend='Коли приїде таксі і скільки коштуватиме?',
            points=[('за 7 хв', [['7']]), ('біла «Шкода»', [['біл']]), ('близько 25 €', [['25']])],
            models=['Водій буде за 7 хвилин, біла «Шкода» ZG 1234-AB. Поїздка — приблизно 25 євро.'])),
    '0b04119b-4d38-5d99-8237-caa95fdcfd95': dict(
        title='A1 урок 36 Велосипед і самокат', level='A1',
        write=dict(
            situation='Ви взяли велосипед напрокат, і проколося колесо. Напишіть у прокат: шина проколота, скажіть, де ви, '
                      'і попросіть допомогти.',
            points=[('шина проколота', [['probus']]), ('де ви', [['nalaz'], ['sam kod'], ['sam na'], ['sam u']]),
                    ('допомога', [['pomo']])],
            hints=['probušen', 'guma', 'kotač', 'napumpati', 'nalazim se kod'],
            models=['Dobar dan, imam probušenu gumu na biciklu. Nalazim se kod Jaruna. Možete li mi pomoći?']),
        mediation=dict(
            source='Biciklisti, pažljivo! Na ovoj stazi vozite najviše 15 km/h. Pješaci imaju prednost.',
            friend='Що написано на табличці на доріжці?',
            points=[('не більше 15 км/год', [['15']]), ('пішоходи мають перевагу', [['пішох']])],
            models=['Їхати обережно, не більше 15 км/год. Пішоходи мають перевагу.'])),
    'd6ca64d8-4c71-5936-a930-51e400f5681d': dict(
        title='A1 урок 37 Заправка й паркування', level='A1',
        write=dict(
            situation='Ви позичали машину в Даші. Напишіть їй: ви залили повний бак, а машина стоїть на парковці в зоні 2 '
                      'біля вокзалу.',
            points=[('залили повний бак', [['natoc'], ['gorivo'], ['benzin'], ['rezervoar']]),
                    ('де машина', [['parkir'], ['zon']])],
            hints=['natočiti', 'pun rezervoar', 'bezolovni benzin', 'parkirno mjesto', 'zona'],
            models=['Natočila sam pun rezervoar benzina. Auto je parkiran u zoni 2 kod kolodvora.']),
        mediation=dict(
            source='Zona 1: najdulje 2 sata, 1,60 €/h.\nPlaćanje SMS-om ili na automatu.',
            friend='Скільки тут можна стояти і як платити?',
            points=[('максимум 2 години', [['2']]), ('1,60 € за годину', [['1', '60']]), ('SMS або автомат', [['sms'], ['автомат']])],
            models=['Тут максимум 2 години, 1,60 євро за годину. Платити можна через SMS або в автоматі.'])),
    '06f927cf-f38c-51b5-a1f9-696698ad23fb': dict(
        title='A1 урок 38 На автомагістралі', level='A1',
        write=dict(
            situation='Ви запізнюєтеся на зустріч. Напишіть колезі: на автомагістралі затор через аварію, будете на 30 хвилин пізніше.',
            points=[('затор', [['kolon'], ['zastoj'], ['guzv']]), ('аварія', [['nesrec'], ['sudar']]),
                    ('запізнення', [['kasn'], ['30']])],
            hints=['kolona', 'zastoj', 'prometna nesreća', 'autocesta', 'kasnit ću'],
            models=['Na autocesti je kolona zbog prometne nesreće. Kasnit ću oko 30 minuta.']),
        mediation=dict(
            source='Radovi na cesti! Ograničenje brzine 60 km/h. Izlaz Karlovac zatvoren.',
            friend='Що на тому знаку? Нам же на з’їзд Карловац.',
            points=[('ремонт, обмеження 60 км/год', [['60']]), ('з’їзд Карловац закритий', [['закрит']])],
            models=['Там ремонт дороги, обмеження швидкості 60 км/год. І з’їзд на Карловац закритий.'])),
    'cd5db261-a421-511d-8100-f86bf2335bbe': dict(
        title='A1 урок 39 В автосервісі', level='A1',
        write=dict(
            situation='Напишіть механіку: на панелі горить лампочка, а мотор дивно звучить; спитайте, коли можна привезти машину.',
            points=[('горить лампочка', [['lampic']]), ('дивний звук мотора', [['zvuk'], ['zvuc'], ['motor']]),
                    ('коли привезти', [['kada'], ['kad'], ['termin']])],
            hints=['lampica', 'motor', 'čudan zvuk', 'servis', 'kada mogu doći?'],
            models=['Dobar dan, na autu svijetli lampica, a motor čudno zvuči. Kada mogu dovesti auto na servis?']),
        mediation=dict(
            source='Popravak: zamjena akumulatora i brisača — 145 €. Auto je gotov sutra poslije 12 h.',
            friend='Що вони написали? Скільки коштує?',
            points=[('замінять акумулятор і двірники', [['акумулятор']]), ('145 €', [['145']]), ('готово завтра після 12', [['завтра']])],
            models=['Замінять акумулятор і двірники — 145 євро. Машина буде готова завтра після 12-ї.'])),
}

"""
Письмо й переказ (§57, §58) у модулях A1.5–A1.7 · 2026-11-28 — по 2 вправи на урок (26 уроків).

Рішення власника 2026-11-07: «пілот підходить, додавай письмо й переказ у решту модулів A0 і A1».
Переказ до A1.10 — хорватське → українське (рішення 2026-11-05). Слова підказок — зі слів уроку.
Генератор: python3 -B scripts/gen_writing.py a1_m05_m07.
"""

DATE = '20261128'
TITLE = 'модулі A1.5–A1.7'
LEVELS = {'A1'}
MEDIATION_SITUATION = 'Друг не знає хорватської. Перекажіть йому українською головне.'

REVIEW_NOTES = [
    'Урок 64: *Uđi u e-Građane* — так кажуть, чи краще *Prijavi se u sustav e-Građani*?',
    'Урок 64: *vjerodajnica* у тексті про e-Građani — зрозуміле слово для A1, чи замінити на *način prijave*?',
]

LESSONS = {
    # ------------------------------------------------------------------ A1.5 Житло
    '278947e3-ae50-5818-abd7-7f07b8ab5c44': dict(
        title='A1 урок 40 Шукаю квартиру: оголошення', level='A1',
        write=dict(
            situation='Напишіть агенції нерухомості: вас цікавить трикімнатна квартира з оголошення; спитайте, чи є в будинку ліфт '
                      'і коли можна подивитися квартиру.',
            points=[('трикімнатна квартира', [['trosob']]), ('чи є ліфт', [['dizal']]),
                    ('коли подивитися', [['pogled'], ['razgled'], ['vidjet']])],
            hints=['trosoban stan', 'dizalo', 'balkon', 'useljiv', 'kada mogu pogledati?'],
            models=['Poštovani, zanima me trosoban stan iz oglasa. Ima li zgrada dizalo i kada mogu pogledati stan?']),
        mediation=dict(
            source='Novogradnja, useljivo odmah. Polog: dvije najamnine. Kućni ljubimci nisu dopušteni.',
            friend='Можна з собакою? І яка застава?',
            points=[('з тваринами не можна', [['тварин']]), ('застава — дві місячні оплати', [['дв'], ['2']])],
            models=['Новобудова, заїжджати можна одразу. Але з тваринами не можна, а застава — дві місячні оплати.'])),
    '3ea9520d-2baa-56b2-aa85-402e3e3ecb9b': dict(
        title='A1 урок 41 Мій район: що поруч?', level='A1',
        write=dict(
            situation='Друг переїжджає у ваш район і питає, що поруч. Напишіть: навпроти будинку — магазин, а поблизу — парк '
                      'з лавками і спортивний центр.',
            points=[('магазин', [['ducan'], ['trgovin']]), ('парк', [['park']]), ('спортивний центр', [['sport']])],
            hints=['nasuprot', 'u blizini', 'dućan', 'klupa', 'sportski centar', 'pješačka zona'],
            models=['Nasuprot zgrade je dućan, a u blizini su park s klupama i sportski centar.']),
        mediation=dict(
            source='Kvart je miran i siguran, ali ulica je prometna. Do stare jezgre — 10 minuta pješice.',
            friend='Як тобі район? Далеко до центру?',
            points=[('тихий і безпечний', [['безпеч'], ['тих'], ['спокій']]),
                    ('вулиця жвава', [['жвав'], ['багато машин'], ['рух']]),
                    ('до старого міста 10 хв пішки', [['10']])],
            models=['Район тихий і безпечний, але вулиця жвава. До старого міста — 10 хвилин пішки.'])),
    'de93d3ab-6769-5daf-9560-8858285a8136': dict(
        title='A1 урок 42 Меблі для квартири', level='A1',
        write=dict(
            situation='Ви купили комод у меблевому магазині. Напишіть їм: коли можуть доставити комод і чи можуть його зібрати.',
            points=[('доставити', [['dostav']]), ('комод', [['komod']]), ('зібрати', [['sklop'], ['montir']])],
            hints=['dostaviti', 'komoda', 'montirati', 'sklopiti', 'naslonjač'],
            models=['Dobar dan, kada možete dostaviti komodu? Možete li je i montirati?']),
        mediation=dict(
            source='Prodajem ugaonu garnituru, malo korištenu, 200 €. Preuzimanje u Sesvetama.',
            friend='Що за диван продають? Скільки?',
            points=[('кутовий диван', [['кутов']]), ('200 €', [['200']]), ('забирати в Сесветах', [['сесвет']])],
            models=['Продають кутовий диван, мало вживаний, за 200 євро. Забирати в Сесветах.'])),
    '23f3aad6-4447-5b75-9dd1-891773457f7e': dict(
        title='A1 урок 43 Переїзд', level='A1',
        write=dict(
            situation='Напишіть у фірму з переїздів: ви переїжджаєте в суботу, потрібен фургон і двоє працівників, '
                      'є кілька крихких речей.',
            points=[('субота', [['subot']]), ('фургон', [['kombi']]), ('крихкі речі', [['lomljiv']])],
            hints=['selidba', 'seliti se', 'kombi', 'lomljivo', 'kartonske kutije'],
            models=['Dobar dan, selim se u subotu. Trebam kombi i dva radnika. Imam i nekoliko lomljivih stvari.']),
        mediation=dict(
            source='Kutije zatvorite ljepljivom trakom. Na lomljive stvari napišite: OPREZ!',
            friend='Що каже фірма? Як пакувати?',
            points=[('закрити коробки скотчем', [['скотч'], ['стрічк']]), ('на крихких написати «ОБЕРЕЖНО»', [['обережн']])],
            models=['Коробки закрити скотчем, а на коробках з крихкими речами написати «ОБЕРЕЖНО!».'])),
    'b69a8cca-4918-562f-8ae5-22f8d7ba2f76': dict(
        title='A1 урок 44 Рахунки й комунальні послуги', level='A1',
        write=dict(
            situation='Прийшов рахунок за воду. Напишіть орендодавцю: хто його платить — ви чи він, і до якого числа?',
            points=[('рахунок за воду', [['racun', 'vod']]), ('хто платить', [['tko', 'plac']]), ('до якого числа', [['rok'], ['do kad']])],
            hints=['račun za vodu', 'rok plaćanja', 'trajni nalog', 'režije', 'tko plaća?'],
            models=['Poštovani, stigao je račun za vodu. Tko ga plaća, Vi ili ja? I do kada je rok plaćanja?']),
        mediation=dict(
            source='OPOMENA: račun za odvoz smeća nije plaćen. Platite do 15. 3. da izbjegnete troškove.',
            friend='Що це за лист?',
            points=[('нагадування: не оплачено вивіз сміття', [['смітт']]), ('сплатити до 15 березня', [['15']])],
            models=['Це нагадування: рахунок за вивіз сміття не оплачений. Треба заплатити до 15 березня.'])),
    '8fc3399d-0405-5517-9358-d3ad6308d860': dict(
        title='A1 урок 45 Щось не працює', level='A1',
        write=dict(
            situation='Напишіть орендодавцю: кран у ванній капає, а злив у раковині забитий; попросіть прислати сантехніка.',
            points=[('кран капає', [['slavin'], ['kap']]), ('злив забитий', [['zacep'], ['odvod']]),
                    ('сантехнік', [['vodoinstalater']])],
            hints=['slavina kapa', 'začepljen', 'odvod', 'vodoinstalater', 'domar'],
            models=['Poštovani, slavina u kupaonici kapa, a odvod u umivaoniku je začepljen. Možete li poslati vodoinstalatera?']),
        mediation=dict(
            source='Pregorio je osigurač na drugom katu. Električar dolazi oko 17 sati.',
            friend='Чому немає світла?',
            points=[('перегорів запобіжник', [['запобіжн'], ['пробк']]), ('електрик прийде близько 17:00', [['17']])],
            models=['На другому поверсі перегорів запобіжник. Електрик прийде близько 17:00.'])),
    'dd2c0f3c-19f2-5c73-b448-a0631cd97e69': dict(
        title='A1 урок 46 Дрібний ремонт', level='A1',
        write=dict(
            situation='Напишіть сусідові: попросіть позичити дриль і драбину на суботу; пообіцяйте повернути того ж дня.',
            points=[('позичити', [['posud']]), ('дриль', [['busilic']]), ('драбина', [['ljestv']])],
            hints=['posuditi', 'bušilica', 'ljestve', 'čekić', 'vratit ću'],
            models=['Bok, susjede! Možeš li mi posuditi bušilicu i ljestve u subotu? Vratit ću ih isti dan.']),
        mediation=dict(
            source='Zid ličiti u dva sloja. Između slojeva pričekajte 4 sata.',
            friend='Що написано на банці з фарбою?',
            points=[('фарбувати у два шари', [['шар']]), ('між шарами чекати 4 години', [['4']])],
            models=['Фарбувати у два шари, а між шарами чекати 4 години.'])),
    '62b118f9-a5e0-587b-82f8-39de181ddeba': dict(
        title='A1 урок 47 Опалення, холод і спека', level='A1',
        write=dict(
            situation='Напишіть орендодавцю: радіатор у спальні не гріє, а на стіні з’явилася пліснява.',
            points=[('радіатор не гріє', [['radijator']]), ('пліснява', [['plijes']])],
            hints=['radijator', 'ne grije', 'plijesan', 'vlaga', 'prozračiti'],
            models=['Poštovani, radijator u spavaćoj sobi ne grije, a na zidu se pojavila plijesan.']),
        mediation=dict(
            source='Grijanje se uključuje 15. listopada. Molimo stanare da redovito prozračuju stanove.',
            friend='Коли ввімкнуть опалення?',
            points=[('15 жовтня', [['15']]), ('просять регулярно провітрювати', [['провітр']])],
            models=['Опалення ввімкнуть 15 жовтня. І просять регулярно провітрювати квартири.'])),
    'a42b9121-2ec0-5064-909b-f59f315b3c4a': dict(
        title='A1 урок 48 Новий сусід', level='A1',
        write=dict(
            situation='У ваш будинок переїхав новий сусід. Напишіть йому записку: привітайте з переїздом, назвіться '
                      'і скажіть, щоб звертався, якщо щось треба.',
            points=[('привітання', [['dobrodosl']]), ('хто ви', [['zovem'], ['ja sam']]),
                    ('звертайтеся', [['pokucaj'], ['javi'], ['slobodno']])],
            hints=['dobrodošli', 'zovem se', 'susjed', 'slobodno pokucajte', 'ako nešto trebate'],
            models=['Dobrodošli u zgradu! Ja sam Olena iz stana 5. Ako nešto trebate, slobodno pokucajte.']),
        mediation=dict(
            source='Dragi susjedi, u subotu slavim rođendan. Ispričavam se ako bude glasno do 23 h!',
            friend='Що за записка на дверях ліфта?',
            points=[('у суботу день народження', [['народжен']]), ('вибачається, якщо буде гучно до 23:00', [['23']])],
            models=['Сусід пише, що в суботу святкує день народження, і заздалегідь вибачається, якщо буде гучно до 23:00.'])),
    'f296bc84-8059-5981-a5b9-9d4531627e18': dict(
        title='A1 урок 49 Правила будинку', level='A1',
        write=dict(
            situation='Хтось залишає сміття біля контейнера. Напишіть у чат будинку: попросіть не залишати сміття, '
                      'сортувати відходи й дотримуватися тиші вночі.',
            points=[('сміття біля контейнера', [['smec'], ['otpad']]), ('сортувати', [['razvrst'], ['reciklir']]),
                    ('тиша вночі', [['nocni mir'], ['tiho']])],
            hints=['otpad', 'kontejner', 'reciklaža', 'noćni mir', 'poštovati', 'kućni red'],
            models=['Dragi susjedi, molim da ne ostavljate smeće pored kontejnera i da razvrstavate otpad. '
                    'I poštujmo noćni mir, hvala!']),
        mediation=dict(
            source='Kućni red: noćni mir od 22 do 6 h. Bicikli se ne smiju ostavljati u stubištu.',
            friend='Що тут у правилах будинку?',
            points=[('тиша з 22:00 до 6:00', [['22']]), ('велосипеди не лишати на сходах', [['велосипед']])],
            models=['Тиша вночі — з 22:00 до 6:00. І велосипеди не можна залишати на сходах.'])),

    # ------------------------------------------------------------------ A1.6 Робота
    'b369f01f-4a84-57b4-98cb-150d236f4d7f': dict(
        title='A1 урок 50 Професії: хто де працює', level='A1',
        write=dict(
            situation='Даша питає про вашу родину. Напишіть, ким і де працюєте ви і хтось із ваших рідних.',
            points=[('ким працюєте ви', [['radim kao'], ['po zanimanju'], ['radim u'], ['radim na']]),
                    ('ким працює хтось із рідних', [['moj'], ['moja'], ['muz'], ['zena'], ['brat'], ['sestr'], ['mam'], ['tat']])],
            hints=['radim kao', 'skladište', 'tvornica', 'medicinska sestra', 'po zanimanju sam'],
            models=['Radim kao skladištar u tvornici. Moja žena je medicinska sestra i radi u bolnici.']),
        mediation=dict(
            source='Tražimo njegovateljicu za dom za starije. Rad u smjenama, smještaj osiguran.',
            friend='Що за оголошення? Я ж доглядальниця.',
            points=[('шукають доглядальницю в будинок для літніх', [['доглядальниц']]), ('робота змінами', [['змін']]),
                    ('житло надають', [['житл']])],
            models=['Шукають доглядальницю в будинок для літніх людей. Робота змінами, житло надають.'])),
    'd813e9c0-2331-59d8-90f1-cea7e9a61c7d': dict(
        title='A1 урок 51 Мій робочий день', level='A1',
        write=dict(
            situation='Напишіть начальнику: сьогодні ви працюєте з дому, а звіт надішлете до 15:00.',
            points=[('з дому', [['od kuc']]), ('звіт', [['izvjest']]), ('до 15:00', [['15']])],
            hints=['rad od kuće', 'izvještaj', 'poslati', 'do 15 sati', 'dnevni sastanak'],
            models=['Dobro jutro, danas radim od kuće. Izvještaj ću poslati do 15 sati.']),
        mediation=dict(
            source='Dnevni sastanak sutra počinje u 8:30, ne u 9. Donesite izvještaje.',
            friend='Що написав шеф у чат?',
            points=[('нарада о 8:30, а не о 9', [['8']]), ('принести звіти', [['звіт']])],
            models=['Завтра щоденна нарада о 8:30, а не о 9-й. Треба принести звіти.'])),
    'c9b87882-5e31-5485-aea7-0169216466a8': dict(
        title='A1 урок 52 Шукаю роботу', level='A1',
        write=dict(
            situation='Напишіть роботодавцю за оголошенням: вас цікавить посада, резюме у вкладенні; спитайте про робочий час.',
            points=[('посада з оголошення', [['oglas'], ['radno mjesto'], ['posao']]), ('резюме', [['zivotopis']]),
                    ('робочий час', [['radno vrijeme'], ['satnic'], ['smjen'], ['uvjet']])],
            hints=['oglas za posao', 'životopis', 'prijaviti se', 'radno vrijeme', 'satnica'],
            models=['Poštovani, javljam se na oglas za posao skladištara. U privitku šaljem životopis. Kakvo je radno vrijeme?']),
        mediation=dict(
            source='Tražimo konobara/konobaricu. Uvjeti: iskustvo, osnovno znanje engleskog. Satnica 7 €.',
            friend='Що треба для цієї роботи? Скільки платять?',
            points=[('офіціант / офіціантка', [['офіціант']]), ('досвід і базова англійська', [['досвід']]),
                    ('7 € за годину', [['7']])],
            models=['Шукають офіціанта чи офіціантку. Треба досвід і базова англійська. Платять 7 євро за годину.'])),
    '92858dbe-ede1-5bc5-b80a-c796c5598019': dict(
        title='A1 урок 53 Співбесіда: де ви працювали?', level='A1',
        write=dict(
            situation='Підготуйтеся до співбесіди. Напишіть 1–2 речення: де ви працювали раніше і скільки років.',
            points=[('де працювали', [['radio'], ['radila']]), ('скільки років', [['godin']])],
            hints=['radio / radila sam', 'prethodni posao', 'iskustvo', 'godina', 'timski rad'],
            models=['Prije sam radila kao frizerka u Kijevu, pet godina. Imam iskustva i u timskom radu.',
                    'Tri godine sam radio kao skladištar u velikoj tvornici.']),
        mediation=dict(
            source='Hvala na razgovoru! Odluku ćemo vam javiti do petka.',
            friend='Що вони написали після співбесіди?',
            points=[('дякують за розмову', [['дяку']]), ("відповідь — до п'ятниці", [["п'ятниц"]])],
            models=['Дякують за співбесіду. Рішення повідомлять до п’ятниці.'])),
    '4d6f3498-2cc5-54a0-b4e4-c66add71ef12': dict(
        title='A1 урок 54 Договір і зарплата', level='A1',
        write=dict(
            situation='Вам пропонують роботу. Напишіть у відділ кадрів: договір строковий чи безстроковий, і коли виплата зарплати?',
            points=[('договір', [['ugovor']]), ('строковий чи безстроковий', [['odreden'], ['neodreden']]),
                    ('виплата зарплати', [['isplat'], ['plac']])],
            hints=['ugovor na određeno', 'ugovor na neodređeno', 'isplata plaće', 'probni rad', 'puno radno vrijeme'],
            models=['Poštovani, je li ugovor na određeno ili na neodređeno? I kada je isplata plaće?']),
        mediation=dict(
            source='Ugovor na određeno, 6 mjeseci. Probni rad: 1 mjesec. Isplata plaće do 15. u mjesecu.',
            friend='Що в договорі? Коли зарплата?',
            points=[('строковий, на 6 місяців', [['6']]), ('випробувальний термін — 1 місяць', [['випробуваль']]),
                    ('зарплата до 15-го', [['15']])],
            models=['Договір строковий, на 6 місяців. Випробувальний термін — 1 місяць. Зарплата — до 15-го числа.'])),
    '2c56a486-dbbb-5102-b7cb-754c59cf94c3': dict(
        title='A1 урок 55 Перший робочий день: як було?', level='A1',
        write=dict(
            situation='Даша питає: «Kako je bilo prvi dan?» Напишіть, як минув день: які колеги і хто вам усе показав.',
            points=[('як було', [['bilo'], ['bio'], ['bila']]), ('колеги', [['koleg'], ['tim'], ['ekip']]),
                    ('хто показав / пояснив', [['pokaza'], ['objasn'], ['mentor'], ['naucil'], ['naucio']])],
            hints=['bilo je', 'kolege', 'mentor', 'objasniti', 'naučiti', 'radna odjeća'],
            models=['Bilo je super! Kolege su jako dragi, a mentor mi je sve objasnio.']),
        mediation=dict(
            source='Prvi dan: dođite u 7:45 na recepciju. Radnu odjeću i zaštitnu opremu dobit ćete u svlačionici.',
            friend='Куди мені завтра йти і що взяти?',
            points=[('о 7:45 на рецепцію', [['7']]), ('одяг і захист дадуть у роздягальні', [['роздягальн'], ['дадуть']])],
            models=['Прийди о 7:45 на рецепцію. Робочий одяг і захисне спорядження дадуть у роздягальні.'])),
    '99088d92-0f0c-52c2-b51f-548d903fc9ef': dict(
        title='A1 урок 56 Правила на роботі', level='A1',
        write=dict(
            situation='Новий колега питає про правила. Напишіть: тут не можна курити, треба носити уніформу, '
                      'а про відпустку треба попереджати заздалегідь.',
            points=[('не можна курити', [['pusi'], ['pusen']]), ('уніформа', [['uniform']]), ('відпустка', [['dopust'], ['godisnj']])],
            hints=['ne smije se', 'moraš', 'zabrana pušenja', 'uniforma', 'najaviti dopust'],
            models=['Ovdje se ne smije pušiti. Moraš nositi uniformu, a dopust moraš najaviti unaprijed.']),
        mediation=dict(
            source='Zabranjen ulaz bez zaštitne kacige!',
            friend='Що написано на дверях складу?',
            points=[('без каски заходити не можна', [['каск'], ['шолом']])],
            models=['Без захисної каски заходити заборонено.'])),
    'e806dd39-4d38-5781-ad2d-949961dd95f9': dict(
        title='A1 урок 57 Дзвінок на роботу: я захворів', level='A1',
        write=dict(
            situation='Напишіть начальниці: ви захворіли, завтра не прийдете на роботу, а лікарняний надішлете, щойно отримаєте.',
            points=[('захворіли', [['razbol'], ['bolest'], ['prehlad']]), ('завтра не прийдете', [['necu doc'], ['ne mogu doc']]),
                    ('лікарняний', [['doznak'], ['bolovanj']])],
            hints=['razbolio / razboljela sam se', 'prehlađen', 'neću doći', 'doznaka', 'nadoknaditi'],
            models=['Poštovana, razboljela sam se i sutra neću doći na posao. Doznaku ću poslati čim je dobijem.']),
        mediation=dict(
            source='Dobar dan, ovdje tajnica dr. Jurić. Doktor danas ne radi. Ostavite poruku ili nazovite sutra.',
            friend='Ти дзвонила лікарю? Що там сказали?',
            points=[('лікар сьогодні не працює', [['не працю']]), ('залишити повідомлення або подзвонити завтра', [['завтра'], ['повідомл']])],
            models=['Секретарка сказала, що лікар сьогодні не працює. Можна залишити повідомлення або подзвонити завтра.'])),
    'ee016ba8-5160-581d-b440-1bcb7647173d': dict(
        title='A1 урок 58 В офісі', level='A1',
        write=dict(
            situation='Ваш принтер не друкує. Напишіть колезі й попросіть роздрукувати вашу презентацію — 10 примірників.',
            points=[('принтер не працює', [['pisac']]), ('роздрукувати', [['ispis']]), ('презентація', [['prezentacij']])],
            hints=['pisač', 'ispisati', 'skenirati', 'prezentacija', 'sala za sastanke'],
            models=['Moj pisač ne radi. Možeš li mi ispisati prezentaciju? Treba mi 10 primjeraka.']),
        mediation=dict(
            source='Sastanak u sali 2 u 11 h. Aparat za kavu ne radi — popravak sutra.',
            friend='Що написали в загальний чат?',
            points=[('нарада о 11:00 у залі 2', [['11']]), ('кавовий автомат не працює', [['кав']])],
            models=['Нарада о 11:00 у залі 2. А кавовий автомат не працює — полагодять завтра.'])),

    # ------------------------------------------------------------------ A1.7 Комп’ютер, телефон та інтернет
    '8e08a8e3-8969-52fc-bc82-5a403dd7ad35': dict(
        title='A1 урок 59 Комп’ютер і телефон', level='A1',
        write=dict(
            situation='Напишіть Даші: ваш телефон дуже повільний; ви вже його перезапустили й встановили оновлення, але не допомогло.',
            points=[('перезапустили', [['ponovno pokren']]), ('оновлення', [['azurir']]),
                    ('не допомогло', [['nije', 'pomo'], ['i dalje']])],
            hints=['ponovno pokrenuti', 'ažuriranje', 'instalirati', 'baterija', 'postavke'],
            models=['Mobitel mi je jako spor. Već sam ga ponovno pokrenula i instalirala ažuriranje, ali nije pomoglo.']),
        mediation=dict(
            source='Baterija: 5 %. Napunite uređaj.\nDostupno ažuriranje — instalirati sada?',
            friend='Що мені пише телефон?',
            points=[('батарея 5 % — зарядити', [['заряд']]), ('є оновлення — встановити?', [['оновлен']])],
            models=['Батарея — 5 %, треба зарядити. І є оновлення — питає, чи встановити зараз.'])),
    '31bbedca-4b51-5478-8513-df5cb996ffd9': dict(
        title='A1 урок 60 Магазин електроніки', level='A1',
        write=dict(
            situation='Напишіть у магазин електроніки: чи є у них бездротові навушники і захисне скло для телефону?',
            points=[('бездротові навушники', [['slusalic']]), ('захисне скло', [['zastitno stakl']])],
            hints=['bežične slušalice', 'zaštitno staklo', 'futrola', 'kabel', 'adapter'],
            models=['Dobar dan, imate li bežične slušalice i zaštitno staklo za mobitel?']),
        mediation=dict(
            source='Pametni sat — 129 €\nJamstvo: 2 godine. Kabel nije uključen.',
            friend='Скільки коштує годинник? Кабель є в комплекті?',
            points=[('129 €', [['129']]), ('гарантія 2 роки', [['гаранті']]), ('кабелю немає', [['кабел']])],
            models=['Годинник коштує 129 євро, гарантія 2 роки. Кабелю в комплекті немає.'])),
    '35203547-5f9a-5857-95a0-3a0d596f715d': dict(
        title='A1 урок 61 Мобільний зв’язок', level='A1',
        write=dict(
            situation='Напишіть мобільному оператору: хочете тариф з необмеженим інтернетом і перенести свій номер.',
            points=[('тариф', [['tarif']]), ('необмежений інтернет', [['neogranic']]), ('перенести номер', [['prijenos']])],
            hints=['tarifa', 'neograničeni podaci', 'prijenos broja', 'SIM kartica', 'roming'],
            models=['Dobar dan, želim tarifu s neograničenim mobilnim podacima i prijenos svog broja.']),
        mediation=dict(
            source='Potrošili ste 90 % paketa podataka. Dodatnih 5 GB — 3 €. Odgovorite DA.',
            friend='Що за SMS від оператора?',
            points=[('використано 90 % інтернету', [['90']]), ('ще 5 ГБ за 3 €', [['5']]), ('відповісти «DA»', [['da']])],
            models=['Ти використав 90 % інтернету. Ще 5 ГБ коштують 3 євро — треба відповісти «DA».'])),
    '71537166-9f48-503f-b564-3a4f99a192c5': dict(
        title='A1 урок 62 Електронна пошта й повідомлення', level='A1',
        write=dict(
            situation='Напишіть колезі: ви надіслали їй лист із файлом у вкладенні; попросіть переслати його шефу.',
            points=[('надіслали лист', [['posla']]), ('вкладення', [['privit']]), ('переслати', [['proslij']])],
            hints=['poslati', 'privitak', 'datoteka', 'proslijediti', 'predmet'],
            models=['Poslala sam ti mail s datotekom u privitku. Možeš li ga proslijediti šefu?']),
        mediation=dict(
            source='Vaš mail nije dostavljen: adresa primatelja ne postoji.',
            friend='Що це за відповідь прийшла на мій лист?',
            points=[('лист не доставлено', [['не доставл']]), ('такої адреси немає', [['не існу'], ['неправильн'], ['немає']])],
            models=['Лист не доставлено: такої адреси одержувача не існує.'])),
    'f355be7d-c423-5651-938e-71b8ca970a62': dict(
        title='A1 урок 63 Акаунт і пароль: я забув пароль', level='A1',
        write=dict(
            situation='Напишіть у службу підтримки: ви забули пароль, акаунт заблоковано, а код підтвердження не приходить.',
            points=[('забули пароль', [['zaboravi'], ['lozink']]), ('заблоковано', [['blokir']]), ('код не приходить', [['kod']])],
            hints=['zaboravio / zaboravila sam lozinku', 'blokiran', 'kod za potvrdu', 'resetirati', 'korisničko ime'],
            models=['Poštovani, zaboravio sam lozinku i račun mi je blokiran. Kod za potvrdu ne stiže.']),
        mediation=dict(
            source='Nikome ne šaljite kod za potvrdu. Banka od vas nikad neće tražiti lozinku.',
            friend='Мені пишуть, що треба надіслати код. А що тут написано?',
            points=[('нікому не надсилати код', [['нікому']]), ('банк ніколи не просить пароль', [['ніколи']])],
            models=['Тут написано: нікому не надсилай код підтвердження. Банк ніколи не просить пароль.'])),
    '953e12fb-a6f6-5ae5-aa7a-ebfe248d24da': dict(
        title='A1 урок 64 Онлайн-послуги: запис, оплата, e-Građani', level='A1',
        write=dict(
            situation='Друг питає, як записатися до лікаря онлайн. Напишіть: зайди в e-Građani з мобільним токеном і заповни форму.',
            points=[('e-Građani', [['gradan']]), ('мобільний токен', [['token']]), ('заповнити форму', [['obraz'], ['ispun']])],
            hints=['e-Građani', 'mobilni token', 'ispuniti obrazac', 'e-naručivanje', 'prijaviti se'],
            models=['Uđi u e-Građane s mobilnim tokenom i ispuni obrazac za e-naručivanje.']),
        mediation=dict(
            source='Za pristup sustavu e-Građani potrebna je vjerodajnica, npr. mobilni token banke.',
            friend='Що потрібно, щоб зайти в e-Građani?',
            points=[('потрібен, наприклад, мобільний токен банку', [['токен']])],
            models=['Потрібні дані для входу — наприклад, мобільний токен банку.'])),
    '4edd1556-f088-5d14-8f59-529b35747609': dict(
        title='A1 урок 65 Соцмережі', level='A1',
        write=dict(
            situation='Ви створили групу для батьків класу. Напишіть перший допис: привітайтеся, поясніть, для чого група, '
                      'і попросіть не ділитися фото дітей публічно.',
            points=[('привітання', [['dragi'], ['pozdrav'], ['bok']]), ('для чого група', [['grup']]),
                    ('не ділитися фото публічно', [['ne dijel'], ['javno']])],
            hints=['grupa', 'objava', 'dijeliti', 'javno', 'privatno'],
            models=['Dragi roditelji, ova grupa je za obavijesti o razredu. Molim vas, ne dijelite fotografije djece javno.']),
        mediation=dict(
            source='Vaš profil je sada privatan. Objave vide samo pratitelji.',
            friend='Що мені тепер пише соцмережа?',
            points=[('профіль приватний', [['приватн']]), ('дописи бачать лише підписники', [['підписник']])],
            models=['Твій профіль тепер приватний — дописи бачать лише підписники.'])),
}

"""
Письмо й переказ (§57, §58) у модулях A1.11–A1.13 · 2026-11-28 — по 2 вправи на урок (18 уроків).

Рішення власника 2026-11-07: «пілот підходить, додавай письмо й переказ у решту модулів A0 і A1».
Рішення 2026-11-05: переказ хорватське → українське до A1.10, **навпаки — з A1.11**: друг (не знає хорватської)
просить українською щось передати, людина пише хорватською (direction = ua_hr, перевірка — як у «Напишіть повідомлення»).
Текст для переказу (source_ua) — те, що просить друг. Генератор: python3 -B scripts/gen_writing.py a1_m11_m13.
"""

DATE = '20261128'
TITLE = 'модулі A1.11–A1.13'
LEVELS = {'A1'}
MEDIATION_SITUATION = 'Друг не знає хорватської. Передайте хорватською те, що він просить.'
UA_HR = 'ua_hr'

REVIEW_NOTES = [
    'Урок 99: *padobran je izumio jedan Hrvat, Faust Vrančić* — формулювання про винахід парашута (Vrančić описав *Homo volans*) — точне?',
    'Урок 97: *kitite božićno drvce* / *kititi bor* — що природніше?',
    'Урок 109: *Ona je iz Odese* — форма родового *Odese* (від *Odesa*) правильна?',
]

LESSONS = {
    # ------------------------------------------------------------------ A1.11 Хорватська культура
    'd9ef1de4-f4db-590e-bafd-474f84c8e03f': dict(
        title='A1 урок 94 Дубровник і Спліт: історія й архітектура', level='A1',
        write=dict(
            situation='Напишіть Даші про екскурсію Дубровником: що ви бачили і що сподобалося найбільше.',
            points=[('що бачили', [['zidin'], ['tvrdav'], ['samostan'], ['vrata'], ['toranj'], ['ulic']]),
                    ('що найбільше сподобалося', [['najvise'], ['svid']])],
            hints=['gradske zidine', 'tvrđava', 'samostan', 'srednjovjekovni', 'najviše mi se svidio'],
            models=['Danas smo bili u Dubrovniku. Vidjeli smo gradske zidine i tvrđavu Lovrijenac, '
                    'a najviše mi se svidio stari samostan.']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай, будь ласка, екскурсовода, коли починається екскурсія і скільки вона триває.',
            points=[('коли починається', [['kada', 'poc'], ['kad', 'poc'], ['u koliko']]), ('скільки триває', [['koliko', 'traj']])],
            hints=['kada počinje', 'koliko traje', 'razgled', 'turistički vodič', 'moja prijateljica pita'],
            models=['Oprostite, moja prijateljica pita kada počinje razgled grada i koliko traje.'])),
    'f1b2093d-9699-59af-92b9-ed7bdf7fad49': dict(
        title='A1 урок 95 Хорватська кухня', level='A1',
        write=dict(
            situation='Напишіть Даші: яка хорватська страва вам найбільше смакує, а яку ви ще хочете скуштувати.',
            points=[('що смакує', [['volim'], ['najbolj'], ['ukusn'], ['odlicn'], ['obozav']]),
                    ('страва', [['prsut'], ['sir'], ['sarm'], ['strukl'], ['fritul'], ['pek'], ['brudet'], ['pasticad'], ['cevap'],
                                ['kulen'], ['cobanac'], ['rizot'], ['kremsnit'], ['blitv']]),
                    ('що ще хочете скуштувати', [['probat'], ['jos nisam']])],
            hints=['najviše volim', 'specijalitet', 'probati', 'peka', 'štrukli', 'pašticada'],
            models=['Najviše volim štrukle i pašticadu. Još nisam probala peku — moramo zajedno!']),
        mediation=dict(
            direction=UA_HR,
            friend='Скажи офіціантові, що я не їм м’яса, і спитай, що вони можуть порадити.',
            points=[('не їсть м’яса', [['ne jede mes'], ['vegetarij']]), ('що порадять', [['preporuc'], ['predloz'], ['savjet']])],
            hints=['ne jede meso', 'bez mesa', 'što biste preporučili?', 'blitva', 'crni rižot'],
            models=['Moja prijateljica ne jede meso. Što biste joj preporučili?'])),
    '2fabcd03-324d-5355-b96e-022723fbeda7': dict(
        title='A1 урок 96 Хорватські звичаї', level='A1',
        write=dict(
            situation='Даша кличе вас на недільний обід до своєї бабусі. Відповідайте: подякуйте, скажіть, що прийдете, '
                      'і спитайте, чи треба там роззуватися.',
            points=[('подяка', [['hval']]), ('прийдете', [['doc'], ['dolaz'], ['rado']]), ('чи роззуватися', [['izut']])],
            hints=['hvala na pozivu', 'rado ću doći', 'izuti se', 'nedjeljni ručak', 'red je'],
            models=['Hvala na pozivu, rado ću doći! Trebam li se izuti kod bake?']),
        mediation=dict(
            direction=UA_HR,
            friend='Скажи господині від мене, що все дуже смачно, і подякуй за гостинність.',
            points=[('усе дуже смачно', [['ukusn'], ['fino']]), ('дякує за гостинність', [['hval', 'gost'], ['zahval', 'gost']])],
            hints=['jako je ukusno', 'zahvaljuje', 'gostoljubiv', 'domaćica', 'moja prijateljica kaže'],
            models=['Moja prijateljica kaže da je sve jako ukusno i zahvaljuje Vam na gostoljubivosti.'])),
    'f67bd38c-a41c-51df-b9c0-081737600fce': dict(
        title='A1 урок 97 Святкуємо: Різдво, Великдень', level='A1',
        write=dict(
            situation='Напишіть Даші привітання з Різдвом і спитайте, як вона святкує — чи піде на опівнічну месу.',
            points=[('привітання', [['sretan'], ['cestit']]), ('як святкує', [['kako'], ['ides li'], ['idete li'], ['polnoc']])],
            hints=['Sretan Božić', 'Sretan Uskrs', 'polnoćka', 'božićno drvce', 'okititi'],
            models=['Sretan Božić, Dašo! Kako slavite — idete li na polnoćku?']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай у сусідки, коли тут прикрашають ялинку — до Різдва чи на Святвечір?',
            points=[('коли прикрашають ялинку', [['kit', 'drvc'], ['kit', 'bor'], ['okit']])],
            hints=['kititi', 'božićno drvce', 'Badnjak', 'prije Božića', 'moja prijateljica pita'],
            models=['Moja prijateljica pita kada ovdje kitite božićno drvce — prije Božića ili na Badnjak?'])),
    '33c041a0-e71a-55c1-94c8-64941876c6d2': dict(
        title='A1 урок 98 Державні свята й неробочі дні', level='A1',
        write=dict(
            situation='Напишіть колезі: у четвер свято Тіла Христового, у п’ятницю ви берете вихідний — довгі вихідні; '
                      'спитайте, що планує вона.',
            points=[('свято', [['praznik'], ['tijelov'], ['neradn']]), ('довгі вихідні', [['produz'], ['slobodan dan']]),
                    ('що планує вона', [['planir'], ['sto ces'], ['kamo']])],
            hints=['državni praznik', 'neradni dan', 'produženi vikend', 'Tijelovo', 'Velika Gospa'],
            models=['U četvrtak je Tijelovo, a ja u petak uzimam slobodan dan. Produženi vikend! Što ti planiraš?']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай у магазині, чи вони працюють 15 серпня.',
            points=[('чи працюють', [['radite'], ['radi li'], ['otvoren']]), ('15 серпня', [['15'], ['velik', 'gosp']])],
            hints=['radite li', 'Velika Gospa', 'neradni dan', '15. kolovoza'],
            models=['Oprostite, radite li 15. kolovoza, na Veliku Gospu?'])),
    '5ae02c5f-7ba1-5b59-be71-f744d6e9b169': dict(
        title='A1 урок 99 Символи й винаходи', level='A1',
        write=dict(
            situation='Напишіть Даші, що ви дізналися: краватка — хорватський винахід, і ще один винахід хорватів.',
            points=[('краватка', [['kravat']]), ('винахід', [['izum']]), ('хорватський', [['hrvat']])],
            hints=['kravata', 'izum', 'izumitelj', 'tehnička olovka', 'padobran', 'nisam znao / znala'],
            models=['Nisam znala da je kravata hrvatski izum! I padobran je izumio jedan Hrvat, Faust Vrančić.']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай у продавчині, чи є краватки з шаховницею — я хочу подарунок татові.',
            points=[('чи є краватки', [['imate li', 'kravat'], ['ima li', 'kravat']]), ('з шаховницею', [['sahovnic']]),
                    ('подарунок татові', [['poklon'], ['dar']])],
            hints=['imate li', 'kravata', 'šahovnica', 'poklon za tatu'],
            models=['Dobar dan, imate li kravate sa šahovnicom? Moja prijateljica traži poklon za tatu.'])),
    'b026f1b1-879d-59b5-8506-ee99e128c9c1': dict(
        title='A1 урок 100 Фестивалі й карнавали', level='A1',
        write=dict(
            situation='Запросіть Дашу на карнавальну ходу в Рієці: коли, і скажіть, у кого ви перевдягнетеся.',
            points=[('карнавал', [['karneval'], ['maskar'], ['povork']]), ('коли', [['subot'], ['nedjelj'], ['veljac'], ['sutra']]),
                    ('костюм', [['kostim'], ['maskir'], ['prerus']])],
            hints=['karneval', 'maškare', 'povorka', 'kostim', 'maskirati se', 'gusar'],
            models=['Idemo u nedjelju na karnevalsku povorku u Rijeci? Ja ću se maskirati u gusara!']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай, о котрій починається хода і де краще стати, щоб усе бачити.',
            points=[('о котрій хода', [['kada', 'povork'], ['kad', 'povork'], ['koliko', 'povork']]), ('де краще стати', [['gdje']])],
            hints=['u koliko sati', 'povorka', 'počinje', 'gdje je najbolje stati'],
            models=['Oprostite, u koliko sati počinje povorka i gdje je najbolje stati da sve vidimo?'])),
    '8bb4331d-c7c0-5039-acf9-756684424039': dict(
        title='A1 урок 101 Казки й легенди', level='A1',
        write=dict(
            situation='Напишіть для дитини початок казки (2–3 речення): «Жили-були…», герой і чарівна істота.',
            points=[('початок казки', [['bilo jednom'], ['bio jednom'], ['bila jednom'], ['jednom davno']]),
                    ('герой', [['kraljevic'], ['kraljevn'], ['junak'], ['djevojc'], ['decak']]),
                    ('чарівна істота', [['vil'], ['zmaj'], ['vjestic'], ['carob'], ['div'], ['patulj']])],
            hints=['bio jednom jedan', 'kraljević', 'kraljevna', 'vila', 'zmaj', 'čarobni'],
            models=['Bio jednom jedan hrabri kraljević. U šumi je živio zmaj, a dobra vila mu je pomogla.']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай у бібліотекарки, чи є «Priče iz davnine» для дітей і чи можна взяти їх додому.',
            points=[('чи є книжка', [['imate li'], ['ima li']]), ('чи можна взяти додому', [['posud'], ['kuc']])],
            hints=['imate li', 'Priče iz davnine', 'posuditi', 'za djecu'],
            models=['Dobar dan, imate li «Priče iz davnine» za djecu? Možemo li ih posuditi?'])),

    # ------------------------------------------------------------------ A1.12 Сім’я й установи: школа, банк, документи
    '42c31cfb-8680-5450-8453-245f3abd475a': dict(
        title='A1 урок 102 Дитячий садок', level='A1',
        write=dict(
            situation='Напишіть виховательці: сьогодні дитину забере бабуся о 15:00, а запасний одяг ви поклали в шафку.',
            points=[('хто забере', [['pokup'], ['bak']]), ('о 15:00', [['15']]), ('запасний одяг', [['rezervn']])],
            hints=['pokupiti', 'dovesti', 'rezervna odjeća', 'odgojiteljica', 'ormarić'],
            models=['Poštovana, danas će Ivana pokupiti baka u 15 sati. Rezervnu odjeću sam stavila u ormarić.']),
        mediation=dict(
            direction=UA_HR,
            friend='Скажи виховательці, що мій син не їсть свинини, і спитай, чи можна йому інше меню.',
            points=[('не їсть свинини', [['svinjetin'], ['svinjsk']]), ('чи можна іншу страву', [['drug', 'jel'], ['drug', 'obrok'], ['zamjen']])],
            hints=['ne jede', 'svinjetina', 'drugo jelo', 'jelovnik'],
            models=['Njezin sin ne jede svinjetinu. Može li dobiti drugo jelo?'])),
    '7c8e16ec-03f3-55dd-a61a-fb59c2401692': dict(
        title='A1 урок 103 Школа: класи, уроки, розклад', level='A1',
        write=dict(
            situation='Напишіть класній керівничці: завтра донька не буде на першому уроці, бо в неї огляд у лікаря; '
                      'спитайте, яке домашнє завдання.',
            points=[('не буде на першому уроці', [['nece'], ['nije']]), ('чому', [['lijecnik'], ['doktor'], ['pregled'], ['zubar']]),
                    ('домашнє завдання', [['zadac']])],
            hints=['razrednica', 'školski sat', 'zadaća', 'neće biti', 'roditeljski sastanak'],
            models=['Poštovana razrednice, sutra Marta neće biti na prvom satu jer ima pregled kod liječnika. Koju zadaću imaju?']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай учительку, до котрої триває продовжений день і чи треба за нього платити.',
            points=[('до котрої', [['do kad'], ['do koliko'], ['kada zavrs']]), ('чи платити', [['plac'], ['plati'], ['kost']])],
            hints=['produženi boravak', 'do kada traje', 'plaća li se', 'koliko košta'],
            models=['Oprostite, do kada traje produženi boravak i plaća li se?'])),
    'e4904007-82bc-5759-89a9-05fb7a2c65c5': dict(
        title='A1 урок 104 Шкільне приладдя', level='A1',
        write=dict(
            situation='Напишіть партнерові список шкільного приладдя: пенал, гумка, лінійка і два зошити.',
            points=[('пенал', [['pernic']]), ('лінійка', [['ravnal']]), ('зошити', [['biljeznic']])],
            hints=['pernica', 'gumica', 'ravnalo', 'šiljilo', 'bilježnica', 'popis pribora'],
            models=['Za školu trebamo kupiti pernicu, gumicu, ravnalo i dvije bilježnice.']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай у продавчині, чи є шкільні рюкзаки зі знижкою.',
            points=[('шкільні рюкзаки', [['torb']]), ('зі знижкою', [['popust'], ['akcij'], ['snizen']])],
            hints=['školska torba', 'na popustu', 'imate li'],
            models=['Dobar dan, imate li školske torbe na popustu?'])),
    '11b565a4-1e2a-50d2-8d9d-c05e84371402': dict(
        title='A1 урок 105 Навчання й мовні курси', level='A1',
        write=dict(
            situation='Напишіть у мовну школу: хочете записатися на курс хорватської для початківців; спитайте, '
                      'коли тест рівня і скільки коштує курс.',
            points=[('записатися', [['upis']]), ('тест рівня', [['razin']]), ('скільки коштує', [['kost'], ['cijen']])],
            hints=['upisati se', 'početni tečaj', 'test razine', 'intenzivni tečaj', 'koliko košta'],
            models=['Poštovani, želim se upisati na početni tečaj hrvatskog. Kada je test razine i koliko košta tečaj?']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай, чи є вечірні заняття — я вдень працюю.',
            points=[('чи є вечірні заняття', [['vecer']]), ('вдень працює', [['radi'], ['posl']])],
            hints=['večernja nastava', 'imate li', 'radi preko dana'],
            models=['Imate li večernju nastavu? Moja prijateljica radi preko dana.'])),
    '1c468857-b9aa-5143-aa84-6ea02aa2443c': dict(
        title='A1 урок 106 Пошта і банкомат', level='A1',
        write=dict(
            situation='Напишіть партнерові: на пошті на нього чекає рекомендований лист; хай візьме повідомлення й посвідчення особи.',
            points=[('рекомендований лист', [['preporuc'], ['pism']]), ('повідомлення', [['obavijest']]),
                    ('документ', [['osobn'], ['iskaznic'], ['putovnic']])],
            hints=['preporučeno pismo', 'obavijest', 'pošta', 'paket', 'osobna iskaznica'],
            models=['Na pošti te čeka preporučeno pismo. Ponesi obavijest i osobnu iskaznicu.']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай на пошті, скільки коштує надіслати цей пакунок в Україну і скільки він буде їхати.',
            points=[('скільки коштує', [['koliko', 'kost']]), ('в Україну', [['ukrajin']]),
                    ('скільки їхатиме', [['koliko dugo'], ['koliko', 'traj'], ['kada', 'stig']])],
            hints=['koliko košta', 'slanje paketa', 'u Ukrajinu', 'koliko dugo putuje'],
            models=['Koliko košta slanje ovog paketa u Ukrajinu i koliko dugo putuje?'])),
    'fee5b77b-dc3b-5fd5-818a-c5496e95c23b': dict(
        title='A1 урок 107 У банку', level='A1',
        write=dict(
            situation='Напишіть у банк: хочете відкрити поточний рахунок; спитайте, які документи потрібні і яка щомісячна плата.',
            points=[('відкрити рахунок', [['otvor']]), ('документи', [['dokument'], ['osobn'], ['oib']]), ('плата', [['naknad']])],
            hints=['otvoriti račun', 'tekući račun', 'naknada', 'OIB', 'osobna iskaznica'],
            models=['Poštovani, želim otvoriti tekući račun. Koji su dokumenti potrebni i kolika je mjesečna naknada?']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай у банку, чи можна переказати гроші на рахунок в Україні і яка комісія.',
            points=[('переказ в Україну', [['ukrajin']]), ('яка комісія', [['naknad'], ['provizij']])],
            hints=['uplatiti', 'račun u Ukrajini', 'naknada', 'provizija'],
            models=['Može li se uplatiti novac na račun u Ukrajini i kolika je naknada?'])),
    'fe2839bc-fd72-5e8b-bc0e-937d48a90aa8': dict(
        title='A1 урок 108 Продовження перебування', level='A1',
        write=dict(
            situation='Ваш дозвіл на перебування скоро закінчується. Напишіть до установи: хочете подати на продовження; '
                      'спитайте, які документи потрібні.',
            points=[('дозвіл закінчується', [['istjec'], ['istice'], ['dozvol']]), ('продовження', [['produlj']]),
                    ('які документи', [['dokument']])],
            hints=['produljenje', 'privremeni boravak', 'istjecati', 'dokaz o smještaju', 'ovjereni prijevod'],
            models=['Poštovani, moja dozvola boravka uskoro istječe. Želim podnijeti zahtjev za produljenje. '
                    'Koji su dokumenti potrebni?']),
        mediation=dict(
            direction=UA_HR,
            friend='Спитай у нотаріуса, скільки коштує засвідчити копію паспорта.',
            points=[('скільки коштує', [['koliko', 'kost']]), ('засвідчити копію', [['ovjer'], ['presli']])],
            hints=['ovjera', 'preslika putovnice', 'javni bilježnik', 'koliko košta'],
            models=['Koliko košta ovjera preslike putovnice?'])),

    # ------------------------------------------------------------------ A1.13 Підсумок A1: моє життя в Хорватії
    'fc1baff0-0e48-5676-bd3c-47d88d31e582': dict(
        title='A1 урок 109 Розкажіть про себе', level='A1',
        write=dict(
            situation='Напишіть про себе для групи на мовному курсі: звідки ви, чим займаєтеся і яка ви людина.',
            points=[('звідки ви', [['dolaz'], ['iz ukrajin'], ['podrijetl'], ['rodom']]),
                    ('чим займаєтеся', [['radim'], ['struk'], ['struc'], ['zanimanj']]),
                    ('яка ви людина', [['strpljiv'], ['otvor'], ['pouzdan'], ['znatizelj'], ['komunikativ'], ['samostal'],
                                        ['samouvjer']])],
            hints=['dolazim iz', 'po struci sam', 'odrastao / odrasla sam', 'strpljiv', 'otvoren', 'pouzdan'],
            models=['Zovem se Olena i dolazim iz Ukrajine. Po struci sam računovođa, a sada radim u skladištu. '
                    'Mislim da sam strpljiva i pouzdana.']),
        mediation=dict(
            direction=UA_HR,
            friend='Познайом мене з нею: скажи, що я з Одеси, працюю медсестрою і тут уже рік.',
            points=[('з Одеси', [['odes']]), ('медсестра', [['sestr']]), ('тут уже рік', [['godin']])],
            hints=['ovo je moja prijateljica', 'iz Odese', 'medicinska sestra', 'već godinu dana'],
            models=['Ovo je moja prijateljica. Ona je iz Odese, radi kao medicinska sestra i ovdje je već godinu dana.'])),
    '4b2bf351-c5fc-57ca-9fd9-24fb8a4bfc0d': dict(
        title='A1 урок 110 Як усе почалося: мій перший рік', level='A1',
        write=dict(
            situation='Даша питає, як минув ваш перший рік у Хорватії. Напишіть 2–3 речення: що було важко, до чого звикли '
                      'і за чим сумуєте.',
            points=[('що було важко', [['tesk'], ['pocet']]), ('до чого звикли', [['navik'], ['snas'], ['snal']]),
                    ('за чим сумуєте', [['nedostaj']])],
            hints=['na početku', 'snaći se', 'naviknuti se', 'nedostaje mi', 'korak po korak'],
            models=['Na početku mi je bilo teško, ali korak po korak sam se snašla. Navikla sam se na mentalitet, '
                    'ali nedostaje mi obitelj.']),
        mediation=dict(
            direction=UA_HR,
            friend='Скажи волонтерам, що я теж хочу допомагати і можу у вихідні.',
            points=[('теж хоче допомагати', [['volontir'], ['pomag'], ['pomoc']]), ('може у вихідні', [['vikend'], ['subot'], ['nedjelj']])],
            hints=['volontirati', 'pomagati', 'vikendom', 'moja prijateljica također želi'],
            models=['Moja prijateljica također želi volontirati. Može vikendom.'])),
    'dbb91fa1-4a97-5c04-99a8-8ac1d508b952': dict(
        title='A1 урок 111 Нове життя: мої плани', level='A1',
        write=dict(
            situation='Напишіть про свої плани на наступний рік: яка ваша мета і чого ви хочете досягти.',
            points=[('мета', [['cilj'], ['zelim'], ['plan'], ['nadam']]),
                    ('чого досягти', [['jezik'], ['hrvatsk'], ['posao'], ['posl'], ['tecno'], ['stan'], ['usavrs']])],
            hints=['moj cilj je', 'nadam se da', 'tečno', 'usavršiti', 'postati', 'uspjeti'],
            models=['Moj cilj je da iduće godine tečno govorim hrvatski. Nadam se da ću naći bolji posao i ostati ovdje.']),
        mediation=dict(
            direction=UA_HR,
            friend='Скажи йому, що я планую відкрити своє кафе і хочу з ним порадитися.',
            points=[('планує відкрити кафе', [['otvor', 'kafi'], ['otvor', 'kav']]), ('хоче поради', [['savjet']])],
            hints=['planira otvoriti', 'kafić', 'savjet', 'moj prijatelj'],
            models=['Moj prijatelj planira otvoriti svoj kafić i htio bi tvoj savjet.'])),
}

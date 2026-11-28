"""
Письмо й переказ (§57, §58) у модулях A1.8–A1.10 · 2026-11-28 — по 2 вправи на урок (28 уроків).

Рішення власника 2026-11-07: «пілот підходить, додавай письмо й переказ у решту модулів A0 і A1».
Переказ до A1.10 — хорватське → українське (рішення 2026-11-05). Слова підказок — зі слів уроку.
Генератор: python3 -B scripts/gen_writing.py a1_m08_m10.
"""

DATE = '20261128'
TITLE = 'модулі A1.8–A1.10'
LEVELS = {'A1'}
MEDIATION_SITUATION = 'Друг не знає хорватської. Перекажіть йому українською головне.'

REVIEW_NOTES = [
    'Урок 92: ціна квитка на Плітвіце (40 € у червні – вересні) — звірити з актуальним ціником або прибрати число.',
    'Урок 66: *Za hitne slučajeve zovite 194* — у табличці амбулаторії частіше пишуть 112 чи 194?',
]

LESSONS = {
    # ------------------------------------------------------------------ A1.8 Здоров’я
    '08e31e8b-f8f7-5a80-89ed-093bc68dae03': dict(
        title='A1 урок 66 Запис до лікаря', level='A1',
        write=dict(
            situation='Напишіть в амбулаторію сімейного лікаря: хочете записатися на перший вільний термін, '
                      'бо вже тиждень болить спина.',
            points=[('записатися', [['naruc'], ['termin']]), ('що болить', [['bol']]), ('як довго', [['tjed'], ['dana']])],
            hints=['naručiti se', 'prvi slobodni termin', 'boli me / bole me', 'zdravstvena iskaznica', 'simptom'],
            models=['Dobar dan, htjela bih se naručiti na prvi slobodni termin. Već me tjedan dana bole leđa.']),
        mediation=dict(
            source='Ambulanta radi: pon – pet 7 – 14 h. Za hitne slučajeve zovite 194.',
            friend='Коли працює амбулаторія? А якщо терміново?',
            points=[('пн–пт з 7 до 14', [['14']]), ('терміново — 194', [['194']])],
            models=['Амбулаторія працює з понеділка по п’ятницю з 7 до 14. Якщо терміново — дзвонити 194.'])),
    'b6859b5e-db71-543a-8d05-db9b43811d8a': dict(
        title='A1 урок 67 Внутрішні органи', level='A1',
        write=dict(
            situation='Даша питає, що сказав лікар. Напишіть: у вас проблема зі шлунком, і ще треба перевірити печінку.',
            points=[('шлунок', [['zelud'], ['zeluc']]), ('печінка', [['jetr']]), ('що треба', [['moram'], ['treb'], ['provjer']])],
            hints=['želudac', 'jetra', 'probava', 'provjeriti', 'liječnik kaže da'],
            models=['Liječnik kaže da imam problem sa želucem. Moram provjeriti i jetru.']),
        mediation=dict(
            source='Nalaz: srce i pluća uredni. Preporuka: kontrola štitnjače za 6 mjeseci.',
            friend='Що в моєму висновку? Усе добре?',
            points=[('серце й легені в нормі', [['норм'], ['добр']]), ('перевірити щитоподібну через 6 місяців', [['6']])],
            models=['Серце й легені в нормі. Радять перевірити щитоподібну залозу через 6 місяців.'])),
    '878c0712-e4e5-5a7d-aab5-510c781da0c7': dict(
        title='A1 урок 68 Симптоми: що з вами сталося?', level='A1',
        write=dict(
            situation='Напишіть подрузі-медсестрі: з ранку у вас запаморочення й слабкість, а тепер ще й морозить. Спитайте, що робити.',
            points=[('запаморочення', [['vrtoglav']]), ('слабкість або озноб', [['slab'], ['zimic'], ['groznic']]),
                    ('що робити', [['sto da'], ['sto mi'], ['savjet']])],
            hints=['vrtoglavica', 'slabost', 'zimica', 'kašljem', 'što da radim?'],
            models=['Od jutra imam vrtoglavicu i slabost, a sad imam i zimicu. Što da radim?']),
        mediation=dict(
            source='Ako imate temperaturu iznad 38,5 °C, ostanite kod kuće i nazovite liječnika.',
            friend='Що написано на дверях амбулаторії?',
            points=[('температура вище 38,5', [['38']]), ('лишатися вдома й телефонувати лікарю', [['вдома'], ['дзвон'], ['телефон']])],
            models=['Якщо температура вище 38,5, лишайтеся вдома й зателефонуйте лікарю.'])),
    '431b51ad-baa3-5387-94ac-a7273fdb9263': dict(
        title='A1 урок 69 Діагноз і лікування', level='A1',
        write=dict(
            situation='Напишіть колезі, що сказала лікарка: у вас запалення горла, вона прописала антибіотик і три дні спокою.',
            points=[('діагноз', [['upal'], ['grip'], ['infekcij'], ['virus']]), ('ліки', [['antibiotik'], ['terapij']]),
                    ('спокій', [['mirovanj'], ['odmor']])],
            hints=['upala', 'gripa', 'propisati', 'antibiotik', 'mirovanje', 'oporavak'],
            models=['Liječnica kaže da imam upalu grla. Propisala mi je antibiotik i tri dana mirovanja.']),
        mediation=dict(
            source='Dijagnoza: virusna infekcija. Terapija: mirovanje, puno tekućine, lijek za temperaturu po potrebi.',
            friend='Що лікар написав? Антибіотик треба?',
            points=[('вірусна інфекція', [['вірус']]), ('спокій і багато пити', [['пит'], ['рідин']])],
            models=['Діагноз — вірусна інфекція. Лікування: спокій, багато пити і ліки від температури за потреби. '
                    'Антибіотика не призначили.'])),
    '123e68fa-291f-5ad6-8403-51db7020d641': dict(
        title='A1 урок 70 В аптеці: як приймати ліки', level='A1',
        write=dict(
            situation='Напишіть партнерові, як пити сироп від кашлю: двічі на день, після їжі.',
            points=[('сироп', [['sirup']]), ('двічі на день', [['dvaput'], ['dva puta']]), ('після їжі', [['jel']])],
            hints=['sirup protiv kašlja', 'dvaput dnevno', 'prije jela', 'poslije jela', 'natašte'],
            models=['Sirup protiv kašlja pij dvaput dnevno, poslije jela.']),
        mediation=dict(
            source='Uzimati 1 kapsulu natašte. Ne uzimati s mlijekom. Moguća nuspojava: pospanost.',
            friend='Як пити ці капсули?',
            points=[('1 капсула натщесерце', [['натще']]), ('не з молоком', [['молок']]), ('може бути сонливість', [['сон']])],
            models=['По 1 капсулі натщесерце, не запивати молоком. Може бути сонливість.'])),
    '247c3445-6ba3-50f0-a441-9073d6734451': dict(
        title='A1 урок 71 У стоматолога', level='A1',
        write=dict(
            situation='Напишіть у стоматологію: болить зуб і випала пломба; спитайте, чи є термін якнайшвидше.',
            points=[('болить зуб', [['bol'], ['zubobol']]), ('випала пломба', [['plomb']]), ('якнайшвидше', [['sto prije'], ['danas'], ['hitn']])],
            hints=['zubobolja', 'plomba', 'ispala mi je', 'termin', 'što prije'],
            models=['Dobar dan, boli me zub i ispala mi je plomba. Imate li termin što prije?']),
        mediation=dict(
            source='Nakon vađenja zuba 2 sata ne jedite. Danas ne pijte vruće napitke.',
            friend='Що мені сказали після видалення зуба?',
            points=[('2 години не їсти', [['2']]), ('сьогодні не пити гарячого', [['гаряч']])],
            models=['Після видалення 2 години не їсти і сьогодні не пити нічого гарячого.'])),
    '293af384-4ee2-5746-80a8-e8ffdc7009bc': dict(
        title='A1 урок 72 Аналізи й обстеження', level='A1',
        write=dict(
            situation='Напишіть у лабораторію: коли можна прийти здати кров, чи треба натщесерце, і коли будуть результати.',
            points=[('здати кров', [['krv']]), ('натщесерце', [['natast']]), ('результати', [['nalaz']])],
            hints=['vaditi krv', 'natašte', 'nalaz krvi', 'laboratorij', 'pretraga'],
            models=['Dobar dan, kada mogu doći vaditi krv? Trebam li doći natašte i kada će biti nalazi?']),
        mediation=dict(
            source='Vaši nalazi su gotovi. Kolesterol je malo povišen — javite se liječniku.',
            friend='Прийшли мої аналізи. Що там?',
            points=[('результати готові', [['готов']]), ('холестерин трохи підвищений', [['холестерин']]),
                    ('сходити до лікаря', [['лікар']])],
            models=['Результати готові. Холестерин трохи підвищений — треба сходити до лікаря.'])),
    'd5dee6c5-f510-57b9-a1ed-4b0a60e8e09a': dict(
        title='A1 урок 73 Травма й швидка допомога', level='A1',
        write=dict(
            situation='Напишіть партнерові: ви впали й підвернули ногу, зараз ви в приймальному відділенні — хай не хвилюється.',
            points=[('впали', [['pao'], ['pala']]), ('підвернули', [['ugan']]), ('де ви', [['hitn']])],
            hints=['pao / pala sam', 'uganuti', 'otečen', 'hitni prijem', 'ne brini'],
            models=['Pala sam i uganula gležanj. Sad sam na hitnom prijemu, ne brini.']),
        mediation=dict(
            source='Mirovanje 7 dana. Zavoj mijenjati svaki dan. Kontrola za tjedan dana.',
            friend='Що лікар сказав про мою ногу?',
            points=[('7 днів спокою', [['7']]), ('бинт міняти щодня', [['бинт']]), ('контроль через тиждень', [['тижд']])],
            models=['Тиждень спокою — 7 днів. Бинт міняти щодня, а через тиждень — на контроль.'])),
    '0df023bb-17fb-5006-91bf-3b911dd30295': dict(
        title='A1 урок 74 У педіатра', level='A1',
        write=dict(
            situation='Напишіть педіатрові: у доньки висипка й температура 38; спитайте, чи можна прийти сьогодні.',
            points=[('висипка', [['osip']]), ('температура', [['temperatur'], ['38']]), ('сьогодні', [['danas']])],
            hints=['osip', 'temperatura', 'povraća', 'toplomjer', 'možemo li doći'],
            models=['Poštovana doktorice, kći ima osip i temperaturu 38. Možemo li doći danas?']),
        mediation=dict(
            source='Cijepljenje: utorak u 10 h. Ponesite knjižicu cijepljenja.',
            friend='Коли щеплення і що взяти?',
            points=[('вівторок о 10:00', [['10']]), ('взяти книжечку щеплень', [['картк'], ['книжечк']])],
            models=['Щеплення у вівторок о 10:00. Треба взяти книжечку щеплень.'])),
    '4bcf3852-7d28-5ceb-80ca-1870222d6834': dict(
        title='A1 урок 75 Здоровий спосіб життя', level='A1',
        write=dict(
            situation='Даша питає про ваші звички. Напишіть, що ви робите для здоров’я: як рухаєтеся і скільки спите.',
            points=[('рух', [['vjezb'], ['setam'], ['hodam'], ['kretanj'], ['trcim'], ['bicikl']]), ('сон', [['spav']])],
            hints=['zdrav život', 'vježbati', 'kretanje', 'spavati', 'svježi zrak', 'navika'],
            models=['Svaki dan hodam pola sata i spavam barem sedam sati. Pokušavam imati manje stresa.']),
        mediation=dict(
            source='Šetnja za zdravlje: svake subote u 9 h, ispred sportskog centra. Besplatno!',
            friend='Що за оголошення?',
            points=[('щосуботи о 9:00', [['9']]), ('біля спортивного центру', [['спорт']]), ('безкоштовно', [['безкошт']])],
            models=['Щосуботи о 9:00 — прогулянка для здоров’я біля спортивного центру. Безкоштовно.'])),
    '692e9310-7a5b-5adf-9f0a-a66b72fc5459': dict(
        title='A1 урок 76 Надзвичайні ситуації', level='A1',
        write=dict(
            situation='У під’їзді пахне димом. Напишіть у чат будинку: на сходах дим, ви подзвонили пожежникам; '
                      'не користуйтеся ліфтом.',
            points=[('дим', [['dim']]), ('подзвонили пожежникам', [['vatrogas'], ['193'], ['112']]), ('не ліфт', [['dizal']])],
            hints=['dim', 'vatrogasci', 'izlaz u nuždi', 'opasnost', 'ne koristite dizalo'],
            models=['Pozor! U stubištu je dim. Nazvala sam vatrogasce na 193. Ne koristite dizalo!']),
        mediation=dict(
            source='U slučaju potresa: ostanite mirni, sklonite se pod stol, ne koristite dizalo.',
            friend='Що на цій інструкції в коридорі?',
            points=[('зберігати спокій', [['спок']]), ('сховатися під стіл', [['стіл'], ['стол']]), ('не користуватися ліфтом', [['ліфт']])],
            models=['У разі землетрусу: зберігати спокій, сховатися під стіл і не користуватися ліфтом.'])),

    # ------------------------------------------------------------------ A1.9 Люди й вільний час
    '6df343ef-4a40-5dfb-9100-7ab47fb1667d': dict(
        title='A1 урок 77 Як звернутися? Dašo! Gospodine!', level='A1',
        write=dict(
            situation='Напишіть пані Ковач (офіційно, на «Ви»): спитайте, чи можна перенести зустріч на четвер.',
            points=[('ввічливе звертання', [['postovan'], ['gospod']]), ('на «Ви»', [['mozete'], ['vas'], ['vam']]),
                    ('перенести на четвер', [['cetvrt']])],
            hints=['poštovana gospođo', 'poštovani gospodine', 'Vi / Vas', 'možete li', 'srdačan pozdrav'],
            models=['Poštovana gospođo Kovač, možemo li pomaknuti sastanak na četvrtak? Hvala Vam i srdačan pozdrav.']),
        mediation=dict(
            source='Možemo prijeći na ti? Ja sam Marko.',
            friend='Що він мені написав?',
            points=[('пропонує перейти на «ти»', [['ти']]), ('його звуть Марко', [['марко']])],
            models=['Пропонує перейти на «ти». Його звуть Марко.'])),
    'fac55dd6-0020-5997-8461-45ee2f94d3c5': dict(
        title='A1 урок 78 Почуття і настрій', level='A1',
        write=dict(
            situation='Даша питає: «Kako si danas?» Напишіть, який у вас настрій і чому.',
            points=[('настрій', [['raspolozen'], ['volje'], ['zadovolj'], ['opust'], ['razocar'], ['uzbud'], ['ponos'], ['brin'],
                                 ['umor']]),
                    ('чому', [['jer'], ['zbog']])],
            hints=['dobro raspoložen(a)', 'loše volje', 'zadovoljan', 'brinuti se', 'jer'],
            models=['Danas sam dobro raspoložena jer sam dobila novi posao!',
                    'Malo sam loše volje jer se brinem za mamu.']),
        mediation=dict(
            source='Jako sam razočarana. Koncert je otkazan, a toliko sam se veselila.',
            friend='Що пише Даша? Ми ж разом ішли на концерт.',
            points=[('вона розчарована', [['розчарован']]), ('концерт скасували', [['скасува'], ['відмін']])],
            models=['Даша дуже розчарована: концерт скасували, а вона так чекала.'])),
    '3ed8282d-b9fa-5151-b184-73fd352f8ba7': dict(
        title='A1 урок 79 Запрошення', level='A1',
        write=dict(
            situation='Даша запрошує вас на день народження в суботу. Відповідайте: подякуйте, скажіть, що радо прийдете, '
                      'і спитайте, що принести.',
            points=[('подяка', [['hval']]), ('прийдете', [['rado'], ['doci'], ['dolazim']]), ('що принести', [['donijet'], ['donesem']])],
            hints=['hvala na pozivu', 'rado', 'doći ću', 'što da donesem?', 'nažalost ne mogu'],
            models=['Hvala na pozivu! Rado ću doći. Što da donesem?']),
        mediation=dict(
            source='Pozivamo vas na domjenak u petak u 18 h u uredu. Pratnja je dobrodošla!',
            friend='Що за запрошення? Мені теж можна?',
            points=[('п’ятниця, 18:00, в офісі', [['18']]), ('можна прийти з супутником', [['супутник'], ['партнер'], ['можна']])],
            models=['Запрошують на фуршет у п’ятницю о 18:00 в офісі. Можна з супутником — тож і тобі можна.'])),
    'dde31f54-28b8-505b-aba6-3e578601fccb': dict(
        title='A1 урок 80 Домовляємося про зустріч', level='A1',
        write=dict(
            situation='Ви йдете з друзями в гори. Напишіть у чат: зустрічаємося в неділю о 8:00 біля гірського притулку.',
            points=[('коли', [['nedjelj'], ['subot']]), ('о котрій', [['8'], ['sati']]),
                    ('де зустрічаємося', [['nad'], ['okup'], ['mjesto sastank'], ['vidimo se']])],
            hints=['nađimo se', 'mjesto sastanka', 'okupiti se', 'planinarski dom', 'javi'],
            models=['Nađimo se u nedjelju u 8 sati kod planinarskog doma na Sljemenu.']),
        mediation=dict(
            source='Izlet se otkazuje zbog bure. Novi termin: sljedeća subota, isto mjesto u 9 h.',
            friend='Що з походом?',
            points=[('скасували через буру', [['бур'], ['вітер'], ['скасува']]), ('наступна субота, 9:00, там само', [['9']])],
            models=['Похід скасували через буру. Новий день — наступна субота о 9:00, на тому самому місці.'])),
    '1c16ceee-5f42-536a-98b4-7dcabaa3be6d': dict(
        title='A1 урок 81 Хобі', level='A1',
        write=dict(
            situation='Розкажіть Даші про своє хобі: що ви любите робити у вільний час і як часто.',
            points=[('що любите робити', [['slik'], ['crt'], ['plet'], ['sivat'], ['pjev'], ['ples'], ['svir'], ['sah'], ['pec'],
                                          ['vrt'], ['skuplj'], ['slusa'], ['citat'], ['kuha']]),
                    ('як часто', [['cesto'], ['svaki'], ['vikend'], ['tjedno'], ['ponekad'], ['subot'], ['nedjelj']])],
            hints=['u slobodno vrijeme', 'volim', 'plesti', 'svirati', 'društvene igre', 'vikendom'],
            models=['U slobodno vrijeme volim plesti i slušati glazbu. Vikendom ponekad pecam s bratom.']),
        mediation=dict(
            source='Tečaj slikanja za odrasle: srijedom 18 – 20 h. Materijal je uključen u cijenu.',
            friend='Коли цей курс малювання? Фарби треба купувати?',
            points=[('по середах з 18 до 20', [['серед'], ['18']]), ('матеріали входять у ціну', [['вход'], ['не треба']])],
            models=['Курс малювання по середах з 18 до 20. Матеріали входять у ціну, купувати не треба.'])),
    'e61e3942-cd86-5f75-9eb5-d878242125bf': dict(
        title='A1 урок 82 Спорт і матчі', level='A1',
        write=dict(
            situation='Напишіть другові після матчу: ви дивилися гру, і скажіть, хто переміг або що була нічия.',
            points=[('матч', [['utakmic']]), ('результат', [['pobijed'], ['nerijes'], ['gol'], ['izgub']])],
            hints=['utakmica', 'pobijediti', 'neriješeno', 'gol', 'navijati'],
            models=['Jesi li gledao utakmicu? Hajduk je pobijedio 2 : 1!',
                    'Gledali smo utakmicu. Bilo je neriješeno, 1 : 1.']),
        mediation=dict(
            source='Trening rukometa za djecu: utorkom i četvrtkom u 17 h. Ponesite tenisice i bocu vode.',
            friend='Коли тренування з гандболу для сина і що взяти?',
            points=[('вівторок і четвер о 17:00', [['17']]), ('кросівки й пляшку води', [['кросівк'], ['вод']])],
            models=['Тренування по вівторках і четвергах о 17:00. Взяти кросівки й пляшку води.'])),
    '631c7f59-de43-5081-adb7-77bdf23ce805': dict(
        title='A1 урок 83 Театр, кіно й концерти', level='A1',
        write=dict(
            situation='У вас два квитки на концерт у п’ятницю. Запросіть Дашу: що, коли, і спитайте, чи піде вона з вами.',
            points=[('концерт', [['koncert']]), ('квитки', [['ulaznic'], ['kart']]), ('коли', [['petak'], ['subot'], ['sutra'], ['sati']])],
            hints=['koncert', 'ulaznica', 'predstava', 'u petak', 'ideš sa mnom?'],
            models=['Dašo, imam dvije ulaznice za koncert u petak u 20 sati. Ideš sa mnom?']),
        mediation=dict(
            source='Predstava počinje u 19:30. Ulaz u dvoranu nakon početka nije moguć.',
            friend='О котрій вистава? Можна трохи запізнитися?',
            points=[('о 19:30', [['19']]), ('після початку не пускають', [['не пуск'], ['не можна']])],
            models=['Вистава о 19:30. Після початку в зал не пускають, тож запізнюватися не можна.'])),
    '3f440ad8-f057-5898-b773-6aa8816fa8a3': dict(
        title='A1 урок 84 Хтось, щось, десь', level='A1',
        write=dict(
            situation='Ви загубили гаманець у кафе. Напишіть їм: учора ви десь у них загубили гаманець — можливо, хтось знайшов?',
            points=[('десь', [['negdje']]), ('гаманець', [['novcanik'], ['nesto']]), ('хтось знайшов?', [['netko']])],
            hints=['netko', 'nešto', 'negdje', 'nitko', 'izgubio / izgubila sam'],
            models=['Dobar dan, jučer sam negdje kod vas izgubila novčanik. Je li ga netko možda našao?']),
        mediation=dict(
            source='Nitko nije zvao i ništa nismo našli, ali javit ćemo ako netko donese torbu.',
            friend='Що сказали в кафе про мою сумку?',
            points=[('нічого не знайшли', [['нічого']]), ('повідомлять, якщо хтось принесе', [['повідом'], ['подзвон'], ['зателефону']])],
            models=['Нічого не знайшли, ніхто не дзвонив. Але повідомлять, якщо хтось принесе сумку.'])),
    'ec1b7982-c092-5504-a233-4162f92f512a': dict(
        title='A1 урок 85 Що ти думаєш? Mislim da…', level='A1',
        write=dict(
            situation='Даша питає, що ви думаєте про фільм, який ви разом дивилися. Напишіть свою думку: цікавий чи нудний.',
            points=[('ваша думка', [['mislim'], ['po mom'], ['smatram']]),
                    ('оцінка', [['zanimljiv'], ['dosad'], ['dobar'], ['los'], ['super'], ['bolj']])],
            hints=['mislim da', 'po mom mišljenju', 'zanimljiv', 'dosadan', 'slažem se'],
            models=['Mislim da je film bio zanimljiv, ali predug.',
                    'Po mom mišljenju, knjiga je bolja od filma. Film mi je bio dosadan.']),
        mediation=dict(
            source='Ne slažem se s tobom. Mislim da je kraj bio odličan!',
            friend='Що вона відповіла на мій коментар про фільм?',
            points=[('не згодна з тобою', [['не згод']]), ('кінець був чудовий', [['кін']])],
            models=['Вона з тобою не згодна — думає, що кінець був чудовий.'])),
    '0d0547ed-c0ef-53bd-bfe4-c482c84c40f4': dict(
        title='A1 урок 86 Кохання й стосунки', level='A1',
        write=dict(
            situation='Напишіть подрузі новину: ви закохані, у п’ятницю у вас побачення — розкажіть, куди йдете.',
            points=[('закохані', [['zaljub'], ['decko'], ['cur'], ['simpatij']]), ('побачення', [['spoj']]),
                    ('коли / куди', [['petak'], ['subot'], ['idemo'], ['vecer'], ['kino']])],
            hints=['zaljubljen(a)', 'dečko', 'cura', 'spoj', 'idemo na večeru'],
            models=['Imam vijest — zaljubljena sam! U petak imam spoj s Markom, idemo na večeru.']),
        mediation=dict(
            source='Marko i Ana su se zaručili! Vjenčanje je u lipnju.',
            friend='Що там нового в Марка?',
            points=[('Марко й Ана заручилися', [['заручил']]), ('весілля в червні', [['червн']])],
            models=['Марко й Ана заручилися! Весілля в червні.'])),

    # ------------------------------------------------------------------ A1.10 Подорожуємо Хорватією
    '0cb42e87-0ece-5e12-a07c-05cb5c370157': dict(
        title='A1 урок 87 Прогноз погоди', level='A1',
        write=dict(
            situation='Напишіть друзям у чат: завтра буде бура й зливи, тому морську прогулянку переносимо на неділю.',
            points=[('погода', [['bur'], ['jug'], ['kis'], ['pljus'], ['vjetr']]),
                    ('переносимо', [['odgad'], ['otkaz'], ['pomic'], ['pomak'], ['drugi put']])],
            hints=['bura', 'jugo', 'pljusak', 'vjetrovito', 'odgoditi', 'sutra će biti'],
            models=['Sutra će biti bura i pljuskovi, pa izlet brodom odgađamo za nedjelju.']),
        mediation=dict(
            source='Upozorenje: jaka bura, udari vjetra do 100 km/h. Katamarani ne plove.',
            friend='Що з погодою? Наш катамаран завтра буде?',
            points=[('сильна бура, пориви до 100 км/год', [['100']]), ('катамарани не ходять', [['не ход'], ['не плав'], ['скасова']])],
            models=['Попередження: сильна бура, пориви вітру до 100 км/год. Катамарани не ходять.'])),
    '373074e1-3c4b-5d0f-a4f3-3ed06e0904f2': dict(
        title='A1 урок 88 Плани на відпустку', level='A1',
        write=dict(
            situation='Напишіть Даші про плани на відпустку: куди поїдете, коли і де житимете.',
            points=[('куди', [['ic'], ['putov'], ['otputov'], ['ljetov']]),
                    ('коли', [['srpn'], ['kolovoz'], ['lipnj'], ['lipanj'], ['rujn'], ['ljet'], ['tjed']]),
                    ('де житимете', [['kamp'], ['smjestaj'], ['apartman'], ['sator'], ['hotel']])],
            hints=['ići ćemo', 'u srpnju', 'kamp', 'privatni smještaj', 'šator', 'polupansion'],
            models=['U srpnju ćemo ići na Krk na deset dana. Bit ćemo u kampu, pod šatorom.']),
        mediation=dict(
            source='Privatni smještaj: apartman za 4 osobe, 90 €/noć. U predsezoni popust 20 %.',
            friend='Скільки коштує апартамент? А знижка є?',
            points=[('90 € за ніч', [['90']]), ('у передсезон знижка 20 %', [['20']])],
            models=['Апартамент на 4 людей — 90 євро за ніч. У передсезон знижка 20 %.'])),
    '8633c234-d638-57f1-ad92-1c78be43fb07': dict(
        title='A1 урок 89 Краї Хорватії', level='A1',
        write=dict(
            situation='Даша питає, яка частина Хорватії вам найбільше подобається. Напишіть, який край і чому.',
            points=[('який край', [['istr'], ['dalmacij'], ['slavonij'], ['zagorj'], ['lik'], ['kvarner'], ['zagreb']]),
                    ('чому', [['jer'], ['zbog']])],
            hints=['najviše mi se sviđa', 'Istra', 'Dalmacija', 'Slavonija', 'Zagorje', 'jer'],
            models=['Najviše mi se sviđa Istra jer ima lijepe gradiće, more i dobru hranu.']),
        mediation=dict(
            source='Slavonija je ravnica, poznata po kulenu i tamburici. Ljudi su jako gostoljubivi.',
            friend='Що пишуть про Славонію?',
            points=[('рівнина', [['рівнин']]), ('відома кулен і тамбурицею', [['кулен'], ['тамбур']]), ('люди гостинні', [['гостин']])],
            models=['Славонія — це рівнина, відома ковбасою кулен і тамбурицею. Люди там дуже гостинні.'])),
    '9a44edc5-7e46-5377-bfcb-20cd93ac333b': dict(
        title='A1 урок 90 Далмація: Задар', level='A1',
        write=dict(
            situation='Напишіть подрузі листівку із Задара: що ви бачили і що вам сподобалося.',
            points=[('що бачили', [['orgulj'], ['pozdrav suncu'], ['forum'], ['zvonik'], ['setnic']]),
                    ('враження', [['svid'], ['prediv'], ['prekras'], ['odusevl'], ['lijep']])],
            hints=['morske orgulje', 'Pozdrav Suncu', 'zalazak sunca', 'šetnica', 'predivno'],
            models=['Pozdrav iz Zadra! Slušala sam morske orgulje, a zalazak sunca kod Pozdrava Suncu je predivan.']),
        mediation=dict(
            source='Morske orgulje: ne stajati na stepenicama za vrijeme jakih valova.',
            friend='Що написано біля морських органів?',
            points=[('не стояти на сходах, коли сильні хвилі', [['хвил']])],
            models=['Не стояти на сходах, коли сильні хвилі.'])),
    '71ab330d-abbe-57a7-870e-77e59daf3627': dict(
        title='A1 урок 91 На острів: пором і море', level='A1',
        write=dict(
            situation='Напишіть Даші: пором на Брач о 9:30, зустрічаємося в порту о 9; нагадайте взяти купальник і крем від сонця.',
            points=[('пором', [['trajekt']]), ('коли', [['9']]), ('що взяти', [['kupac'], ['krem'], ['rucnik'], ['suncobran']])],
            hints=['trajekt', 'trajektna luka', 'ukrcaj', 'kupaći kostim', 'plaža'],
            models=['Trajekt za Brač je u 9:30. Nađimo se u luci u 9. Ponesi kupaći kostim i kremu za sunčanje!']),
        mediation=dict(
            source='Ukrcaj vozila počinje 30 minuta prije polaska. Putnici bez auta — 15 minuta prije.',
            friend='Коли треба бути на поромі?',
            points=[('з машиною — за 30 хв', [['30']]), ('без машини — за 15 хв', [['15']])],
            models=['Машини заїжджають за 30 хвилин до відправлення, а пасажири без машини — за 15 хвилин.'])),
    '84a20a00-701a-5ce5-a3c8-fca72986f912': dict(
        title='A1 урок 92 Національні парки', level='A1',
        write=dict(
            situation='Напишіть другові: ви були на Плитвицьких озерах; що бачили і що там заборонено.',
            points=[('що бачили', [['slap'], ['jezer'], ['sum']]), ('що заборонено', [['zabranj'], ['ne smi']])],
            hints=['nacionalni park', 'slap', 'jezero', 'zabranjeno kupanje', 'priroda'],
            models=['Bili smo na Plitvičkim jezerima. Slapovi su predivni, ali kupanje je zabranjeno.']),
        mediation=dict(
            source='Ulaznica: 40 € (lipanj – rujan). Ne hranite životinje. Ne skrećite sa staze.',
            friend='Скільки квиток і які тут правила?',
            points=[('квиток 40 € улітку', [['40']]), ('не годувати тварин', [['годув']]), ('не сходити зі стежки', [['стежк']])],
            models=['Квиток — 40 євро з червня по вересень. Не можна годувати тварин і сходити зі стежки.'])),
    '88e6f563-29dd-5e5d-865b-67fa47474b07': dict(
        title='A1 урок 93 Дикі тварини', level='A1',
        write=dict(
            situation='Напишіть у чат друзів-туристів: сьогодні на стежці ви бачили сліди ведмедя; будьте обережні, ходіть групою.',
            points=[('яка тварина', [['medvjed'], ['vuk'], ['ris'], ['zmij'], ['poskok'], ['svinj']]),
                    ('будьте обережні', [['paz'], ['oprez']])],
            hints=['medvjed', 'poskok', 'divlja svinja', 'pažljivo', 'pazite'],
            models=['Danas smo na stazi vidjeli tragove medvjeda. Pazite i hodajte u grupi!']),
        mediation=dict(
            source='Oprez, poskok! Ne hodajte izvan staze i nosite visoke cipele.',
            friend='Що на табличці?',
            points=[('обережно, гадюка (поскок)', [['гадюк'], ['змі'], ['поскок']]), ('не сходити зі стежки', [['стежк']]),
                    ('високе взуття', [['взутт'], ['черевик']])],
            models=['Обережно, тут водиться поскок — отруйна гадюка. Не сходьте зі стежки й носіть високе взуття.'])),
}

"""
Малий пакет практики під мету (2026-12-23): фрази й тексти для «Документів» A1, «Навчання» A1 і A2, фрази для «Роботи» A1 і A2.
Дані для scripts/gen_goal_practice.py. Нових слів і уроків немає.
"""

DATE = '20261226'

# (рівень, ситуація) → [(хорватською, українською)]
PHRASES = {
    ('A1', 'administration'): [
        ('Koje dokumente trebam donijeti?', 'Які документи мені треба принести?'),
        ('Gdje mogu predati zahtjev?', 'Де я можу подати заяву?'),
        ('Nemam sve dokumente.', 'У мене не всі документи.'),
        ('Možete li mi pomoći ispuniti obrazac?', 'Можете допомогти мені заповнити бланк?'),
        ('Gdje trebam potpisati?', 'Де мені підписати?'),
        ('Trebam li ovjereni prijevod?', 'Мені потрібен завірений переклад?'),
        ('Koliko dugo se čeka?', 'Скільки треба чекати?'),
        ('Promijenila sam adresu.', 'Я змінила адресу.'),
        ('Imam termin u deset sati.', 'У мене запис на десяту годину.'),
        ('Trebam potvrdu za školu.', 'Мені потрібна довідка для школи.'),
    ],
    ('A1', 'bank'): [
        ('Želim otvoriti račun u banci.', 'Я хочу відкрити рахунок у банку.'),
        ('Izgubila sam bankovnu karticu.', 'Я загубила банківську картку.'),
    ],
    ('A1', 'education'): [
        ('Kada počinje nova grupa?', 'Коли починається нова група?'),
        ('Koliko puta tjedno imamo nastavu?', 'Скільки разів на тиждень у нас заняття?'),
        ('Nisam bila na zadnjem satu.', 'Мене не було на останньому занятті.'),
        ('Nisam stigla napisati zadaću.', 'Я не встигла зробити домашнє завдання.'),
        ('Možete li to objasniti još jednom?', 'Можете пояснити це ще раз?'),
        ('Ne razumijem ovo pravilo.', 'Я не розумію цього правила.'),
        ('Kako se piše ova riječ?', 'Як пишеться це слово?'),
        ('Kada pišemo test?', 'Коли ми пишемо тест?'),
        ('Možemo li učiti zajedno?', 'Можемо вчитися разом?'),
        ('Moje dijete je bolesno i danas ne dolazi u školu.', 'Моя дитина хвора й сьогодні не прийде до школи.'),
        ('Kada je roditeljski sastanak?', 'Коли батьківські збори?'),
        ('Koji pribor trebamo kupiti?', 'Яке приладдя нам треба купити?'),
    ],
    ('A2', 'education'): [
        ('Htjela bih se prijaviti na ispit.', 'Я хотіла б записатися на іспит.'),
        ('Položila sam ispit!', 'Я склала іспит!'),
        ('Nisam položila ispit. Kada ga mogu ponoviti?', 'Я не склала іспит. Коли можна перескласти?'),
        ('Koji je rok za prijavu?', 'До якого числа можна подати заявку?'),
        ('Možete li mi preporučiti dobar udžbenik?', 'Можете порадити мені хороший підручник?'),
        ('Kako napreduje moje dijete?', 'Які успіхи в моєї дитини?'),
        ('Moj sin ima problema s matematikom.', 'У мого сина труднощі з математикою.'),
        ('Postoji li dodatna nastava hrvatskog?', 'Чи є додаткові заняття з хорватської?'),
        ('Kako mogu dobiti stipendiju?', 'Як я можу отримати стипендію?'),
        ('Stalno miješam ove dvije riječi.', 'Я постійно плутаю ці два слова.'),
        ('Bojim se govoriti jer griješim.', 'Я боюся говорити, бо роблю помилки.'),
        ('Želim nastaviti učiti na sljedećoj razini.', 'Я хочу вчитися далі на наступному рівні.'),
    ],
    ('A1', 'work'): [
        ('Kada mogu početi raditi?', 'Коли я можу почати працювати?'),
        ('Kolika je plaća?', 'Яка зарплата?'),
        ('Imam iskustva u ovom poslu.', 'Я маю досвід у цій роботі.'),
        ('Mogu li danas otići ranije?', 'Можна мені сьогодні піти раніше?'),
        ('Kome se trebam javiti?', 'До кого мені звернутися?'),
        ('Trebam slobodan dan u petak.', 'Мені потрібен вихідний у п’ятницю.'),
    ],
    ('A2', 'work'): [
        ('Nisam dobio plaću za prošli mjesec.', 'Я не отримав зарплату за минулий місяць.'),
        ('Jučer sam radio tri sata prekovremeno.', 'Учора я працював три години понаднормово.'),
        ('Možete li mi poslati ugovor e-mailom?', 'Можете надіслати мені договір електронною поштою?'),
        ('Predlažem da se nađemo u četvrtak.', 'Пропоную зустрітися в четвер.'),
        ('Ne slažem se s tim prijedlogom.', 'Я не погоджуюся з цією пропозицією.'),
        ('Javit ću vam do kraja dana.', 'Я повідомлю вам до кінця дня.'),
    ],
}

# Код, рівень, модуль, ситуація, вид, назва (ua, hr), текст, переклад, питання (перший варіант — правильний)
TEXTS = [
    dict(code='RD-A1-053', cefr='A1', module=12, order=53, type='email', situation='administration',
         title=('Картка вже готова', 'Vaša iskaznica je gotova'),
         hr='Poštovana gospođo Kovalenko,\nVaša iskaznica je gotova. Možete doći od ponedjeljka do petka, od 8 do 14 sati, na šalter broj 4. '
            'Trebate donijeti putovnicu i potvrdu o plaćanju. Na ulazu uzmite broj i čekajte na red.\nSrdačan pozdrav,\nIvana Perić',
         ua='Шановна пані Коваленко!\nВаша картка готова. Можете прийти з понеділка по п’ятницю, з 8 до 14 години, до віконця номер 4. '
            'Треба принести паспорт і підтвердження оплати. На вході візьміть номер і чекайте на чергу.\nЗ повагою,\nІвана Перич',
         questions=[('Що готово?', ['Картка', 'Паспорт', 'Переклад']),
                    ('Коли можна прийти?', ['З понеділка по п’ятницю, з 8 до 14', 'Щодня, з 8 до 20', 'Лише в суботу вранці']),
                    ('Що зробити на вході?', ['Узяти номер', 'Заплатити', 'Заповнити бланк'])]),
    dict(code='RD-A1-054', cefr='A1', module=12, order=54, type='chat', situation='administration',
         title=('Потрібна довідка для садка', 'Trebam potvrdu za vrtić'),
         hr='Daša: Bok, Ivana! Trebam potvrdu o adresi za vrtić. Gdje je mogu dobiti?\n'
            'Ivana: Bok! Možeš poslati zahtjev online ili otići u MUP.\n'
            'Daša: Online ne mogu, zaboravila sam lozinku. Što trebam donijeti u MUP?\n'
            'Ivana: Putovnicu i ugovor o najmu. Dođi rano, ujutro nema gužve!\n'
            'Daša: Hvala ti puno!',
         ua='Даша: Привіт, Івано! Мені потрібна довідка про адресу для садка. Де я можу її отримати?\n'
            'Івана: Привіт! Можеш надіслати заяву онлайн або піти в MUP.\n'
            'Даша: Онлайн не можу, я забула пароль. Що треба принести в MUP?\n'
            'Івана: Паспорт і договір оренди. Приходь рано, вранці немає черги!\n'
            'Даша: Дуже тобі дякую!',
         questions=[('Для чого Даші довідка?', ['Для садка', 'Для банку', 'Для роботи']),
                    ('Чому Даша не може надіслати заяву онлайн?', ['Забула пароль', 'Немає телефона', 'Сайт не працює']),
                    ('Що взяти в MUP?', ['Паспорт і договір оренди', 'Лише паспорт', 'Фото й гроші'])]),
    dict(code='RD-A1-055', cefr='A1', module=12, order=55, type='email', situation='education',
         title=('Курс починається в понеділок', 'Tečaj počinje u ponedjeljak'),
         hr='Dobar dan, Dašo!\nVaš tečaj hrvatskog počinje u ponedjeljak, 11. siječnja, u 18 sati. Učionica je na drugom katu. '
            'U grupi je deset ljudi. Ponesite bilježnicu i olovku. Udžbenik možete kupiti u školi.\n'
            'Ako ne možete doći, nazovite nas.\nSrdačan pozdrav,\nMarija Babić',
         ua='Добрий день, Дашо!\nВаш курс хорватської починається в понеділок, 11 січня, о 18 годині. Аудиторія — на другому поверсі '
            '(в Україні — третій). У групі десять людей. Візьміть із собою зошит і олівець. Підручник можна купити в школі.\n'
            'Якщо не можете прийти, зателефонуйте нам.\nЗ повагою,\nМарія Бабич',
         questions=[('Коли починається курс?', ['У понеділок о 18 годині', 'У понеділок о 8 годині', 'У вівторок увечері']),
                    ('Скільки людей у групі?', ['Десять', 'Одинадцять', 'Вісімнадцять']),
                    ('Де купити підручник?', ['У школі', 'В інтернеті', 'У книгарні'])]),
    dict(code='RD-A1-056', cefr='A1', module=12, order=56, type='chat', situation='education',
         title=('Що задали?', 'Što imamo za zadaću?'),
         hr='Elena: Bok, Dašo! Danas nisam bila na tečaju. Što imamo za zadaću?\n'
            'Daša: Bok! Trebamo napisati kratak tekst o obitelji i naučiti dvadeset riječi.\n'
            'Elena: Na kojoj stranici su riječi?\n'
            'Daša: Na stranici 34. U četvrtak pišemo test!\n'
            'Elena: Možemo li učiti zajedno?\n'
            'Daša: Naravno! Sutra u pet, u knjižnici.',
         ua='Елена: Привіт, Дашо! Сьогодні мене не було на курсі. Що нам задали?\n'
            'Даша: Привіт! Треба написати короткий текст про сім’ю й вивчити двадцять слів.\n'
            'Елена: На якій сторінці слова?\n'
            'Даша: На сторінці 34. У четвер пишемо тест!\n'
            'Елена: Можемо вчитися разом?\n'
            'Даша: Звичайно! Завтра о п’ятій, у бібліотеці.',
         questions=[('Про що треба написати текст?', ['Про сім’ю', 'Про роботу', 'Про бібліотеку']),
                    ('Коли тест?', ['У четвер', 'Завтра', 'У понеділок']),
                    ('Де Даша й Елена вчитимуться?', ['У бібліотеці', 'Удома в Елени', 'У кафе'])]),
    dict(code='RD-A2-057', cefr='A2', module=2, order=57, type='notice', situation='education',
         title=('Оголошення про іспит', 'Obavijest o ispitu'),
         hr='OBAVIJEST O ISPITU\nIspit iz hrvatskog jezika je u subotu, 12. lipnja, u 9 sati, u učionici broj 3. Dođite petnaest minuta ranije '
            'i ponesite osobnu iskaznicu ili putovnicu. Pisani dio traje dva sata, a usmeni petnaest minuta. '
            'Na ispitu ne smijete koristiti mobitel ni rječnik. Rezultate ćemo vam poslati e-mailom za tjedan dana. '
            'Ako ne položite ispit, možete ga ponoviti u rujnu. Ako ste bolesni i ne možete doći, javite nam se prije ispita.',
         ua='ОГОЛОШЕННЯ ПРО ІСПИТ\nІспит із хорватської мови — у суботу, 12 червня, о 9 годині, в аудиторії номер 3. Приходьте на п’ятнадцять хвилин раніше '
            'й візьміть із собою посвідчення особи або паспорт. Письмова частина триває дві години, а усна — п’ятнадцять хвилин. '
            'На іспиті не можна користуватися телефоном і словником. Результати ми надішлемо вам електронною поштою за тиждень. '
            'Якщо не складете іспит, можете перескласти його у вересні. Якщо ви захворіли й не можете прийти, повідомте нам до іспиту.',
         questions=[('Скільки триває письмова частина?', ['Дві години', 'П’ятнадцять хвилин', 'Дев’ять годин']),
                    ('Чим не можна користуватися?', ['Телефоном і словником', 'Ручкою', 'Паспортом']),
                    ('Коли можна перескласти іспит?', ['У вересні', 'За тиждень', 'У червні'])]),
    dict(code='RD-A2-058', cefr='A2', module=2, order=58, type='story', situation='education',
         title=('Як я вчу хорватську', 'Kako učim hrvatski'),
         hr='Zovem se Darja i već godinu dana učim hrvatski. Na početku mi je bilo teško jer sam se bojala govoriti. '
            'Stalno sam miješala ukrajinske i hrvatske riječi. Onda mi je profesorica dala dobar savjet: „Učite svaki dan, ali malo.” '
            'Sada svako jutro ponavljam deset riječi, a u autobusu slušam hrvatski radio. Navečer čitam kratke tekstove i pišem nove riječi u bilježnicu. '
            'Jednom tjedno pijem kavu sa susjedom Marijom i govorimo samo hrvatski. Još uvijek griješim, ali se više ne bojim. '
            'Prošli mjesec sam položila ispit i bila sam jako sretna!',
         ua='Мене звати Дар’я, і я вже рік учу хорватську. Спочатку мені було важко, бо я боялася говорити. '
            'Я постійно плутала українські й хорватські слова. Потім викладачка дала мені добру пораду: «Вчіться щодня, але потроху». '
            'Тепер я щоранку повторюю десять слів, а в автобусі слухаю хорватське радіо. Увечері читаю короткі тексти й записую нові слова в зошит. '
            'Раз на тиждень п’ю каву із сусідкою Марією, і ми говоримо лише хорватською. Я досі роблю помилки, але вже не боюся. '
            'Минулого місяця я склала іспит і була дуже щаслива!',
         questions=[('Чому Дар’ї спочатку було важко?', ['Боялася говорити', 'Не мала часу', 'Не мала підручника']),
                    ('Що порадила викладачка?', ['Вчитися щодня, але потроху', 'Вчитися лише у вихідні', 'Читати довгі книжки']),
                    ('Що Дар’я робить раз на тиждень?', ['П’є каву із сусідкою', 'Складає іспит', 'Слухає радіо'])]),
]

# ---------------------------------------------------------------- словнички текстів
# форма → (лема, частина мови, граматика чи None, переклад). Решту форм беремо з наявних словничків робочої бази
# (scripts/goal_practice_snapshot.json), якщо там для форми рівно один запис.
NM, NF, NN = 'іменник, чоловічий рід', 'іменник, жіночий рід', 'іменник, середній рід'
VI, VP = 'дієслово, недоконаний вид (що робити?)', 'дієслово, доконаний вид (що зробити?)'
ADJ, ADV = 'прикметник', 'прислівник'
BE = 'дієслово «бути» (недоконаний вид); короткі форми sam, si, je, smo, ste, su'
LOC1, LOCM = 'місцевий відмінок (де? про кого? про що?), однина', 'місцевий відмінок (де? про кого? про що?), множина'
ACC1, ACCM = 'знахідний відмінок (кого? що?), однина', 'знахідний відмінок (кого? що?), множина'
GEN1, GENM = 'родовий відмінок (кого? чого?), однина', 'родовий відмінок (кого? чого?), множина'
INS1 = 'орудний відмінок (ким? чим?), однина'
IMP = 'наказовий спосіб: ви (зробіть!)'
PF = 'минулий час (форма на -l): ж. р., однина'

GLOSS = {
    'poštovana': ('poštovani', 'прикметник «шановний» (звертання в листі)', 'називний відмінок (хто? що?), однина, ж. р. Звертання до жінки в листі', 'шановний'),
    'je': ('biti', BE, 'теперішній час: він / вона / воно', 'бути; є'),
    'sam': ('biti', BE, 'теперішній час: я. Також допоміжне в минулому часі («zaboravila sam» — я забула)', 'бути; є'),
    'nisam': ('biti', BE, 'теперішній час: я. Заперечна форма: «nisam bila» — мене не було', 'бути; є'),
    'bila': ('biti', BE, PF, 'бути; є'),
    'bilo': ('biti', BE, 'минулий час (форма на -l): с. р., однина. «Bilo je …» — було …', 'бути; є'),
    'gotova': ('gotov', ADJ, 'називний відмінок (хто? що?), однина, ж. р.', 'готовий'),
    'petka': ('petak', NM, GEN1 + '. «do petka» — до п’ятниці', 'п’ятниця'),
    'pet': ('pet', 'числівник', None, 'п’ять'),
    'sati': ('sat', NM, GENM + '. Після 5 і більше: «osam sati»', 'година'),
    'sata': ('sat', NM, 'форма після 2, 3, 4 (як родовий однини)', 'година'),
    'na': ('na', 'прийменник: + знахідний — куди? («na posao»), + місцевий — де? («na poslu»)', None, 'на'),
    'u': ('u', 'прийменник: + знахідний — куди? («u školu»), + місцевий — де? («u Zagrebu»)', None, 'у; в; о (котрій годині)'),
    'za': ('za', 'прийменник: + знахідний — для, за («za vrtić» — для садка)', None, 'для; за'),
    'putovnicu': ('putovnica', NF, ACC1, 'закордонний паспорт'),
    'potvrdu': ('potvrda', NF, ACC1, 'довідка / підтвердження'),
    'plaćanju': ('plaćanje', NN, LOC1, 'оплата'),
    'ulazu': ('ulaz', NM, LOC1, 'вхід'),
    'red': ('red', NM, '«čekati na red» — чекати своєї черги', 'черга'),
    'srdačan': ('srdačan', ADJ, None, 'сердечний («Srdačan pozdrav» — з повагою)'),
    'ivana': ('Ivana', 'ім’я (жіноче)', None, 'Івана (ім’я)'),
    'mogu': ('moći', 'дієслово, недоконаний вид (що робити?)', 'теперішній час: я', 'могти'),
    'mup': ('MUP', NM, None, 'МВС / Міністерство внутрішніх справ'),
    'ne': ('ne', 'частка «не; ні»', None, 'не (заперечення); ні'),
    'najmu': ('najam', NM, LOC1 + '. «ugovor o najmu» — договір оренди', 'оренда'),
    'dođi': ('doći', VP, 'наказовий спосіб: ти (прийди!)', 'прийти'),
    'gužve': ('gužva', NF, GEN1 + '. «nema gužve» — людей небагато', 'натовп; тиснява'),
    'hvala': ('hvala', 'сталий вираз', None, 'дякую'),
    'ti': ('ti', 'займенник', 'давальний відмінок (кому?): тобі', 'ти'),
    'vaš': ('vaš', 'займенник', None, 'ваш'),
    'tečaj': ('tečaj', NM, None, 'курс'),
    'tečaju': ('tečaj', NM, LOC1, 'курс'),
    'hrvatskog': ('hrvatski', ADJ, GEN1 + ', ч. р. «tečaj hrvatskog» — курс хорватської', 'хорватська (мова); хорватський'),
    'hrvatski': ('hrvatski', ADJ, None, 'хорватська (мова); хорватський'),
    'hrvatske': ('hrvatski', ADJ, ACCM + ', ж. р. «hrvatske riječi» — хорватські слова', 'хорватська (мова); хорватський'),
    'ukrajinske': ('ukrajinski', ADJ, ACCM + ', ж. р.', 'українська (мова); український'),
    'učionica': ('učionica', NF, None, 'клас, аудиторія'),
    'učionici': ('učionica', NF, LOC1, 'клас, аудиторія'),
    'drugom': ('drugi', 'порядковий числівник', LOC1 + ', ч. р.', 'другий; інший'),
    'grupi': ('grupa', NF, LOC1, 'група'),
    'ljudi': ('ljudi', 'іменник, ч. р., лише множина', None, 'люди'),
    'olovku': ('olovka', NF, ACC1, 'олівець'),
    'udžbenik': ('udžbenik', NM, None, 'підручник'),
    'nas': ('mi', 'займенник', 'знахідний відмінок (кого? що?): нас. «nazovite nas» — зателефонуйте нам', 'ми'),
    'mi': ('ja', 'займенник', 'давальний відмінок (кому?), коротка форма: мені', 'я'),
    'nam': ('mi', 'займенник', 'давальний відмінок (кому? чому?): нам', 'ми'),
    'vam': ('vi', 'займенник', 'давальний відмінок (кому? чому?): вам', 'ви'),
    'ga': ('on', 'займенник', 'знахідний відмінок (кого? що?), коротка форма: його', 'він'),
    'elena': ('Elena', 'ім’я (жіноче)', None, 'Елена (ім’я)'),
    'kratak': ('kratak', ADJ, None, 'короткий'),
    'kratke': ('kratak', ADJ, ACCM + ', ч. р.', 'короткий'),
    'tekst': ('tekst', NM, None, 'текст'),
    'tekstove': ('tekst', NM, ACCM, 'текст'),
    'obitelji': ('obitelj', NF, LOC1, 'сім’я, родина'),
    'naučiti': ('naučiti', VP, None, 'вивчити'),
    'riječi': ('riječ', NF, 'множина (називний і знахідний) або родовий відмінок множини після числа', 'слово'),
    'stranici': ('stranica', NF, LOC1, 'сторінка'),
    'pišemo': ('pisati', VI, 'теперішній час: ми', 'писати'),
    'pišem': ('pisati', VI, 'теперішній час: я', 'писати'),
    'test': ('test', NM, None, 'тест'),
    'učiti': ('učiti', VI, None, 'вчити (ся)'),
    'učite': ('učiti', VI, 'наказовий спосіб: ви (вчіться!)', 'вчити (ся)'),
    # A2
    'ispit': ('ispit', NM, None, 'іспит / екзамен'),
    'ispitu': ('ispit', NM, LOC1, 'іспит / екзамен'),
    'ispita': ('ispit', NM, GEN1, 'іспит / екзамен'),
    'jezika': ('jezik', NM, GEN1, 'мова'),
    'subotu': ('subota', NF, ACC1 + '. «u subotu» — у суботу', 'субота'),
    'dođite': ('doći', VP, 'наказовий спосіб: ви (прийдіть!)', 'прийти'),
    'minuta': ('minuta', NF, GENM + '. Після 5 і більше: «petnaest minuta»', 'хвилина'),
    'ranije': ('ranije', ADV, None, 'раніше'),
    'osobnu': ('osobna iskaznica', 'сталий вираз', ACC1 + ', ж. р.; частина виразу «osobna iskaznica»', 'посвідчення особи'),
    'iskaznicu': ('osobna iskaznica', 'сталий вираз', ACC1 + '; частина виразу «osobna iskaznica»', 'посвідчення особи'),
    'pisani': ('pisani', ADJ, None, 'письмовий'),
    'dio': ('dio', NM, None, 'частина'),
    'usmeni': ('usmeni', ADJ, None, 'усний'),
    'smijete': ('smjeti', VI, 'теперішній час: ви (і ввічливе «Ви»). «ne smijete» — не можна', 'сміти, мати дозвіл'),
    'koristiti': ('koristiti', VI, None, 'використовувати'),
    'rječnik': ('rječnik', NM, None, 'словник'),
    'rezultate': ('rezultat', NM, ACCM, 'результат'),
    'ćemo': ('htjeti', 'дієслово, недоконаний вид (що робити?)', 'майбутній час: ми (+ інфінітив: «ćemo poslati» — надішлемо)', 'хотіти'),
    'e-mailom': ('e-mail', NM, INS1 + '. «e-mailom» — електронною поштою', 'електронний лист; імейл'),
    'dana': ('dan', NM, 'родовий відмінок: «tjedan dana» — тиждень, «godinu dana» — рік', 'день'),
    'položite': ('položiti', VP, 'теперішній час: ви (і ввічливе «Ви»). «položiti ispit» — скласти іспит', 'скласти (іспит)'),
    'rujnu': ('rujan', NM, LOC1, 'вересень'),
    'bolesni': ('bolestan', ADJ, 'називний відмінок (хто? що?), множина, ч. р.', 'хворий'),
    'javite': ('javiti se', VP, IMP + '. «Javite nam se!» — дайте нам знати', 'дати знати; озватися'),
    'prije': ('prije', 'прийменник + родовий відмінок', None, 'до; перед'),
    'zovem': ('zvati se', VI, 'теперішній час: я. «zovem se» — мене звати', 'зватися'),
    'početku': ('na početku', 'сталий вираз', 'частина сталого виразу «na početku»', 'на початку'),
    'bojala': ('bojati se', VI, PF, 'боятися'),
    'bojim': ('bojati se', VI, 'теперішній час: я', 'боятися'),
    'govoriti': ('govoriti', VI, None, 'говорити'),
    'govorimo': ('govoriti', VI, 'теперішній час: ми', 'говорити'),
    'miješala': ('miješati', VI, PF, 'змішувати; плутати'),
    'profesorica': ('profesorica', NF, None, 'викладачка; вчителька'),
    'svako': ('svaki', 'займенник', ACC1 + ', с. р. «svako jutro» — щоранку', 'кожен'),
    'ponavljam': ('ponavljati', VI, 'теперішній час: я', 'повторювати'),
    'slušam': ('slušati', VI, 'теперішній час: я', 'слухати'),
    'radio': ('radio', NM, None, 'радіо'),
    'čitam': ('čitati', VI, 'теперішній час: я', 'читати'),
    'nove': ('nov', ADJ, ACCM + ', ж. р.', 'новий'),
    'jednom': ('jednom', ADV, '«jednom tjedno» — раз на тиждень', 'один раз; колись'),
    'pijem': ('piti', VI, 'теперішній час: я', 'пити'),
    'susjedom': ('susjeda', NF, INS1, 'сусідка'),
    'marijom': ('Marija', 'ім’я (жіноче)', INS1, 'Марія (ім’я)'),
    'samo': ('samo', ADV, None, 'тільки; лише'),
    'još': ('još', ADV, '«još uvijek» — досі', 'ще'),
    'više': ('više', ADV, '«više se ne bojim» — я вже не боюся', 'більше'),
    'prošli': ('prošli', ADJ, ACC1 + ', ч. р. «prošli mjesec» — минулого місяця', 'минулий'),
}
# та сама форма, інше значення в цьому тексті: код → {форма: …}
TEXT_GLOSS = {
    'RD-A1-053': {'iskaznica': ('iskaznica', NF, None, 'посвідчення; картка'),
                  'potvrdu': ('potvrda', NF, ACC1 + '. «potvrda o plaćanju» — підтвердження оплати', 'довідка / підтвердження')},
}

ASK = [
    '1. *Trebam potvrdu o adresi* — чи так кажуть у розмові (офіційно — *potvrda / uvjerenje o prebivalištu, boravištu*).',
    '2. *Imam termin u deset sati*, *Koliko dugo se čeka?*, *Kome se trebam javiti?* — чи природно.',
    '3. *Kako napreduje moje dijete?*, *Moj sin ima problema s matematikom* — розмова з учителем.',
    '4. *Nisam stigla napisati zadaću*, *Kada pišemo test?* — розмова на курсі.',
    '5. *Rezultate ćemo vam poslati e-mailom za tjedan dana* — чи не краще *u roku od tjedan dana*.',
    '6. *Učite svaki dan, ali malo* — порада викладачки.',
]

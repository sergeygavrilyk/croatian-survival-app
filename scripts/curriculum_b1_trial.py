"""
Пробний модуль у формі B1 — лише для самоперевірки генератора (gen_curriculum_b1.py --selftest, scripts/dev/b1_trial.sh).
У робочу базу не йде. Слова, діалоги й частину вправ узято з двох готових уроків A2; «Виправте помилку», лист і довгий
запис написано для проби. Формат даних уроку — scripts/curriculum_b1_rules.py; це й зразок для модулів B1.
"""
import copy

import gen_curriculum_a2_v2 as A2

MARKS = {'register': 'standard', 'regionality': 'general', 'usage_tags': []}


def _base(module: int, order: int) -> dict:
    """Урок A2 → 3 діалоги по 8 реплік і слова з мітками."""
    L = copy.deepcopy(A2.MODULES[module].LESSONS[order - 1])
    turns = [t for s in L['scenes'] for t in s[2]]
    L['scenes'] = [(*L['scenes'][i % 2][:2], turns[i * 2:i * 2 + 8]) for i in range(3)]
    L['vocab'] = [(*v, dict(MARKS)) for v in L['vocab']]
    L['scene_roles'] = ['neutral', 'problem', 'friends']
    del L['situation']       # у B1 ситуація — у кожного діалогу своя
    return L


COURSE = _base(2, 1)
COURSE.update(
    grammar='VIDN', scene_situations=['education', 'education', 'small_talk'], zivi=['bravo'], recognition=['vokabular'],
    build=[('Складіть: «Я відвідую курс двічі на тиждень.»', 'Pohađam tečaj dvaput tjedno.', ['Tečaj pohađam dvaput tjedno.', 'Dvaput tjedno pohađam tečaj.']),
           ('Складіть: «Можна платити частинами?»', 'Je li moguće plaćanje u ratama?', [])],
    fix=dict(wrong='Jučer sam dva sata napisala zadaću.', right='Jučer sam dva sata pisala zadaću.',
             why='«Dva sata» — скільки тривало, тому недоконаний вид: «pisala». «Napisala» — уже готово.'),
    listening=dict(kind='voicemail', situation='Мовна школа залишила вам повідомлення.', script=COURSE['listening']['script'], questions=[
        ('До якої групи вас записали?', ['A1', 'A2', 'B1'], 1, 1),
        ('О котрій починаються заняття?', '18', ['18:00', 'osamnaest', 'о 18', 'о шостій вечора'], 2),
        ('Що треба зробити до кінця тижня?', ['написати тест', 'принести документи', 'внести першу частину оплати'], 2, 3),
    ]),
)

HELP = _base(12, 3)
HELP.pop('write')
HELP['vocab'][-1] = ('kužiti', 'розуміти, доганяти', 'v', 'ipfv', 'Kužiš li što ti govorim?',
                     {'register': 'colloquial', 'regionality': 'general', 'usage_tags': [], 'standard_lemma': 'razumjeti'})
HELP.update(
    grammar='REK', scene_situations=['helping', 'society', 'small_talk'], zivi=['makar sat tjedno'], recognition=['kužiti'],
    build=[('Складіть: «Ми зібрали дві тонни їжі.»', 'Prikupili smo dvije tone hrane.', ['Dvije tone hrane smo prikupili.']),
           ('Складіть: «Я волонтерю в будинку для літніх людей.»', 'Volontiram u domu za starije.', ['U domu za starije volontiram.'])],
    fix=dict(wrong='Zahvalila sam volontere na pomoći.', right='Zahvalila sam volonterima na pomoći.',
             why='Українською дякуємо кому, і хорватською так само: «zahvaliti» + давальний — «volonterima».'),
    mediation=dict(direction='hr_ua', friend='Що просять принести і куди?',
                   source='Trebamo dugotrajnu hranu i higijenske potrepštine. Donesite ih u subotu u školu.',
                   points=[('їжа тривалого зберігання', [['їж'], ['продукт']]), ('засоби гігієни', [['гігієн']]), ('у суботу в школу', [['субот', 'школ']])],
                   models=['Просять принести їжу тривалого зберігання й засоби гігієни — у суботу в школу.']),
    listening=dict(
        long=True, kind='report', title='Репортаж про волонтерів',
        situation='Ви їдете в машині й слухаєте місцеве радіо. Дізнайтеся, хто допомагає людям і чого бракує.',
        script=[
            ('Dobar dan, slušate emisiju o ljudima koji pomažu drugima.', 'Добрий день, ви слухаєте передачу про людей, які допомагають іншим.'),
            ('Danas smo posjetili dvoranu škole u Zadru, gdje volonteri svake subote prikupljaju humanitarnu pomoć.',
             'Сьогодні ми побували в залі школи в Задарі, де волонтери щосуботи збирають гуманітарну допомогу.'),
            ('Akcija je počela prije dvije godine, kad je mala grupa susjeda skupila prve pakete za obitelji iz Ukrajine.',
             'Акція почалася два роки тому, коли невелика група сусідів зібрала перші пакунки для родин з України.'),
            ('Danas ih ima više od četrdeset, od studenata do umirovljenika.', 'Сьогодні їх понад сорок, від студентів до пенсіонерів.'),
            ('Najviše trebaju dugotrajnu hranu, higijenske potrepštine i toplu odjeću za djecu.',
             'Найбільше потрібні їжа тривалого зберігання, засоби гігієни й теплий одяг для дітей.'),
            ('Pakete zatim voze u dom za starije, u pučku kuhinju i obiteljima koje su tek stigle u grad.',
             'Потім пакунки везуть до будинку для літніх людей, до благодійної їдальні й родинам, які щойно приїхали до міста.'),
            ('Voditeljica akcije kaže da ljudi rado doniraju, ali da im nedostaje vozača.',
             'Керівниця акції каже, що люди охоче роблять пожертви, але їм бракує водіїв.'),
            ('Zato poziva sve koji imaju automobil i dva slobodna sata subotom da se jave.',
             'Тому вона запрошує всіх, хто має автомобіль і дві вільні години в суботу, відгукнутися.'),
            ('Prijaviti se možete u školi, radnim danom od osam do dvanaest sati.', 'Записатися можна в школі, у будні з восьмої до дванадцятої.'),
            ('Hvala što nas slušate i želimo vam ugodan dan.', 'Дякуємо, що слухаєте нас, і бажаємо гарного дня.'),
        ],
        questions=[
            dict(q='Де збирають допомогу?', options=['у лікарні', 'у шкільній залі', 'у будинку для літніх людей'], correct=1, turn=1, hr='dvoranu škole'),
            dict(q='Скільки зараз волонтерів?', answer='понад 40 (više od četrdeset)', accept=['40'], keys=[['40='], ['cetrdeset='], ['сорок']],
                 turn=3, hr='više od četrdeset', good=['više od 40', 'više od četrdeset ljudi', 'понад сорок', 'більше сорока'], gaps=['14', 'dvadeset']),
            dict(q='Кого бракує?', answer='водіїв (vozača)', keys=[['vozac'], ['воді']], turn=6, hr='nedostaje vozača',
                 good=['vozača', 'vozači s automobilom', 'водіїв', 'не вистачає водіїв'], gaps=['hrane', 'волонтерів']),
            dict(q='Як можна записатися?', options=['прийти до школи в будні', 'подзвонити на радіо', 'прийти в суботу'], correct=0, turn=8,
                 hr='u školi, radnim danom'),
        ]),
    letter=dict(
        title='Напишіть подрузі, як ви волонтерили', intro='Застосунок веде вас по одному кроку. З ваших речень складеться лист.',
        reread='Перечитайте вголос: чи всюди минулий час?',
        steps=[
            dict(title='Привітання', q='Привітайтеся й запитайте, як справи', starters=['Draga Ana,', 'Bok, Ana!'], hints=['kako si', 'dugo ti nisam pisala'],
                 points=[('привітання', [['drag'], ['bok='], ['zdravo='], ['hej=']], 'Почніть так: «Draga Ana»',
                          dict(keys=[['dobar dan='], ['dobro jutro=']], ua='Подрузі частіше пишуть «Draga Ana» або «Bok»')),
                         ('запитання, як справи', [['kako'], ['sto ima'], ['jesi li dobro=']], 'Додайте «kako si?»')],
                 example='Draga Ana, kako si? Dugo ti nisam pisala.',
                 good=['Bok, Ana! Što ima novo?', 'Zdravo, Ana, kako ide?', 'Hej, Ana! Jesi li dobro?', 'Dobar dan, Ana. Kako si?', 'Draga moja Ana, kako su tvoji?'],
                 gaps=[('Kako si, Ana?', 'привітання'), ('Draga Ana, pišem ti iz Zadra.', 'запитання, як справи')]),
            dict(title='Що ви робили', q='Коли ви волонтерили і що робили?', note='1–2 речення в минулому часі', starters=['Prošlu subotu…'],
                 hints=['humanitarna akcija', 'pakirati', 'prikupiti'],
                 points=[('що ви робили', [['volontira'], ['pomaga'], ['pakira'], ['prikup'], ['nosi']], 'Скажіть у минулому часі: «volontirala sam» або «volontirao sam»'),
                         ('коли', [['subot'], ['nedjelj'], ['jucer='], ['vikend'], ['tjed']], 'Додайте, коли це було: «u subotu»')],
                 example='U subotu sam volontirala na humanitarnoj akciji.',
                 good=['Prošlu subotu sam pakirao hranu.', 'Jučer smo prikupljali donacije.', 'Za vikend sam pomagala u pučkoj kuhinji.',
                       'Prošli tjedan volontirao sam u domu za starije.', 'U nedjelju smo nosili pakete.'],
                 gaps=[('Volontirala sam u školi.', 'коли'), ('U subotu je padala kiša.', 'що ви робили')]),
            dict(title='Кому допомогли', q='Кому ви допомогли?', starters=['Pomogli smo…'], hints=['dom za starije', 'donirati'],
                 points=[('кому допомогли', [['starij'], ['djec'], ['obitelj'], ['ljud'], ['susjed']], 'Додайте, кому: «starijima», «djeci»')],
                 example='Pakirali smo hranu za starije i za djecu.',
                 good=['Pomogli smo starijima.', 'Donirali smo igračke djeci.', 'Hrana je bila za obitelji iz Ukrajine.', 'Nosili smo pakete susjedima.',
                       'Radili smo za ljude bez posla.'],
                 gaps=[('Pakirali smo dugotrajnu hranu.', 'кому допомогли')]),
            dict(title='Що ви відчули', q='Що ви відчули і чому?', starters=['Bila sam…', 'Bio sam…'], hints=['jer', 'dirnuti', 'solidarnost'],
                 points=[('що ви відчули', [['sret'], ['zadovolj'], ['lijepo='], ['drago='], ['svidjel'], ['umor']], 'Скажіть, що відчули: «bila sam sretna»'),
                         ('причина', [['jer='], ['zato sto='], ['zbog=']], 'Додайте слово «jer» (бо)')],
                 example='Bila sam umorna, ali sretna jer su ljudi bili zahvalni.',
                 good=['Bilo mi je drago jer smo pomogli.', 'Osjećao sam se lijepo zato što su svi pomagali.', 'Bila sam zadovoljna jer je sve bilo dobro organizirano.',
                       'Svidjelo mi se zbog ljudi.', 'Bio sam sretan jer smo prikupili puno hrane.'],
                 gaps=[('Bila sam jako sretna.', 'причина'), ('Jer su ljudi pomagali.', 'що ви відчули')]),
            dict(title='Запрошення й підпис', q='Запросіть подругу й попрощайтеся', starters=['Dođi i ti…', 'Puno pozdrava,'], hints=['vidimo se', 'volontiranje'],
                 points=[('запрошення', [['dodi='], ['pridruzi='], ['mozes='], ['zelis='], ['hoces='], ['pozivam=']], 'Додайте «Dođi i ti»'),
                         ('прощання', [['pozdrav'], ['vidimo se='], ['cujemo se='], ['pusa='], ['grlim=']], 'Додайте «Puno pozdrava» і своє ім’я')],
                 example='Dođi i ti sljedeći put! Puno pozdrava, Olena',
                 good=['Želiš li volontirati sa mnom? Pusa, Olena', 'Pridruži nam se u subotu! Lijep pozdrav, Ivan', 'Možeš doći s nama. Vidimo se!',
                       'Pozivam te na sljedeću akciju. Grlim te, Olena', 'Hoćeš li pomoći? Čujemo se!'],
                 gaps=[('Dođi i ti!', 'прощання'), ('Puno pozdrava, Olena', 'запрошення')]),
        ]),
)

LESSONS = [COURSE, HELP]
# Підказка → чому можна, хоч слова немає в уроках до цього: {'nažalost': 'слово з діалогу уроку'}
HINTS_OK: dict[str, str] = {}
REVIEW_NOTES = ['- Пробний модуль: носію не потрібен.']

PROGRAM = {1: dict(title=('Проба', 'Proba'), old=None, lessons=len(LESSONS))}
GRAMMAR = {'VIDN': dict(db=None, title_ua='Вид дієслова: нюанси (проба)'), 'REK': dict(db=None, title_ua='Керування (проба)')}

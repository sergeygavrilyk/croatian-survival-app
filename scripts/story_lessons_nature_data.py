"""
Уроки з історією й картинами, 6 уроків: A1 93, 95, 100; A2 57, 74 і «Хорватія в ЄС» (A2.15) — дані для scripts/gen_story_lessons_nature.py.
Тексти власні; «Кордон, монети й міст» — наявний текст RD-A2-060 з новим абзацом про Пелєшацький міст.
Факти (грудень 2026): novilist.hr, biom.hr, ukrajinskazajednicarh.com, hrcak.srce.hr, ich.unesco.org, ec.europa.eu.

Формат словничка — як у story_lessons_places_data.py: «форма | лема | що це за слово | форма в тексті | переклад».
"""
from story_lessons_places_data import C, COMMON, gloss, pic

C.update(VOC='кличний відмінок (звертання), однина', P1='теперішній час: я', P1M='теперішній час: ми', DATM='давальний відмінок (кому? чому?), множина')

STORIES = [
    # ================================================================== A1, урок 93
    dict(
        code='RD-A1-061', level='A1', module=10, lesson_id='88e6f563-29dd-5e5d-865b-67fa47474b07', lesson_title='Урок 93: Дикі тварини',
        type='story', situation=None, title=('Клепетан і Малена', 'Klepetan i Malena'),
        body_hr=(
            'Stjepan je radio u školi u selu Brodski Varoš. Godine 1993. kraj ribnjaka našao je rodu. Lovci su je ranili i više nije mogla letjeti. '
            'Stjepan ju je odnio kući i dao joj ime Malena.\n'
            'Ljeti je Malena živjela u gnijezdu, a zimi kod Stjepana, na toplom. On joj je svaki dan donosio ribu.\n'
            'Jednog proljeća doletio je Klepetan. Zavolio je Malenu i ostao s njom cijelo ljeto. Imali su i male rode. Ali roda je divlja ptica. '
            'U kolovozu je Klepetan otišao u Afriku, a Malena je ostala sama.\n'
            'Svi su mislili: neće se vratiti. Ali u proljeće je opet bio tu! Tako je bilo gotovo dvadeset godina. Cijela Hrvatska čekala je Klepetana.\n'
            'Malena je uginula 2021. godine. Ljudi i danas pričaju o njoj i o ptici koja je svake godine letjela tisuće kilometara – samo zbog nje.'),
        body_ua=(
            'Степан працював у школі в селі Бродський Варош. 1993 року біля ставка він знайшов лелечиху. Мисливці поранили її, і вона більше не могла літати. '
            'Степан відніс її додому й назвав Маленою.\n'
            'Улітку Малена жила в гнізді, а взимку — у Степана, в теплі. Він щодня приносив їй рибу.\n'
            'Однієї весни прилетів Клепетан. Він полюбив Малену й залишився з нею на ціле літо. У них були й лелеченята. Але лелека — дикий птах. '
            'У серпні Клепетан відлетів до Африки, а Малена залишилася сама.\n'
            'Усі думали: він не повернеться. Але навесні він знову був тут! Так було майже двадцять років. Уся Хорватія чекала на Клепетана.\n'
            'Малена померла 2021 року. Люди й сьогодні розповідають про неї і про птаха, який щороку летів тисячі кілометрів — лише заради неї.'),
        gloss=gloss('''
stjepan | Stjepan | IMC | - | Степан (ім’я)
stjepana | Stjepan | IMC | {GEN1} | Степан (ім’я)
radio | raditi | VI | {PM} | працювати; робити
školi | škola | NF | {LOC1} | школа
selu | selo | NN | {LOC1} | село
brodski | Brodski Varoš | PLACE | частина назви «Brodski Varoš» | Бродський Варош (село)
varoš | Brodski Varoš | PLACE | частина назви «Brodski Varoš» | Бродський Варош (село)
kraj | kraj | PGEN | - | біля
ribnjaka | ribnjak | NM | {GEN1} | ставок (з рибою)
našao | naći | VP | {PM} | знайти
rodu | roda | NF | {ACC1} | лелека
roda | roda | NF | - | лелека
rode | roda | NF | {ACCM} | лелека
lovci | lovac | NM | {NOMM} | мисливець
ranili | raniti | VP | {PMM} | поранити
mogla | moći | VI | {PF} | могти
letjeti | letjeti | VI | - | літати, летіти
letjela | letjeti | VI | {PF} | літати, летіти
ju | ona | PRON | {ACC1} (коротка форма перед «je») | вона
odnio | odnijeti | VP | {PM} | віднести
kući | kuća | NF | «kući» — додому | будинок; дім
dao | dati | VP | {PM} | дати
joj | ona | PRON | {DAT1} (коротка форма) | вона
ime | ime | NN | - | ім’я
malena | Malena | ім’я (лелечихи) | - | Малена
malenu | Malena | ім’я (лелечихи) | {ACC1} | Малена
ljeti | ljeti | ADV | - | улітку
živjela | živjeti | VI | {PF} | жити
gnijezdu | gnijezdo | NN | {LOC1} | гніздо
zimi | zimi | ADV | - | узимку
toplom | topao | ADJ | {LOC1}, с. р. «na toplom» — у теплі | теплий
svaki | svaki | PRO | «svaki dan» — щодня | кожен
dan | dan | NM | - | день
donosio | donositi | VI | {PM} | приносити
ribu | riba | NF | {ACC1} | риба
jednog | jedan | NUM | {GEN1}, с. р. «jednog proljeća» — однієї весни | один
proljeća | proljeće | NN | {GEN1} | весна
proljeće | proljeće | NN | {ACC1}. «u proljeće» — навесні | весна
doletio | doletjeti | VP | {PM} | прилетіти
klepetan | Klepetan | ім’я (лелеки) | - | Клепетан
klepetana | Klepetan | ім’я (лелеки) | {ACC1} | Клепетан
zavolio | zavoljeti | VP | {PM} | полюбити
ostao | ostati | VP | {PM} | залишитися
ostala | ostati | VP | {PF} | залишитися
njom | ona | PRON | {INS1} («s njom» — з нею) | вона
cijelo | cijel | ADJ | {ACC1}, с. р. | цілий, увесь
ljeto | ljeto | NN | - | літо
imali | imati | VI | {PMM} | мати
male | mali | ADJ | {ACCM}, ж. р. | малий
divlja | divlji | ADJ | {NOM}, ж. р. | дикий
ptica | ptica | NF | - | птах
kolovozu | kolovoz | NM | {LOC1} | серпень
otišao | otići | VP | {PM} | піти; вирушити
afriku | Afrika | PLACE | {ACC1}. «u Afriku» — куди? | Африка
sama | sam | прикметник «сам, самотній» | {NOM}, ж. р. | сам; самотній
svi | svi | PRO | - | усі
mislili | misliti | VI | {PMM} | думати
neće | htjeti | дієслово «хотіти» (недоконаний вид); короткі форми ću, ćeš… — для майбутнього часу | майбутній час, заперечення: «neće se vratiti» — не повернеться | хотіти
vratiti | vratiti se | VP | інфінітив без «se»: «neće se vratiti» — не повернеться | повернутися
opet | opet | ADV | - | знову
tu | tu | ADV | - | тут
tako | tako | ADV | - | так
dvadeset | dvadeset | NUM | - | двадцять
godina | godina | NF | {GENM} | рік
cijela | cijel | ADJ | {NOM}, ж. р. | цілий, увесь
hrvatska | Hrvatska | PLACE | - | Хорватія
čekala | čekati | VI | {PF} | чекати
uginula | uginuti | VP | {PF}. Кажуть про тварин | загинути, померти
pričaju | pričati | VI | {P3M} | розповідати; розмовляти
o | o | PLOC | - | про
njoj | ona | PRON | {LOC1} | вона
ptici | ptica | NF | {LOC1} | птах
koja | koji | відносний займенник «який, що» | {NOM}, ж. р. | який
svake | svaki | PRO | {GEN1}, ж. р. «svake godine» — щороку | кожен
tisuće | tisuća | NF | {ACCM} | тисяча
kilometara | kilometar | NM | {GENM} | кілометр
zbog | zbog | PGEN | - | через; заради
nje | ona | PRON | {GEN1} | вона
je | biti | BE | теперішній час: він / вона / воно; допоміжне в минулому часі. А в «ranili su je» je — це «її» (від ona) | бути; є
'''),
        questions=[
            ('Чому Малена не могла літати?', 'Її поранили мисливці', ['Вона була дуже мала', 'Її поранили мисливці', 'Вона боялася моря']),
            ('Куди Клепетан летів у серпні?', 'До Африки', ['До Африки', 'До Австрії', 'На острови']),
            ('Чому Клепетан щороку повертався?', 'Заради Малени', ['Через рибу', 'Через холод', 'Заради Малени']),
        ],
        images=[
            pic('roda-gnijezdo.webp', 'Gnijezdo na stupu', 'Гніздо на стовпі, Хорватія, 2012 рік', 'Фото: велике гніздо з гілок на стовпі, у ньому стоїть білий птах із довгим дзьобом, поруч — двоє пташенят',
                'Voltteri', 'White stork and youngs in nest in Croatia.jpg', 'CC BY-SA 4.0', exercise='stork', year='2012'),
            pic('roda-draz.webp', 'Bijela roda u Dražu', 'Білий лелека в селі Драж, 2024 рік', 'Фото: білий птах із чорними крилами, червоним дзьобом і червоними ногами йде травою і несе в дзьобі суху траву',
                'Pasztilla aka Attila Terbócs', 'Darázs, fehér gólya 2024 02.jpg', 'CC BY-SA 4.0', exercise='wild', year='2024'),
        ],
        exercises={
            'stork': ('f0b1d110-fb1f-5cb9-90c0-92fe587ea2fc', 'Що означає «ris»?', 'Який птах сидить у гнізді?', 'roda', ['sova', 'galeb', 'orao'], 'roda'),
            'wild': ('f429a680-ff48-55c1-923c-708852fa70b5', 'Що означає «šišmiš»?', 'Лелека живе на волі, а не в людей. Який це птах?', 'divlji', ['domaći', 'plitak', 'tužan'], 'divlji'),
        },
    ),
    # ================================================================== A1, урок 95
    dict(
        code='RD-A1-062', level='A1', module=11, lesson_id='f1b2093d-9699-59af-92b9-ed7bdf7fad49', lesson_title='Урок 95: Хорватська кухня',
        type='message', situation=None, title=('Лист про їжу', 'Pismo o hrani'),
        body_hr=(
            'Draga mama!\n'
            'Putujem po Hrvatskoj i svaki dan probam nešto novo. U Zagrebu sam jela štrukle. To je tijesto sa svježim sirom, kuhano ili pečeno. '
            'Malo su kao naši varenyky, ali su veći!\n'
            'U Slavoniji sam probala kulen. To je ljuta kobasica. Pojela sam jedan komad i popila dvije čaše vode.\n'
            'Na otoku Pagu jela sam paški sir. Ovce tamo žive blizu mora, zato je i sir malo slan.\n'
            'U Splitu je baka Marija kuhala pašticadu. To je meso u tamnom, slatkom umaku. Prvo stoji u octu cijelu noć, a onda se dugo kuha. '
            '„Za dobro jelo treba vremena”, kaže baka.\n'
            'Poslije ručka bile su fritule, male i slatke. „Samo jednu”, rekla sam. Pojela sam ih deset!\n'
            'Sada znam: svaki kraj Hrvatske ima svoj okus. Ali tvoj boršč je i dalje najbolji.\n'
            'Tvoja Daša'),
        body_ua=(
            'Люба мамо!\n'
            'Я подорожую Хорватією і щодня куштую щось нове. У Загребі я їла штруклі. Це тісто зі свіжим сиром, варене або печене. '
            'Вони трохи схожі на наші вареники, але більші!\n'
            'У Славонії я скуштувала кулен. Це гостра ковбаса. Я з’їла один шматок і випила дві склянки води.\n'
            'На острові Паг я їла пазький сир. Вівці там живуть біля моря, тому й сир трохи солоний.\n'
            'У Спліті бабуся Марія готувала паштицаду. Це м’ясо в темному солодкому соусі. Спершу воно цілу ніч стоїть в оцті, а потім довго вариться. '
            '«На добру страву потрібен час», — каже бабуся.\n'
            'Після обіду були фрітуле, маленькі й солодкі. «Лише одну», — сказала я. З’їла десять!\n'
            'Тепер я знаю: кожен край Хорватії має свій смак. Але твій борщ і далі найкращий.\n'
            'Твоя Даша'),
        gloss=gloss('''
draga | drag | ADJ | {VOC}, ж. р. | дорогий, любий
mama | mama | NF | - | мама
putujem | putovati | VI | {P1} | подорожувати
po | po | PLOC | - | по
hrvatskoj | Hrvatska | PLACE | {LOC1} | Хорватія
hrvatske | Hrvatska | PLACE | {GEN1} | Хорватія
svaki | svaki | PRO | «svaki dan» — щодня | кожен
dan | dan | NM | - | день
probam | probati | VB | {P1} | куштувати; пробувати
probala | probati | VB | {PF} | куштувати; пробувати
nešto | nešto | PRO | - | щось
novo | nov | ADJ | {ACC1}, с. р. «nešto novo» — щось нове | новий
zagrebu | Zagreb | PLACE | {LOC1} | Загреб (столиця Хорватії)
sam | biti | BE | теперішній час: я. Допоміжне в минулому часі («jela sam» — я їла) | бути; є
jela | jesti | VI | {PF} | їсти
štrukle | štrukli | NMP | {ACCM} | штруклі (тісто з сиром)
tijesto | tijesto | NN | - | тісто
sa | s | PREP_S | форма прийменника s перед с-, з-, ш-, ж-: «sa svježim sirom» | з (разом із)
svježim | svježi sir | MW | {INS1}; частина виразу «svježi sir» | свіжий (кисломолочний) сир
sirom | svježi sir | MW | {INS1}; частина виразу «svježi sir» | свіжий (кисломолочний) сир
kuhano | kuhan | ADJ | {NOM}, с. р. | варений
pečeno | pečen | ADJ | {NOM}, с. р. | печений, смажений
malo | malo | ADV | - | мало; трохи
kao | kao | сполучник «як» | - | як
naši | naš | POSS | {NOMM}, ч. р. | наш
varenyky | varenyky | українське слово латиницею, множина | - | вареники
veći | velik | ADJ | вищий ступінь: «veći» — більший; {NOMM}, ч. р. | великий
slavoniji | Slavonija | PLACE | {LOC1} | Славонія
kulen | kulen | NM | - | кулен (гостра славонська ковбаса)
ljuta | ljut | ADJ | {NOM}, ж. р. | гострий (про їжу); злий
kobasica | kobasica | NF | - | ковбаса; сосиска
pojela | pojesti | VP | {PF} | з’їсти
jedan | jedan | NUM | - | один
komad | komad | NM | - | шматок; штука
popila | popiti | VP | {PF} | випити
dvije | dva | NUM | ж. р. | два
čaše | čaša | NF | форма після 2, 3, 4 (як родовий однини) | склянка
vode | voda | NF | {GEN1} | вода
otoku | otok | NM | {LOC1} | острів
pagu | Pag | PLACE | {LOC1} | Паг (острів)
paški | paški sir | MW | частина виразу «paški sir» | пазький сир (з острова Паг)
sir | sir | NM | «paški sir» — пазький сир | сир
ovce | ovca | NF | {NOMM} | вівця
tamo | tamo | ADV | - | там; туди
žive | živjeti | VI | {P3M} | жити
blizu | blizu | PGEN | - | близько, біля
mora | more | NN | {GEN1} | море
slan | slan | ADJ | - | солоний
splitu | Split | PLACE | {LOC1} | Спліт (місто)
baka | baka | NF | - | бабуся
marija | Marija | IMF | - | Марія (ім’я)
kuhala | kuhati | VI | {PF} | варити; готувати їжу
kuha | kuhati | VI | {P3}. «kuha se» — вариться | варити; готувати їжу
pašticadu | pašticada | NF | {ACC1} | паштицада (далматинська тушкована яловичина)
meso | meso | NN | - | м’ясо
tamnom | taman | ADJ | {LOC1}, ч. р. | темний
slatkom | sladak | ADJ | {LOC1}, ч. р. | солодкий
slatke | sladak | ADJ | {NOMM}, ж. р. | солодкий
umaku | umak | NM | {LOC1} | соус
prvo | prvo | прислівник «спочатку» | - | спочатку
stoji | stajati | VI | {P3} | стояти
octu | ocat | NM | {LOC1} | оцет
cijelu | cijel | ADJ | {ACC1}, ж. р. | цілий, увесь
noć | noć | NF | - | ніч
dugo | dugo | ADV | - | довго
dobro | dobar | ADJ | {ACC1}, с. р. | добрий; гарний
jelo | jelo | NN | - | страва
treba | trebati | VI | {P3}: «treba vremena» — потрібен час | потребувати; «treba» — треба
vremena | vrijeme | NN | {GEN1} | час; погода
ručka | ručak | NM | {GEN1} | обід
bile | biti | BE | {PFM} | бути; є
fritule | fritule | NFP | - | фрітуле (маленькі пончики)
male | mali | ADJ | {NOMM}, ж. р. | малий
jednu | jedan | NUM | {ACC1}, ж. р. | один
rekla | reći | VP | {PF} | сказати
ih | oni | PRON | {GENM} (коротка форма) | вони
deset | deset | NUM | - | десять
sada | sada | ADV | - | зараз, тепер
znam | znati | VI | {P1} | знати
kraj | kraj | NM | - | край, місцевість; кінець
ima | imati | VI | {P3} | мати
svoj | svoj | присвійний займенник «свій» | - | свій
okus | okus | NM | - | смак
tvoj | tvoj | POSS | - | твій
tvoja | tvoj | POSS | {NOM}, ж. р. | твій
boršč | boršč | NM | - | борщ
dalje | dalje | ADV | «i dalje» — і далі, досі | далі
najbolji | dobar | ADJ | найвищий ступінь: «najbolji» — найкращий | добрий; гарний
daša | Daša | IMF | - | Даша (ім’я)
za | za | PACC | - | для; за
'''),
        questions=[
            ('Що таке кулен?', 'Гостра ковбаса', ['Солодкий пончик', 'Гостра ковбаса', 'Солоний сир']),
            ('Чому пазький сир солоний?', 'Вівці живуть біля моря', ['Вівці живуть біля моря', 'Він цілу ніч стоїть в оцті', 'Його варять у морській воді']),
            ('Скільки фрітуле з’їла Даша?', 'Десять', ['Одну', 'Дві', 'Десять']),
        ],
        images=[
            pic('strukli.webp', 'Štrukli u Zagrebu', 'Штруклі в загребському ресторані, 2024 рік', 'Фото: запечена страва під білою сметанною скоринкою в білій формі, поруч — виделки, склянки й келихи',
                'Gveret Tered', 'Zagorski Štrukli - La Štruk restaurant.jpg', 'CC BY-SA 4.0', exercise='strukli', year='2024'),
            pic('pasticada.webp', 'Dalmatinska pašticada', 'Далматинська паштицада, 2021 рік', 'Фото: на білій тарілці шматок темного м’яса в густому коричневому соусі',
                'Ponor', 'Pašticada - Dalmatinska pašticada - Dalmatian pot roast - Croatia.jpg', 'CC BY-SA 4.0', exercise='pasticada', year='2021'),
        ],
        exercises={
            'strukli': ('e6edf0b6-252d-5563-98b0-8edb7a84b891', 'Що означає «orahnjača»?', 'Це тісто зі свіжим сиром. Що це за страва?', 'štrukli', ['sarma', 'fritule', 'makovnjača'], 'štrukli'),
            'pasticada': ('a5bd9209-1e7c-5f49-bf40-1c20020a9ed9', 'Що означає «pašticada»?', 'М’ясо в темному соусі, далматинська страва. Як вона називається?', 'pašticada', ['crni rižot', 'brudet', 'kremšnita'], 'pašticada'),
        },
    ),
    # ================================================================== A1, урок 100
    dict(
        code='RD-A1-063', level='A1', module=11, lesson_id='b026f1b1-879d-59b5-8506-ee99e128c9c1', lesson_title='Урок 100: Фестивалі й карнавали',
        type='story', situation=None, title=('Дзвони, що проганяють зиму', 'Zvona koja tjeraju zimu'),
        body_hr=(
            'Zima je. Selo blizu Rijeke još je tiho. Odjednom se čuju zvona. Dolaze zvončari!\n'
            'Na glavi imaju velike maske s rogovima i crvenim jezikom. Na leđima nose ovčju kožu, a oko struka teško zvono. Mali Luka se boji i drži djeda za ruku.\n'
            '„Ne boj se”, kaže djed. „To su naši prijatelji. Oni tjeraju zimu i zlo, a zovu proljeće.”\n'
            'Djed je nekad i sam bio zvončar. Zvončari idu od sela do sela i hodaju cijeli dan. Ljudi ih svugdje čekaju s hranom i vinom. '
            'Od 2009. godine ovaj je običaj na popisu UNESCO-a.\n'
            'U nedjelju svi idu u Rijeku na veliki karneval. Na ulici su glazba, ples i tisuće maski. Na kraju ljudi spale Pusta, veliku lutku. '
            'Pust je kriv za sve loše u staroj godini!\n'
            'Luka se više ne boji. „Djede, kad ću ja biti zvončar?”\n'
            '„Kad pojedeš ručak”, smije se djed. „Zvono je teško!”'),
        body_ua=(
            'Зима. У селі біля Рієки ще тихо. Раптом чути дзвони. Ідуть дзвонарі!\n'
            'На голові в них великі маски з рогами й червоним язиком. На спині вони носять овечу шкуру, а навколо пояса — важкий дзвін. Малий Лука боїться й тримає дідуся за руку.\n'
            '«Не бійся, — каже дідусь. — Це наші друзі. Вони проганяють зиму й зло і кличуть весну».\n'
            'Дідусь колись і сам був дзвонарем. Дзвонарі йдуть від села до села й ходять цілий день. Люди всюди чекають на них з їжею та вином. '
            'Із 2009 року цей звичай — у списку ЮНЕСКО.\n'
            'У неділю всі їдуть до Рієки на великий карнавал. На вулиці музика, танці й тисячі масок. Наприкінці люди спалюють Пуста, велику ляльку. '
            'Пуст винен у всьому поганому, що було в старому році!\n'
            'Лука більше не боїться. «Дідусю, коли я буду дзвонарем?»\n'
            '«Коли з’їси обід, — сміється дідусь. — Дзвін важкий!»'),
        gloss=gloss('''
zima | zima | NF | - | зима
zimu | zima | NF | {ACC1} | зима
selo | selo | NN | - | село
sela | selo | NN | {GEN1} | село
blizu | blizu | PGEN | - | близько, біля
rijeke | Rijeka | PLACE | {GEN1} | Рієка (місто)
rijeku | Rijeka | PLACE | {ACC1}. «u Rijeku» — куди? | Рієка (місто)
tiho | tiho | ADV | - | тихо
odjednom | odjednom | ADV | - | раптом
čuju | čuti | VB | {P3M}. «čuju se» — чутно | чути
zvona | zvono | NN | {NOMM} | дзвін
zvono | zvono | NN | - | дзвін
dolaze | dolaziti | VI | {P3M} | приходити, прибувати
zvončari | zvončari | NMP | - | дзвонарі (ряджені з дзвонами)
zvončar | zvončari | NM | однина: «zvončar» — один із дзвонарів | дзвонар
glavi | glava | NF | {LOC1} | голова
imaju | imati | VI | {P3M} | мати
velike | velik | ADJ | {ACCM}, ж. р. | великий
veliki | velik | ADJ | {ACC1}, ч. р. (означена форма) | великий
veliku | velik | ADJ | {ACC1}, ж. р. | великий
maske | maska | NF | {ACCM} | маска
maski | maska | NF | {GENM} | маска
rogovima | rog | NM | {INSM} | ріг
crvenim | crven | ADJ | {INS1}, ч. р. | червоний
jezikom | jezik | NM | {INS1} | язик; мова
leđima | leđa | іменник, с. р., лише множина | {LOCM} | спина
nose | nositi | VI | {P3M} | носити
ovčju | ovčja koža | MW | {ACC1}; частина виразу «ovčja koža» | овеча шкура
kožu | ovčja koža | MW | {ACC1}; частина виразу «ovčja koža» | овеча шкура
oko | oko | PGEN | - | навколо; близько
struka | struk | NM | {GEN1} | талія, пояс
teško | težak | ADJ | {NOM}, с. р. | важкий
mali | mali | ADJ | - | малий
luka | Luka | IMC | - | Лука (ім’я)
boji | bojati se | VI | {P3} | боятися
boj | bojati se | VI | наказовий спосіб: ти («ne boj se» — не бійся) | боятися
drži | držati | VI | {P3} | тримати
djeda | djed | NM | {ACC1} | дідусь
djed | djed | NM | - | дідусь
djede | djed | NM | {VOC} | дідусь
ruku | ruka | NF | {ACC1} | рука
naši | naš | POSS | {NOMM}, ч. р. | наш
prijatelji | prijatelj | NM | {NOMM} | друг
oni | oni | PRON | - | вони
tjeraju | tjerati | VI | {P3M} | проганяти, гнати
zlo | zlo | NN | - | зло
zovu | zvati | VI | {P3M} | кликати; називати
proljeće | proljeće | NN | - | весна
sam | sam | прикметник «сам» | - | сам; самотній
idu | ići | VI | {P3M} | іти, їхати
hodaju | hodati | VI | {P3M} | ходити
cijeli | cijel | ADJ | {ACC1}, ч. р. (означена форма) | цілий, увесь
dan | dan | NM | - | день
ih | oni | PRON | {ACCM} (коротка форма) | вони
svugdje | svugdje | ADV | - | всюди
čekaju | čekati | VI | {P3M} | чекати
hranom | hrana | NF | {INS1} | їжа
vinom | vino | NN | {INS1} | вино
ovaj | ovaj | DEM | - | цей
običaj | običaj | NM | - | звичай
popisu | popis | NM | {LOC1} | список
unesco-a | UNESCO | назва організації | {GEN1} | ЮНЕСКО
nedjelju | nedjelja | NF | {ACC1}. «u nedjelju» — у неділю | неділя
svi | svi | PRO | - | усі
karneval | karneval | NM | - | карнавал
ulici | ulica | NF | {LOC1} | вулиця
glazba | glazba | NF | - | музика
ples | ples | NM | - | танець
tisuće | tisuća | NF | {NOMM} | тисяча
kraju | kraj | NM | {LOC1}. «na kraju» — наприкінці | кінець; край
spale | spaliti | VP | {P3M} | спалити
pusta | Pust | ім’я (карнавальної ляльки) | {ACC1} | Пуст
pust | Pust | ім’я (карнавальної ляльки) | - | Пуст
lutku | lutka | NF | {ACC1} | лялька
kriv | kriv | ADJ | «kriv za …» — винен у … | винний
sve | sve | PRO | - | усе
loše | loš | ADJ | {ACC1}, с. р. | поганий
staroj | star | ADJ | {LOC1}, ж. р. | старий
godini | godina | NF | {LOC1} | рік
ću | htjeti | дієслово «хотіти» (недоконаний вид); короткі форми ću, ćeš… — для майбутнього часу | майбутній час: я («ću biti» — буду) | хотіти
ja | ja | PRON | - | я
biti | biti | BE | - | бути; є
pojedeš | pojesti | VP | теперішній час: ти. «kad pojedeš» — коли з’їси | з’їсти
ručak | ručak | NM | - | обід
smije | smijati se | VI | {P3}. «smije se» — сміється | сміятися
'''),
        questions=[
            ('Навіщо дзвонарі ходять селами?', 'Щоб прогнати зиму', ['Щоб прогнати зиму', 'Щоб продати маски', 'Щоб знайти вівцю']),
            ('Ким колись був дідусь?', 'Дзвонарем', ['Музикантом', 'Дзвонарем', 'Кухарем']),
            ('Що роблять із Пустом наприкінці?', 'Спалюють', ['Дарують дітям', 'Кидають у море', 'Спалюють']),
        ],
        images=[
            pic('zvoncar-maska.webp', 'Halubajski zvončar', 'Халубайський дзвонар, Вишково, 2008 рік', 'Фото: людина у великій білій звіриній масці й овечій шкурі танцює на сцені, піднявши кулак',
                'Roberta F.', 'Zvoncari viskovo 2008 9.jpg', 'CC BY-SA 3.0', exercise='bells', year='2008'),
            pic('zvoncar-viskovo.webp', 'Zvončar na Viškovu', 'Дзвонар зняв маску, Вишково, 2008 рік', 'Фото: чоловік у смугастій сорочці й овечій шкурі, маска відкинута на спину, обома руками він тримає її за краї',
                'Roberta F.', 'Zvoncari viskovo 2008 1.jpg', 'CC BY-SA 3.0', exercise='horn', year='2008'),
        ],
        exercises={
            'bells': ('cc5e78e8-cdf4-5e52-b3ac-3caa54eb24a3', 'Що означає «zvončari»?', 'Хто ходить селами в таких масках і проганяє зиму?', 'zvončari', ['kostim', 'poklade', 'bubanj'], 'zvončari'),
            'horn': ('c9cc2607-e2ed-5df0-8eb2-d42b24aa12cc', 'Як хорватською «танець»?', 'За що чоловік тримає свою маску?', 'rog', ['bubanj', 'konfeti', 'kostim'], 'rog'),
        },
    ),
    # ================================================================== A2, урок 57
    dict(
        code='RD-A2-068', level='A2', module=9, lesson_id='03c6044d-1ebf-5dee-becb-e4748f65511c', lesson_title='Урок 57: Природа й охорона довкілля',
        type='article', situation=None, title=('Перший політ', 'Prvi let'),
        body_hr=(
            'Na otoku Cresu, iznad mora, živi bjeloglavi sup. To je jedna od najvećih ptica u Hrvatskoj: kad leti, široka je više od dva i pol metra. Ova je vrsta ugrožena.\n'
            'Supovi rade gnijezda na stijenama, odmah iznad mora. Kad mlada ptica prvi put leti, još nema iskustva. Ako je uplaši brod, može pasti u more. '
            'Iz vode teško može sama poletjeti.\n'
            'Zato ljeti u oporavilištu u mjestu Beli često zvoni telefon. „U moru je velika ptica!” govore ljudi s broda. '
            'Spasioci odmah dolaze, a pomažu im ljudi iz mjesta i volonteri. Mokra i umorna ptica dobije hranu, vodu i mir.\n'
            'Nakon oporavka dolazi najljepši dan. Vrata se otvore, ptica stane na kraj stijene, raširi krila i poleti. Ljudi dolje šute, a neki i plaču.\n'
            'Zašto su supovi važni? Jedu uginule životinje i tako čiste prirodu. I mi im možemo pomoći: ne vozimo brod blizu stijena i ne bacamo smeće u more.'),
        body_ua=(
            'На острові Црес, високо над морем, живе білоголовий сип. Це один із найбільших птахів Хорватії: коли летить, він завширшки понад два з половиною метри. Цей вид під загрозою.\n'
            'Сипи роблять гнізда на скелях, просто над морем. Коли молодий птах летить уперше, він ще не має досвіду. Якщо його злякає човен, він може впасти в море. '
            'З води йому важко злетіти самому.\n'
            'Тому влітку в центрі порятунку в містечку Белі часто дзвонить телефон. «У морі великий птах!» — кажуть люди з човна. '
            'Рятувальники одразу приїжджають, а допомагають їм люди з містечка й волонтери. Мокрий і втомлений птах отримує їжу, воду й спокій.\n'
            'Після одужання настає найкращий день. Двері відчиняються, птах стає на край скелі, розправляє крила й летить. Люди внизу мовчать, а дехто й плаче.\n'
            'Чому сипи важливі? Вони їдять загиблих тварин і так очищують природу. І ми можемо їм допомогти: не підпливати човном близько до скель і не кидати сміття в море.'),
        gloss=gloss('''
otoku | otok | NM | {LOC1} | острів
cresu | Cres | PLACE | {LOC1} | Црес (острів)
iznad | iznad | PGEN | - | над
mora | more | NN | {GEN1} | море
more | more | NN | {ACC1}. «u more» — куди? | море
moru | more | NN | {LOC1} | море
živi | živjeti | VI | {P3} | жити
bjeloglavi | bjeloglavi sup | MW | частина виразу «bjeloglavi sup» | білоголовий сип (великий хижий птах)
sup | bjeloglavi sup | MW | коротко від «bjeloglavi sup» | білоголовий сип (великий хижий птах)
supovi | bjeloglavi sup | MW | {NOMM}; коротко від «bjeloglavi sup» | білоголовий сип (великий хижий птах)
jedna | jedan | NUM | {NOM}, ж. р. «jedna od najvećih» — одна з найбільших | один
najvećih | velik | ADJ | найвищий ступінь: «najveći» — найбільший; {GENM} | великий
ptica | ptica | NF | «velika ptica» — називний однини; «jedna od najvećih ptica» — родовий множини | птах
hrvatskoj | Hrvatska | PLACE | {LOC1} | Хорватія
krila | krilo | NN | {ACCM} | крило
dva | dva | NUM | - | два
pol | pol | «з половиною»: «dva i pol» — два з половиною | - | половина
metra | metar | NM | форма після 2, 3, 4 (як родовий однини) | метр
ova | ovaj | DEM | {NOM}, ж. р. | цей
vrsta | vrsta | NF | - | вид
ugrožena | ugrožen | ADJ | {NOM}, ж. р. | під загрозою, зникаючий
rade | raditi | VI | {P3M} | робити; працювати
gnijezda | gnijezdo | NN | {ACCM} | гніздо
stijenama | stijena | NF | {LOCM} | скеля
stijene | stijena | NF | {GEN1} | скеля
stijena | stijena | NF | {GENM} | скеля
odmah | odmah | ADV | - | одразу; просто (поруч)
mlada | mlad | ADJ | {NOM}, ж. р. | молодий
prvi | prvi put | MW | частина виразу «prvi put» | уперше
put | prvi put | MW | частина виразу «prvi put» | уперше
leti | letjeti | VI | {P3} | літати, летіти
nema | nema | дієслово | «nema iskustva» — не має досвіду | немає (+ родовий відмінок)
iskustva | iskustvo | NN | {GEN1} | досвід
ako | ako | CONJ | - | якщо
uplaši | uplašiti | VP | {P3} | злякати
brod | brod | NM | - | корабель; човен
broda | brod | NM | {GEN1} | корабель; човен
može | moći | VI | {P3} | могти
pasti | pasti | VP | - | впасти
vode | voda | NF | {GEN1} | вода
vodu | voda | NF | {ACC1} | вода
teško | teško | ADV | - | важко
sama | sam | прикметник «сам» | {NOM}, ж. р. | сам; самотній
poletjeti | poletjeti | VP | - | злетіти
poleti | poletjeti | VP | {P3} | злетіти
ljeti | ljeti | ADV | - | улітку
oporavilištu | oporavilište | NN | {LOC1} | центр порятунку (тварин)
mjestu | mjesto | NN | {LOC1} | місце; містечко
mjesta | mjesto | NN | {GEN1} | місце; містечко
govore | govoriti | VI | {P3M} | говорити
široka | širok | ADJ | {NOM}, ж. р. | широкий
dolaze | dolaziti | VI | {P3M} | приходити, прибувати
kraj | kraj | NM | - | край; кінець
je | biti | BE | теперішній час: він / вона / воно. А в «ako je uplaši» je — це «її» (від ona) | бути; є
beli | Beli | PLACE | - | Белі (село на острові Црес)
često | često | ADV | - | часто
zvoni | zvoniti | VI | {P3} | дзвонити
telefon | telefon | NM | - | телефон
velika | velik | ADJ | {NOM}, ж. р. | великий
spasioci | spasilac | NM | {NOMM} | рятувальник
pomažu | pomagati | VI | {P3M} | допомагати
im | oni | PRON | {DATM} (коротка форма) | вони
volonteri | volonter | NM | {NOMM} | волонтер
mokra | mokar | ADJ | {NOM}, ж. р. | мокрий
umorna | umoran | ADJ | {NOM}, ж. р. | втомлений
dobije | dobiti | VP | {P3} | отримати
hranu | hrana | NF | {ACC1} | їжа
mir | mir | NM | - | мир; спокій
nakon | nakon | PGEN | - | після
oporavka | oporavak | NM | {GEN1} | одужання
dolazi | dolaziti | VI | {P3} | приходити
najljepši | lijep | ADJ | найвищий ступінь: «najljepši» — найкращий, найгарніший | гарний
dan | dan | NM | - | день
vrata | vrata | іменник, с. р., лише множина | - | двері
otvore | otvoriti | VP | {P3M}. «otvore se» — відчиняться | відчинити
stane | stati | VP | {P3} | стати
raširi | raširiti | VP | {P3} | розправити; розширити
dolje | dolje | ADV | - | унизу
šute | šutjeti | VI | {P3M} | мовчати
neki | neki | PRO | {NOMM}, ч. р. | деякий; хтось
plaču | plakati | VI | {P3M} | плакати
zašto | zašto | ADV | - | чому
važni | važan | ADJ | {NOMM}, ч. р. | важливий
jedu | jesti | VI | {P3M} | їсти
uginule | uginuo | ADJ | {ACCM}, ж. р. Кажуть про тварин | загиблий, мертвий
životinje | životinja | NF | {ACCM} | тварина
tako | tako | ADV | - | так
čiste | čistiti | VI | {P3M} | чистити, прибирати
prirodu | priroda | NF | {ACC1} | природа
mi | mi | PRON | - | ми
možemo | moći | VI | {P1M} | могти
pomoći | pomoći | VP | - | допомогти
vozimo | voziti | VI | {P1M} | везти; вести (машину, човен)
blizu | blizu | PGEN | - | близько, біля
bacamo | bacati smeće | MW | {P1M}; частина виразу «bacati smeće» | кидати сміття, смітити
smeće | bacati smeće | MW | частина виразу «bacati smeće» | кидати сміття, смітити
su | biti | BE | теперішній час: вони | бути; є
'''),
        questions=[
            ('Чому молодий птах може впасти в море?', 'Його може злякати човен', ['Він шукає рибу', 'Він занадто старий', 'Його може злякати човен']),
            ('Хто допомагає рятувальникам?', 'Місцеві жителі й волонтери', ['Місцеві жителі й волонтери', 'Лише поліція', 'Рибалки з Італії']),
            ('Чим сипи корисні для природи?', 'Їдять загиблих тварин', ['Садять ліс', 'Їдять загиблих тварин', 'Збирають сміття']),
        ],
        images=[
            pic('sup-let.webp', 'Bjeloglavi sup u letu', 'Білоголовий сип у польоті, фото з Іспанії', 'Фото: великий коричневий птах із широко розправленими крилами летить повз скелю',
                'BirdingInSpain', 'Griffon Vulture, Gyps fulvus, in flight.jpg', 'CC BY-SA 3.0', exercise='species'),
            pic('beli-centar.webp', 'Dvorište centra u Belom', 'Подвір’я центру в Белі на острові Црес', 'Фото: кам’яне подвір’я з деревами, лавою і стовпом із дерев’яними вказівниками',
                'Croq', 'Caput-Insuale-Beli1.JPG', 'CC BY-SA 3.0', exercise='helper'),
        ],
        exercises={
            'species': ('67a54174-a4ff-5526-a988-a09533f3e8e6', 'Що означає «štedjeti vodu»?', 'Таких птахів у Хорватії мало, вони можуть зникнути. Який це вид?', 'ugrožen', ['zagađen', 'jednokratan', 'višekratan'], 'ugrožen'),
            'helper': ('1a66e9ce-53d2-5b9f-905c-55f6864eb61a', 'Як хорватською «волонтер»?', 'Тут рятують птахів. Хто допомагає в центрі безкоштовно?', 'volonter', ['lovac', 'kupac', 'ministar'], 'volonter'),
        },
    ),
    # ================================================================== A2, урок 74
    dict(
        code='RD-A2-069', level='A2', module=12, lesson_id='695e119d-c66c-5c02-9f3e-a2a161403585', lesson_title='Урок 74: Українська громада й організації',
        type='story', situation=None, title=('Писанки з Липовлян', 'Pisanice iz Lipovljana'),
        body_hr=(
            'Darja je iz Harkova i živi u Zagrebu. Jedne subote prijateljica ju je pozvala u Lipovljane, malo mjesto blizu Novske. „Idemo raditi pisanice”, rekla je.\n'
            'U dvorani je sjedila gospođa Olga. „Dobar dan”, rekla je na ukrajinskom. Darja se iznenadila: Olga je rođena u Hrvatskoj!\n'
            '„Moji su preci došli iz Galicije prije više od sto godina”, pričala je Olga. „Bili su siromašni, a ovdje je bilo zemlje. Nisu znali jezik. '
            'Donijeli su samo ono što ne treba kofer: pjesme, molitve i recepte.”\n'
            'Rusini su u Hrvatsku stigli još ranije. U selima kraj Vukovara i danas čuvaju svoj jezik, a nedjeljom idu u grkokatoličku crkvu.\n'
            'Godine 1992. Ukrajinci u Lipovljanima osnovali su kulturno društvo „Karpati”. Članovi pjevaju, plešu i pokazuju djeci kako se ukrašavaju pisanice.\n'
            'Darja je dugo crtala tanke linije voskom. Prvi put nakon dolaska u Hrvatsku nije mislila na papire i rokove.\n'
            '„Dođi opet”, rekla je Olga. „Ovdje si kod kuće.”'),
        body_ua=(
            'Дар’я з Харкова, живе в Загребі. Однієї суботи подруга запросила її до Липовлян, маленького містечка біля Новської. «Їдемо робити писанки», — сказала вона.\n'
            'У залі сиділа пані Ольга. «Добрий день», — сказала вона українською. Дар’я здивувалася: Ольга народилася в Хорватії!\n'
            '«Мої предки приїхали з Галичини понад сто років тому, — розповідала Ольга. — Вони були бідні, а тут була земля. Мови не знали. '
            'Привезли лише те, для чого не потрібна валіза: пісні, молитви й рецепти».\n'
            'Русини прибули до Хорватії ще раніше. У селах біля Вуковара вони й сьогодні бережуть свою мову, а в неділю йдуть до греко-католицької церкви.\n'
            '1992 року українці в Липовлянах заснували культурне товариство «Карпати». Його члени співають, танцюють і показують дітям, як оздоблювати писанки.\n'
            'Дар’я довго малювала воском тонкі лінії. Уперше після приїзду до Хорватії вона не думала про документи й терміни.\n'
            '«Приходь ще, — сказала Ольга. — Тут ти вдома».'),
        gloss=gloss('''
darja | Darja | IMF | - | Дар’я (ім’я)
harkova | Harkiv | PLACE | {GEN1} | Харків (місто)
živi | živjeti | VI | {P3} | жити
zagrebu | Zagreb | PLACE | {LOC1} | Загреб (столиця Хорватії)
jedne | jedan | NUM | {GEN1}, ж. р. «jedne subote» — однієї суботи | один
subote | subota | NF | {GEN1} | субота
prijateljica | prijateljica | NF | - | подруга
ju | ona | PRON | {ACC1} (коротка форма перед «je») | вона
pozvala | pozvati | VP | {PF} | запросити
lipovljane | Lipovljani | PLACE | {ACCM}. «u Lipovljane» — куди? | Липовляни (містечко)
lipovljanima | Lipovljani | PLACE | {LOCM} | Липовляни (містечко)
malo | mali | ADJ | {ACC1}, с. р. | малий
mjesto | mjesto | NN | - | місце; містечко
blizu | blizu | PGEN | - | близько, біля
novske | Novska | PLACE | {GEN1} | Новська (місто)
idemo | ići | VI | {P1M} | іти, їхати
raditi | raditi | VI | - | робити; працювати
pisanice | pisanica | NF | «raditi pisanice» — знахідний множини; «ukrašavaju se pisanice» — називний множини | писанка
rekla | reći | VP | {PF} | сказати
dvorani | dvorana | NF | {LOC1} | зал
sjedila | sjediti | VI | {PF} | сидіти
gospođa | gospođa | NF | - | пані
olga | Olga | IMF | - | Ольга (ім’я)
dobar | dobar | ADJ | - | добрий; гарний
dan | dan | NM | - | день
ukrajinskom | ukrajinski | прикметник «український»; як іменник — українська мова | {LOC1}. «na ukrajinskom» — українською | українська (мова); український
iznenadila | iznenaditi se | VP | {PF} | здивуватися
rođena | rođen | ADJ | {NOM}, ж. р. «rođena je» — вона народилася | народжений
hrvatskoj | Hrvatska | PLACE | {LOC1} | Хорватія
hrvatsku | Hrvatska | PLACE | {ACC1}. «u Hrvatsku» — куди? | Хорватія
moji | moj | POSS | {NOMM}, ч. р. | мій
preci | predak | NM | {NOMM} | предок
došli | doći | VP | {PMM} | прийти, приїхати
galicije | Galicija | PLACE | {GEN1} | Галичина
prije | prije | PGEN | «prije više od sto godina» — понад сто років тому | до; тому
sto | sto | NUM | - | сто
godina | godina | NF | {GENM} | рік
pričala | pričati | VI | {PF} | розповідати; розмовляти
bili | biti | BE | {PMM} | бути; є
siromašni | siromašan | ADJ | {NOMM}, ч. р. | бідний
ovdje | ovdje | ADV | - | тут
zemlje | zemlja | NF | {GEN1} | земля; країна
znali | znati | VI | {PMM} | знати
jezik | jezik | NM | - | мова; язик
donijeli | donijeti | VP | {PMM} | принести, привезти
ono | ono | DEM | «ono što» — те, що | те
treba | trebati | VI | {P3}: «što ne treba kofer» — що не потребує валізи | потребувати; «treba» — треба
kofer | kofer | NM | - | валіза
pjesme | pjesma | NF | {ACCM} | пісня; вірш
molitve | molitva | NF | {ACCM} | молитва
recepte | recept | NM | {ACCM} | рецепт
rusini | Rusini | назва народу, множина | - | русини
stigli | stići | VP | {PMM} | прибути
ranije | ranije | ADV | - | раніше
selima | selo | NN | {LOCM} | село
kraj | kraj | PGEN | - | біля
vukovara | Vukovar | PLACE | {GEN1} | Вуковар (місто)
čuvaju | čuvati | VI | {P3M} | берегти, зберігати
svoj | svoj | присвійний займенник «свій» | - | свій
nedjeljom | nedjelja | NF | {INS1}. «nedjeljom» — по неділях | неділя
idu | ići | VI | {P3M} | іти, їхати
grkokatoličku | grkokatolička crkva | MW | {ACC1}; частина виразу «grkokatolička crkva» | греко-католицька церква
crkvu | grkokatolička crkva | MW | {ACC1}; частина виразу «grkokatolička crkva» | греко-католицька церква
ukrajinci | Ukrajinac | NM | {NOMM} | українець
osnovali | osnovati | VP | {PMM} | заснувати
kulturno | kulturno društvo | MW | частина виразу «kulturno društvo» | культурне товариство
društvo | kulturno društvo | MW | частина виразу «kulturno društvo» | культурне товариство
karpati | Karpati | назва організації | - | «Карпати»
članovi | član | NM | {NOMM} | член (організації)
pjevaju | pjevati | VI | {P3M} | співати
plešu | plesati | VI | {P3M} | танцювати
pokazuju | pokazivati | VI | {P3M} | показувати
djeci | djeca | іменник, збірний: «діти» | {DAT1} | діти
ukrašavaju | ukrašavati | VI | {P3M}. «kako se ukrašavaju» — як оздоблюють | прикрашати, оздоблювати
dugo | dugo | ADV | - | довго
crtala | crtati | VI | {PF} | малювати (лініями), креслити
tanke | tanak | ADJ | {ACCM}, ж. р. | тонкий
linije | linija | NF | {ACCM} | лінія
voskom | vosak | NM | {INS1} | віск
prvi | prvi put | MW | частина виразу «prvi put» | уперше
put | prvi put | MW | частина виразу «prvi put» | уперше
nakon | nakon | PGEN | - | після
dolaska | dolazak | NM | {GEN1} | прибуття, приїзд
mislila | misliti | VI | {PF}. «misliti na» — думати про | думати
papire | papir | NM | {ACCM}. «papiri» — розмовно: документи | папір
rokove | rok | NM | {ACCM} | термін, строк
dođi | doći | VP | наказовий спосіб: ти (прийди!) | прийти, приїхати
opet | opet | ADV | - | знову
si | biti | BE | теперішній час: ти | бути; є
kuće | kuća | NF | {GEN1}. «kod kuće» — удома | будинок; дім
bilo | biti | BE | {PN}. «bilo je zemlje» — була земля | бути; є
'''),
        questions=[
            ('Звідки приїхали предки пані Ольги?', 'З Галичини', ['Із Харкова', 'З Галичини', 'З Вуковара']),
            ('Що таке «Карпати» в Липовлянах?', 'Культурне товариство', ['Культурне товариство', 'Готель', 'Школа водіння']),
            ('Про що Дар’я не думала того дня?', 'Про документи й терміни', ['Про писанки', 'Про подругу', 'Про документи й терміни']),
        ],
        images=[
            pic('miklusevci-crkva.webp', 'Crkva u Mikluševcima', 'Церква в русинському селі Миклушевці, 2015 рік', 'Фото: висока світла церква з дзвіницею й годинником за металевою огорожею',
                'MirkoS18', 'Eastern Catholic Church in Mikluševci Миклошевци.JPG', 'CC BY-SA 4.0', exercise='church', year='2015'),
            pic('rusinski-vez.webp', 'Rusinski vez', 'Русинська вишивка', 'Фото: ткане полотно з білими й теракотовими смугами, на них — вишитий синій, рожевий і жовтий візерунок',
                'V (hr.wikipedia)', 'Rusinski vez.JPG', 'CC BY-SA 3.0', exercise='embroidery'),
        ],
        exercises={
            'church': ('0f714070-26e9-55f9-9acc-445a9e50ac6a', 'Як хорватською «культурне товариство»?', 'Русини із села Миклушевці ходять до цієї церкви. Яка це церква?', 'grkokatolička crkva', ['pravoslavna crkva', 'subotnja škola', 'kulturno društvo'], 'grkokatolička crkva'),
            'embroidery': ('07cfefe0-264b-5ca1-b3d1-3ffd1dbc63a7', 'Що означає «nacionalna manjina»?', 'Чия це вишивка? Цей народ живе в селах біля Вуковара.', 'Rusini', ['Dalmatinci', 'Talijani', 'Slovenci'], 'Rusini'),
        },
    ),
]

# ================================================================== A2.15 «Хорватія в ЄС»: наявний текст RD-A2-060 стає історією уроку
UPDATE = dict(
    code='RD-A2-060', level='A2', module=15, lesson_id='ca1e0884-079c-5d13-b227-d7e7879fd75e', lesson_title='Хорватія в ЄС',
    type='story', situation='education', title=('Кордон, монети й міст', 'Granica, kovanice i most'), old_title='Що змінилося 1 січня 2023 року',
    before_hr='Nekoliko starih kovanica', before_ua='Кілька старих монет',
    add_hr=('Ljeti zajedno idemo autom u Dubrovnik. Prije smo na tom putu morali kroz Bosnu i Hercegovinu, pa smo dvaput stajali na granici. '
            'Od srpnja 2022. vozimo preko Pelješkog mosta. Velik dio novca za most dala je Europska unija.'),
    add_ua=('Улітку ми разом їздимо автомобілем до Дубровника. Раніше на цьому шляху треба було їхати через Боснію і Герцеговину, тож ми двічі стояли на кордоні. '
            'З липня 2022 року їдемо через Пелєшацький міст. Велику частину грошей на міст дав Європейський Союз.'),
    # слова, яких ще не було в тексті
    gloss=gloss('''
zajedno | zajedno | ADV | - | разом
idemo | ići | VI | {P1M} | іти, їхати
autom | auto | NM | {INS1} | автомобіль
dubrovnik | Dubrovnik | PLACE | - | Дубровник (місто)
tom | taj | DEM | {LOC1}, ч. р. | той, цей
putu | put | NM | {LOC1} | дорога, шлях
morali | morati | VI | {PMM} | мусити
kroz | kroz | PACC | - | крізь, через
bosnu | Bosna i Hercegovina | PLACE | {ACC1}; частина назви «Bosna i Hercegovina» | Боснія і Герцеговина
hercegovinu | Bosna i Hercegovina | PLACE | {ACC1}; частина назви «Bosna i Hercegovina» | Боснія і Герцеговина
pa | pa | CONJ | - | тож; і
dvaput | dvaput | ADV | - | двічі
stajali | stajati | VI | {PMM} | стояти
od | od | PGEN | - | від; з
srpnja | srpanj | NM | {GEN1} | липень
vozimo | voziti | VI | {P1M} | їхати (за кермом); везти
preko | preko | PGEN | - | через; понад
pelješkog | Pelješki most | MW | {GEN1}; частина виразу «Pelješki most» | Пелєшацький міст
mosta | Pelješki most | MW | {GEN1}; частина виразу «Pelješki most» | Пелєшацький міст
velik | velik | ADJ | - | великий
dio | dio | NM | - | частина
novca | novac | NM | {GEN1} | гроші
za | za | PACC | - | для; за
most | most | NM | - | міст
dala | dati | VP | {PF} | дати
europska | Europska unija | MW | частина виразу «Europska unija» | Європейський Союз
unija | Europska unija | MW | частина виразу «Europska unija» | Європейський Союз
'''),
    question=('Де ставали двічі дорогою до Дубровника?', 'На кордоні', ['На кордоні', 'На мосту', 'На заправці']),
    images=[
        pic('peljeski-most.webp', 'Pelješki most', 'Пелєшацький міст, 2025 рік', 'Фото: довгий білий міст на високих опорах із тросами над спокійним морем, за ним — гори в хмарах',
            'kallerna', 'Pelješac Bridge 1.jpg', 'CC BY-SA 4.0', exercise='border', year='2025'),
        pic('peljeski-most-2.webp', 'Pelješki most', 'Пелєшацький міст, 2025 рік', 'Фото: міст зблизька — високі бетонні опори у воді, пілони з тросами, на березі — будинки',
            'kallerna', 'Pelješac Bridge 3.jpg', 'CC BY-SA 4.0', exercise='funds', year='2025'),
    ],
    exercises={
        'border': ('74b582ae-3c8f-5049-9ac3-b716c7e0c586', 'Що означає «pristupiti»?', 'Чого немає на дорозі через цей міст, але було на старій дорозі до Дубровника?', 'granična kontrola', ['poljoprivreda', 'referendum', 'valuta'], 'granična kontrola'),
        'funds': ('22366123-26ee-593a-afb7-9bdc11c58fa8', 'Що означає «poljoprivreda»?', 'Звідки більша частина грошей на цей міст?', 'europski fondovi', ['granična kontrola', 'europodručje', 'poljoprivreda'], 'europski fondovi'),
    },
)

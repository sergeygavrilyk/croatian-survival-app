"""
Письмо й переказ: точніші ключі пунктів (scripts/gen_writing_keys.py).

Ключ — список основ, і в тексті мають бути всі. Доти багато пунктів «X не працює» чи «не можна X» мали ключем лише X,
тож протилежна за змістом відповідь теж проходила. Тут до X додано заперечення або слово з тим самим змістом.

FIXES: id вправи → {пункт: (ключі, добрі відповіді, погані відповіді)}. Добрі мають зарахувати пункт, погані — ні;
перевіряє scripts/dev/check_writing_keys.mts тим самим кодом, що й на екрані уроку (lib/writing.ts).
Основа — початок слова, «=» — слово повністю, кілька слів — саме в такому порядку.
"""
from __future__ import annotations


def pairs(targets: str, marks: list[str]) -> list[list[str]]:
    """Кожне X (через «|») з кожною ознакою; порядок у тексті довільний."""
    return [[t, m] for t in targets.split('|') for m in marks]


# «не працює»: ne radi / ne rade, зламався, несправний
BROKEN = ['ne rad', 'ne funkcionira', 'pokvar', 'kvar', 'neisprav', 'nije isprav']
# «не можна» українською
FORBID = ['не можна', 'заборон', 'не дозвол', 'ні=']
FORBID_HR = ['ne smij', 'ne moze', 'zabran', 'nije dozvolj', 'nije dopust', 'nemoj']

FIXES: dict[str, dict[str, tuple[list[list[str]], list[str], list[str]]]] = {
    # ---------------------------------------------------------------- A0, хорватською
    'd7fa3b10-ad98-50a9-82da-3b1f9b16bd06': {  # Урок 48
        'бойлер не працює': (
            pairs('bojler', BROKEN + ['ne grij']),
            ['Bojler ne radi.', 'Dobar dan, bojler je pokvaren.', 'Imamo kvar, bojler ne grije vodu.', 'Pokvario se bojler.', 'Ne radi nam bojler.'],
            ['Bojler radi.', 'Bojler je nov.', 'Imam bojler.']),
        'немає гарячої води': (
            [['nem', 'topl', 'vod'], ['nem', 'vruc', 'vod'], ['bez topl'], ['bez vruc'], ['nije topl'], ['vod', 'hladn'], ['ne radi topl']],
            ['Nemamo tople vode.', 'Nema tople vode.', 'Topla voda ne dolazi, nemam je.', 'Voda je hladna.', 'Voda nije topla.', 'Dva dana smo bez tople vode.', 'Nema vruće vode.'],
            ['Imam tople vode.', 'Topla voda radi.', 'Voda je topla.']),
    },
    'b74bf2e9-9b03-530e-a6ba-b1cbf04b3052': {  # Урок 45
        'письмовий стіл': (
            [['stol='], ['stola='], ['stolove=']],
            ['Prodajem radni stol.', 'Prodajem krevet i stol.', 'Prodajem krevet, ormar, radni stol.', 'Imam dva radna stola.'],
            ['Prodajem stolicu.', 'Prodajem krevet i stolice.', 'Prodajem stolnjak.']),
    },
    'ec6aba19-8d47-5fc8-8b58-68072127816c': {  # Урок 46
        'на столі': (
            [['na=', 'stolu=']],
            ['Paket je na stolu.', 'Na stolu je paket.', 'Paket je na radnom stolu.'],
            ['Paket je na stolici.', 'Paket je ispod stola.']),
    },
    # ---------------------------------------------------------------- A1, хорватською
    '1ea23020-70fb-5415-ad75-b81109234f29': {  # Урок 56
        'не можна курити': (
            pairs('pusi|pusen', FORBID_HR + ['ne mozes', 'nije dozvol']) + [['ne pusi'], ['bez pusenja']],
            ['Ne smiješ pušiti.', 'Ovdje je zabranjeno pušenje.', 'Pušenje nije dozvoljeno.', 'Nemoj pušiti na poslu.', 'Ne pušimo ovdje.', 'Ovdje se ne može pušiti.', 'Pušenje nije dopušteno.'],
            ['Ovdje možeš pušiti.', 'Smiješ pušiti.']),
    },
    '26974137-d5d8-5e37-8cea-7a7c7e005cac': {  # Урок 76
        'не ліфт': (
            pairs('dizal|lift', ['ne korist', 'nemoj', 'ne smij', 'ne ulaz', 'ne idi', 'ne voz', 'ne mozemo', 'ne mozete', 'zabran', 'izbjeg', 'umjesto', 'opasn'])
            + [['ne dizal'], ['ne lift'], ['bez dizal'], ['bez lift']],
            ['Ne koristite dizalo!', 'Nemojte ići dizalom!', 'Idite stubama, ne dizalom.', 'Ne ulazite u lift!', 'Zabranjeno je koristiti dizalo.'],
            ['Koristite dizalo!', 'Idite dizalom.']),
    },
    '3ab16a8b-0ee8-5f45-8d8e-d81d0529ea32': {  # Урок 65
        'не ділитися фото публічно': (
            [['ne dijel'], ['ne objav'], ['ne stavlj'], ['ne salj'], ['ne=', 'javn'], ['nisu javn']]
            + pairs('dijel|podijel|objav|stavlj|javn|sal|slat', ['nemoj', 'ne smij', 'zabran', 'nije dozvolj', 'nije dopust']),
            ['Ne dijelite fotografije javno.', 'Nemojte objavljivati slike djece.', 'Ne objavljujte slike.', 'Zabranjeno je dijeliti fotografije.', 'Molim vas, nemojte javno dijeliti slike.', 'Slike ne smijete podijeliti.'],
            ['Dijelite slike javno.', 'Možete objaviti fotografije.']),
    },
    '41d397d3-d6a2-5a49-bf97-14a22e57c0f7': {  # Урок 63
        'код не приходить': (
            pairs('kod=|kôd=|koda=|sms|poruk', ['ne stiz', 'ne dolaz', 'ne dobiv', 'ne prim', 'ne vid', 'nem', 'nije stig', 'nije dos', 'ne mogu dobi'])
            + [[t, a, b] for t in ('kod=', 'koda=', 'sms', 'poruk') for a, b in (('nije=', 'stig'), ('nije=', 'dos'), ('nisam=', 'dobi'), ('nisam=', 'prim'))],
            ['Kod ne stiže.', 'Kod za potvrdu ne dolazi.', 'Nisam dobila kod.', 'Kod još nije stigao.', 'Ne dobivam kod.', 'Nema koda.', 'SMS s kodom ne stiže.'],
            ['Kod je stigao.', 'Dobila sam kod.', 'Imam kod.']),
    },
    '4a2d2d44-5974-53a2-87f4-5bb99c3ba06c': {  # Урок 102
        'не їсть свинини': (
            pairs('svinjetin|svinjsk', ['ne jede', 'ne smij', 'ne moze', 'ne vol', 'alergi']) + [['bez svinj']],
            ['Njezin sin ne jede svinjetinu.', 'Sin ne smije jesti svinjetinu.', 'Dječak ne jede svinjsko meso.', 'Može li jelo bez svinjetine?', 'Svinjetinu ne jede.'],
            ['Njezin sin jede svinjetinu.', 'Sin voli svinjetinu.']),
    },
    '57941463-080e-5659-ba8e-31cfba0ddc66': {  # Урок 47
        'радіатор не гріє': (
            pairs('radijator|grijanj', BROKEN + ['ne grij', 'hladan', 'hladn', 'nije topl']),
            ['Radijator ne grije.', 'Radijator u sobi ne radi.', 'Radijator je hladan.', 'Pokvario se radijator.', 'Radijatori ne griju.'],
            ['Radijator grije.', 'Imam radijator u sobi.']),
    },
    '8dd77e7e-6b18-5665-a7a1-3b819df369dc': {  # Урок 58
        'принтер не працює': (
            pairs('pisac|printer', BROKEN + ['ne ispis', 'ne print', 'ne tisk']),
            ['Moj pisač ne radi.', 'Printer ne radi.', 'Pisač je pokvaren.', 'Pokvario mi se pisač.', 'Ne radi mi pisač.'],
            ['Moj pisač radi.', 'Imam pisač.']),
    },
    '04855ba3-ae99-5a22-b85c-faf196c610f0': {  # Урок 23
        'шапка': (
            [['kapa='], ['kapu='], ['kape='], ['kapom=']],
            ['Ponesi kapu.', 'Treba ti topla kapa.', 'Uzmi rukavice i kape.'],
            ['Ponesi kaput.', 'Uzmi topli kaput i šal.']),
    },
    # ---------------------------------------------------------------- A2, хорватською
    'e6c35369-378b-5844-ac5d-fc9d1eb6dab9': {  # Урок 2: «pas» із підказки не зараховувалося — основа була лише «ps»
        'чи дозволені собаки': (
            [['ps'], ['pas='], ['ljubim'], ['zivotinj']],
            ['Jesu li psi dopušteni?', 'Smije li pas s nama?', 'Imamo malog psa.', 'Jesu li kućni ljubimci dopušteni?', 'Primate li životinje?'],
            ['Imate li parking?', 'Je li apartman slobodan?']),
    },
    '1008a03c-9463-5112-9de6-354578a3d6ef': {  # Урок 65
        'не кожного дня': (
            [['ne=', 'svaki dan'], ['ne=', 'svakog dana'], ['nije=', 'svaki dan'], ['ne svakodnevn'], ['ne stalno'], ['ne uvijek'], ['ponekad'], ['povremeno'],
             ['nekoliko dana'], ['nekoliko puta'], ['dva dana'], ['tri dana'], ['jednom tjedno'], ['dvaput tjedno']],
            ['Ima smisla, iako ne svaki dan.', 'Dobro je, ali ne svaki dan.', 'Ne treba raditi od kuće svaki dan.', 'Samo nekoliko dana u tjednu.', 'Dobro je ponekad raditi od kuće.', 'Ali ne svakog dana.'],
            ['Rad od kuće ima smisla svaki dan.', 'Slaže se, iako je teško.']),
    },
    '158a54f3-ae68-5abf-bce7-c89facd808d5': {  # Урок 71
        'не відмовлятися': (
            [['nemoj', 'odbi'], ['ne odbi'], ['ne smij', 'odbi'], ['ne treba', 'odbi'], ['nije', 'odbi'], ['nepristoj', 'odbi'], ['uzmi'], ['prihvat'], ['probaj'], ['kusaj'], ['nemoj reci ne']],
            ['Nemoj odbiti kolač!', 'Ne odbijaj kavu.', 'Uzmi kolač.', 'Nije pristojno odbiti kolač.', 'Prihvati kolač i kavu.', 'Nepristojno je odbiti.'],
            ['Odbij kolač.', 'Možeš odbiti kolač.']),
    },
    '2b92a90c-bb54-5708-b1e5-c9eed34d9acd': {  # Урок 26
        'не хотіли образити': (
            pairs('uvrijed|povrijed|naljut', ['nisam=', 'nije=', 'nismo=', 'ne=']) + [['nije', 'namjer'], ['nisam', 'namjer'], ['nisam', 'ozbiljn'], ['nisam', 'tako', 'mislil'], ['slucajno']],
            ['Nisam te htjela uvrijediti.', 'Nisam te htio povrijediti.', 'Nije mi bila namjera.', 'Nisam mislila ozbiljno.', 'Oprosti, nisam te želio uvrijediti.'],
            ['Htjela sam te uvrijediti.', 'Uvrijedio sam te.']),
    },
    '54f347ce-be03-5557-bedd-da34472a11b5': {  # Урок 49
        'чому не пройшло': (
            [['zasto', 'nije='], ['zasto', 'ne='], ['zasto', 'pao='], ['zasto', 'pala='], ['razlog'], ['zbog cega'], ['nije=', 'prosao='], ['nije=', 'prosla='], ['nije=', 'proslo='],
             ['u cemu je problem'], ['sto nije'], ['sto ne valja']],
            ['Zašto auto nije prošao?', 'Zašto moj auto nije prošao tehnički?', 'Zbog čega auto nije prošao?', 'Koji je razlog?', 'Što nije u redu s autom?', 'Auto nije prošao. U čemu je problem?'],
            ['Zašto je auto prošao?', 'Auto je prošao.']),
    },
    '776fb263-3e6b-5acb-8cf9-5294cbc68f35': {  # Урок 58
        'немає світла': (
            pairs('struj|svjetl', ['nem', 'nije bilo', 'ne radi', 'nesta', 'prekid']) + [['bez struj'], ['bez svjetl'], ['ostali bez', 'struj']],
            ['Nemamo struje.', 'Nema struje.', 'Ostali smo bez struje.', 'Nestala je struja.', 'Zbog oluje smo bez struje.', 'Nema svjetla.'],
            ['Imamo struje.', 'Struja radi.']),
    },
    '7903e859-f185-5baa-a208-958c413f98ee': {  # Урок 56
        'освітлення не працює': (
            pairs('rasvjet|svjetl|lamp', BROKEN + ['ne svijetl', 'ne gor', 'ugas', 'nem']),
            ['Javna rasvjeta ne radi.', 'Ulična rasvjeta je pokvarena.', 'Svjetla ne rade.', 'Nema rasvjete.', 'Lampa kod škole ne radi.'],
            ['Rasvjeta radi.', 'Kod škole je rasvjeta.']),
    },
    'b15667f5-d0a0-58b6-8452-6d6164f917f6': {  # Урок 60
        'трамвай не ходитиме': (
            pairs('tramvaj', ['nece', 'ne voz', 'ne id', 'ne rad', 'ne prometuj', 'nem', 'obustav', 'ukin', 'prekid']) + [['bez tramvaj']],
            ['Tramvaj neće voziti tri tjedna.', 'Tramvaji ne voze.', 'Nema tramvaja tri tjedna.', 'Tri tjedna bez tramvaja.', 'Neće biti tramvaja.', 'Tramvaj ne ide.'],
            ['Tramvaj će voziti.', 'Tramvaj vozi tri tjedna.']),
    },
    'b2ab53b0-461a-537a-93bc-ab036cd90f1d': {  # Урок 86
        'не все зрозуміли': (
            pairs('razum|shvat|jasn', ['nisam=', 'nismo=', 'nije=', 'ne=', 'nisu=']) + [['ne razum'], ['nejasn'], ['tesko', 'razum']],
            ['Nisam sve razumjela.', 'Ne razumijem sve u pismu.', 'Nije mi sve jasno.', 'Nešto mi je nejasno.', 'Nisam razumio pismo.', 'Nisam sve shvatio.'],
            ['Sve sam razumjela.', 'Pismo razumijem.']),
    },
    'b40e5d2c-602c-585b-809b-1a116ea44d37': {  # Урок 63
        'син не читає субтитри': (
            pairs('titl|podnaslov', ['ne cita', 'ne zna', 'ne moze', 'ne stig', 'ne razum', 'ne uspij', 'jos ne', 'tesko']) + [['bez titl'], ['ne cita'], ['ne zna cita']],
            ['Njezin sin još ne čita titlove.', 'Sin ne može čitati titlove.', 'Dječak ne zna čitati.', 'Titlove ne čita.', 'Sin ne stigne pročitati titlove.'],
            ['Sin čita titlove.', 'Sin voli titlove.']),
    },
    'ba7f788c-804e-5319-8a5a-5142154116d5': {  # Урок 82
        'без шапочки': (
            [['bez kap'], ['bez=', 'kap'], ['mora', 'kap'], ['treba', 'kap'], ['obavez', 'kap'], ['nem', 'kap'], ['potrebn', 'kap']],
            ['Smije li plivati bez kape?', 'Može li bez plivačke kape?', 'Mora li imati kapu?', 'Je li kapa obavezna?', 'Kći nema kapu. Smije li plivati?', 'Treba li joj kapa?'],
            ['Smije li plivati s kapom?', 'Kći ima kapu.']),
    },
    'be352619-b309-56c7-b960-66bcd1987525': {  # Урок 50
        'не надав переваги': (
            pairs('prednost', ['oduze', 'nije', 'nisam', 'ne=', 'bez', 'ignorira']) + [['imao sam prednost'], ['imala sam prednost'], ['ja sam ima', 'prednost']],
            ['Vozač mi je oduzeo prednost.', 'Drugi vozač mi nije dao prednost.', 'Oduzeta mi je prednost.', 'Imala sam prednost.', 'Vozač nije poštovao prednost.'],
            ['Vozač mi je dao prednost.']),
    },
    'cde9822d-b2bf-509a-b498-ade8d186cead': {  # Урок 64
        'не сподобався': (
            pairs('svid|dopa|odusev|zanimlj|dobar=', ['nije=', 'ne=', 'nimalo']) + [['razocar'], ['dosad'], ['los=']],
            ['Film mu se nije svidio.', 'Nije mu se svidio.', 'Ne sviđa mu se film.', 'Film mu nije bio zanimljiv.', 'Bio je razočaran.', 'Film mu je bio dosadan.'],
            ['Film mu se svidio.', 'Sviđa mu se film.']),
    },
    'd9190431-7a3d-5207-8eda-5911b1417981': {  # Урок 3
        'кондиціонер не працює': (
            pairs('klim', BROKEN + ['ne hlad', 'ne pali', 'ne mog']),
            ['Klima ne radi.', 'U sobi 305 ne radi klima.', 'Klima je pokvarena.', 'Klima ne hladi.', 'Pokvarila se klima.', 'Klima-uređaj ne radi.'],
            ['Klima radi.', 'U sobi imamo klimu.']),
    },
    'f4e50df2-5a70-5880-851e-56324cb215cb': {  # Урок 26
        'не ображається': (
            pairs('uvrijed|povrijed|ljut|naljut', ['nije=', 'ne=', 'vise ne=']) + [['ne ljut'], ['ne zamjer']],
            ['Moja prijateljica nije ljuta na tebe.', 'Ona se ne ljuti.', 'Prijateljica nije uvrijeđena.', 'Ne zamjera ti.', 'Više nije ljuta.'],
            ['Prijateljica je ljuta na tebe.', 'Ona je uvrijeđena.']),
    },
    # ---------------------------------------------------------------- A0, переказ українською
    '22781ade-a90f-5d7e-a291-05c727d8315d': {  # Урок 48
        'завтра не буде світла': (
            pairs('світл|електр|струм', ['не буде', 'нем', 'без=', 'вимк', 'вимик', 'відкл', 'зникн', 'відсутн']),
            ['Завтра не буде світла.', 'Завтра без світла з 9 до 13.', 'Завтра вимкнуть електрику.', 'Світла завтра не буде.', 'Немає струму через роботи.'],
            ['Завтра буде світло.', 'Завтра з 9 до 13 ремонт світла.']),
    },
    '2a4f17e0-f8c8-550f-b2cd-ee2ae779cdaf': {  # Урок 24
        'у п’ятницю не працює': (
            pairs("п'ятниц", ['не прац', 'зачин', 'закри', 'вихідн', 'не відчин', 'не відкр', 'ні=', 'крім', 'нем']),
            ['У п’ятницю не працює.', "А в п'ятницю зачинено.", 'П’ятниця — вихідний.', 'У п’ятницю — ні.'],
            ['Працює з понеділка до п’ятниці.', 'У п’ятницю працює.']),
    },
    '3a631d56-9133-575a-9afa-022db79414d3': {  # Питаю і вчуся сам
        'немає крапки': (
            pairs('крапк', ['нем', 'без=', 'забу', 'пропу', 'бракує', 'не вистач', 'не поста', 'постав', 'додат', 'додай', 'потріб', 'треба']),
            ['У кінці немає крапки.', 'Ти забула крапку.', 'Треба поставити крапку.', 'Речення без крапки.', 'Бракує крапки в кінці.'],
            ['У кінці є крапка.']),
    },
    '721e8c7c-1db1-5f0c-8419-deb7e285be03': {  # Урок 42
        'собакам не можна в басейн': (
            pairs('басейн', FORBID + ['не пуск', 'не пуст', 'крім', 'не заход', 'не мож']),
            ['Собакам не можна в басейн.', 'У басейн собак не пускають.', 'Басейн для собак заборонений.', 'Собаки не можуть заходити в басейн.'],
            ['Собакам можна в басейн.', 'Є басейн для собак.']),
    },
    '7c3aa6b4-a79c-58cd-aac0-01b2cb6cda5a': {  # Урок 70
        'не користуватися ліфтом': (
            pairs('ліфт', FORBID + ['не корист', 'не використ', 'не їд', 'не їзд', 'не сід', 'не заход', 'замість', 'не треба', 'уник', 'а не']) + [['не ліфт'], ['без ліфт']],
            ['Не користуватися ліфтом.', 'Ліфтом не можна, треба сходами.', 'Іти сходами, а не ліфтом.', 'Ліфт заборонено.', 'Не користуйся ліфтом.'],
            ['Користуватися ліфтом.', 'Спускатися ліфтом.']),
    },
    'a7612467-eae7-5b3b-9819-b675d14976b0': {  # Урок 3
        'не говорить англійською': (
            pairs('англ', ['не говор', 'не розмовл', 'не зна', 'не волод', 'не вмі', 'не розум']) + [['не англ']],
            ['Каже, що не говорить англійською.', 'Він не знає англійської.', 'Англійську не розуміє.', 'Вона не розмовляє англійською.'],
            ['Каже, що говорить англійською.', 'Просить говорити англійською.']),
    },
    # ---------------------------------------------------------------- A1, переказ українською
    '08950e70-fbde-5823-843b-2d32775943cb': {  # Урок 90
        'не стояти на сходах, коли сильні хвилі': (
            pairs('хвил', FORBID + ['не стій', 'не стоя', 'не став', 'не вихо', 'не спуск', 'не сід', 'не сид', 'не заход', 'не підход', 'небезпеч', 'не треба']),
            ['Не стояти на сходах, коли сильні хвилі.', 'Коли великі хвилі, на сходах стояти не можна.', 'Не стій на сходах під час хвиль.', 'Небезпечно стояти на сходах, коли хвилі.'],
            ['Стояти на сходах, коли сильні хвилі.', 'Можна дивитися на хвилі зі сходів.']),
    },
    '1ab13a8d-f452-5eae-94c5-af808168e74a': {  # Урок 25
        'не наносити навколо очей': (
            pairs('очей=|очі=|очима=|очам=', FORBID + ['не нан', 'не нак', 'не маз', 'не мащ', 'не нама', 'не маст', 'уник', 'крім', 'окрім', 'не для', 'не корист', 'не використ', 'не потрап', 'не треба', 'обмин', 'омин'])
            + [['не навколо оч'], ['не біля оч'], ['не на оч']],
            ['Не наносити навколо очей.', 'Навколо очей мазати не можна.', 'Тільки не біля очей.', 'Не мастити навколо очей.', 'Уникати зони навколо очей.', 'Не наноси навколо очей.'],
            ['Наносити навколо очей.', 'Крем для шкіри навколо очей.']),
    },
    '28065970-d7c0-5aff-afd3-826990a09f2e': {  # Урок 40
        'з тваринами не можна': (
            pairs('тварин|улюбленц', FORBID + ['без=', 'не пуск', 'не прийм', 'не бер', 'не хоч', 'не мож']),
            ['З тваринами не можна.', 'Без тварин.', 'Тварини заборонені.', 'З домашніми улюбленцями не пускають.', 'Тварин не дозволяють.'],
            ['З тваринами можна.', 'Можна заїжджати одразу, з тваринами теж.']),
    },
    '371042e6-fb5c-5018-b36f-73cd4d11551a': {  # Урок 76
        'не користуватися ліфтом': (
            pairs('ліфт', FORBID + ['не корист', 'не використ', 'не їд', 'не їзд', 'не сід', 'не заход', 'замість', 'не треба', 'уник', 'а не']) + [['не ліфт'], ['без ліфт']],
            ['Не користуватися ліфтом.', 'Ліфтом не можна.', 'Не заходити в ліфт.', 'Не використовувати ліфт.'],
            ['Користуватися ліфтом.', 'Спуститися ліфтом.']),
    },
    '4453acb9-2e43-567a-9680-c3bf2d1ea218': {  # Урок 60
        'кабелю немає': (
            pairs('кабел', ['нем', 'без=', 'не вход', 'не йде', 'не вклю', 'не дода', 'не буде', 'окрем', 'докуп', 'купит', 'відсутн']),
            ['Кабелю немає.', 'Без кабелю.', 'Кабель не входить у комплект.', 'Кабель треба купити окремо.', 'Кабелю в комплекті нема.'],
            ['Кабель є в комплекті.', 'Кабель входить.']),
    },
    '6a19871d-f878-5cac-81e9-b2c45c9ddb82': {  # Урок 44
        'нагадування: не оплачено вивіз сміття': (
            pairs('смітт', ['не оплач', 'неоплач', 'не заплач', 'не сплач', 'не оплат', 'не заплат', 'не сплат', 'нагад', 'борг', 'треба', 'потрібно', 'заплати', 'сплати', 'оплатити']),
            ['Рахунок за сміття не оплачений.', 'Нагадують, що не заплачено за сміття.', 'Є борг за вивіз сміття.', 'Треба заплатити за сміття.', 'Нагадування про оплату сміття.'],
            ['Рахунок за сміття оплачений.', 'Сміття вивезуть до 15 березня.']),
    },
    '712b457d-a85f-56eb-8a33-13b1c2170021': {  # Урок 58
        'кавовий автомат не працює': (
            pairs('кав', ['не прац', 'злам', 'полам', 'несправ', 'ремонт', 'відремонт', 'полаго', 'почин', 'не буде', 'нем']),
            ['Кавовий автомат не працює.', 'Автомат з кавою зламався.', 'Кавоварка не працює до завтра.', 'Кави немає, автомат полагодять завтра.'],
            ['Кавовий автомат працює.', 'Буде кава.']),
    },
    '776ecce6-fd6d-55f4-afa4-6ee40c689b21': {  # Урок 5
        'син не їсть і плаче': (
            pairs('плач|плака', ['не їс', 'не їв', 'не хоче їсти', 'не поїв', 'нічого не ї', 'відмовл', 'апетит', 'погано їс', 'погано їв', 'мало їс', 'мало їв']),
            ['Син не їсть і плаче.', 'Він плаче і нічого не їсть.', 'Син плакав і не їв.', 'Плаче, не хоче їсти.', 'Немає апетиту і плаче.'],
            ['Син їсть і не плаче.', 'Син плаче.']),
    },
    '88c94fe6-6556-55c0-a4fa-8299efe269e9': {  # Урок 71
        '2 години не їсти': (
            pairs('2=|дві=|двох=', ['не їст', 'не їж', 'не їс', 'не можна', 'нічого', 'без їж', 'утрим', 'голод']),
            ['2 години не їсти.', 'Не можна їсти дві години.', 'Дві години нічого не їж.', 'Не їсти протягом двох годин.'],
            ['Їсти через кожні 2 години.', 'Прийти через 2 години.']),
        'сьогодні не пити гарячого': (
            pairs('гаряч', ['не пи', 'не можна', 'заборон', 'нічого', 'уник', 'без=', 'жодн']),
            ['Сьогодні не пити гарячого.', 'Гаряче пити не можна.', 'Без гарячих напоїв сьогодні.', 'Не пий нічого гарячого.'],
            ['Пити гаряче.', 'Сьогодні пити гарячий чай.']),
    },
    '8d5b9edc-a191-5da1-a000-fa32f89c5076': {  # Урок 30
        'не через гараж': (
            pairs('гараж', FORBID + ['не через', 'не захо', 'не вхо', 'не йд', 'не йт', 'не ход', 'не треба', 'не мож', 'а не']) + [['не гараж']],
            ['Не через гараж.', 'Через гараж не можна.', 'Не заходь через гараж.', 'Вхід ззаду, а не через гараж.'],
            ['Заходити через гараж.', 'Вхід — через гараж.']),
    },
    '91e50fbd-f9c3-54f4-91d7-7bb8099a9d11': {  # Урок 49
        'велосипеди не лишати на сходах': (
            pairs('велосипед', FORBID + ['не лиш', 'не залиш', 'не став', 'не трима', 'не треба', 'не поста', 'не клас', 'не мож']),
            ['Велосипеди не лишати на сходах.', 'Не став велосипед на сходах.', 'Велосипеди на сходах заборонено.', 'На сходах не можна залишати велосипеди.'],
            ['Велосипеди лишати на сходах.', 'Велосипеди можна на сходах.']),
    },
    'c9db7dd1-ee0c-5235-b098-8a9d09daa7fa': {  # Урок 10
        'автобуса ще немає': (
            pairs('автобус', ['нем', 'не при', 'не їд', 'не буде', 'затрим', 'запізн', 'чека', 'ще не']),
            ['Автобуса ще немає.', 'Автобус ще не приїхав.', 'Чекає на автобус.', 'Автобус затримується.'],
            ['Автобус уже приїхав.', 'Вона в автобусі.']),
    },
    'd66cd279-c3d9-5606-bfbc-38d590323c43': {  # Урок 70
        'не з молоком': (
            pairs('молок', FORBID + ['не запив', 'не пи', 'не прийм', 'не вжив', 'не міша', 'не змішу', 'не бер', 'крім', 'окрім', 'не треба', 'без=']) + [['не з молок'], ['не молок']],
            ['Не запивати молоком.', 'Не з молоком.', 'Молоком запивати не можна.', 'Запивати водою, не молоком.', 'Без молока.'],
            ['Запивати молоком.', 'Приймати з молоком.']),
    },
    'e4307f97-e34d-52ae-84dc-dc732e8e75d1': {  # Урок 92
        'не годувати тварин': (
            pairs('годув|годуй|корм', FORBID + ['не год', 'не підгод', 'не корм', 'не треба']),
            ['Не годувати тварин.', 'Годувати тварин не можна.', 'Не годуй тварин.', 'Заборонено годувати тварин.'],
            ['Годувати тварин.', 'Можна годувати тварин.']),
        'не сходити зі стежки': (
            pairs('стежк|стежц|стежок', FORBID + ['не сход', 'не звер', 'не відход', "не з'їж", 'не покид', 'трима', 'тільки', 'лише', 'йти по', 'іти по', 'йди по', 'не треба', 'залиша', 'залишай']),
            ['Не сходити зі стежки.', 'Зі стежки сходити не можна.', 'Іти тільки по стежці.', 'Триматися стежки.', 'Не сходь зі стежки.'],
            ['Сходити зі стежки.', 'Можна сходити зі стежки.']),
    },
    'e58066ac-0fde-5ce6-b48b-37ef04b5205a': {  # Урок 93
        'не сходити зі стежки': (
            pairs('стежк|стежц|стежок', FORBID + ['не сход', 'не звер', 'не відход', "не з'їж", 'не покид', 'трима', 'тільки', 'лише', 'йти по', 'іти по', 'йди по', 'не треба', 'залиша', 'залишай']),
            ['Не сходьте зі стежки.', 'Зі стежки не сходити.', 'Іти лише по стежці.', 'Триматися стежки.'],
            ['Сходьте зі стежки.']),
    },
}

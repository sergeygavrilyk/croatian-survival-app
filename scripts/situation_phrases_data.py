"""Фрази шести малих ситуацій: ситуація → група (phrases.purpose, lib/phrase-groups.ts) → (хорватською, переклад, рівень)."""
DATE = '20270114'

DATA = {
    'bank': {
        'problem': [('Kartica mi ne radi.', 'У мене не працює картка.', 'A1'), ('Zaboravila sam PIN.', 'Я забула PIN-код.', 'A1'),
                    ('Bankomat mi je zadržao karticu.', 'Банкомат не повернув мені картку.', 'A2')],
        'need': [('Trebam izvod s računa.', 'Мені потрібна виписка з рахунку.', 'A1'), ('Želim uplatiti novac na račun.', 'Я хочу покласти гроші на рахунок.', 'A1'),
                 ('Želim podići gotovinu.', 'Я хочу зняти готівку.', 'A1'), ('Želim blokirati karticu.', 'Я хочу заблокувати картку.', 'A1')],
        'ask': [('Gdje je najbliži bankomat?', 'Де найближчий банкомат?', 'A0'),
                ('Koje dokumente trebam za otvaranje računa?', 'Які документи потрібні, щоб відкрити рахунок?', 'A1'),
                ('Kada će novac stići na račun?', 'Коли гроші надійдуть на рахунок?', 'A1'),
                ('Kolika je naknada za prijenos u Ukrajinu?', 'Яка комісія за переказ в Україну?', 'A2')],
    },
    'vet': {
        'problem': [('Moj pas već dva dana ne jede.', 'Мій собака вже два дні не їсть.', 'A1'), ('Moja mačka povraća.', 'Моя кішка блює.', 'A1'),
                    ('Pas mi šepa.', 'Мій собака кульгає.', 'A1'), ('Našao sam krpelja na psu.', 'Я знайшов на собаці кліща.', 'A1')],
        'need': [('Želim cijepiti psa protiv bjesnoće.', 'Я хочу щепити собаку від сказу.', 'A1'),
                 ('Trebam putovnicu za kućnog ljubimca.', 'Мені потрібен паспорт для домашнього улюбленця.', 'A1')],
        'queue': [('Trebam termin za mačku.', 'Мені потрібен запис для кішки.', 'A1'), ('Kada trebamo doći na kontrolu?', 'Коли нам прийти на контрольний огляд?', 'A1')],
        'ask': [('Koliko košta pregled?', 'Скільки коштує огляд?', 'A0'), ('Mora li pas imati čip?', 'Чи обов’язково собаці мати чип?', 'A1'),
                ('Koliko puta na dan trebam davati lijek?', 'Скільки разів на день давати ліки?', 'A1'), ('Gdje je dežurni veterinar?', 'Де черговий ветеринар?', 'A1')],
    },
    'car_service': {
        'problem': [('Auto neće upaliti.', 'Авто не заводиться.', 'A1'), ('Probušila mi se guma.', 'У мене пробите колесо.', 'A1'),
                    ('Čujem čudan zvuk kad kočim.', 'Я чую дивний звук, коли гальмую.', 'A2'), ('Upalila se lampica motora.', 'Засвітилася лампочка двигуна.', 'A2')],
        'need': [('Trebam promijeniti gume.', 'Мені треба поміняти шини.', 'A1'), ('Možete li provjeriti kočnice?', 'Можете перевірити гальма?', 'A1')],
        'ask': [('Koliko će koštati popravak?', 'Скільки коштуватиме ремонт?', 'A1'), ('Kada će auto biti gotov?', 'Коли авто буде готове?', 'A1'),
                ('Imate li zamjensko vozilo?', 'Чи є у вас підмінне авто?', 'A2'), ('Koliko traje jamstvo na popravak?', 'Скільки діє гарантія на ремонт?', 'A2')],
        'arrange': [('Nazovite me prije popravka, molim.', 'Зателефонуйте мені перед ремонтом, будь ласка.', 'A1'),
                    ('Mogu li ostaviti auto do sutra?', 'Можна залишити авто до завтра?', 'A1')],
    },
    'it_work': {
        'problem': [('Našla sam pogrešku u aplikaciji.', 'Я знайшла помилку в застосунку.', 'A1'), ('Ne mogu se prijaviti u sustav.', 'Я не можу увійти в систему.', 'A1'),
                    ('Poslužitelj ne radi.', 'Сервер не працює.', 'A1')],
        'need': [('Možeš li pregledati moj kod?', 'Можеш переглянути мій код?', 'A2'), ('Trebam pristup repozitoriju.', 'Мені потрібен доступ до репозиторію.', 'A2')],
        'ask': [('Koji je rok za ovaj zadatak?', 'Який термін у цього завдання?', 'A1')],
        'arrange': [('Trebam još jedan dan za testiranje.', 'Мені потрібен ще один день на тестування.', 'A2'),
                    ('Možemo li to dogovoriti na sastanku?', 'Можемо домовитися про це на нараді?', 'A2')],
        'about': [('Jučer sam završio zadatak.', 'Учора я завершив завдання.', 'A1'), ('Danas radim na novoj funkciji.', 'Сьогодні я працюю над новою функцією.', 'A1')],
    },
    'border': {
        'ask': [('Trebam li otvoriti prtljažnik?', 'Мені відкрити багажник?', 'A1'), ('Koliko se čeka na granici?', 'Скільки чекати на кордоні?', 'A1')],
        'papers': [('Živim u Hrvatskoj i imam privremenu zaštitu.', 'Я живу в Хорватії й маю тимчасовий захист.', 'A1'),
                   ('Djeca imaju svoje putovnice.', 'Діти мають свої паспорти.', 'A1'), ('Imamo psa, ovo je njegova putovnica.', 'У нас собака, ось його паспорт.', 'A1')],
        'about': [('Putujem s djecom.', 'Я подорожую з дітьми.', 'A0'), ('Ostajem deset dana.', 'Я залишаюся на десять днів.', 'A1'),
                  ('Idemo u Zagreb k prijateljima.', 'Ми їдемо в Загреб до друзів.', 'A1')],
    },
    'travel': {
        'problem': [('Nema moje prtljage.', 'Мого багажу немає.', 'A1')],
        'need': [('Imate li slobodnu sobu za dvije noći?', 'Чи є у вас вільний номер на дві ночі?', 'A1'), ('Možete li nas fotografirati?', 'Можете нас сфотографувати?', 'A1')],
        'ask': [('Gdje možemo kupiti ulaznice?', 'Де можна купити вхідні квитки?', 'A1'), ('Do koliko sati radi muzej?', 'До котрої години працює музей?', 'A1'),
                ('Koliko traje obilazak?', 'Скільки триває екскурсія?', 'A1')],
        'arrange': [('Možemo li ostaviti prtljagu na recepciji?', 'Можна залишити багаж на рецепції?', 'A1')],
        'about': [('Imam rezervaciju na ime Kovalenko.', 'У мене бронювання на ім’я Коваленко.', 'A1')],
    },
}

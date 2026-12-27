"""16 нових правил у наявних темах граматики A0–A2 і два виправлення слів · 2026-12-27.

Запуск: python3 -B scripts/gen_grammar_a0_a2_gaps.py [огляд.md]
  → supabase/data_fixes/20261229_grammar_a0_a2_gaps.sql; з аргументом — ще й таблиця правил для носія.
"""
import json, re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from full_lessons import uid

NAME = '20261229_grammar_a0_a2_gaps'
# (рівень, тема, назва правила, формула, пояснення, приклади)
RULES = [
 ('A0', 'Рід, множина і «мій / моя / моє»', 'Слова лише в множині: hlače, vrata',
  'hlače su · naočale su · vrata su',
  'Деякі слова мають лише множину, хоч річ одна: hlače (штани), naočale (окуляри), škare (ножиці), vrata (двері), leđa (спина). Дієслово й прикметник теж у множині: Hlače su nove. Vrata su otvorena. Більшість таких слів — як в українській: «штани нові», «двері відчинені». А ось leđa — «спина» — українською в однині: Bole me leđa.',
  [('Ove hlače su nove.', 'Ці штани нові.'), ('Gdje su moje naočale?', 'Де мої окуляри?'), ('Vrata su otvorena.', 'Двері відчинені.'), ('Trebam škare.', 'Мені потрібні ножиці.'), ('Bole me leđa.', 'У мене болить спина.')]),
 ('A0', 'Вимова: хорватські літери', 'Велика літера: Hrvat, але hrvatski',
  'Hrvat · Ukrajinka — hrvatski · ukrajinski',
  'Назви народів пишемо з великої літери: Hrvat, Hrvatica, Ukrajinac, Ukrajinka. Назви мов і прикметники — з малої: hrvatski, ukrajinski. В українській «хорват» і «українка» теж з малої, тому тут легко помилитися. Дні й місяці — з малої, як в українській: ponedjeljak, svibanj.',
  [('Ja sam Ukrajinka.', 'Я українка.'), ('On je Hrvat.', 'Він хорват.'), ('Učim hrvatski.', 'Я вчу хорватську.'), ('Govorite li ukrajinski?', 'Ви говорите українською?')]),
 ('A1', 'Родовий відмінок: основи', 'Auto, kino, Marko: чужі слова й імена на -o',
  'kino → iz kina · auto → bez auta · radio → na radiju · Marko → kod Marka',
  'Українською «кіно», «метро», «радіо» не змінюються, а хорватською — змінюються: kino → iz kina, u kinu; auto → bez auta, autom. У слові radio з’являється -j-: radio → na radiju. Чоловічі імена на -o — так само: Marko → kod Marka, s Markom. Auto й radio — чоловічого роду: novi auto. Типова помилка — «u kino» на питання «де?»: правильно u kinu.',
  [('Vraćamo se iz kina.', 'Ми повертаємося з кіно.'), ('Ne mogu bez auta.', 'Я не можу без машини.'), ('Čula sam to na radiju.', 'Я чула це по радіо.'), ('Večeras smo kod Marka.', 'Сьогодні ввечері ми в Марка.'), ('Bili smo u kinu s Markom.', 'Ми були в кіно з Марком.')]),
 ('A1', 'Знахідний відмінок', 'Za, kroz, uz + знахідний',
  'za mamu · vlak za Zagreb · kroz park · uz more',
  'Після za, kroz, uz іменник стоїть у знахідному. Za — «для» і напрямок транспорту: poklon za mamu, vlak za Zagreb. Kroz — «через, крізь»: kroz park, kroz šumu. Uz — «уздовж» або «разом із, до»: uz more, kolači uz kavu. Українською «для мами» — родовий, а хорватською za mamu — знахідний.',
  [('Ovo je poklon za mamu.', 'Це подарунок для мами.'), ('Vlak za Zagreb polazi u osam.', 'Потяг до Загреба відправляється о восьмій.'), ('Idemo kroz park.', 'Ми йдемо через парк.'), ('Šetamo uz more.', 'Ми гуляємо вздовж моря.'), ('Volim kolače uz kavu.', 'Я люблю тістечка до кави.')]),
 ('A1', 'Орудний відмінок: autobusom, s prijateljem', 'S novim susjedom, s novom susjedom',
  'novi susjed → s novim susjedom · nova susjeda → s novom susjedom',
  'Прикметник в орудному змінюється разом з іменником. Чоловічий і середній рід — -im: s novim susjedom, noćnim vlakom, s toplim mlijekom. Жіночий — -om: s novom susjedom, s mlađom sestrom. Так само moj → s mojim bratom, moja → s mojom sestrom. Типова помилка — «s novom susjedom» про чоловіка: іменник має -om, а прикметник — -im.',
  [('Razgovaram s novim susjedom.', 'Я розмовляю з новим сусідом.'), ('Pijem kavu s toplim mlijekom.', 'Я п’ю каву з теплим молоком.'), ('Živim s mlađom sestrom.', 'Я живу з молодшою сестрою.'), ('Putujemo noćnim vlakom.', 'Ми їдемо нічним потягом.'), ('Idem na more s najboljom prijateljicom.', 'Я їду на море з найкращою подругою.')]),
 ('A1', 'Ступені порівняння', 'Brže, sporije, češće: як?',
  'brzo → brže · sporo → sporije · često → češće · dobro → bolje',
  'На питання kako? (як?) відповідає прислівник. Його вищий ступінь закінчується на -e і не змінюється: sporo → sporije, glasno → glasnije, brzo → brže, često → češće, rijetko → rjeđe. Особливі: dobro → bolje, loše → gore, puno → više, malo → manje. Найвищий — з naj-: najbolje, najviše. Порівняйте: brži vlak (який?), але Vlak vozi brže (як?).',
  [('Govorite sporije, molim.', 'Говоріть повільніше, будь ласка.'), ('Vlakom stižemo brže.', 'Потягом ми доїдемо швидше.'), ('Danas se osjećam bolje.', 'Сьогодні я почуваюся краще.'), ('Sada češće kuham kod kuće.', 'Тепер я частіше готую вдома.'), ('Najviše volim ljeto.', 'Найбільше я люблю літо.')]),
 ('A1', 'Майбутній час: ići ću, bit će', 'Javit ću se, neću se ljutiti: майбутній із se',
  'javit ću se · ja ću se javiti · neću se javiti',
  'У майбутньому часі se стоїть одразу після ću, ćeš, će: Javit ću se sutra. Vidjet ćemo se u petak. Якщо речення починає інше слово, порядок той самий, а інфінітив повний: Ja ću se javiti. Sutra ćemo se odmoriti. Заперечення — neću se: Neću se ljutiti. Українське «-ся» зливається з дієсловом, а se — окреме слово, тому «Javit se ću» — помилка.',
  [('Javit ću se sutra.', 'Я озвуся завтра.'), ('Vidjet ćemo se u petak.', 'Побачимося в п’ятницю.'), ('Ja ću se tuširati prva.', 'Я прийму душ першою.'), ('Za vikend ćemo se odmoriti.', 'На вихідних ми відпочинемо.'), ('Neću se ljutiti.', 'Я не сердитимуся.')]),
 ('A1', 'Модальні дієслова', 'Treba doći ranije: «треба»',
  'treba + інфінітив · ne treba · trebalo je',
  'Коли не кажемо, хто саме, беремо treba + інфінітив — «треба»: Treba doći ranije. Форма одна для всіх. Заперечення — ne treba: Ne treba čekati. Минуле — trebalo je: Trebalo je rezervirati stol. Про конкретну людину дієслово змінюється: Trebaš doći ranije (тобі треба прийти раніше). «Treba da dođem» хорватська норма не радить.',
  [('Treba doći ranije.', 'Треба прийти раніше.'), ('Ne treba čekati.', 'Чекати не треба.'), ('Što treba donijeti?', 'Що треба принести?'), ('Kartu treba kupiti na kiosku.', 'Квиток треба купити в кіоску.'), ('Trebalo je rezervirati stol.', 'Треба було забронювати столик.')]),
 ('A1', 'Теперішній час', 'Дієслова на -irati: parkiram, rezerviram',
  'rezervirati → rezerviram, rezerviraš, rezervira, rezerviramo, rezervirate, rezerviraju',
  'Багато міжнародних дієслів закінчуються на -irati: parkirati, rezervirati, organizirati, studirati, kopirati. Вони змінюються як čitati: parkiram, parkiraš, parkira… Українською ці слова мають «-увати» (паркувати, бронювати), тому рука тягнеться до -uj-, як у kupujem. Але «parkirujem» — помилка: правильно parkiram.',
  [('Parkiram ispred zgrade.', 'Я паркуюся перед будинком.'), ('Rezerviramo stol za dvoje.', 'Ми бронюємо столик на двох.'), ('Ona studira u Zagrebu.', 'Вона навчається в університеті в Загребі.'), ('Tko organizira izlet?', 'Хто організовує екскурсію?')]),
 ('A2', 'Давальний відмінок: повні форми й множина', 'Прикметник у давальному: novom susjedu, novoj susjedi',
  'novi susjed → novom susjedu · nova susjeda → novoj susjedi',
  'Прикметник у давальному однини: чоловічий і середній рід — -om (після м’якого приголосного -em): novom susjedu, starijem bratu; жіночий — -oj: novoj susjedi, mlađoj sestri. Так само moj → mom (mojem) bratu, moja → mojoj mami. Ці форми збігаються з місцевим: o novom susjedu, o novoj susjedi. У множині — -im: novim susjedima.',
  [('Pomažem novom susjedu.', 'Я допомагаю новому сусідові.'), ('Kupujem poklon mlađoj sestri.', 'Я купую подарунок молодшій сестрі.'), ('Javi se starijem bratu.', 'Озвися до старшого брата.'), ('Zahvalila sam ljubaznoj medicinskoj sestri.', 'Я подякувала привітній медсестрі.'), ('Dala sam ključ svojoj prijateljici.', 'Я дала ключ своїй подрузі.')]),
 ('A2', 'Займенники: повні й короткі форми', 'Sebe, sebi, sobom',
  'родовий, знахідний: sebe · давальний, місцевий: sebi · орудний: sobom',
  'Sebe — «себе» — про того, хто діє; форма однакова для всіх осіб. Родовий і знахідний — sebe (kod sebe, za sebe), давальний і місцевий — sebi (o sebi), орудний — sobom (sa sobom). Коротка форма знахідного — se. Українською правило те саме: Brinem se o sebi, а не «Brinem se o meni».',
  [('Brini se o sebi.', 'Дбай про себе.'), ('Ponesi kišobran sa sobom.', 'Візьми із собою парасолю.'), ('Nemam dokumente kod sebe.', 'У мене немає з собою документів.'), ('Kupila sam to za sebe.', 'Я купила це для себе.'), ('Recite nešto o sebi.', 'Розкажіть щось про себе.')]),
 ('A2', 'Займенники: повні й короткі форми', 'Sav, sva, sve: svih, svima',
  'svi ljudi → svih ljudi · svim ljudima · Hvala svima!',
  'Sav — «весь»: sav novac, sva hrana, sve povrće. Множина: svi ljudi, sve žene, sva djeca. Родовий множини — svih: prostor svih stanara. Давальний, місцевий, орудний — svim: svim prijateljima, sa svim dokumentima. Без іменника — svima: Hvala svima! Про час кажуть cijeli: cijeli dan — «весь день».',
  [('Hvala svima na pomoći!', 'Дякую всім за допомогу!'), ('Pozdravi sve prijatelje.', 'Передай вітання всім друзям.'), ('Potrošila sam sav novac.', 'Я витратила всі гроші.'), ('Ovo je zajednički prostor svih stanara.', 'Це спільний простір усіх мешканців.'), ('Poslala sam poruku svim prijateljima.', 'Я надіслала повідомлення всім друзям.')]),
 ('A2', 'Присвійні прикметники й прикметники від назв місць', 'Auto mog brata: чий? — родовим',
  'bratov auto — auto mog brata · bakina kuća — kuća moje bake',
  'Якщо власника називаємо одним словом, беремо присвійний прикметник: bratov auto, bakina kuća. Якщо слів два чи більше — родовий після речі: auto mog brata, kuća moje bake, broj doktora Horvata. Українською так само: «братова машина», але «машина мого брата». Прийменник od тут не потрібен: «auto od mog brata» — лише розмовне.',
  [('Ovo je auto mog brata.', 'Це машина мого брата.'), ('Kuća moje bake je na selu.', 'Будинок моєї бабусі в селі.'), ('Kako se zove muž tvoje sestre?', 'Як звати чоловіка твоєї сестри?'), ('Trebam potpis vlasnika stana.', 'Мені потрібен підпис власника квартири.')]),
 ('A2', 'Звукові зміни: рухоме a, u ruci, mlađi', 'Ije → je: lijep — ljepši, cvijet — cvjetovi',
  'lijep → ljepši · bijel → bjelji · cvijet → cvjetovi · snijeg → snjegovi',
  'Довге ije в інших формах слова часто скорочується до je: bijel → bjelji, cvijet → cvjetovi, dijete → djeca. Якщо перед je стоїть l або n, вони зливаються в lj, nj: lijep → ljepši, snijeg → snjegovi. Після r лишається e: vrijeme → vremena. Українською в цих словах «і» або «и», тож підказки немає: форми вчимо парами. Типова помилка — «lijepši».',
  [('Danas je ljepši dan nego jučer.', 'Сьогодні гарніший день, ніж учора.'), ('Ovi cvjetovi lijepo mirišu.', 'Ці квіти гарно пахнуть.'), ('Zubi su mi sada bjelji.', 'Мої зуби тепер біліші.'), ('U Lici su nekad bili veliki snjegovi.', 'У Ліці колись були великі сніги.')]),
 ('A2', 'Звукові зміни: рухоме a, u ruci, mlađi', 'Posao → posla, dio → dijela: o і l',
  'posao → posla · dio → dijela · topao → topla · radio → radila',
  'У кінці слова l перейшло в o, а перед закінченням l повертається: posao → s posla, na poslu; dio → dijela; topao → topla; radio → radila. У posao й topao зникає ще й рухоме a. Схоже на українське «пішов — пішла». Типова помилка — «na posaou»: правильно na poslu. Множина: poslovi, dijelovi.',
  [('Dolazim s posla u pet.', 'Я приходжу з роботи о п’ятій.'), ('Što radiš na poslu?', 'Що ти робиш на роботі?'), ('Tortu sam podijelila na četiri dijela.', 'Я поділила торт на чотири частини.'), ('Juha je još topla.', 'Суп ще теплий.')]),
 ('A2', 'Підрядні речення: ako, kad, dok, čim, da, što', 'Dok ne, otkad; želim da dođeš',
  'dok ne + доконане · otkad + теперішній · želim ići — želim da dođeš',
  'Dok ne — «поки не», з доконаним дієсловом: Čekaj dok ne dođem. Otkad — «відколи»; якщо дія триває досі, — з теперішнім часом: Otkad živiš ovdje? Після željeti — інфінітив, коли діє та сама людина (Želim doći), і da + теперішній, коли інша: Želim da dođeš — «хочу, щоб ти прийшов». Типова помилка — «Želim da idem» замість Želim ići.',
  [('Čekaj dok ne dođem.', 'Чекай, поки я не прийду.'), ('Ostani doma dok ne ozdraviš.', 'Побудь удома, поки не одужаєш.'), ('Otkad učiš hrvatski?', 'Відколи ти вчиш хорватську?'), ('Otkad živim na moru, više plivam.', 'Відколи живу біля моря, я більше плаваю.'), ('Želim da dođeš na moj rođendan.', 'Я хочу, щоб ти прийшов на мій день народження.')]),
]
CYR = re.compile('[а-яіїєґ]', re.I); LAT = re.compile('[a-zčćđšž]', re.I)
assert len(RULES) == 16 and len({r[2] for r in RULES}) == 16
hrs = [h for r in RULES for h, _ in r[5]]
assert len(set(hrs)) == len(hrs), 'однакові приклади'
for lv, topic, title, pat, expl, ex in RULES:
    assert 150 <= len(expl) <= 460, (title, len(expl))
    assert len(ex) >= 4 and not re.search('[ыэъё]', expl + title), title
    for h, u in ex:
        assert not CYR.search(h) and re.search('[.!?]$', h) and h[0].isupper(), h
        assert not LAT.search(u) and u[-1] == h[-1], (h, u)

q = lambda s: "'" + s.replace("'", "''") + "'"
data = [dict(id=uid('grammar_rule_gaps_20261229', lv, topic, title), cefr=lv, topic=topic, title=title, pattern=pat, expl=expl,
             ex=[dict(hr=h, ua=u) for h, u in ex]) for lv, topic, title, pat, expl, ex in RULES]
rows = ',\n'.join('    ' + json.dumps(d, ensure_ascii=False) for d in data)
NOTE = 'Бета: правила граматики A0–A2, яких бракувало (2026-12-27). Потрібна перевірка носієм.'
sql = f'''-- =====================================================================
-- Граматика A0–A2: 16 правил у наявних темах; два виправлення слів · 2026-12-27
-- Згенеровано: python3 -B scripts/gen_grammar_a0_a2_gaps.py (не редагуйте вручну).
--   * A0 — 2 правила, A1 — 7, A2 — 7; кожне — останнім у своїй темі. Нових тем, уроків і вправ немає.
--   * advokat: розмовне (стандартне — odvjetnik, воно є в уроці). desno: приклад з ljekarna замість apoteka.
--   * Нічого не видаляється; стара версія слів — у content_versions. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME}.sql — правил: 16, слів: 2».
-- =====================================================================

do $rules$
declare
  v_data constant jsonb := $json$[
{rows}
  ]$json$::jsonb;
  r record;
  v_topic uuid;
  v_n int;
begin
  for r in select * from jsonb_to_recordset(v_data) as d(id uuid, cefr text, topic text, title text, pattern text, expl text, ex jsonb) loop
    if exists (select 1 from public.grammar_rules where id = r.id) then continue; end if;  -- уже зроблено
    select count(*) into v_n from public.grammar_topics where cefr = r.cefr and title_ua = r.topic and status = 'PUBLISHED';
    if v_n <> 1 then raise exception 'Тем «%» (%) — %, а має бути одна: звірте базу', r.topic, r.cefr, v_n; end if;
    select id into v_topic from public.grammar_topics where cefr = r.cefr and title_ua = r.topic and status = 'PUBLISHED';
    if exists (select 1 from public.grammar_rules where topic_id = v_topic and title_ua = r.title) then
      raise exception 'Правило «%» уже є — звірте базу', r.title;
    end if;
    insert into public.grammar_rules (id, topic_id, title_ua, explanation_ua, pattern_hr, examples, order_index)
    values (r.id, v_topic, r.title, r.expl, r.pattern, r.ex, (select coalesce(max(order_index), 0) + 1 from public.grammar_rules where topic_id = v_topic));
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('grammar_rule', r.id, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)});
  end loop;
  select count(*) into v_n from public.grammar_rules g join jsonb_to_recordset(v_data) as d(id uuid) on d.id = g.id;
  if v_n <> 16 then raise exception 'Правил %, а має бути 16', v_n; end if;
end $rules$;

do $words$
declare
  v_n int;
begin
  if (select count(*) from public.lexemes where lemma in ('odvjetnik', 'advokat', 'desno') and status = 'PUBLISHED') <> 3 then
    raise exception 'Немає слів odvjetnik, advokat чи desno — звірте базу';
  end if;
  with diff as (
    select l.id, l.status, to_jsonb(l) as was,
           case when l.lemma = 'advokat' then 'colloquial' else l.register end as register,
           case when l.lemma = 'desno' then replace(l.examples::text, 'Apoteka je s desne strane.', 'Ljekarna je s desne strane.')::jsonb else l.examples end as examples
      from public.lexemes l where l.lemma in ('advokat', 'desno') and l.status = 'PUBLISHED'
  ), changed as (
    select d.* from diff d join public.lexemes l on l.id = d.id
     where (l.register, l.examples) is distinct from (d.register, d.examples)
  ), saved as (
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = c.id), 0) + 1,
           was, 'grammar_a0_a2_gaps 2026-12-27: стара версія' from changed c
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'lexeme', id, status, status, 'auto_passed', 'ai', '[]'::jsonb, 'Хорватська норма: odvjetnik, ljekarna (2026-12-27). Бета, потрібна перевірка носієм.' from changed
  )
  update public.lexemes l set register = c.register, examples = c.examples, version = coalesce(l.version, 1) + 1, updated_at = now()
    from changed c where l.id = c.id;
  select count(*) into v_n from public.lexemes l where l.status = 'PUBLISHED'
     and ((l.lemma = 'advokat' and l.register = 'colloquial') or (l.lemma = 'desno' and l.examples::text not like '%Apoteka%'));
  if v_n <> 2 then raise exception 'Слова виправлено не всі: %', v_n; end if;
  raise notice 'Готово: {NAME}.sql — правил: 16, слів: %', v_n;
end $words$;
'''
out = Path(__file__).parent.parent / f'supabase/data_fixes/{NAME}.sql'
out.write_text(sql, encoding='utf-8')
print(out, len(sql.encode()))
if len(sys.argv) > 1:
    md = []
    for k, (lv, topic, title, pat, expl, ex) in enumerate(RULES, 1):
        md.append(f'### {k}. {title}\n\n**{lv}, тема «{topic}».** Формула: *{pat}*\n\n{expl}\n\n' + '\n'.join(f'- *{h}* — {u}' for h, u in ex) + '\n')
    Path(sys.argv[1]).write_text('\n'.join(md), encoding='utf-8')

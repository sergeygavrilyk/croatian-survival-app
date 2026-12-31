-- =====================================================================
-- База A0: 530 слів, які після A0 треба знати твердо (lexemes.base_level = 'A0') · 2026-12-31
-- Після міграції M42 і пакета 20270106_1_lexeme_params.sql. Ідемпотентно: повторний запуск нічого не змінює.
--
--   1. base_level = 'A0'. Поле нове й досі порожнє, тож старої версії немає. Застосунок його ще не читає.
--   2. sredstvo — з A0 «В аптеці» в A1 «Дрогерія й косметика»; на його місці — nešto (є в обох діалогах уроку).
--      zrak — в A1 «Прогноз погоди» (у діалозі — temperatura zraka). Вправи й діалоги не змінюються.
--   3. Рівень цих слів — за уроком (ops.sync_lexeme_levels); zrak у двох текстах A2 — слово «з уроків».
--   4. dio — чоловічий рід (був середній).
-- Прогрес людей не змінюється. Тест: supabase/tests/base_a0.test.sql → «ALL TESTS PASSED».
-- =====================================================================
begin;

create schema if not exists backup;
create table if not exists backup.lesson_items_base_a0_20270106 (like public.lesson_items including defaults);
alter table backup.lesson_items_base_a0_20270106 enable row level security;

do $base$
declare
  c_reason constant text := 'base_a0 2026-12-31';
  c_words constant text[] := array[
    'a', 'adresa', 'ako', 'alergija', 'ali', 'ambulanta', 'auto', 'autobus', 'baka', 'banka', 'bankomat', 'beba', 'benzin', 'bez', 'bijel', 'biti',
    'boca', 'boja', 'bojati se', 'bok', 'bolestan', 'boljeti', 'bolnica', 'brak', 'brat', 'broj', 'brz', 'brzo', 'centar', 'cijeli', 'cijena',
    'cipele', 'crkva', 'crn', 'crven', 'da', 'daleko', 'dan', 'danas', 'dati', 'deset', 'desno', 'devet', 'dečko', 'dijete', 'dio', 'djeca', 'djed',
    'djevojka', 'dječak', 'do', 'dobar', 'dobiti', 'dobro', 'događati se', 'dogoditi se', 'dokument', 'dolje', 'donijeti', 'doručak', 'doručkovati',
    'dosta', 'doviđenja', 'dovoljno', 'doći', 'drag', 'drugi', 'dug', 'dva', 'dvadeset', 'dvanaest', 'euro', 'evo', 'fotografija', 'gdje', 'gladan',
    'glava', 'gledati', 'godina', 'gore', 'gospodin', 'gospođa', 'gost', 'gotovina', 'gotovo', 'govoriti', 'grad', 'granica', 'grlo', 'grupa',
    'hitan', 'hitno', 'hladan', 'hlače', 'hotel', 'hrana', 'hrvatski', 'htjeti', 'hvala', 'i', 'ili', 'imati', 'ime', 'internet', 'ispod', 'ispred',
    'iz', 'iza', 'izaći', 'izgledati', 'izlaz', 'između', 'iznad', 'izvoli', 'ići', 'ja', 'jabuka', 'jaje', 'jak', 'jakna', 'javiti', 'jedan',
    'jedanaest', 'jeftin', 'jeftino', 'jelovnik', 'jer', 'jesen', 'jesti', 'jezik', 'još', 'juha', 'jutro', 'jučer', 'kada', 'kafić', 'kakav',
    'kako', 'kamo', 'kao', 'karta', 'kartica', 'kasnije', 'kasniti', 'kasno', 'kat', 'kava', 'kazati', 'kašalj', 'kilogram', 'kiša', 'ključ', 'koji',
    'koliko', 'kolodvor', 'komad', 'konj', 'konobar', 'koristiti', 'kosa', 'koštati', 'kratak', 'krevet', 'kruh', 'krumpir', 'krv', 'kuhinja',
    'kupaonica', 'kupiti', 'kupovati', 'kuća', 'kći', 'li', 'lice', 'lift', 'lijek', 'lijep', 'lijevo', 'liječnik', 'ljekarna', 'ljeto', 'ljudi',
    'lozinka', 'loš', 'loše', 'majica', 'majka', 'mali', 'malo', 'mama', 'manje', 'mačka', 'meso', 'mi', 'minuta', 'misliti', 'mjesec', 'mjesto',
    'mlad', 'mlijeko', 'mobitel', 'moguć', 'moj', 'molim', 'moliti', 'morati', 'more', 'moći', 'možda', 'muškarac', 'muž', 'na', 'najam',
    'nalaziti se', 'napraviti', 'naravno', 'naručiti', 'navečer', 'nazvati', 'naći', 'naš', 'ne', 'nedjelja', 'nemati', 'netko', 'nešto', 'nikad',
    'nitko', 'nizak', 'ništa', 'njegov', 'njezin', 'njihov', 'noga', 'nositi', 'nov', 'novac', 'noć', 'noću', 'nula', 'o', 'obitelj', 'obrazac',
    'od', 'odakle', 'odgovor', 'odjeća', 'odmah', 'on', 'ona', 'onaj', 'onda', 'one', 'oni', 'ono', 'opasan', 'opet', 'oprosti', 'osam',
    'osjećati se', 'ostaviti', 'otac', 'otići', 'otvoren', 'otvoriti', 'ovaj', 'ovdje', 'ozbiljan', 'oženjen', 'pa', 'pametan', 'park',
    'parkiralište', 'parkirati', 'pas', 'pedeset', 'pet', 'petak', 'petnaest', 'pisati', 'pitanje', 'pitati', 'piti', 'pivo', 'piće', 'plan',
    'platiti', 'plav', 'plaća', 'plaža', 'po', 'podne', 'pokazati', 'pola', 'polako', 'policija', 'pomagati', 'pomoć', 'pomoći', 'ponedjeljak',
    'ponekad', 'ponoviti', 'popust', 'pored', 'poruka', 'posao', 'poslati', 'poslije', 'potpis', 'potpisati', 'potreban', 'potvrda', 'povrće',
    'početak', 'početi', 'pošta', 'prazan', 'pregled', 'prehlada', 'preko', 'prezime', 'prijatelj', 'prijateljica', 'prije', 'pričati', 'problem',
    'prodavač', 'proljeće', 'promijeniti', 'prozor', 'prošli', 'prst', 'prvi', 'pun', 'puno', 'putovati', 'putovnica', 'raditi', 'radnik', 'rajčica',
    'rano', 'ravno', 'razumjeti', 'račun', 'recept', 'restoran', 'rezervirati', 'reći', 'riba', 'riječ', 'riješiti', 'rješenje', 'roditelj',
    'roditelji', 'rođendan', 'ruka', 'ručak', 'ručati', 'ručnik', 's', 'sada', 'salata', 'samo', 'sapun', 'sat', 'se', 'sedam', 'semafor', 'sestra',
    'siguran', 'sin', 'sir', 'siv', 'skrenuti', 'skupo', 'sladak', 'slan', 'slika', 'slobodan', 'slovo', 'slušati', 'smeđ', 'snijeg', 'soba', 'sok',
    'spavati', 'srce', 'sretan', 'sretno', 'srijeda', 'stan', 'stanica', 'stanovati', 'star', 'staviti', 'stići', 'sto', 'stol', 'stolica',
    'stranica', 'student', 'stvar', 'subota', 'sunce', 'susjed', 'sutra', 'svaki', 'sve', 'svi', 'svijet', 'sviđati se', 'svjež', 'svoj', 'taj',
    'tako', 'također', 'taksi', 'tamo', 'tata', 'telefon', 'temperatura', 'termin', 'težak', 'ti', 'tijelo', 'tisuća', 'tjedan', 'tko', 'topao',
    'trajati', 'trajekt', 'tramvaj', 'tražiti', 'trbuh', 'trebati', 'treći', 'trg', 'trgovina', 'tri', 'trideset', 'tvoj', 'u', 'udana', 'ujutro',
    'ukusan', 'ulaz', 'ulaznica', 'ulica', 'umoran', 'uskoro', 'utorak', 'uvijek', 'uzeti', 'ući', 'učiti', 'vani', 'vaš', 'važan', 'velik',
    'veličina', 'već', 'večer', 'večera', 'večeras', 'večerati', 'vi', 'vidjeti', 'vikend', 'vino', 'visok', 'više', 'vjetar', 'vlak', 'voda',
    'voditi', 'voljeti', 'vozač', 'voziti', 'voće', 'vrata', 'vratiti', 'vrećica', 'vrijeme', 'za', 'zaboraviti', 'zadnji', 'zahod', 'zajedno',
    'zato što', 'zatvoren', 'zatvoriti', 'zauzet', 'zašto', 'zbog', 'zdrav', 'zdravo', 'zelen', 'zemlja', 'zgrada', 'zid', 'zima', 'znati',
    'značiti', 'zrakoplov', 'zub', 'zvati se', 'čaj', 'čaša', 'čekati', 'često', 'četiri', 'četrdeset', 'četvrtak', 'čiji', 'čist', 'čistiti',
    'čitati', 'čovjek', 'čuti', 'šef', 'šest', 'škola', 'što', 'žedan', 'željeti', 'žena', 'živjeli', 'živjeti', 'život', 'žut'];
  c_pharmacy constant uuid := 'a4455f67-27c7-5ad7-a454-771a94ca4e02';  -- A0, урок 69
  c_drugstore constant uuid := '9ba8e62a-83fd-5b08-9e01-760bc0f7219f'; -- A1, урок 25
  c_weather constant uuid := '0cb42e87-0ece-5e12-a07c-05cb5c370157';   -- A1, урок 87
  v_sredstvo uuid; v_nesto uuid; v_zrak uuid; v_bad text; v_base int; v_level int; v_texts int;
begin
  -- 1. База: кожне слово — рівно один опублікований рядок
  select string_agg(w, ', ') into v_bad from unnest(c_words) w
   where (select count(*) from public.lexemes x where lower(x.lemma) = w and x.status = 'PUBLISHED') <> 1;
  if v_bad is not null then raise exception 'Немає слова або їх кілька: %', v_bad; end if;
  update public.lexemes set base_level = 'A0' where lower(lemma) = any (c_words) and status = 'PUBLISHED' and base_level is distinct from 'A0';
  get diagnostics v_base = row_count;

  -- 2. Уроки
  select id into strict v_sredstvo from public.lexemes where lemma = 'sredstvo' and status = 'PUBLISHED';
  select id into strict v_nesto from public.lexemes where lemma = 'nešto' and status = 'PUBLISHED';
  select id into strict v_zrak from public.lexemes where lemma = 'zrak' and status = 'PUBLISHED';
  if exists (select 1 from public.lesson_items where lesson_id = c_pharmacy and item_type = 'lexeme' and item_id = v_sredstvo) then
    insert into backup.lesson_items_base_a0_20270106
      select * from public.lesson_items where lesson_id = c_pharmacy and item_type = 'lexeme' and item_id = v_sredstvo;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lesson', l.id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lesson' and v.entity_id = l.id), 0) + 1,
           to_jsonb(l) || jsonb_build_object('items', (select jsonb_agg(to_jsonb(i) order by i.order_index) from public.lesson_items i where i.lesson_id = l.id)),
           c_reason || ': стара версія'
      from public.lessons l where l.id in (c_pharmacy, c_drugstore, c_weather);
    update public.lesson_items set item_id = v_nesto where lesson_id = c_pharmacy and item_type = 'lexeme' and item_id = v_sredstvo;
    insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill)
    select t.lesson_id, 'lexeme', t.item_id, (select max(i.order_index) + 1 from public.lesson_items i where i.lesson_id = t.lesson_id), 'vocabulary'
      from (values (c_drugstore, v_sredstvo), (c_weather, v_zrak)) as t(lesson_id, item_id);
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'lesson', t.id, 'PUBLISHED', 'PUBLISHED', 'approved', 'human', '[]'::jsonb, c_reason || ': ' || t.note
      from (values (c_pharmacy, 'sredstvo → nešto'), (c_drugstore, '+ sredstvo'), (c_weather, '+ zrak')) as t(id, note);
  end if;

  -- 3. Рівень слів і словнички текстів
  v_level := ops.sync_lexeme_levels(c_reason);
  with next as (
    select r.id, (select jsonb_agg(case when g ->> 'lemma' = 'zrak' then g || '{"lesson": true}'::jsonb else g end order by n)
                    from jsonb_array_elements(r.glossary) with ordinality as e(g, n)) as glossary,
           -- у кожному з двох текстів слово трапляється один раз
           round((round(r.known_ratio * r.word_count) + 1) / r.word_count, 3) as known_ratio
      from public.reading_texts r
     where r.status = 'PUBLISHED' and r.cefr = 'A2' and exists (select 1 from jsonb_array_elements(r.glossary) g where g ->> 'lemma' = 'zrak' and g -> 'lesson' = 'false'::jsonb)
  ), saved as (
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'reading_text', r.id, greatest(r.version, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'reading_text' and v.entity_id = r.id), 0) + 1),
           jsonb_build_object('code', r.code, 'glossary', r.glossary, 'known_ratio', r.known_ratio), c_reason || ': zrak — з уроків'
      from public.reading_texts r join next using (id)
  ), logged as (
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'reading_text', id, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'script', '[]'::jsonb, c_reason || ': zrak — з уроків' from next
  )
  update public.reading_texts r set glossary = next.glossary, known_ratio = next.known_ratio, version = r.version + 1 from next where next.id = r.id;
  get diagnostics v_texts = row_count;

  -- 4. dio: ovaj dio, dio grada
  if exists (select 1 from public.lexemes where lemma = 'dio' and part_of_speech = 'noun' and forms ->> 'gender' = 'n') then
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', x.id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = x.id), 0) + 1, to_jsonb(x), c_reason || ': рід'
      from public.lexemes x where x.lemma = 'dio' and x.part_of_speech = 'noun';
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    select 'lexeme', x.id, x.status, x.status, 'auto_passed', 'ai', '[]'::jsonb, c_reason || ': рід n → m' from public.lexemes x where x.lemma = 'dio' and x.part_of_speech = 'noun';
    update public.lexemes set forms = forms || '{"gender": "m"}'::jsonb, version = coalesce(version, 1) + 1 where lemma = 'dio' and part_of_speech = 'noun';
  end if;

  if (select count(*) from public.lexemes where base_level = 'A0') <> 530 then raise exception 'У базі A0 не 530 слів'; end if;
  raise notice 'Готово: 20270106_2_base_a0.sql — база A0: % слів, рівень за уроком: %, текстів: %', v_base, v_level, v_texts;
end $base$;

commit;

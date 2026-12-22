-- =====================================================================
-- Базові дієслова в 39 уроках: htjeti в A0 (урок 51) і 42 дієслова в A2 · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_core_verbs_a2.py (не редагуйте вручну).
--   * 43 дієслова зі словника, нових немає; слова — у кінець списку уроку, рівень слова — рівень уроку.
--   * 43 вправи — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Приклади 27 дієслів — за темою уроку; переклад 3 — точніший.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії уроків і слів — у content_versions. Прогрес користувачів не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261223_core_verbs_a2.sql — …».
-- =====================================================================

begin;

-- Допоміжні функції (тимчасові)
create or replace function pg_temp.lex(p_lemma text) returns uuid language plpgsql as $f$
declare v uuid;
begin
  select id into v from public.lexemes where lower(lemma) = lower(p_lemma) and status = 'PUBLISHED' order by created_at limit 1;
  if v is null then raise exception 'Немає опублікованого слова «%»', p_lemma; end if;
  return v;
end $f$;

-- слова — у кінець уроку; стара версія уроку — у content_versions. false — уже зроблено
create or replace function pg_temp.add_words(p_lesson uuid, p_title text, p_words text[]) returns boolean language plpgsql as $f$
declare w text; v_pos int;
begin
  if not exists (select 1 from public.lessons where id = p_lesson and title_ua = p_title and status = 'PUBLISHED') then
    raise exception 'Немає уроку «%» — звірте базу', p_title;
  end if;
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = p_lesson and change_reason = 'core_verbs a2: стара версія') then
    return false;
  end if;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         'core_verbs a2: стара версія'
    from public.lessons l where l.id = p_lesson;
  select max(order_index) into v_pos from public.lesson_items where lesson_id = p_lesson;
  foreach w in array p_words loop
    v_pos := v_pos + 1;
    insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', pg_temp.lex(w), v_pos, 'vocabulary');
  end loop;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', p_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb,
          'core_verbs a2: базові дієслова й вправи на них. Бета, потрібна перевірка носієм.');
  return true;
end $f$;

-- вправа — нова на місці старої того самого виду; стара — DEPRECATED
create or replace function pg_temp.swap_ex(p_lesson uuid, p_old uuid, p_new uuid, p_type text, p_question text, p_answer text, p_options jsonb, p_lemma text)
returns void language plpgsql as $f$
declare v_n int;
begin
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, lexeme_id)
  select p_new, p_type, p_question, p_answer, p_options, e.level, e.order_index, 'PUBLISHED', pg_temp.lex(p_lemma)
    from public.exercises e where e.id = p_old and e.exercise_type = p_type;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Немає вправи % (%) — звірте базу', p_old, p_type; end if;
  update public.lesson_items set item_id = p_new where lesson_id = p_lesson and item_type = 'exercise' and item_id = p_old;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Вправи % немає в уроці — звірте базу', p_old; end if;
  update public.exercises set status = 'DEPRECATED' where id = p_old
     and not exists (select 1 from public.lesson_items x where x.item_type = 'exercise' and x.item_id = p_old);
end $f$;

-- 1. Нові слова

-- 2. Наявні слова: рівень — як в уроку; переклад і приклади — де потрібно. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset('[{"lemma": "dogovarati", "cefr": "A2", "ua": null, "examples": ["Dogovaramo tko ide na godišnji u srpnju."]}, {"lemma": "dokazati", "cefr": "A2", "ua": "довести (що це правда)", "examples": null}, {"lemma": "dopuštati", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "dovršiti", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "htjeti", "cefr": "A0", "ua": null, "examples": null}, {"lemma": "isplatiti", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "isporučiti", "cefr": "A2", "ua": null, "examples": ["Kurir će isporučiti paket sutra."]}, {"lemma": "ispunjavati", "cefr": "A2", "ua": null, "examples": ["Ispunjavam prijavu za fakultet."]}, {"lemma": "izbjeći", "cefr": "A2", "ua": null, "examples": ["Zdravom prehranom možete izbjeći povišen tlak."]}, {"lemma": "izračunati", "cefr": "A2", "ua": null, "examples": ["Možete li mi izračunati porez?"]}, {"lemma": "kontaktirati", "cefr": "A2", "ua": null, "examples": ["Za dodatna pitanja slobodno me kontaktirajte."]}, {"lemma": "kršiti", "cefr": "A2", "ua": null, "examples": ["Neki vozači stalno krše prometna pravila."]}, {"lemma": "lagati", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "liječiti", "cefr": "A2", "ua": null, "examples": ["Dermatolog liječi bolesti kože."]}, {"lemma": "maknuti", "cefr": "A2", "ua": null, "examples": ["Moramo maknuti stari kauč iz hodnika."]}, {"lemma": "naplaćivati", "cefr": "A2", "ua": null, "examples": ["Majstor naplaćuje izlazak na teren."]}, {"lemma": "obavještavati", "cefr": "A2", "ua": null, "examples": ["Obavještavam vas da kolega danas ne radi."]}, {"lemma": "odbijati", "cefr": "A2", "ua": null, "examples": ["Poslodavac odbija produžiti ugovor."]}, {"lemma": "održavati", "cefr": "A2", "ua": null, "examples": ["Naša obitelj održava stare običaje."]}, {"lemma": "opisivati", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "opraštati", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "ostajati", "cefr": "A2", "ua": null, "examples": ["Mi odlazimo, a prijatelji ostaju ovdje."]}, {"lemma": "ovisiti", "cefr": "A2", "ua": "залежати (від чогось)", "examples": null}, {"lemma": "postizati", "cefr": "A2", "ua": null, "examples": ["Korak po korak postižem svoje ciljeve."]}, {"lemma": "posuđivati", "cefr": "A2", "ua": null, "examples": ["Nikome ne posuđujem svoj auto."]}, {"lemma": "predomisliti se", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "prelaziti", "cefr": "A2", "ua": "переходити; перетинати", "examples": ["Za sat vremena prelazimo granicu."]}, {"lemma": "preporučivati", "cefr": "A2", "ua": null, "examples": ["Vodič preporučuje izlet na Plitvice."]}, {"lemma": "pretpostaviti", "cefr": "A2", "ua": null, "examples": ["Mogu pretpostaviti zašto je cijena tako niska."]}, {"lemma": "primijetiti", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "proizvoditi", "cefr": "A2", "ua": null, "examples": ["U Istri proizvode odlično maslinovo ulje."]}, {"lemma": "razlikovati se", "cefr": "A2", "ua": null, "examples": ["Po čemu se razlikuju naše zemlje?"]}, {"lemma": "razmišljati", "cefr": "A2", "ua": null, "examples": ["Razmišljamo o ljetovanju na otoku."]}, {"lemma": "saznati", "cefr": "A2", "ua": null, "examples": ["To sam saznala iz vijesti."]}, {"lemma": "smanjiti", "cefr": "A2", "ua": null, "examples": ["Tvornica je smanjila broj radnika."]}, {"lemma": "spašavati", "cefr": "A2", "ua": null, "examples": ["Volonteri spašavaju ugrožene životinje."]}, {"lemma": "tvrditi", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "ulagati", "cefr": "A2", "ua": null, "examples": ["Moramo ulagati u novu opremu."]}, {"lemma": "upravljati", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "zabraniti", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "zamisliti", "cefr": "A2", "ua": null, "examples": null}, {"lemma": "štetiti", "cefr": "A2", "ua": null, "examples": ["Plastika šteti moru."]}, {"lemma": "šutjeti", "cefr": "A2", "ua": null, "examples": null}]'::jsonb) as t(lemma text, cefr text, ua text, examples jsonb) loop
    v_id := pg_temp.lex(r.lemma);
    if exists (select 1 from public.content_versions where entity_type = 'lexeme' and entity_id = v_id and change_reason = 'core_verbs a2: слово — стара версія') then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), 'core_verbs a2: слово — стара версія' from public.lexemes l where l.id = v_id;
    update public.lexemes set cefr = r.cefr, ukrainian_translation = coalesce(r.ua, ukrainian_translation),
           examples = case when jsonb_typeof(r.examples) = 'array' then r.examples else examples end, version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;

-- 3. Уроки
do $$
declare v_lesson constant uuid := 'c9e045fb-91ff-52a2-9916-1b698d30eb19';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 51: У кафе', array['htjeti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'f1f278c2-9d2d-58c7-95a5-e4719aace8ae', '782bb953-84ab-55e7-9653-97e5fe33a021', 'multiple_choice', 'Що означає «htjeti»?', 'хотіти', '["підрізати; підстригти", "хотіти", "замовити", "мукати"]'::jsonb, 'htjeti');
end $$;

do $$
declare v_lesson constant uuid := '07da4162-a209-5893-8f3c-db3571a32f29';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 1: Плануємо відпустку на узбережжі', array['razmišljati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'c1fdaa47-2877-5dc1-9c7c-264fcbb152e5', '532cb2f5-2833-5fd7-91e3-f35817b1ccc6', 'multiple_choice', 'Що означає «razmišljati»?', 'міркувати', '["відпочивати влітку (на морі)", "схвалити", "відвідувати", "міркувати"]'::jsonb, 'razmišljati');
end $$;

do $$
declare v_lesson constant uuid := 'b9b0bb4b-ffcb-56e0-bbb0-a927fffa9f39';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 7: Екскурсії й національні парки', array['preporučivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '9b38d40d-6da3-59b7-a29e-68d7be750ddf', '852d090c-5ee4-5cd9-bd69-995e20828ca8', 'multiple_choice', 'Що означає «preporučivati»?', 'рекомендувати', '["бігати", "вболівати", "рекомендувати", "гойдатися"]'::jsonb, 'preporučivati');
end $$;

do $$
declare v_lesson constant uuid := '35e0e7d1-e7a5-5633-8656-21231dc30640';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 8: Оренда авто, скутера чи човна', array['posuđivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '7d8dca5c-81d6-5911-a6b7-84d153b135c7', '9b0bb124-36ad-5fc4-ae28-6f67d50ddf99', 'multiple_choice', 'Що означає «posuđivati»?', 'позичати', '["позичати", "падати", "постукати", "провести"]'::jsonb, 'posuđivati');
end $$;

do $$
declare v_lesson constant uuid := 'aad2c656-7750-545f-88be-b36c1cdb3b79';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 10: Вступ до університету', array['ispunjavati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '53ceee13-9a2e-5280-9a79-6f6d864a1cb4', 'a67b50d0-1b9f-5d78-a053-439a0aa3831e', 'multiple_choice', 'Що означає «ispunjavati»?', 'заповнювати; виконувати', '["опублікувати", "заповнювати; виконувати", "турбуватися", "тушкувати"]'::jsonb, 'ispunjavati');
end $$;

do $$
declare v_lesson constant uuid := 'b22c7dff-1657-5dad-94a6-5d059e346da8';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 19: Колись і тепер: що змінилося', array['smanjiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '2e97bf52-1ab9-558a-93b2-dd0b144e87ef', '6fdf85b6-3d59-5d6d-a252-0fd0200f1911', 'type_answer', 'Напишіть хорватською: «зменшити»', 'smanjiti', null, 'smanjiti');
end $$;

do $$
declare v_lesson constant uuid := '3dfc3a66-be3b-5760-8273-f00b5cb03871';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 20: Великий переїзд: зміни в житті', array['ostajati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'd4b7e5a6-20bb-5455-867d-33e244269b6c', '39abe8cb-2dea-5943-811b-043ef45c65f6', 'multiple_choice', 'Що означає «ostajati»?', 'залишатися', '["звикнути", "залишатися", "спакувати", "покинути, залишити"]'::jsonb, 'ostajati');
end $$;

do $$
declare v_lesson constant uuid := '6440a67e-bb4f-507e-ae20-ebf59c66424e';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 21: Розкажи історію: що сталося?', array['primijetiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '3c1f6931-9dd2-546a-b91d-bcc12712048b', '4c7ee4b0-acb2-5679-a14a-425f9bc6a389', 'type_answer', 'Напишіть хорватською: «помітити»', 'primijetiti', null, 'primijetiti');
end $$;

do $$
declare v_lesson constant uuid := '7b43692b-44ae-5e4f-9022-4290ce7b5eaa';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 23: Який він? Характер людини', array['lagati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '2ebf47a2-79f7-54b4-9f70-701c27d4358d', 'ec4709f7-7c97-51fd-9774-5e714c80a999', 'type_answer', 'Напишіть хорватською: «брехати»', 'lagati', null, 'lagati');
end $$;

do $$
declare v_lesson constant uuid := '6fbe028c-f4c3-50b2-b282-84f62f5d4c78';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 26: Посварилися: суперечка й вибачення', array['opraštati', 'šutjeti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'e32b3f1b-444c-59d5-9cc6-d8a5f72fd675', '5d9328fe-4885-5048-944c-ed8d6767ed1d', 'multiple_choice', 'Що означає «opraštati»?', 'пробачати', '["перервати, зупинити; розійтися (prekinuti s nekim)", "розсердитися", "пробачати", "зачепити, скривдити"]'::jsonb, 'opraštati');
  perform pg_temp.swap_ex(v_lesson, '73200382-a5d9-5f09-972b-f53593c03e4c', 'b76b82d4-5a9f-5a7a-96c6-db7c66c5d1d0', 'type_answer', 'Напишіть хорватською: «мовчати»', 'šutjeti', null, 'šutjeti');
end $$;

do $$
declare v_lesson constant uuid := 'f029711f-710e-5327-be4d-2310435e6eac';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 27: Аргументи й компроміс', array['dokazati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '0c71d3bf-d58c-53d3-ba28-759602c6e120', '4f201756-c238-5abb-b314-f0a8d3a32340', 'multiple_choice', 'Що означає «dokazati»?', 'довести (що це правда)', '["дискутувати", "довести (що це правда)", "запропонувати", "поступитися"]'::jsonb, 'dokazati');
end $$;

do $$
declare v_lesson constant uuid := '97f1ba90-fe04-5907-803f-2ec0854b0a09';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 30: Наради, завдання й терміни', array['dovršiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '652fd310-d091-55d4-822f-93277eea627c', '64f2b7cf-c616-5cea-a403-c7fa55115bc9', 'multiple_choice', 'Що означає «dovršiti»?', 'завершити', '["вітати", "доручити (комусь)", "завершити", "розподілити"]'::jsonb, 'dovršiti');
end $$;

do $$
declare v_lesson constant uuid := '531f3eac-8358-513b-ab35-d57fe69eb64b';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 31: Діловий лист і e-mail', array['kontaktirati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '7333d868-a57a-569c-b1ed-733a355a1f86', 'f2175f42-16dd-5be9-a09b-e9fcbf728142', 'multiple_choice', 'Як хорватською «зв''язатися»?', 'kontaktirati', '["odvući", "šetati", "istražiti", "kontaktirati"]'::jsonb, 'kontaktirati');
end $$;

do $$
declare v_lesson constant uuid := 'd7b6bad3-d46a-5f73-b796-dca7b1538853';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 32: Телефонна розмова на роботі', array['obavještavati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '274dd01b-7644-5c33-b505-19fc44b96b94', 'cd12ba37-a28f-50b6-881f-c06766996451', 'multiple_choice', 'Що означає «obavještavati»?', 'повідомляти', '["продиктувати по літерах", "з''єднати", "повідомляти", "почистити; випатрати (рибу)"]'::jsonb, 'obavještavati');
end $$;

do $$
declare v_lesson constant uuid := '0e0d07a2-2a6c-5090-ab84-3089f20a48b8';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 33: Відпустка й вихідні дні', array['dogovarati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '178270c6-58c9-519a-9da4-71184a0f3547', '851b92a0-d3b9-5c2c-8b4a-de125500464e', 'multiple_choice', 'Що означає «dogovarati»?', 'домовлятися', '["домовлятися", "дозволити", "збігатися", "вилікувати"]'::jsonb, 'dogovarati');
end $$;

do $$
declare v_lesson constant uuid := 'b9bcea21-08a3-56cf-be72-edf6b6c7b03f';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 34: Зарплата: бруто, нето, податки', array['isplatiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'a7ccb839-577d-55e9-afd1-682e2ff40d18', '3e5b3b52-1498-504b-a294-0c599a6cedb4', 'type_answer', 'Напишіть хорватською: «виплатити»', 'isplatiti', null, 'isplatiti');
end $$;

do $$
declare v_lesson constant uuid := '3ceb812b-6a68-5204-beba-52e0cb3031ad';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 35: Звільнення й нова робота', array['odbijati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'b3fa1fb9-c632-5abd-985f-026e53755d3d', '456708b8-a8ca-5c4c-a80b-d5bc6a4d558a', 'multiple_choice', 'Що означає «odbijati»?', 'відмовляти; відхиляти', '["знаходитися; зустрічатися", "плакати", "вдаритися", "відмовляти; відхиляти"]'::jsonb, 'odbijati');
end $$;

do $$
declare v_lesson constant uuid := 'd9c5c952-3ae5-521d-9ccb-c22ccaeb8aab';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 36: Власна справа: obrt', array['upravljati', 'ulagati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'e6008b64-edd4-5ee9-98c7-95baefffd46f', 'fad9fd4e-7fb7-5ebc-a059-dc1f9930f305', 'multiple_choice', 'Як хорватською «керувати»?', 'upravljati', '["provjeriti", "isplatiti se", "bušiti", "upravljati"]'::jsonb, 'upravljati');
  perform pg_temp.swap_ex(v_lesson, '5a5629f4-5701-523e-a387-802078724c55', '25416c65-b3d3-5fdf-ab0e-973dc9bd10ce', 'multiple_choice', 'Що означає «ulagati»?', 'інвестувати; вкладати', '["бути вигідним, окупатися", "інвестувати; вкладати", "грюкати, стукати", "сушити"]'::jsonb, 'ulagati');
end $$;

do $$
declare v_lesson constant uuid := 'bf43b6bd-d547-596b-8981-55a4043cf238';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 38: Майстер удома: кошторис і гарантія', array['naplaćivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '224c887f-bce0-5c14-996c-8c831dcd0034', 'a2b80f96-759f-5cb7-b170-44b4129270c1', 'multiple_choice', 'Що означає «naplaćivati»?', 'стягувати оплату', '["побілити, пофарбувати стіни", "орендувати / здати в оренду", "встановити; вбудувати", "стягувати оплату"]'::jsonb, 'naplaćivati');
end $$;

do $$
declare v_lesson constant uuid := '5f9af92b-06e1-5179-81a3-19625a5b8273';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 40: Податкова й OIB', array['izračunati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '06ba569b-543d-5edf-8158-eda2a13f87fe', '0475927d-4ae3-5748-be91-12efd3ceecea', 'type_answer', 'Напишіть хорватською: «порахувати»', 'izračunati', null, 'izračunati');
end $$;

do $$
declare v_lesson constant uuid := '468ce636-fdba-5b52-9695-dc9daa6a032b';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 43: Сімейний лікар і направлення', array['liječiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '5100e9bf-2595-5629-866b-b0cfb058f9e8', '6aeb735a-68ea-53c8-8a4c-e646dc51c356', 'type_answer', 'Напишіть хорватською: «лікувати»', 'liječiti', null, 'liječiti');
end $$;

do $$
declare v_lesson constant uuid := 'd295953d-21df-54ec-9b99-7aa7b872acca';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 45: Хронічна хвороба й ліки щодня', array['izbjeći']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'caaf86f1-e37b-56e9-ae6b-97de8161c226', '729e6d08-ed72-5034-be89-2413adc343aa', 'type_answer', 'Напишіть хорватською: «уникнути»', 'izbjeći', null, 'izbjeći');
end $$;

do $$
declare v_lesson constant uuid := 'dfa42285-bd22-5df8-bf4a-670f56911803';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 51: Штраф, радар і паркувальні зони', array['kršiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '494d544b-d4f2-5b4a-86ab-f9acc95bb860', 'acbe578d-c31e-5728-8138-edef0b573858', 'type_answer', 'Напишіть хорватською: «порушувати»', 'kršiti', null, 'kršiti');
end $$;

do $$
declare v_lesson constant uuid := '161ebc1e-5359-551e-82a5-ddd878ceb97a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 52: Платні дороги, зимові шини й подорож авто', array['prelaziti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'abc29c72-ae26-5a7e-8306-b307497ec8d9', '666a0f18-b40f-514c-89f1-3d09bf3816eb', 'multiple_choice', 'Що означає «prelaziti»?', 'переходити; перетинати', '["засоромитися", "порушити", "заважати", "переходити; перетинати"]'::jsonb, 'prelaziti');
end $$;

do $$
declare v_lesson constant uuid := '5ef67da9-21aa-58fa-91c2-d8144333a756';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 56: Великі речі й комунальна служба', array['maknuti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'e1951ae3-4a59-5258-83ab-75bc2716fd05', '4006834a-a454-5273-94fa-c2bc1b14715a', 'multiple_choice', 'Що означає «maknuti»?', 'прибрати; відсунути', '["накопичитися", "заплатити", "прибрати; відсунути", "жартувати"]'::jsonb, 'maknuti');
end $$;

do $$
declare v_lesson constant uuid := '03c6044d-1ebf-5dee-becb-e4748f65511c';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 57: Природа й охорона довкілля', array['štetiti', 'spašavati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'b2590f4e-81b8-5843-a4fb-2847f9624dec', '151cadff-0545-5799-bb21-966defa0410f', 'type_answer', 'Напишіть хорватською: «шкодити»', 'štetiti', null, 'štetiti');
  perform pg_temp.swap_ex(v_lesson, '9ff3397a-4f28-5d0f-a079-4da9464764b3', 'b91359fa-9799-578d-8f0b-c147901c7aca', 'multiple_choice', 'Що означає «spašavati»?', 'рятувати', '["відвезти; відвести", "рятувати", "мусити / бути зобов''язаним", "тремтіти"]'::jsonb, 'spašavati');
end $$;

do $$
declare v_lesson constant uuid := '92bd4e0c-f9df-5edb-a65e-9549fe1ef1b8';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 60: Новини, радіо й подкасти', array['saznati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '2f05a043-91e3-5b7c-9a86-2ef6bb4b595d', '398a929e-73e2-59af-bdcb-e4ae1d93c698', 'multiple_choice', 'Як хорватською «довідатися»?', 'saznati', '["pretplatiti se", "svrbjeti", "saznati", "zahtijevati"]'::jsonb, 'saznati');
end $$;

do $$
declare v_lesson constant uuid := '3fc81316-dca8-5661-88c1-eaf2b61aec07';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 61: Оголошення й реклама', array['pretpostaviti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '4676c7c0-ed3a-5776-b787-ade2f62b3e16', '62a2eeef-c97c-56d5-992a-1488806bee3d', 'multiple_choice', 'Що означає «pretpostaviti»?', 'припустити', '["рекламувати, давати оголошення", "припустити", "підрізати; підстригти", "мати"]'::jsonb, 'pretpostaviti');
end $$;

do $$
declare v_lesson constant uuid := '2e7e2800-1867-5d3e-9cee-d712b2e8e9e0';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 62: Книги й читання', array['opisivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'd9f6db70-7f41-53e1-b3a4-5ab6aea71ffc', 'c5763ff9-b06a-5cdb-8ea5-c8f3175cf19b', 'type_answer', 'Напишіть хорватською: «описувати»', 'opisivati', null, 'opisivati');
end $$;

do $$
declare v_lesson constant uuid := 'd6b9db92-a933-5d45-8f17-f6e911a97ab1';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 65: Що ти про це думаєш?', array['tvrditi']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '377bef37-d5ab-54bd-b2d2-fad5890d5c95', '0cf8f4d4-6f26-5e43-9d01-9dde293da365', 'multiple_choice', 'Що означає «tvrditi»?', 'стверджувати', '["погіршитися", "стверджувати", "полоскати горло", "боятися"]'::jsonb, 'tvrditi');
end $$;

do $$
declare v_lesson constant uuid := 'df44c302-d9be-51e9-9c3f-a5faf4ca04a6';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 66: Істрія', array['proizvoditi']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'fff2b935-f8aa-50ae-b70f-2acdd080a332', '95d4b40c-bde9-5526-b1f4-c12dea4cbb93', 'type_answer', 'Напишіть хорватською: «виробляти»', 'proizvoditi', null, 'proizvoditi');
end $$;

do $$
declare v_lesson constant uuid := '7d3c3501-a381-5b3c-a0a2-b269f3dff137';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 71: Звичаї й етикет: як поводитися', array['održavati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'a8e94812-7fd9-595a-8a84-a8298c751f7f', '9262d5d9-5325-5124-88bd-8117fdc885ff', 'multiple_choice', 'Що означає «održavati»?', 'проводити; підтримувати', '["пригостити, подати (до столу)", "проводити; підтримувати", "припрошувати (їсти, пити)", "поводитися"]'::jsonb, 'održavati');
end $$;

do $$
declare v_lesson constant uuid := 'bc5bde26-5065-560b-8877-1302e7048471';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 76: Посилки й перекази в Україну', array['isporučiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '00de12ae-9b7d-555c-9a5e-83cc47dec198', '59c32507-dc86-542b-946f-b9b7b26db909', 'multiple_choice', 'Що означає «isporučiti»?', 'доставити', '["увімкнути", "доставити", "намазати", "образити"]'::jsonb, 'isporučiti');
end $$;

do $$
declare v_lesson constant uuid := '0465a2cd-1da9-5a6e-a47d-434fc8bee342';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 78: Хорватія й Україна: порівнюємо', array['razlikovati se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '2f003458-a045-5b0c-8454-d015548e7634', '0f60973a-8118-5a81-b616-5eae3a799dd8', 'multiple_choice', 'Як хорватською «відрізнятися»?', 'razlikovati se', '["zabiti", "sprijateljiti se", "naviknuti se", "razlikovati se"]'::jsonb, 'razlikovati se');
end $$;

do $$
declare v_lesson constant uuid := 'f2760130-fd69-5932-978c-cc424aaefafa';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 79: Мої цілі на рік', array['postizati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '40f9d55a-c626-5658-84e5-b8c93e901b71', '39bc0ba4-44ab-59f4-bcef-4526e66218b2', 'multiple_choice', 'Що означає «postizati»?', 'досягати', '["досягати", "відмовитися", "накреслити, запланувати", "заощадити"]'::jsonb, 'postizati');
end $$;

do $$
declare v_lesson constant uuid := '00cd6ab0-29c4-5eab-94a4-5319d76fbce4';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 80: Якби я міг… Мрії', array['zamisliti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'e7fab21c-bb51-563c-9047-4e58a2a8f8f5', '6e533108-8bfc-5758-aeb7-61099a1818f1', 'type_answer', 'Напишіть хорватською: «уявити»', 'zamisliti', null, 'zamisliti');
end $$;

do $$
declare v_lesson constant uuid := '0b054356-d4b4-5f6e-b7e9-3dc8f3c9d4ff';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 81: Переносимо й скасовуємо зустріч', array['predomisliti se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'd425c122-878e-5f69-a4b4-beb5935c6cc8', '00819aa6-9cd5-5d61-89a5-c4fa8c4b9034', 'multiple_choice', 'Як хорватською «передумати»?', 'predomisliti se', '["odmarati se", "predomisliti se", "veseliti se", "lizati"]'::jsonb, 'predomisliti se');
end $$;

do $$
declare v_lesson constant uuid := 'b8615bf1-2cc2-5cc1-b89a-ed065a4b9c28';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 82: Можна чи не можна? Дозволи й обов’язки', array['dopuštati', 'zabraniti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'cb98ab2c-1a08-5d85-beb8-1d531b0ea72a', '2e474260-01a0-52c9-99a4-eafb905d6182', 'multiple_choice', 'Що означає «dopuštati»?', 'дозволяти', '["засмагати", "мусити / бути зобов''язаним", "дотримуватися", "дозволяти"]'::jsonb, 'dopuštati');
  perform pg_temp.swap_ex(v_lesson, '22fd78a6-2b41-55f1-8751-9e261e1cb989', 'bc621e72-68a0-5762-abe7-7bfaf80d3ed5', 'multiple_choice', 'Як хорватською «заборонити»?', 'zabraniti', '["biti", "zabraniti", "raspodijeliti", "plaćati"]'::jsonb, 'zabraniti');
end $$;

do $$
declare v_lesson constant uuid := 'f5189d33-5f78-51d5-a1ec-5712c5c87a88';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 83: Якщо… то: умови й домовленості', array['ovisiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'f235b9fa-7ac4-55bc-b7a3-952654bc337b', 'f1f3c074-7fbb-50e7-82b9-715953cc8ead', 'type_answer', 'Напишіть хорватською: «залежати (від чогось)»', 'ovisiti', null, 'ovisiti');
end $$;

-- 4. Самоперевірка
do $$
begin
  if exists (select 1 from (values ('c9e045fb-91ff-52a2-9916-1b698d30eb19'::uuid, 25), ('07da4162-a209-5893-8f3c-db3571a32f29'::uuid, 23), ('b9b0bb4b-ffcb-56e0-bbb0-a927fffa9f39'::uuid, 22), ('35e0e7d1-e7a5-5633-8656-21231dc30640'::uuid, 23), ('aad2c656-7750-545f-88be-b36c1cdb3b79'::uuid, 22), ('b22c7dff-1657-5dad-94a6-5d059e346da8'::uuid, 22), ('3dfc3a66-be3b-5760-8273-f00b5cb03871'::uuid, 23), ('6440a67e-bb4f-507e-ae20-ebf59c66424e'::uuid, 21), ('7b43692b-44ae-5e4f-9022-4290ce7b5eaa'::uuid, 23), ('6fbe028c-f4c3-50b2-b282-84f62f5d4c78'::uuid, 22), ('f029711f-710e-5327-be4d-2310435e6eac'::uuid, 22), ('97f1ba90-fe04-5907-803f-2ec0854b0a09'::uuid, 23), ('531f3eac-8358-513b-ab35-d57fe69eb64b'::uuid, 22), ('d7b6bad3-d46a-5f73-b796-dca7b1538853'::uuid, 22), ('0e0d07a2-2a6c-5090-ab84-3089f20a48b8'::uuid, 22), ('b9bcea21-08a3-56cf-be72-edf6b6c7b03f'::uuid, 25), ('3ceb812b-6a68-5204-beba-52e0cb3031ad'::uuid, 22), ('d9c5c952-3ae5-521d-9ccb-c22ccaeb8aab'::uuid, 23), ('bf43b6bd-d547-596b-8981-55a4043cf238'::uuid, 22), ('5f9af92b-06e1-5179-81a3-19625a5b8273'::uuid, 22), ('468ce636-fdba-5b52-9695-dc9daa6a032b'::uuid, 23), ('d295953d-21df-54ec-9b99-7aa7b872acca'::uuid, 22), ('dfa42285-bd22-5df8-bf4a-670f56911803'::uuid, 22), ('161ebc1e-5359-551e-82a5-ddd878ceb97a'::uuid, 22), ('5ef67da9-21aa-58fa-91c2-d8144333a756'::uuid, 21), ('03c6044d-1ebf-5dee-becb-e4748f65511c'::uuid, 23), ('92bd4e0c-f9df-5edb-a65e-9549fe1ef1b8'::uuid, 22), ('3fc81316-dca8-5661-88c1-eaf2b61aec07'::uuid, 22), ('2e7e2800-1867-5d3e-9cee-d712b2e8e9e0'::uuid, 22), ('d6b9db92-a933-5d45-8f17-f6e911a97ab1'::uuid, 21), ('df44c302-d9be-51e9-9c3f-a5faf4ca04a6'::uuid, 22), ('7d3c3501-a381-5b3c-a0a2-b269f3dff137'::uuid, 22), ('bc5bde26-5065-560b-8877-1302e7048471'::uuid, 22), ('0465a2cd-1da9-5a6e-a47d-434fc8bee342'::uuid, 21), ('f2760130-fd69-5932-978c-cc424aaefafa'::uuid, 22), ('00cd6ab0-29c4-5eab-94a4-5319d76fbce4'::uuid, 21), ('0b054356-d4b4-5f6e-b7e9-3dc8f3c9d4ff'::uuid, 21), ('b8615bf1-2cc2-5cc1-b89a-ed065a4b9c28'::uuid, 22), ('f5189d33-5f78-51d5-a1ec-5712c5c87a88'::uuid, 21)) t(id, n)
              where (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'lexeme') <> t.n
                 or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'exercise' and li.required) <> 15) then
    raise exception 'Кількість слів або вправ в уроках не та, що очікувалась';
  end if;
  raise notice 'Готово: 20261223_core_verbs_a2.sql — уроків 39, дієслів 43 (нових 0), вправ 43';
end $$;

commit;

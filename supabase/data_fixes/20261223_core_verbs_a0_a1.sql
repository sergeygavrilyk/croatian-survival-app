-- =====================================================================
-- Базові дієслова в 42 уроках A0 і A1 · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_core_verbs_a0_a1.py (не редагуйте вручну).
--   * 47 дієслів: 3 нові, 44 — зі словника; слова — у кінець списку уроку, рівень слова — рівень уроку.
--   * 47 вправ — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Приклади 21 дієслів — за темою уроку або виправлено; переклад 3 — точніший.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії уроків і слів — у content_versions. Прогрес користувачів не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261223_core_verbs_a0_a1.sql — …».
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
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = p_lesson and change_reason = 'core_verbs a0–a1: стара версія') then
    return false;
  end if;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         'core_verbs a0–a1: стара версія'
    from public.lessons l where l.id = p_lesson;
  select max(order_index) into v_pos from public.lesson_items where lesson_id = p_lesson;
  foreach w in array p_words loop
    v_pos := v_pos + 1;
    insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', pg_temp.lex(w), v_pos, 'vocabulary');
  end loop;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', p_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb,
          'core_verbs a0–a1: базові дієслова й вправи на них. Бета, потрібна перевірка носієм.');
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
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'skuhati', 'skuhati', 'зварити; приготувати', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "kuhati"}'::jsonb, '["Danas ću skuhati pileću juhu."]'::jsonb, 'PUBLISHED', 'claude_core_verbs_a0_a1', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'skuhati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'stavljati', 'stavljati', 'ставити; класти', 'verb', 'A1', 'core', '{"aspect": "ipfv", "pair": "staviti"}'::jsonb, '["Ne stavljaj torbu na krevet."]'::jsonb, 'PUBLISHED', 'claude_core_verbs_a0_a1', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'stavljati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'slati', 'slati', 'надсилати', 'verb', 'A1', 'core', '{"aspect": "ipfv", "pair": "poslati"}'::jsonb, '["Svaki dan šaljem poruke mami."]'::jsonb, 'PUBLISHED', 'claude_core_verbs_a0_a1', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'slati');

-- 2. Наявні слова: рівень — як в уроку; переклад і приклади — де потрібно. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset('[{"lemma": "birati", "cefr": "A1", "ua": null, "examples": ["Volim birati voće na tržnici."]}, {"lemma": "davati", "cefr": "A1", "ua": null, "examples": ["Učiteljica nam daje puno zadaće."]}, {"lemma": "dobiti", "cefr": "A0", "ua": null, "examples": ["Želim dobiti lijep poklon.", "Gdje mogu dobiti informaciju?"]}, {"lemma": "dobivati", "cefr": "A1", "ua": null, "examples": ["Rijetko dobivam prava pisma."]}, {"lemma": "dogoditi se", "cefr": "A0", "ua": null, "examples": null}, {"lemma": "donositi", "cefr": "A1", "ua": null, "examples": ["Konobar donosi kavu i kolače."]}, {"lemma": "držati", "cefr": "A0", "ua": null, "examples": ["Držim ključeve u ruci."]}, {"lemma": "graditi", "cefr": "A1", "ua": null, "examples": ["Zidari grade novu kuću."]}, {"lemma": "hodati", "cefr": "A0", "ua": null, "examples": ["Volim hodati uz more."]}, {"lemma": "istražiti", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "izabrati", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "iznajmljivati", "cefr": "A1", "ua": "здавати; орендувати", "examples": null}, {"lemma": "kontrolirati", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "koristiti", "cefr": "A0", "ua": null, "examples": ["Ne znam koristiti ovu perilicu."]}, {"lemma": "kupovati", "cefr": "A0", "ua": null, "examples": null}, {"lemma": "letjeti", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "morati", "cefr": "A0", "ua": null, "examples": null}, {"lemma": "moći", "cefr": "A0", "ua": null, "examples": null}, {"lemma": "napraviti", "cefr": "A0", "ua": null, "examples": null}, {"lemma": "oprati", "cefr": "A1", "ua": null, "examples": ["Moram oprati posuđe."]}, {"lemma": "osjetiti", "cefr": "A1", "ua": null, "examples": ["Osjetila sam jaku bol u leđima."]}, {"lemma": "otvarati", "cefr": "A1", "ua": null, "examples": ["Ne otvaraj vrata nepoznatim ljudima."]}, {"lemma": "očekivati", "cefr": "A1", "ua": null, "examples": ["Ne očekujem da će biti lako."]}, {"lemma": "pamtiti", "cefr": "A1", "ua": null, "examples": ["Teško pamtim nove riječi."]}, {"lemma": "pokazivati", "cefr": "A1", "ua": null, "examples": ["Mentor mi pokazuje skladište."]}, {"lemma": "pokušati", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "popiti", "cefr": "A0", "ua": null, "examples": null}, {"lemma": "posjećivati", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "pripremiti", "cefr": "A1", "ua": null, "examples": ["Moram pripremiti doručak."]}, {"lemma": "pričati", "cefr": "A0", "ua": null, "examples": ["Djeca vole pričati o školi."]}, {"lemma": "puniti", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "radovati se", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "rasti", "cefr": "A1", "ua": null, "examples": ["Djeca brzo rastu."]}, {"lemma": "riješiti", "cefr": "A1", "ua": "вирішити (проблему)", "examples": null}, {"lemma": "shvatiti", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "skakati", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "sresti", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "uživati", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "voditi", "cefr": "A1", "ua": "вести; керувати", "examples": ["Ana vodi mali restoran."]}, {"lemma": "zabaviti se", "cefr": "A1", "ua": null, "examples": ["Lijepo se zabavite!", "Dobro smo se zabavili na koncertu."]}, {"lemma": "zaraditi", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "zarađivati", "cefr": "A1", "ua": null, "examples": null}, {"lemma": "zatvarati", "cefr": "A1", "ua": null, "examples": ["Molimo, zatvarajte ulazna vrata."]}, {"lemma": "značiti", "cefr": "A0", "ua": null, "examples": null}]'::jsonb) as t(lemma text, cefr text, ua text, examples jsonb) loop
    v_id := pg_temp.lex(r.lemma);
    if exists (select 1 from public.content_versions where entity_type = 'lexeme' and entity_id = v_id and change_reason = 'core_verbs a0–a1: слово — стара версія') then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), 'core_verbs a0–a1: слово — стара версія' from public.lexemes l where l.id = v_id;
    update public.lexemes set cefr = r.cefr, ukrainian_translation = coalesce(r.ua, ukrainian_translation),
           examples = case when jsonb_typeof(r.examples) = 'array' then r.examples else examples end, version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;

-- 3. Уроки
do $$
declare v_lesson constant uuid := 'a9944193-2dfb-5944-b94c-41c41fdb7ca1';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 10: Мови й національності', array['značiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '30006580-0238-5db1-922d-66497cd255c4', '55572536-b83f-58d1-a2fa-3a304bb8a8e9', 'multiple_choice', 'Що означає «značiti»?', 'означати', '["означати", "переїхати (на нове місце)", "питати", "вчити (ся)"]'::jsonb, 'značiti');
end $$;

do $$
declare v_lesson constant uuid := '8e372ece-ae10-50ae-9cf3-07b52ef2f72d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 24: Дні тижня', array['moći', 'morati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'e8eede20-17fe-5376-a777-455810f8c761', '6d2a88cc-ca8e-56e3-976e-230e34413267', 'multiple_choice', 'Що означає «moći»?', 'могти', '["могти", "чути", "писати", "відпочивати"]'::jsonb, 'moći');
  perform pg_temp.swap_ex(v_lesson, 'c9d5ba42-bd42-5144-9c68-413319be5aef', 'ac58af0b-ad54-57b2-97f5-036226ec76f1', 'multiple_choice', 'Як хорватською «мусити / бути зобов''язаним»?', 'morati', '["učiti", "odmarati se", "morati", "pomnožiti"]'::jsonb, 'morati');
end $$;

do $$
declare v_lesson constant uuid := 'd7cf3059-0d92-5215-8ef4-ad699e317b10';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 30: Свята й привітання', array['dobiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '777dc6b5-34a4-5c0a-ac5e-5f26c1ee3eb9', '5e167b63-ad10-528a-8a81-51c703bf8d3c', 'multiple_choice', 'Як хорватською «отримати / здобути»?', 'dobiti', '["dobiti", "pomnožiti", "poželjeti", "čestitati"]'::jsonb, 'dobiti');
end $$;

do $$
declare v_lesson constant uuid := '2b0e9742-99e1-57e1-a574-67ffb78d2607';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 35: Діти й друзі', array['pričati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '4ebe519e-2c6d-59b8-8eb5-0656e5d986a2', '3c8c7b68-7ce8-5dab-9093-a26e3d081014', 'multiple_choice', 'Що означає «pričati»?', 'розповідати; розмовляти', '["розповідати; розмовляти", "гратися", "записати (в садок, школу); вписати", "відвідати"]'::jsonb, 'pričati');
end $$;

do $$
declare v_lesson constant uuid := '0ecb6f19-2630-533d-9f1b-85102442af08';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 47: Де мої ключі?', array['držati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '3bd7cd23-0262-5b84-9b49-2c06a74061a0', '30f0b3c6-6d43-5699-8a53-28e0eb32cab5', 'type_answer', 'Напишіть хорватською: «тримати»', 'držati', null, 'držati');
end $$;

do $$
declare v_lesson constant uuid := 'e8f4a2ca-af87-5d99-9f9e-a24cfadf73c9';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 48: Побутова техніка й поломки', array['koristiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '0d1e7f4a-d06c-5077-94ec-cba9b324d258', '268cb827-28a0-5e4e-aa79-c6eacd45a38e', 'multiple_choice', 'Що означає «koristiti»?', 'використовувати', '["використовувати", "відремонтувати / полагодити", "прибрати", "дати"]'::jsonb, 'koristiti');
end $$;

do $$
declare v_lesson constant uuid := '77d640c4-4190-544a-8094-4e699f9a0a10';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 53: Напої', array['popiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '03a8188b-68a6-5d57-bf4f-cdd1205b2b97', 'fbd88f04-2416-557b-b4ca-4f0c88a37a1d', 'multiple_choice', 'Як хорватською «випити»?', 'popiti', '["popiti", "biti", "oženiti se", "raditi"]'::jsonb, 'popiti');
end $$;

do $$
declare v_lesson constant uuid := 'e6925fe5-e7fb-5594-9d3f-87fab1b5598d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 54: Що на вечерю?', array['napraviti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '78c8eb95-8a6f-5bd8-90bd-9f53aa5586c4', '97427aa8-e5c5-5a9a-b5eb-1b6b73c31dda', 'multiple_choice', 'Що означає «napraviti»?', 'зробити', '["кульгати", "зробити", "заощаджувати", "мати"]'::jsonb, 'napraviti');
end $$;

do $$
declare v_lesson constant uuid := '28913ad6-490f-5d89-bad7-9b303c673fcd';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 57: На касі', array['kupovati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'a269d8db-ddeb-5a2d-9d23-62e7d048cebd', '2a4f16af-1a22-5f59-94df-76cc400272ff', 'multiple_choice', 'Що означає «kupovati»?', 'купувати (процес)', '["замінити", "купувати (процес)", "мати", "увімкнути"]'::jsonb, 'kupovati');
end $$;

do $$
declare v_lesson constant uuid := '55af257e-e4d1-51ed-9637-388a7e0b4baf';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 62: Як пройти?', array['hodati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'c5bb7f7c-54b8-56cb-a0f6-2f16de935733', 'e0c51f26-526f-5f82-8192-47ce557f3b32', 'multiple_choice', 'Що означає «hodati»?', 'ходити', '["повернути (ліворуч, праворуч)", "продовжити", "ходити", "показати"]'::jsonb, 'hodati');
end $$;

do $$
declare v_lesson constant uuid := '48f26e9d-96c5-5189-8ec6-db1f9d58e200';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 70: Допоможіть!', array['dogoditi se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'f25b21ae-d53e-584f-9788-c250e3703573', '6cf1a9c1-a654-55b5-927e-f362cbe36f16', 'multiple_choice', 'Що означає «dogoditi se»?', 'статися', '["заспокоїтися", "допомогти", "горіти", "статися"]'::jsonb, 'dogoditi se');
end $$;

do $$
declare v_lesson constant uuid := '458b73de-d6b3-5bd3-98ad-c243a2fff03f';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 7: Вихідні', array['uživati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'a4805431-aa41-5e72-937f-48f8b2942849', 'e9ea7a3a-b29b-53f3-85e6-4568615cc298', 'multiple_choice', 'Як хорватською «насолоджуватися»?', 'uživati', '["prošetati", "uživati", "planinariti", "provesti"]'::jsonb, 'uživati');
end $$;

do $$
declare v_lesson constant uuid := 'bb7bc159-cb40-5a8a-91b7-c6da05c6342a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 11: Що на сніданок?', array['pripremiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '75d5224e-405f-55a9-ab76-794960efa7cd', '60241536-baf3-504d-9ff0-1c21a9dc1627', 'multiple_choice', 'Як хорватською «підготувати / приготувати»?', 'pripremiti', '["useliti se", "pripremiti", "obući se", "zvoniti"]'::jsonb, 'pripremiti');
end $$;

do $$
declare v_lesson constant uuid := '46a89cf5-41e0-50a2-99b1-f4e66a5ff146';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 13: Ринок на тиждень: скільки чого?', array['birati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '0fdc9440-f6cd-50f8-9e5c-ca8d72477429', '53a1e308-ee98-5081-a129-26fc7dbfbcc0', 'multiple_choice', 'Що означає «birati»?', 'обирати', '["обирати", "загубити; втратити; програти", "зачинити / закрити", "приймати душ"]'::jsonb, 'birati');
end $$;

do $$
declare v_lesson constant uuid := '1e8c2d0e-28f6-5873-aa9f-5d0ad2567fb8';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 15: У кафе й пекарні', array['donositi']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '9d2268f1-2329-5f3a-b661-b8e77c2b1a2c', 'ef0c236c-e669-5945-b556-f7c1a26b723c', 'multiple_choice', 'Як хорватською «приносити»?', 'donositi', '["posjetiti", "kupiti", "donositi", "usisavati"]'::jsonb, 'donositi');
end $$;

do $$
declare v_lesson constant uuid := '213ab10f-63a4-5e1c-8b2e-156c433de874';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 16: Посуд і сервірування', array['oprati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '8b68fa54-ffff-5ed4-91d5-d3f110802ced', 'f0b14d9a-9a98-546c-8d8f-d7ed0c4fba24', 'type_answer', 'Напишіть хорватською: «помити»', 'oprati', null, 'oprati');
end $$;

do $$
declare v_lesson constant uuid := '17fcd38a-e295-5849-9ba3-1ef240c6be78';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 18: Готуємо суп', array['skuhati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '1480053e-67d2-5f41-b1bb-bd4590e9789e', 'cdc6429f-7a9f-5353-a787-b1efd7efc567', 'multiple_choice', 'Що означає «skuhati»?', 'зварити; приготувати', '["поквапитися", "знаходитися; зустрічатися", "зварити; приготувати", "охолодити"]'::jsonb, 'skuhati');
end $$;

do $$
declare v_lesson constant uuid := '7042ff57-9a20-514a-ab80-71b6f63579f7';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 27: Яка краща? Порівнюємо товари', array['izabrati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '74fc2b99-b956-5471-9d18-fbceb6ef1f78', '7282610b-b047-5299-87eb-c1cec5c3c270', 'multiple_choice', 'Що означає «izabrati»?', 'обрати', '["охолодити", "обрати", "паркуватися", "іти, їхати"]'::jsonb, 'izabrati');
end $$;

do $$
declare v_lesson constant uuid := '69ec0776-4f69-5f86-afac-6652234a7da5';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 34: В аеропорту', array['letjeti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '122e3486-4060-5985-80cc-78a89bee6583', '4ac3e1b8-e7d1-55ac-af6d-94f732bffe91', 'type_answer', 'Напишіть хорватською: «летіти»', 'letjeti', null, 'letjeti');
end $$;

do $$
declare v_lesson constant uuid := '278947e3-ae50-5818-abd7-7f07b8ab5c44';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 40: Шукаю квартиру: оголошення', array['iznajmljivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '7b1838b8-92e9-56c8-a0b8-f2054dcece27', 'a43d422a-863d-541c-b6a9-e5f763318ef5', 'multiple_choice', 'Що означає «iznajmljivati»?', 'здавати; орендувати', '["відпустити", "повторити", "розігріти; нагріти", "здавати; орендувати"]'::jsonb, 'iznajmljivati');
end $$;

do $$
declare v_lesson constant uuid := 'de93d3ab-6769-5daf-9560-8858285a8136';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 42: Меблі для квартири', array['stavljati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '0260c93a-1751-5da5-bb3e-5cf8eede612b', 'e3fc4df3-3cdf-5756-a98a-bac22dc68a73', 'multiple_choice', 'Що означає «stavljati»?', 'ставити; класти', '["стерилізувати", "замовити", "ставити; класти", "взяти з собою (кого-небудь)"]'::jsonb, 'stavljati');
end $$;

do $$
declare v_lesson constant uuid := '8fc3399d-0405-5517-9358-d3ad6308d860';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 45: Щось не працює', array['riješiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '14c3624b-9780-57dd-b155-e10d9640b47a', 'd2c62843-7ffd-55b8-a3d1-0b9fcee5d32e', 'multiple_choice', 'Як хорватською «вирішити (проблему)»?', 'riješiti', '["riješiti", "smrdjeti", "pregorjeti", "curiti"]'::jsonb, 'riješiti');
end $$;

do $$
declare v_lesson constant uuid := 'f296bc84-8059-5981-a5b9-9d4531627e18';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 49: Правила будинку', array['otvarati', 'zatvarati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '7bed230d-3e79-53f4-85ba-ed9871318071', '58bf734c-876d-5125-9bff-d9dd202b9f2c', 'multiple_choice', 'Що означає «otvarati»?', 'відкривати', '["відкривати", "сортувати", "сушити", "поважати"]'::jsonb, 'otvarati');
  perform pg_temp.swap_ex(v_lesson, 'e2afe66a-7490-529f-a0ba-d76b42a5cef4', '417f361a-4af8-55a3-8f10-21a765445532', 'multiple_choice', 'Як хорватською «закривати»?', 'zatvarati', '["sortirati", "sušiti", "zatvarati", "poštovati"]'::jsonb, 'zatvarati');
end $$;

do $$
declare v_lesson constant uuid := 'b369f01f-4a84-57b4-98cb-150d236f4d7f';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 50: Професії: хто де працює', array['voditi', 'graditi']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'edca327f-55df-5c03-bab5-abb4a69159ff', '97878161-c344-5b5f-ac96-2d7279ebe726', 'multiple_choice', 'Що означає «voditi»?', 'вести; керувати', '["розуміти", "вести; керувати", "нявкати", "оглядати (пам’ятки)"]'::jsonb, 'voditi');
  perform pg_temp.swap_ex(v_lesson, '59d789bd-010d-56a4-b625-5c1bfc2803ad', '1f7a4af3-2ee4-5fc7-a4fc-01d8a589cfca', 'type_answer', 'Напишіть хорватською: «будувати»', 'graditi', null, 'graditi');
end $$;

do $$
declare v_lesson constant uuid := 'c9b87882-5e31-5485-aea7-0169216466a8';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 52: Шукаю роботу', array['pokušati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '478fe433-4ce2-5d08-82db-babf1167a665', 'e0a46676-d21a-562f-b28d-9d08ce821aa8', 'multiple_choice', 'Що означає «pokušati»?', 'спробувати', '["зареєструватися; подати заявку", "спробувати", "заскочити, зайти ненадовго", "заснути"]'::jsonb, 'pokušati');
end $$;

do $$
declare v_lesson constant uuid := '4d6f3498-2cc5-54a0-b4e4-c66add71ef12';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 54: Договір і зарплата', array['zaraditi', 'zarađivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '90276eb9-0935-5b9a-9345-578fdd3eaef8', '370866d4-c8bc-5921-96d8-e32851b80f1c', 'multiple_choice', 'Що означає «zaraditi»?', 'заробити', '["виправити", "забути", "заробити", "зав’язувати; пристібати"]'::jsonb, 'zaraditi');
  perform pg_temp.swap_ex(v_lesson, 'ed91c5ef-187b-5cea-b5a3-c4fd1929845a', '5f97f3a9-2f20-5396-886b-5f99233130bb', 'multiple_choice', 'Як хорватською «заробляти»?', 'zarađivati', '["zalutati", "odgovarati", "zarađivati", "mahati"]'::jsonb, 'zarađivati');
end $$;

do $$
declare v_lesson constant uuid := '2c56a486-dbbb-5102-b7cb-754c59cf94c3';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 55: Перший робочий день: як було?', array['pokazivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '88021b56-96a5-571c-a372-5088b9fce68c', '7c124d61-0ae8-52a3-8620-c0251c5acb23', 'multiple_choice', 'Що означає «pokazivati»?', 'показувати', '["показувати", "виносити", "запам’ятати", "вивчити"]'::jsonb, 'pokazivati');
end $$;

do $$
declare v_lesson constant uuid := '31bbedca-4b51-5478-8513-df5cb996ffd9';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 60: Магазин електроніки', array['puniti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '8e8262c5-b6cf-5921-a6db-82a6549f14f0', '662ecdcd-4d25-5296-86a2-b3e6ee964759', 'multiple_choice', 'Що означає «puniti»?', 'заряджати; наповнювати', '["виносити", "бігати", "прокомпостувати (квиток); скасувати", "заряджати; наповнювати"]'::jsonb, 'puniti');
end $$;

do $$
declare v_lesson constant uuid := '71537166-9f48-503f-b564-3a4f99a192c5';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 62: Електронна пошта й повідомлення', array['slati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '8f72dbf9-c62e-5576-98d1-90943e928f66', '0e7847bb-0a21-5764-b1a7-5ed064f0dc8a', 'multiple_choice', 'Як хорватською «надсилати»?', 'slati', '["pročitati", "obrisati", "slati", "primiti"]'::jsonb, 'slati');
end $$;

do $$
declare v_lesson constant uuid := '878c0712-e4e5-5a7d-aab5-510c781da0c7';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 68: Симптоми: що з вами сталося?', array['osjetiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '6ba7057d-7ace-5d08-8cfd-2ae2bc218edc', '7e4a42b6-217a-5ec0-813f-ea68d457a842', 'multiple_choice', 'Як хорватською «відчути»?', 'osjetiti', '["osjetiti", "kašljati", "pogoršati se", "kihati"]'::jsonb, 'osjetiti');
end $$;

do $$
declare v_lesson constant uuid := '293af384-4ee2-5746-80a8-e8ffdc7009bc';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 72: Аналізи й обстеження', array['kontrolirati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '5d5da63e-a1cc-56d7-aa35-79c46c6dacf5', '583dab08-20f7-51cd-9886-ff84d7c090b8', 'multiple_choice', 'Що означає «kontrolirati»?', 'контролювати', '["контролювати", "пекти; запікати", "копіювати", "відімкнути"]'::jsonb, 'kontrolirati');
end $$;

do $$
declare v_lesson constant uuid := 'fac55dd6-0020-5997-8461-45ee2f94d3c5';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 78: Почуття і настрій', array['radovati se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '2b26b677-c266-5b81-935e-d1ef39ad643b', 'a407f888-51a9-5403-b889-e0a222df10bf', 'type_answer', 'Напишіть хорватською: «радіти»', 'radovati se', null, 'radovati se');
end $$;

do $$
declare v_lesson constant uuid := 'dde31f54-28b8-505b-aba6-3e578601fccb';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 80: Домовляємося про зустріч', array['sresti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '212c21ff-44a9-5bf8-9ad3-fab1b7868ae0', 'a1a30a03-f999-56b8-9531-b62f6e27e6e8', 'multiple_choice', 'Що означає «sresti»?', 'зустріти (когось випадково)', '["зустріти (когось випадково)", "піднятися, вилізти (вгору)", "ходити пішки", "повідомити"]'::jsonb, 'sresti');
end $$;

do $$
declare v_lesson constant uuid := '631c7f59-de43-5081-adb7-77bdf23ce805';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 83: Театр, кіно й концерти', array['zabaviti se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'd0de1810-68d6-597f-b535-b2c3a04bac27', 'bd3065d1-814c-5ded-b370-592b3f538155', 'multiple_choice', 'Що означає «zabaviti se»?', 'розважитися / повеселитися', '["розважитися / повеселитися", "повертатися", "перемогти", "аплодувати, плескати"]'::jsonb, 'zabaviti se');
end $$;

do $$
declare v_lesson constant uuid := '373074e1-3c4b-5d0f-a4f3-3ed06e0904f2';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 88: Плани на відпустку', array['posjećivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '587f5851-fb71-5103-9dcc-47225de71772', 'a9ecdc13-802f-547b-8b27-f16648bc97cd', 'multiple_choice', 'Як хорватською «відвідувати»?', 'posjećivati', '["posjećivati", "doći", "kampirati", "ostaviti"]'::jsonb, 'posjećivati');
end $$;

do $$
declare v_lesson constant uuid := '84a20a00-701a-5ce5-a3c8-fca72986f912';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 92: Національні парки', array['istražiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '1eb9e521-c545-5a40-aea3-9a4d5b0084f8', '1db976c4-2aa2-5bc2-8fd5-64706589f955', 'multiple_choice', 'Що означає «istražiti»?', 'дослідити; оглянути', '["перейти", "рекомендувати", "запакувати (у коробки)", "дослідити; оглянути"]'::jsonb, 'istražiti');
end $$;

do $$
declare v_lesson constant uuid := '88e6f563-29dd-5e5d-865b-67fa47474b07';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 93: Дикі тварини', array['skakati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '65ab91ce-fa0f-5add-a183-8d07f694b4e7', '7cb73b69-c779-52e0-bedd-6bf3f1840d6a', 'type_answer', 'Напишіть хорватською: «стрибати»', 'skakati', null, 'skakati');
end $$;

do $$
declare v_lesson constant uuid := '42c31cfb-8680-5450-8453-245f3abd475a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 102: Дитячий садок', array['rasti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '2c7e9c21-41ae-5a3a-ba49-77ff8a16152a', '0f5b8b3b-b446-5149-b0e8-e6fe3f3214eb', 'type_answer', 'Напишіть хорватською: «рости»', 'rasti', null, 'rasti');
end $$;

do $$
declare v_lesson constant uuid := '7c8e16ec-03f3-55dd-a61a-fb59c2401692';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 103: Школа: класи, уроки, розклад', array['davati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '1dfeb791-152a-5d99-8806-73e2da6b608b', 'dbaa4ef6-19b6-50da-99f4-6c4d6334c83f', 'type_answer', 'Напишіть хорватською: «давати»', 'davati', null, 'davati');
end $$;

do $$
declare v_lesson constant uuid := '11b565a4-1e2a-50d2-8d9d-c05e84371402';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 105: Навчання й мовні курси', array['pamtiti', 'shvatiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'ad47c7a4-cfe6-5826-a340-4f51a758d629', '9ef60fce-b63d-5a20-bfb6-d665ddf09ed8', 'multiple_choice', 'Як хорватською «пам''ятати»?', 'pamtiti', '["uputiti", "pamtiti", "upisati se", "napisati"]'::jsonb, 'pamtiti');
  perform pg_temp.swap_ex(v_lesson, 'a2978753-b575-5f79-92e9-030f590ba109', '16249efe-01c5-50d7-b8b2-e41f685f5b05', 'multiple_choice', 'Що означає «shvatiti»?', 'зрозуміти, осягнути', '["записатися", "зрозуміти, осягнути", "поважати", "звертатися (до когось)"]'::jsonb, 'shvatiti');
end $$;

do $$
declare v_lesson constant uuid := '1c468857-b9aa-5143-aa84-6ea02aa2443c';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 106: Пошта і банкомат', array['dobivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '203dd694-9f5d-55b9-9cfa-a8cef5749ea0', 'de79c63c-3c33-5d99-8396-51906f8c409f', 'multiple_choice', 'Що означає «dobivati»?', 'отримувати', '["відчинити / відкрити", "гасити (вогонь)", "зважувати", "отримувати"]'::jsonb, 'dobivati');
end $$;

do $$
declare v_lesson constant uuid := 'dbb91fa1-4a97-5c04-99a8-8ac1d508b952';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 111: Нове життя: мої плани', array['očekivati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '191ef04b-7c9f-5a70-9861-a1a53fd61829', '22a1a227-22d5-50ca-a6a2-c5cb05f3a07f', 'multiple_choice', 'Як хорватською «очікувати»?', 'očekivati', '["usavršiti", "truditi se", "uspjeti", "očekivati"]'::jsonb, 'očekivati');
end $$;

-- 4. Самоперевірка
do $$
begin
  if exists (select 1 from (values ('a9944193-2dfb-5944-b94c-41c41fdb7ca1'::uuid, 22), ('8e372ece-ae10-50ae-9cf3-07b52ef2f72d'::uuid, 24), ('d7cf3059-0d92-5215-8ef4-ad699e317b10'::uuid, 25), ('2b0e9742-99e1-57e1-a574-67ffb78d2607'::uuid, 24), ('0ecb6f19-2630-533d-9f1b-85102442af08'::uuid, 23), ('e8f4a2ca-af87-5d99-9f9e-a24cfadf73c9'::uuid, 23), ('77d640c4-4190-544a-8094-4e699f9a0a10'::uuid, 24), ('e6925fe5-e7fb-5594-9d3f-87fab1b5598d'::uuid, 24), ('28913ad6-490f-5d89-bad7-9b303c673fcd'::uuid, 22), ('55af257e-e4d1-51ed-9637-388a7e0b4baf'::uuid, 24), ('48f26e9d-96c5-5189-8ec6-db1f9d58e200'::uuid, 24), ('458b73de-d6b3-5bd3-98ad-c243a2fff03f'::uuid, 21), ('bb7bc159-cb40-5a8a-91b7-c6da05c6342a'::uuid, 21), ('46a89cf5-41e0-50a2-99b1-f4e66a5ff146'::uuid, 21), ('1e8c2d0e-28f6-5873-aa9f-5d0ad2567fb8'::uuid, 21), ('213ab10f-63a4-5e1c-8b2e-156c433de874'::uuid, 21), ('17fcd38a-e295-5849-9ba3-1ef240c6be78'::uuid, 20), ('7042ff57-9a20-514a-ab80-71b6f63579f7'::uuid, 21), ('69ec0776-4f69-5f86-afac-6652234a7da5'::uuid, 21), ('278947e3-ae50-5818-abd7-7f07b8ab5c44'::uuid, 20), ('de93d3ab-6769-5daf-9560-8858285a8136'::uuid, 21), ('8fc3399d-0405-5517-9358-d3ad6308d860'::uuid, 21), ('f296bc84-8059-5981-a5b9-9d4531627e18'::uuid, 21), ('b369f01f-4a84-57b4-98cb-150d236f4d7f'::uuid, 22), ('c9b87882-5e31-5485-aea7-0169216466a8'::uuid, 21), ('4d6f3498-2cc5-54a0-b4e4-c66add71ef12'::uuid, 18), ('2c56a486-dbbb-5102-b7cb-754c59cf94c3'::uuid, 20), ('31bbedca-4b51-5478-8513-df5cb996ffd9'::uuid, 21), ('71537166-9f48-503f-b564-3a4f99a192c5'::uuid, 19), ('878c0712-e4e5-5a7d-aab5-510c781da0c7'::uuid, 21), ('293af384-4ee2-5746-80a8-e8ffdc7009bc'::uuid, 21), ('fac55dd6-0020-5997-8461-45ee2f94d3c5'::uuid, 21), ('dde31f54-28b8-505b-aba6-3e578601fccb'::uuid, 21), ('631c7f59-de43-5081-adb7-77bdf23ce805'::uuid, 21), ('373074e1-3c4b-5d0f-a4f3-3ed06e0904f2'::uuid, 21), ('84a20a00-701a-5ce5-a3c8-fca72986f912'::uuid, 21), ('88e6f563-29dd-5e5d-865b-67fa47474b07'::uuid, 21), ('42c31cfb-8680-5450-8453-245f3abd475a'::uuid, 21), ('7c8e16ec-03f3-55dd-a61a-fb59c2401692'::uuid, 22), ('11b565a4-1e2a-50d2-8d9d-c05e84371402'::uuid, 22), ('1c468857-b9aa-5143-aa84-6ea02aa2443c'::uuid, 20), ('dbb91fa1-4a97-5c04-99a8-8ac1d508b952'::uuid, 21)) t(id, n)
              where (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'lexeme') <> t.n
                 or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'exercise' and li.required) <> 15) then
    raise exception 'Кількість слів або вправ в уроках не та, що очікувалась';
  end if;
  raise notice 'Готово: 20261223_core_verbs_a0_a1.sql — уроків 42, дієслів 47 (нових 3), вправ 47';
end $$;

commit;

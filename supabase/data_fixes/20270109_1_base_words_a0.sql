-- =====================================================================
-- Слова бази A0 — в уроки A0 · 2026-12-31
-- Згенеровано: python3 -B scripts/gen_base_words_a0.py (не редагуйте вручну).
--   * 63 слова й вирази (u, na, misliti, treba mi…) — у кінець списків 32 уроків A0; з них 12 нових у словнику.
--   * 6 слів, які тепер учать в A0, у списках 5 уроків A1 замінено новими словами за темою (у діалогах вони лишаються).
--   * 59 вправ — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * База A0: 649 → 668. Рівень слова (cefr) — за першим уроком.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії — у content_versions, склад уроків — у backup. Прогрес людей не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20270109_1_base_words_a0.sql — …».
-- =====================================================================

begin;

create table if not exists backup.lesson_items_base_words_20270109 (like public.lesson_items including defaults);
do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'lesson_items_base_words_20270109_pkey') then
    alter table backup.lesson_items_base_words_20270109 add constraint lesson_items_base_words_20270109_pkey primary key (id);
  end if;
end $$;
revoke all on backup.lesson_items_base_words_20270109 from anon, authenticated;

-- Слово за лемою; однакових лем кілька — «лема|частина мови» (scripts/lexeme_lookup.py)
create or replace function pg_temp.lexeme(p_word text) returns uuid language plpgsql as $f$
declare
  v_lemma constant text := split_part(p_word, '|', 1);
  v_pos constant text := nullif(split_part(p_word, '|', 2), '');
  v_ids uuid[]; v_found text;
begin
  select array_agg(id), string_agg(coalesce(part_of_speech, '?') || ' «' || ukrainian_translation || '»', ', ' order by part_of_speech)
    into v_ids, v_found from public.lexemes
   where lower(lemma) = lower(v_lemma) and status = 'PUBLISHED' and (v_pos is null or part_of_speech = v_pos);
  if v_ids is null then raise exception 'Немає опублікованого слова «%»', p_word; end if;
  if cardinality(v_ids) > 1 then
    raise exception 'Слів «%» у словнику кілька: %. Допишіть частину мови: «%|…»', v_lemma, v_found, v_lemma;
  end if;
  return v_ids[1];
end $f$;

-- Чи додавати слово: такого (лема + частина мови) ще немає. Та сама лема з іншою частиною мови — лише з позначкою «лема|частина мови»
create or replace function pg_temp.is_new_word(p_word text, p_pos text) returns boolean language plpgsql as $f$
declare v_lemma constant text := split_part(p_word, '|', 1); v_found text;
begin
  if exists (select 1 from public.lexemes where lower(lemma) = lower(v_lemma) and part_of_speech is not distinct from p_pos) then return false; end if;
  if position('|' in p_word) > 0 then return true; end if;
  select string_agg(coalesce(part_of_speech, '?') || ' «' || ukrainian_translation || '»', ', ') into v_found
    from public.lexemes where lower(lemma) = lower(v_lemma);
  if v_found is not null then
    raise exception 'Слово «%» (%) уже є в словнику як %. Це інше слово — «%|%»; те саме — заберіть з нових', v_lemma, p_pos, v_found, v_lemma, p_pos;
  end if;
  return true;
end $f$;

-- Допоміжні функції (тимчасові)
-- урок ще не змінено → стара версія в content_versions, копія складу в backup; false — уже зроблено
create or replace function pg_temp.open_lesson(p_lesson uuid, p_title text) returns boolean language plpgsql as $f$
begin
  if not exists (select 1 from public.lessons where id = p_lesson and title_ua = p_title and status = 'PUBLISHED') then
    raise exception 'Немає уроку «%» — звірте базу', p_title;
  end if;
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = p_lesson and change_reason = 'base_words_a0 2026-12-31: стара версія') then
    return false;
  end if;
  insert into backup.lesson_items_base_words_20270109 select li.* from public.lesson_items li where li.lesson_id = p_lesson on conflict (id) do nothing;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         'base_words_a0 2026-12-31: стара версія'
    from public.lessons l where l.id = p_lesson;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', p_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'base_words_a0 2026-12-31: слова бази A0 й вправи на них. Бета, потрібна перевірка носієм.');
  return true;
end $f$;

-- слова — у кінець уроку
create or replace function pg_temp.add_words(p_lesson uuid, p_words text[]) returns void language plpgsql as $f$
declare v_pos int;
begin
  select max(order_index) into v_pos from public.lesson_items where lesson_id = p_lesson;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill)
  select p_lesson, 'lexeme', pg_temp.lexeme(w), v_pos + i, 'vocabulary' from unnest(p_words) with ordinality as t(w, i);
end $f$;

-- слово — на місці іншого
create or replace function pg_temp.swap_word(p_lesson uuid, p_old text, p_new text) returns void language plpgsql as $f$
declare v_n int;
begin
  update public.lesson_items set item_id = pg_temp.lexeme(p_new) where lesson_id = p_lesson and item_type = 'lexeme' and item_id = pg_temp.lexeme(p_old);
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Слова «%» немає в уроці — звірте базу', p_old; end if;
end $f$;

-- вправа — нова на місці старої того самого виду; стара — DEPRECATED
create or replace function pg_temp.swap_ex(p_lesson uuid, p_old uuid, p_new uuid, p_type text, p_question text, p_answer text, p_options jsonb, p_word text)
returns void language plpgsql as $f$
declare v_n int;
begin
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, lexeme_id)
  select p_new, p_type, p_question, p_answer, p_options, e.level, e.order_index, 'PUBLISHED', pg_temp.lexeme(p_word)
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
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'jako', 'jako', 'дуже; сильно', 'adverb', 'A0', 'word', '{}'::jsonb, '["Govoriš jako dobro hrvatski!"]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('jako', 'adverb');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'tu', 'tu', 'тут', 'adverb', 'A0', 'word', '{}'::jsonb, '["Tu sam, u kuhinji."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('tu', 'adverb');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'ostali', 'ostali', 'решта, інші', 'adjective', 'A0', 'word', '{}'::jsonb, '["Nas je pet, ostali dolaze kasnije."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('ostali', 'adjective');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'mnogi', 'mnogi', 'багато хто; численні', 'adjective', 'A0', 'word', '{}'::jsonb, '["Mnogi ljudi ljeti idu na more."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('mnogi', 'adjective');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'mnogo', 'mnogo', 'багато', 'adverb', 'A0', 'word', '{}'::jsonb, '["Danas imam mnogo posla."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('mnogo', 'adverb');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'oko', 'oko', 'навколо; близько', 'preposition', 'A0', 'function_word', '{}'::jsonb, '["Karta košta oko dvadeset eura."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('oko|preposition', 'preposition');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'kad', 'kad', 'коли; якщо', 'conjunction', 'A0', 'function_word', '{}'::jsonb, '["Kad pada kiša, idem autobusom."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('kad', 'conjunction');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'pojesti', 'pojesti', 'з''їсти', 'verb', 'A0', 'word', '{"aspect": "pfv", "pair": "jesti"}'::jsonb, '["Želim pojesti nešto toplo."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('pojesti', 'verb');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'drugačiji', 'drugaciji', 'інший, не такий', 'adjective', 'A0', 'word', '{}'::jsonb, '["Imate li ovu majicu u drugačijoj boji?"]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('drugačiji', 'adjective');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'nego', 'nego', 'ніж; а', 'conjunction', 'A0', 'function_word', '{}'::jsonb, '["Ovaj kruh je jeftiniji nego onaj."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('nego', 'conjunction');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'kod', 'kod', 'у (кого), біля', 'preposition', 'A0', 'function_word', '{}'::jsonb, '["Sutra sam kod liječnika."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('kod|preposition', 'preposition');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'neka', 'neka', 'хай, нехай', 'particle', 'A0', 'function_word', '{}'::jsonb, '["Neka djeca sjede ovdje."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', 'A0', 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('neka', 'particle');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'nekoliko puta', 'nekoliko puta', 'кілька разів', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Zvao sam te nekoliko puta."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', null, 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('nekoliko puta', 'phrase');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'perivoj', 'perivoj', 'міський парк (доглянутий)', 'noun', 'A1', 'word', '{"gender": "m"}'::jsonb, '["Navečer šetamo perivojem."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', null, 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('perivoj', 'noun');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'medicinska dokumentacija', 'medicinska dokumentacija', 'медичні документи', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Ponesite svu medicinsku dokumentaciju."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', null, 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('medicinska dokumentacija', 'phrase');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'bilo kad', 'bilo kad', 'будь-коли', 'adverb', 'A1', 'word', '{}'::jsonb, '["Možeš me nazvati bilo kad."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', null, 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('bilo kad', 'adverb');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'bilo gdje', 'bilo gdje', 'будь-де', 'adverb', 'A1', 'word', '{}'::jsonb, '["Sjedni bilo gdje."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', null, 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('bilo gdje', 'adverb');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, base_level, register, regionality, usage_tags)
select 'položiti ispit', 'poloziti ispit', 'скласти іспит', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Sljedeće godine želim položiti ispit iz hrvatskog."]'::jsonb, 'PUBLISHED', 'claude_base_words_a0', null, 'standard', 'general', array[]::text[]
 where pg_temp.is_new_word('položiti ispit', 'phrase');

-- 2. Приклади 3 наявних слів. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset('[{"word": "hitan", "examples": ["Imam hitan posao."]}, {"word": "ništa", "examples": ["Ne vidim ništa."]}, {"word": "po", "examples": ["To je dvadeset eura po osobi.", "Idem po kruh u pekaru."]}]'::jsonb) as t(word text, examples jsonb) loop
    v_id := pg_temp.lexeme(r.word);
    if exists (select 1 from public.lexemes where id = v_id and examples = r.examples) then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), 'base_words_a0 2026-12-31: приклад — стара версія' from public.lexemes l where l.id = v_id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lexeme', v_id, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'base_words_a0 2026-12-31: новий приклад. Бета, потрібна перевірка носієм.');
    update public.lexemes set examples = r.examples, version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;

-- 3. Уроки
do $$
declare v_lesson constant uuid := 'a17f2f16-1be9-50f2-8e16-2bebfcced33b';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 3: Вибачте, я не розумію') then return; end if;
  perform pg_temp.add_words(v_lesson, array['imam pitanje', 'još jednom']);
  perform pg_temp.swap_ex(v_lesson, 'a24d9030-e511-5375-969b-582b4b705540', '8ef41849-c300-5d22-aa55-61c92b919a57', 'multiple_choice', 'Що означає «imam pitanje»?', 'у мене є запитання', '["у мене є запитання", "мало / трохи", "що означає", "як сказати"]'::jsonb, 'imam pitanje');
  perform pg_temp.swap_ex(v_lesson, '609cb0a4-75dd-52a3-8fb5-16a3d3ce8638', 'e9da059f-baf2-58e6-9b57-17f85b4160be', 'type_answer', 'Напишіть хорватською: «ще раз»', 'još jednom', null, 'još jednom');
end $$;

do $$
declare v_lesson constant uuid := 'e704760a-f743-5762-9c1a-027b10ca030a';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 4: Ввічливі слова') then return; end if;
  perform pg_temp.add_words(v_lesson, array['izvoli', 'nema veze']);
  perform pg_temp.swap_ex(v_lesson, '36b806f0-5e73-5be6-9224-e5410195c5b0', 'f1635b2f-d812-505d-9db3-eaf60210570b', 'multiple_choice', 'Що означає «nema veze»?', 'нічого страшного', '["на жаль", "і тобі (теж)", "чи можна мені…?", "нічого страшного"]'::jsonb, 'nema veze');
  perform pg_temp.swap_ex(v_lesson, '70414170-18ec-5ff1-a06c-230395d59bbe', '76a72801-02e8-51bf-8924-0f4e6f3c76ca', 'multiple_choice', 'Що означає «izvoli»?', 'прошу (тобі)', '["нічого страшного", "проблема", "прошу (тобі)", "немає проблем"]'::jsonb, 'izvoli');
end $$;

do $$
declare v_lesson constant uuid := '2b6ed342-cc80-5bd9-baf0-b66109624d62';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 5: Як тебе звати?') then return; end if;
  perform pg_temp.add_words(v_lesson, array['se', 'a']);
  perform pg_temp.swap_ex(v_lesson, '90b9bbb3-5fa3-5e3b-b2d1-0ea12f1039fd', '41db5077-3b9f-5ebc-8ff8-002b34da29e3', 'fill_in_the_blank', 'Kako ___ zoveš?', 'se', '["je", "te", "se", "si"]'::jsonb, 'se');
end $$;

do $$
declare v_lesson constant uuid := '8abb83d8-ec02-5921-ac9b-814489816fcd';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 6: Я, ти, він: особові займенники') then return; end if;
  perform pg_temp.add_words(v_lesson, array['netko', 'nitko', 'i']);
  perform pg_temp.swap_ex(v_lesson, '304d2f1b-e7bd-566e-86c9-a6411c50a955', 'b7c01f38-0106-57ba-a365-74738deaa0d3', 'multiple_choice', 'Що означає «netko»?', 'хтось', '["юнак", "вони", "колега (чоловік)", "хтось"]'::jsonb, 'netko');
  perform pg_temp.swap_ex(v_lesson, '2f8602c8-3e2a-5991-bc55-8e8da447603f', 'beda0ad7-e381-506d-9aa6-19cd867e7859', 'multiple_choice', 'Як хорватською «ніхто»?', 'nitko', '["kolegica", "nitko", "muškarac", "netko"]'::jsonb, 'nitko');
end $$;

do $$
declare v_lesson constant uuid := '8f6439a9-c6ac-5271-99c8-1f0adc5d7599';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 7: Питальні слова') then return; end if;
  perform pg_temp.add_words(v_lesson, array['li', 'jer', 'ništa', 'misliti']);
  perform pg_temp.swap_ex(v_lesson, 'fd53caf9-ceca-5d74-9fba-f50fc7a562d8', '03603e76-6354-5507-9bc0-18c2fcd8e832', 'multiple_choice', 'Що означає «jer»?', 'бо; тому що', '["звідки", "де", "коли (також kad)", "бо; тому що"]'::jsonb, 'jer');
  perform pg_temp.swap_ex(v_lesson, '10221bb3-5963-52a3-a488-e2ffcdc521a9', 'e3cff730-c4fa-5910-806f-015635e6f851', 'multiple_choice', 'Як хорватською «нічого»?', 'ništa', '["od kada", "kako", "kakav", "ništa"]'::jsonb, 'ništa');
end $$;

do $$
declare v_lesson constant uuid := '04167753-db83-5163-a91c-9f71dac18ab5';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 8: Звідки ви?') then return; end if;
  perform pg_temp.add_words(v_lesson, array['život', 'otići']);
  perform pg_temp.swap_ex(v_lesson, 'f080955e-8274-53a2-b9a3-fa7fc0cee308', 'c1b2531e-4350-5a8f-a428-37b7df629c1f', 'multiple_choice', 'Що означає «otići»?', 'піти, поїхати', '["вже", "перед, раніше", "Хорватія", "піти, поїхати"]'::jsonb, 'otići');
  perform pg_temp.swap_ex(v_lesson, 'b7f0611b-c71c-5d2a-ac16-502fa93d10fc', '4943e0dc-28c5-57f3-9693-abd05950412c', 'type_answer', 'Напишіть хорватською: «життя»', 'život', null, 'život');
end $$;

do $$
declare v_lesson constant uuid := 'a9944193-2dfb-5944-b94c-41c41fdb7ca1';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 10: Мови й національності') then return; end if;
  perform pg_temp.add_words(v_lesson, array['kazati', 'o', 'jako']);
  perform pg_temp.swap_ex(v_lesson, 'd5315e35-17a1-5f10-a8e0-e2def8dca50c', 'babba823-64f9-553d-bbe8-4f3808e2f413', 'multiple_choice', 'Що означає «kazati»?', 'сказати', '["іноземка", "дуже; сильно", "сказати", "про"]'::jsonb, 'kazati');
  perform pg_temp.swap_ex(v_lesson, '7a6132c8-199c-5b1c-bb16-f46737490cdb', '3c69d8a8-54cc-520d-aba3-984e4fdbdd2b', 'multiple_choice', 'Як хорватською «дуже; сильно»?', 'jako', '["znati", "jako", "Ukrajinac", "značiti"]'::jsonb, 'jako');
end $$;

do $$
declare v_lesson constant uuid := 'adf335ee-0cba-5c9a-b86a-8baac868edbc';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 11: Де ви живете?') then return; end if;
  perform pg_temp.add_words(v_lesson, array['u', 'na', 'tu', 'izlaz']);
  perform pg_temp.swap_ex(v_lesson, 'fd7f5c0c-9563-56c3-9198-6b133a57224e', '40c7c614-b59a-5bdf-84c6-02d7492ca327', 'multiple_choice', 'Що означає «izlaz»?', 'вихід; виїзд', '["де ви живете", "місце тимчасового проживання", "вихід; виїзд", "поштова скринька"]'::jsonb, 'izlaz');
  perform pg_temp.swap_ex(v_lesson, 'd2ded3fe-5dc4-5cab-bd84-c4c61ade3eb0', 'd4678500-8ff5-558f-9108-871bafbb7c00', 'multiple_choice', 'Що означає «tu»?', 'тут', '["вулиця", "район (міста)", "тут", "орендар житла"]'::jsonb, 'tu');
end $$;

do $$
declare v_lesson constant uuid := 'e30c65f2-1a30-5b51-85e7-6a460cd1799f';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 15: Числа від 11 до 20') then return; end if;
  perform pg_temp.add_words(v_lesson, array['za', 's', 'nemati', 'ostali']);
  perform pg_temp.swap_ex(v_lesson, '02ea160a-a0e5-5640-bdf0-aa819e05d581', '4c2ed696-e412-5b12-931b-34916784f9ab', 'multiple_choice', 'Що означає «ostali»?', 'решта, інші', '["тринадцять", "п''ятнадцять", "разом; загалом", "решта, інші"]'::jsonb, 'ostali');
  perform pg_temp.swap_ex(v_lesson, '7366e162-884b-545e-8a3a-04bb66a795bb', '75f5b3a8-803d-50c2-9190-46b36eae0ee2', 'type_answer', 'Напишіть хорватською: «не мати»', 'nemati', null, 'nemati');
  perform pg_temp.swap_ex(v_lesson, '2569b921-ad6f-5430-97af-e18b31245136', '44b9ebfa-9216-567d-b26f-dfd6a6704151', 'fill_in_the_blank', 'Stol ___ dvanaest osoba, molim.', 'za', '["od", "s", "za", "u"]'::jsonb, 'za');
end $$;

do $$
declare v_lesson constant uuid := 'ffb92726-2fb1-5070-bf5c-5d2fb3b9393a';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 16: Десятки й номер телефону') then return; end if;
  perform pg_temp.add_words(v_lesson, array['samo trenutak', 'opet', 'siguran']);
  perform pg_temp.swap_ex(v_lesson, '46cef8b2-68a2-5b77-9c5b-2b7d5efcee1c', '4c1976e9-2767-5202-8fa9-82dc93c1981c', 'multiple_choice', 'Що означає «samo trenutak»?', 'хвилинку', '["записати", "сто", "телефонний код", "хвилинку"]'::jsonb, 'samo trenutak');
  perform pg_temp.swap_ex(v_lesson, '5808882e-21f0-57d6-a64e-f7eac043893c', 'ec36fb42-c23d-54be-b24b-4a696fcf0737', 'multiple_choice', 'Як хорватською «знову»?', 'opet', '["siguran", "nazvati", "opet", "zapisati"]'::jsonb, 'opet');
end $$;

do $$
declare v_lesson constant uuid := 'c0d7b467-acb2-581a-975b-497e63f45aa7';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 17: Сотні: від 100 до 1000') then return; end if;
  perform pg_temp.add_words(v_lesson, array['od', 'do']);
  perform pg_temp.swap_ex(v_lesson, '7e082347-55b7-5363-8a31-c1f160ad1cda', '29e6913a-0876-505f-bc88-1d91ade4a7f0', 'multiple_choice', 'Що означає «od»?', 'від', '["від", "двісті", "п''ятсот", "сімсот"]'::jsonb, 'od');
  perform pg_temp.swap_ex(v_lesson, 'fac5d263-e052-571a-9968-1ab1e8e4c8fc', '361257e7-b3d3-5551-93c4-3396698e2a0b', 'fill_in_the_blank', 'Od Zagreba ___ Splita je oko četiristo kilometara.', 'do', '["iz", "od", "do", "u"]'::jsonb, 'do');
end $$;

do $$
declare v_lesson constant uuid := '1f41cb75-1ce5-57ba-a56f-58561ee1d983';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 18: Тисячі, мільйони, мільярди') then return; end if;
  perform pg_temp.add_words(v_lesson, array['mnogi']);
  perform pg_temp.swap_ex(v_lesson, '4c5c81ec-4458-5651-b3ec-3a4cc428d948', '235d3fbf-21e3-5c7d-bf55-4788f36538cb', 'multiple_choice', 'Що означає «mnogi»?', 'багато хто; численні', '["населення", "багато хто; численні", "майже; практично", "гроші"]'::jsonb, 'mnogi');
end $$;

do $$
declare v_lesson constant uuid := '40f7c64a-ad42-5fe2-a230-7b1e98607112';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 19: Перший, другий, третій') then return; end if;
  perform pg_temp.add_words(v_lesson, array['tko je zadnji', 'pa']);
  perform pg_temp.swap_ex(v_lesson, '3c1bba67-0e06-546b-9823-1c9e358cf876', 'afc82e2d-d599-50ec-be13-a1e41ad531fb', 'multiple_choice', 'Що означає «tko je zadnji»?', 'хто останній', '["хто останній", "тоді", "другий", "сотий"]'::jsonb, 'tko je zadnji');
end $$;

do $$
declare v_lesson constant uuid := 'ba35964d-f0d8-5d15-9566-ef44d37e6d12';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 20: Рахуємо: плюс, мінус, помножити') then return; end if;
  perform pg_temp.add_words(v_lesson, array['po']);
  perform pg_temp.swap_ex(v_lesson, '9ad17482-d164-5c56-9c0f-47a47c4d2ef3', 'cb92cfed-40e6-5bb7-9884-e53a21193702', 'fill_in_the_blank', 'To je dvadeset dva eura ___ osobi.', 'po', '["po", "na", "od", "u"]'::jsonb, 'po');
end $$;

do $$
declare v_lesson constant uuid := '22dd7878-4fa8-5e1c-909e-71c70ffd9918';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 21: Приблизно, половина, відсотки') then return; end if;
  perform pg_temp.add_words(v_lesson, array['dio', 'mnogo', 'oko|preposition']);
  perform pg_temp.swap_ex(v_lesson, '097c8085-0a22-52a5-9812-16149b273f7b', '97e483b6-c376-5773-bbf0-b648679bb616', 'multiple_choice', 'Як хорватською «частина»?', 'dio', '["dio", "sve", "mnogo", "barem"]'::jsonb, 'dio');
  perform pg_temp.swap_ex(v_lesson, '39e26095-8a7a-5b23-ab6c-856c43a4764d', 'd1ba8359-69bc-5dca-bacd-af498cf1286a', 'multiple_choice', 'Що означає «mnogo»?', 'багато', '["половина", "відсоток; відсотків", "усе", "багато"]'::jsonb, 'mnogo');
  perform pg_temp.swap_ex(v_lesson, 'd9b5e116-ab3d-5e74-b38a-0d39e264089a', '993d99af-d454-501e-9da0-075904b51189', 'multiple_choice', 'Що означає «oko»?', 'навколо; близько', '["чверть; четверта частина", "достатньо", "третина", "навколо; близько"]'::jsonb, 'oko|preposition');
end $$;

do $$
declare v_lesson constant uuid := '427e5058-7381-58a0-8f21-bd170866dbae';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 23: Скільки це коштує?') then return; end if;
  perform pg_temp.add_words(v_lesson, array['jeftin', 'treba mi']);
  perform pg_temp.swap_ex(v_lesson, 'a8a8d06e-7729-5c9f-8ab5-435f98cf2757', 'dd43b1e6-3f3a-569f-b178-089080cd9aea', 'multiple_choice', 'Що означає «treba mi»?', 'мені потрібно', '["повернути", "дорого", "дрібні гроші", "мені потрібно"]'::jsonb, 'treba mi');
  perform pg_temp.swap_ex(v_lesson, '941f980b-50b8-578b-8e2f-657384a14aaf', '99490173-2385-5986-acd2-28b999853762', 'multiple_choice', 'Як хорватською «дешевий»?', 'jeftin', '["novčanica", "jeftin", "cijena", "euro"]'::jsonb, 'jeftin');
end $$;

do $$
declare v_lesson constant uuid := '238d9508-3c2e-5ee6-910f-0ae8863c2dc7';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 25: Учора, сьогодні, завтра') then return; end if;
  perform pg_temp.add_words(v_lesson, array['spavati', 'često', 'nikad']);
  perform pg_temp.swap_ex(v_lesson, '9ba66988-6ffd-58ae-8f58-7255a47f709d', '53dd4386-d47c-5cc3-a221-d1adf8ad58da', 'multiple_choice', 'Що означає «spavati»?', 'спати', '["після обіду; пополудні", "спати", "учора ввечері", "завжди"]'::jsonb, 'spavati');
  perform pg_temp.swap_ex(v_lesson, '64e0e5d2-88e2-5550-918d-be609a72dacc', 'cc4a7245-49c8-50d3-85d0-48993c8dfa04', 'multiple_choice', 'Як хорватською «ніколи»?', 'nikad', '["spavati", "ujutro", "nikad", "noću"]'::jsonb, 'nikad');
  perform pg_temp.swap_ex(v_lesson, 'a101df38-4d2d-5944-89a5-e39f1f994339', '461b486b-198d-5b21-b28f-aa18b0161469', 'type_answer', 'Напишіть хорватською: «часто»', 'često', null, 'često');
end $$;

do $$
declare v_lesson constant uuid := '39b1e31f-b573-5000-9713-1660688c3cc9';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 26: Котра година?') then return; end if;
  perform pg_temp.add_words(v_lesson, array['pola sata']);
  perform pg_temp.swap_ex(v_lesson, '373eb268-d23a-5f8c-bf4a-f61c24135593', '819f0fd0-ff57-5724-b651-eb0a911fb2e6', 'multiple_choice', 'Що означає «pola sata»?', 'пів години', '["пів години", "робочий час", "о котрій (годині)?", "пізно"]'::jsonb, 'pola sata');
end $$;

do $$
declare v_lesson constant uuid := '036fc4fb-1bf2-5100-9fd0-6f6a612554a1';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 27: Місяці й пори року') then return; end if;
  perform pg_temp.add_words(v_lesson, array['svaki']);
  perform pg_temp.swap_ex(v_lesson, 'a117f1d0-834a-5cf9-aaab-405142e4ab17', '75e50ddf-0563-5365-8254-1b5fdaf5e050', 'type_answer', 'Напишіть хорватською: «кожен»', 'svaki', null, 'svaki');
end $$;

do $$
declare v_lesson constant uuid := 'efcf49e0-c058-5986-9cf7-aee921887a81';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 29: Яка сьогодні погода?') then return; end if;
  perform pg_temp.add_words(v_lesson, array['kad', 'bez', 'zbog']);
  perform pg_temp.swap_ex(v_lesson, '301f096b-8592-522a-8dfe-b8af92571036', '2b85d131-9889-52fe-ab53-8cda478c9af1', 'fill_in_the_blank', 'Danas je sunčano, dan je ___ kiše.', 'bez', '["bez", "na", "zbog", "s"]'::jsonb, 'bez');
  perform pg_temp.swap_ex(v_lesson, '9d33a118-dbe9-5070-b567-454113bf87a1', '7e1910de-ffa9-525b-803c-4fe5eba73fa5', 'multiple_choice', 'Як хорватською «через (з причини)»?', 'zbog', '["hladno", "jugo", "kiša", "zbog"]'::jsonb, 'zbog');
end $$;

do $$
declare v_lesson constant uuid := '7bbaf7ff-10bb-512a-91c5-798b59ec92a5';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 50: Я голодний') then return; end if;
  perform pg_temp.add_words(v_lesson, array['pojesti']);
  perform pg_temp.swap_ex(v_lesson, '089be1e2-89b6-5a6d-81d9-89313471d36b', 'baf82271-8a7a-5a0d-9a3a-71f9fd17aac4', 'type_answer', 'Напишіть хорватською: «з''їсти»', 'pojesti', null, 'pojesti');
end $$;

do $$
declare v_lesson constant uuid := 'b01e2f67-3e7a-5ab6-99bb-fae374f431e0';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 58: Одяг: що купити?') then return; end if;
  perform pg_temp.add_words(v_lesson, array['sviđati se']);
  perform pg_temp.swap_ex(v_lesson, 'd38340d0-8d06-5e0e-a12e-f91fe4853343', 'a549c16a-36b1-5026-a1b6-354c92da2753', 'multiple_choice', 'Що означає «sviđati se»?', 'подобатися', '["цей", "блузка", "той", "подобатися"]'::jsonb, 'sviđati se');
end $$;

do $$
declare v_lesson constant uuid := '288e7610-99c8-5696-989a-86f60ce38b0a';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 59: Кольори') then return; end if;
  perform pg_temp.add_words(v_lesson, array['drugačiji']);
  perform pg_temp.swap_ex(v_lesson, 'f401c4d7-4474-5964-969e-a31e06bb0397', 'b3c28af5-a35e-5d0d-9714-43050e0ee0db', 'multiple_choice', 'Що означає «drugačiji»?', 'інший, не такий', '["фіолетовий", "інший, не такий", "блакитний, світло-синій", "бежевий"]'::jsonb, 'drugačiji');
end $$;

do $$
declare v_lesson constant uuid := '6836e57c-030c-59f8-9818-b44c08b126a6';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 60: Можна дешевше?') then return; end if;
  perform pg_temp.add_words(v_lesson, array['nego', 'moguć']);
  perform pg_temp.swap_ex(v_lesson, '68065a14-dea0-5263-8315-ebf58d5fe2fc', '1de4782e-46ae-5937-a2d2-5af298049e5b', 'multiple_choice', 'Що означає «nego»?', 'ніж; а', '["ніж; а", "продавати", "можливий", "продати"]'::jsonb, 'nego');
  perform pg_temp.swap_ex(v_lesson, '021817a2-edea-51a7-a911-bb6ef910efd8', '02f91548-68b4-5858-a14e-17221dba2b2d', 'type_answer', 'Напишіть хорватською: «можливий»', 'moguć', null, 'moguć');
end $$;

do $$
declare v_lesson constant uuid := '0addd5be-230b-582f-baed-a5d18eb1d619';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 61: Місця в місті') then return; end if;
  perform pg_temp.add_words(v_lesson, array['gledati']);
  perform pg_temp.swap_ex(v_lesson, '8bbe6e8e-500e-5f0b-ac23-2946819b40eb', 'f3fdcbfb-7502-51c5-8d98-726b5ab2d877', 'multiple_choice', 'Як хорватською «дивитися»?', 'gledati', '["veleposlanstvo", "gledati", "općina", "najbliži"]'::jsonb, 'gledati');
end $$;

do $$
declare v_lesson constant uuid := '1e0384e5-6097-56ed-ab56-cf530f02ab73';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 63: Старе місто') then return; end if;
  perform pg_temp.add_words(v_lesson, array['zatvoren']);
  perform pg_temp.swap_ex(v_lesson, 'a807fa14-3ba3-5e61-8ca6-27c750e71b37', '05bf0c9f-2908-5faf-ab25-4622ced10ad3', 'multiple_choice', 'Що означає «zatvoren»?', 'зачинений / закритий', '["палац", "міські мури", "історія", "зачинений / закритий"]'::jsonb, 'zatvoren');
end $$;

do $$
declare v_lesson constant uuid := 'e0b9d742-0418-597b-9482-b6e2d82469da';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 65: Таксі, авто чи велосипед?') then return; end if;
  perform pg_temp.add_words(v_lesson, array['preko']);
  perform pg_temp.swap_ex(v_lesson, '4d85a740-130c-51c5-9ccd-8f45ef6a74d9', '0a87a376-d760-5f85-ac71-ccc6cf9133f9', 'multiple_choice', 'Що означає «preko»?', 'через', '["велосипед", "через", "штраф / покарання", "паркуватися"]'::jsonb, 'preko');
end $$;

do $$
declare v_lesson constant uuid := 'edbae9ca-c4f4-575d-b876-d50b0a1fd9b5';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 66: У готелі') then return; end if;
  perform pg_temp.add_words(v_lesson, array['internet']);
  perform pg_temp.swap_ex(v_lesson, '10e832dc-b1f1-5825-b6a1-b3e99a3aa64e', '3086b7ad-2985-59b6-be93-c1ab7d35a534', 'type_answer', 'Напишіть хорватською: «інтернет»', 'internet', null, 'internet');
end $$;

do $$
declare v_lesson constant uuid := 'fbc71f82-e715-5bab-a990-b8542fb0fe01';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 68: У лікаря') then return; end if;
  perform pg_temp.add_words(v_lesson, array['hitan', 'kod|preposition']);
  perform pg_temp.swap_ex(v_lesson, '930dec19-305d-52c1-938e-b559eeecb44a', 'adeeb1f6-f333-595d-9e14-9a376387672d', 'multiple_choice', 'Що означає «hitan»?', 'терміновий, невідкладний', '["рідина", "направлення", "терміновий, невідкладний", "алергія"]'::jsonb, 'hitan');
  perform pg_temp.swap_ex(v_lesson, '1377ce18-3b58-5fe1-afb3-24278714a8f1', '6f953c83-2ae7-5bd3-83c1-001c6f394fdf', 'multiple_choice', 'Як хорватською «у (кого), біля»?', 'kod', '["dom zdravlja", "temperatura", "pregled", "kod"]'::jsonb, 'kod|preposition');
end $$;

do $$
declare v_lesson constant uuid := 'a4455f67-27c7-5ad7-a454-771a94ca4e02';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 69: В аптеці') then return; end if;
  perform pg_temp.add_words(v_lesson, array['neka']);
  perform pg_temp.swap_ex(v_lesson, 'f2422342-71ed-53ce-8848-a61e1e1bb96d', '05a6a572-ec49-527b-a3aa-f7b2b6040883', 'multiple_choice', 'Що означає «neka»?', 'хай, нехай', '["біль у горлі", "за рецептом", "парацетамол", "хай, нехай"]'::jsonb, 'neka');
end $$;

do $$
declare v_lesson constant uuid := 'd2689a70-cb73-515f-9d81-6bb0f0fc1cff';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 71: У поліції') then return; end if;
  perform pg_temp.add_words(v_lesson, array['događati se', 'moliti']);
  perform pg_temp.swap_ex(v_lesson, '8c083304-bacb-5889-8f53-d336fa16329b', 'ac835d58-9968-5cb4-91b4-44dc65af34a1', 'multiple_choice', 'Що означає «događati se»?', 'відбуватися', '["раптом", "відбуватися", "зникнути", "свідок"]'::jsonb, 'događati se');
  perform pg_temp.swap_ex(v_lesson, '9be00f71-8ea9-5a21-9f6a-1088c692b4f2', 'd692fb11-8ba3-5a30-a0f4-ba6aa682d845', 'multiple_choice', 'Як хорватською «просити»?', 'moliti', '["svjedok", "zapisnik", "moliti", "krađa"]'::jsonb, 'moliti');
end $$;

do $$
declare v_lesson constant uuid := '19df3241-90f3-5450-94ac-642d79fb2869';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 73: Документи в MUP') then return; end if;
  perform pg_temp.add_words(v_lesson, array['potreban']);
  perform pg_temp.swap_ex(v_lesson, 'ee763593-ac0e-53ce-a455-a2e8d29a2967', '461e5851-f9d2-5c80-a960-e08fdb8bbb55', 'type_answer', 'Напишіть хорватською: «потрібний»', 'potreban', null, 'potreban');
end $$;

do $$
declare v_lesson constant uuid := '959e879f-a28d-5bed-9c09-16cff91ef456';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 3: Як часто?') then return; end if;
  perform pg_temp.swap_word(v_lesson, 'svaki', 'nekoliko puta');
  perform pg_temp.swap_ex(v_lesson, '882c680f-769d-5bef-9886-f76ddf32e912', '3ec7e243-b098-51ee-a3ac-86c4bc7d3b72', 'multiple_choice', 'Що означає «nekoliko puta»?', 'кілька разів', '["регулярно", "постійно, весь час", "кілька разів", "ніколи"]'::jsonb, 'nekoliko puta');
end $$;

do $$
declare v_lesson constant uuid := '3ea9520d-2baa-56b2-aa85-402e3e3ecb9b';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 41: Мій район: що поруч?') then return; end if;
  perform pg_temp.swap_word(v_lesson, 'siguran', 'perivoj');
  perform pg_temp.swap_ex(v_lesson, '6301a1f5-2a7a-5d37-b6e0-e93adbbeec9c', 'd866f9c2-3520-5f0c-9a88-dba5b29aaec9', 'multiple_choice', 'Що означає «perivoj»?', 'міський парк (доглянутий)', '["кладовище", "пам''ятник", "міський парк (доглянутий)", "квітковий магазин"]'::jsonb, 'perivoj');
  perform pg_temp.swap_ex(v_lesson, 'ec150c2e-14b1-5733-9fab-badf23b9cc5b', 'f2920553-8cca-5b97-b9b7-04a2cbd07258', 'type_answer', 'Напишіть хорватською: «лава; лавка»', 'klupa', null, 'klupa');
end $$;

do $$
declare v_lesson constant uuid := '08e31e8b-f8f7-5a80-89ed-093bc68dae03';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 66: Запис до лікаря') then return; end if;
  perform pg_temp.swap_word(v_lesson, 'hitan', 'medicinska dokumentacija');
  perform pg_temp.swap_ex(v_lesson, '9a851698-a2e4-512f-9332-5af953a42a75', '3ff609a0-b197-51ed-a6e4-f5601f3c42a9', 'multiple_choice', 'Що означає «medicinska dokumentacija»?', 'медичні документи', '["амбулаторія", "біль", "додаткове медичне страхування", "медичні документи"]'::jsonb, 'medicinska dokumentacija');
end $$;

do $$
declare v_lesson constant uuid := '3f440ad8-f057-5898-b773-6aa8816fa8a3';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 84: Хтось, щось, десь') then return; end if;
  perform pg_temp.swap_word(v_lesson, 'netko', 'bilo kad');
  perform pg_temp.swap_word(v_lesson, 'ništa', 'bilo gdje');
  perform pg_temp.swap_ex(v_lesson, 'b0c1f0cd-df9d-5ac8-83b8-df9f140e2188', 'b8f9d233-279a-5c8f-b512-f4084512383c', 'multiple_choice', 'Як хорватською «будь-коли»?', 'bilo kad', '["nešto", "bilo kad", "nekamo", "ničiji"]'::jsonb, 'bilo kad');
  perform pg_temp.swap_ex(v_lesson, '6a0c7678-ea58-5614-9767-e8e9d4035363', 'e867d607-4b99-5d72-adb7-2e512e2179fc', 'multiple_choice', 'Що означає «bilo gdje»?', 'будь-де', '["будь-де", "що-небудь", "будь-хто", "кудись"]'::jsonb, 'bilo gdje');
end $$;

do $$
declare v_lesson constant uuid := 'dbb91fa1-4a97-5c04-99a8-8ac1d508b952';
begin
  if not pg_temp.open_lesson(v_lesson, 'Урок 111: Нове життя: мої плани') then return; end if;
  perform pg_temp.swap_word(v_lesson, 'život', 'položiti ispit');
  perform pg_temp.swap_ex(v_lesson, '8d69f2e6-653e-554d-a207-cdae0fd11228', '2c2f718f-6d82-5cde-9738-9c14ad82c342', 'multiple_choice', 'Як хорватською «скласти іспит»?', 'položiti ispit', '["napredovati", "položiti ispit", "odlučiti", "želja"]'::jsonb, 'položiti ispit');
end $$;

-- 4. База A0 і рівень слів (за першим уроком; стара версія — у content_versions)
update public.lexemes set base_level = 'A0' where id in (select pg_temp.lexeme(w) from unnest(array['treba mi', 'nema veze', 'još jednom', 'samo trenutak', 'imam pitanje', 'pola sata', 'tko je zadnji']::text[]) w) and base_level is distinct from 'A0';
do $$ begin perform ops.sync_lexeme_levels('base_words_a0 2026-12-31'); end $$;

-- 5. Самоперевірка
do $$
declare v_base int;
begin
  if exists (select 1 from (values ('a17f2f16-1be9-50f2-8e16-2bebfcced33b'::uuid, 25), ('e704760a-f743-5762-9c1a-027b10ca030a'::uuid, 25), ('2b6ed342-cc80-5bd9-baf0-b66109624d62'::uuid, 25), ('8abb83d8-ec02-5921-ac9b-814489816fcd'::uuid, 25), ('8f6439a9-c6ac-5271-99c8-1f0adc5d7599'::uuid, 25), ('04167753-db83-5163-a91c-9f71dac18ab5'::uuid, 24), ('a9944193-2dfb-5944-b94c-41c41fdb7ca1'::uuid, 25), ('adf335ee-0cba-5c9a-b86a-8baac868edbc'::uuid, 25), ('e30c65f2-1a30-5b51-85e7-6a460cd1799f'::uuid, 19), ('ffb92726-2fb1-5070-bf5c-5d2fb3b9393a'::uuid, 19), ('c0d7b467-acb2-581a-975b-497e63f45aa7'::uuid, 18), ('1f41cb75-1ce5-57ba-a56f-58561ee1d983'::uuid, 13), ('40f7c64a-ad42-5fe2-a230-7b1e98607112'::uuid, 20), ('ba35964d-f0d8-5d15-9566-ef44d37e6d12'::uuid, 19), ('22dd7878-4fa8-5e1c-909e-71c70ffd9918'::uuid, 19), ('427e5058-7381-58a0-8f21-bd170866dbae'::uuid, 16), ('238d9508-3c2e-5ee6-910f-0ae8863c2dc7'::uuid, 25), ('39b1e31f-b573-5000-9713-1660688c3cc9'::uuid, 23), ('036fc4fb-1bf2-5100-9fd0-6f6a612554a1'::uuid, 24), ('efcf49e0-c058-5986-9cf7-aee921887a81'::uuid, 25), ('7bbaf7ff-10bb-512a-91c5-798b59ec92a5'::uuid, 23), ('b01e2f67-3e7a-5ab6-99bb-fae374f431e0'::uuid, 23), ('288e7610-99c8-5696-989a-86f60ce38b0a'::uuid, 22), ('6836e57c-030c-59f8-9818-b44c08b126a6'::uuid, 24), ('0addd5be-230b-582f-baed-a5d18eb1d619'::uuid, 23), ('1e0384e5-6097-56ed-ab56-cf530f02ab73'::uuid, 25), ('e0b9d742-0418-597b-9482-b6e2d82469da'::uuid, 23), ('edbae9ca-c4f4-575d-b876-d50b0a1fd9b5'::uuid, 23), ('fbc71f82-e715-5bab-a990-b8542fb0fe01'::uuid, 24), ('a4455f67-27c7-5ad7-a454-771a94ca4e02'::uuid, 21), ('d2689a70-cb73-515f-9d81-6bb0f0fc1cff'::uuid, 22), ('19df3241-90f3-5450-94ac-642d79fb2869'::uuid, 21), ('959e879f-a28d-5bed-9c09-16cff91ef456'::uuid, 20), ('3ea9520d-2baa-56b2-aa85-402e3e3ecb9b'::uuid, 20), ('08e31e8b-f8f7-5a80-89ed-093bc68dae03'::uuid, 18), ('3f440ad8-f057-5898-b773-6aa8816fa8a3'::uuid, 20), ('dbb91fa1-4a97-5c04-99a8-8ac1d508b952'::uuid, 21)) t(id, n)
              where (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'lexeme') <> t.n
                 or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'exercise' and li.required) <> 15) then
    raise exception 'Кількість слів або вправ в уроках не та, що очікувалась';
  end if;
  if exists (select 1 from unnest(array['imam pitanje', 'još jednom', 'izvoli', 'nema veze', 'se', 'a', 'netko', 'nitko', 'i', 'li', 'jer', 'ništa', 'misliti', 'život', 'otići', 'kazati', 'o', 'jako', 'u', 'na', 'tu', 'izlaz', 'za', 's', 'nemati', 'ostali', 'samo trenutak', 'opet', 'siguran', 'od', 'do', 'mnogi', 'tko je zadnji', 'pa', 'po', 'dio', 'mnogo', 'oko|preposition', 'jeftin', 'treba mi', 'spavati', 'često', 'nikad', 'pola sata', 'svaki', 'kad', 'bez', 'zbog', 'pojesti', 'sviđati se', 'drugačiji', 'nego', 'moguć', 'gledati', 'zatvoren', 'preko', 'internet', 'hitan', 'kod|preposition', 'neka', 'događati se', 'moliti', 'potreban']) w
              where not exists (select 1 from public.lexemes x where x.id = pg_temp.lexeme(w) and x.cefr = 'A0' and x.base_level = 'A0')) then
    raise exception 'Не всі слова пакета — рівень A0 і база A0';
  end if;
  select count(*) into v_base from public.lexemes where base_level = 'A0' and status = 'PUBLISHED';
  if v_base <> 668 then raise exception 'У базі A0 % слів, а не 668', v_base; end if;
  raise notice 'Готово: 20270109_1_base_words_a0.sql — уроків 37, слів 63 + 6 замін (нових у словнику 18), вправ 59, база A0: %', v_base;
end $$;

commit;

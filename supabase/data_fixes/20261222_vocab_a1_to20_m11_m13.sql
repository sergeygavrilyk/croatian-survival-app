-- =====================================================================
-- Нові слова в 14 уроках A1.11–A1.13 і 85 (до 20 на урок) · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_vocab_a1_to20.py m11_m13 (не редагуйте вручну).
--   * 45 нових слів і 14 наявних, яких не було в уроках; слова — у кінець списку уроку.
--   * 36 вправ — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії уроків і слів — у content_versions. Прогрес користувачів не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261222_vocab_a1_to20_m11_m13.sql — …».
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
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = p_lesson and change_reason = 'vocab_a1_to20 m11–m13: стара версія') then
    return false;
  end if;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         'vocab_a1_to20 m11–m13: стара версія'
    from public.lessons l where l.id = p_lesson;
  select max(order_index) into v_pos from public.lesson_items where lesson_id = p_lesson;
  foreach w in array p_words loop
    v_pos := v_pos + 1;
    insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', pg_temp.lex(w), v_pos, 'vocabulary');
  end loop;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', p_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb,
          'vocab_a1_to20 m11–m13: нові слова й вправи на них. Бета, потрібна перевірка носієм.');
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
select 'na primjer', 'na primjer', 'наприклад', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Volim stare filmove, na primjer komedije."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'na primjer');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'svjetska baština', 'svjetska bastina', 'світова спадщина', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Dubrovnik je na popisu svjetske baštine."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'svjetska baština');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'srednji vijek', 'srednji vijek', 'середньовіччя', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Ova tvrđava je iz srednjeg vijeka."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'srednji vijek');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kralj', 'kralj', 'король', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Tko je bio prvi hrvatski kralj?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kralj');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'car', 'car', 'імператор', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Car Dioklecijan je živio u Splitu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'car');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'travarica', 'travarica', 'настоянка на травах', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Djed nam je ponudio domaću travaricu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'travarica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'orahnjača', 'orahnjaca', 'горіховий рулет', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Za Božić baka uvijek peče orahnjaču."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'orahnjača');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'makovnjača', 'makovnjaca', 'маковий рулет', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Više volim makovnjaču nego čokoladnu tortu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'makovnjača');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pučka fešta', 'pucka festa', 'народне гуляння', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Na trgu je večeras pučka fešta."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array['italianism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pučka fešta');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'procesija', 'procesija', 'хресна хода', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Procesija ide od crkve do mora."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'procesija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zaštitnik grada', 'zastitnik grada', 'святий покровитель міста', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Sveti Vlaho je zaštitnik grada Dubrovnika."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zaštitnik grada');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'praznovjerje', 'praznovjerje', 'забобон', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Crna mačka? To je samo praznovjerje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'praznovjerje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'folklor', 'folklor', 'фольклор', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Moja kći pleše folklor."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'folklor');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'Djed Božićnjak', 'djed bozicnjak', 'різдвяний дід, Санта-Клаус', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Što ti je donio Djed Božićnjak?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'djed božićnjak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'medenjak', 'medenjak', 'медове печиво, медяник', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Za Božić pečemo medenjake."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'medenjak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'mimohod', 'mimohod', 'парад, урочистий марш', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Na trgu je danas vojni mimohod."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mimohod');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'Silvestrovo', 'silvestrovo', 'новорічний вечір (31 грудня)', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Gdje ste bili za Silvestrovo?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'silvestrovo');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'neovisnost', 'neovisnost', 'незалежність', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Ukrajina slavi neovisnost u kolovozu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'neovisnost');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'priredba', 'priredba', 'дитячий виступ, ранок (у садку, школі)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["U petak je priredba u vrtiću."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'priredba');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'brojalica', 'brojalica', 'лічилка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Djeca su naučila novu brojalicu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'brojalica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'plastelin', 'plastelin', 'пластилін', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Radimo životinje od plastelina."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'plastelin');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'bojanka', 'bojanka', 'розмальовка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kupila sam ti novu bojanku."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bojanka');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pješčanik', 'pjescanik', 'пісочниця', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Djeca se igraju u pješčaniku."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pješčanik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'crtež', 'crtez', 'малюнок', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Tvoj crtež je jako lijep."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'crtež');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'razglednica', 'razglednica', 'листівка (з видом міста, моря)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Poslala sam mami razglednicu iz Zadra."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'razglednica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'žig', 'zig', 'поштовий штемпель', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Na omotnici je žig pošte."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'žig');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'poštarina', 'postarina', 'плата за пересилання', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kolika je poštarina za Ukrajinu?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poštarina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'čitljivo', 'citljivo', 'розбірливо', 'adverb', 'A1', 'core', '{}'::jsonb, '["Napišite adresu čitljivo."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'čitljivo');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'poslovnica', 'poslovnica', 'відділення (банку)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Gdje je najbliža poslovnica banke?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poslovnica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prebaciti', 'prebaciti', 'переказати (гроші)', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "prebacivati"}'::jsonb, '["Želim prebaciti novac na drugi račun."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prebaciti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'limit', 'limit', 'ліміт', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Koliki je dnevni limit na kartici?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'limit');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'putna isprava', 'putna isprava', 'проїзний документ', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Trebam novu putnu ispravu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'putna isprava');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'svrha boravka', 'svrha boravka', 'мета перебування', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Koja je svrha vašeg boravka?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'svrha boravka');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'spajanje obitelji', 'spajanje obitelji', 'возз’єднання сім’ї', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Muž je podnio zahtjev za spajanje obitelji."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'spajanje obitelji');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'osobnost', 'osobnost', 'особистість', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Daša ima jaku osobnost."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'osobnost');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vedar', 'vedar', 'життєрадісний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Marko je uvijek vedar i nasmijan."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vedar');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pričljiv', 'pricljiv', 'балакучий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Moja susjeda je jako pričljiva."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pričljiv');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'šutljiv', 'sutljiv', 'мовчазний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Brat mi je šutljiv, a ja volim razgovarati."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'šutljiv');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'organiziran', 'organiziran', 'організований', 'adjective', 'A1', 'core', '{}'::jsonb, '["Na poslu sam vrlo organizirana."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'organiziran');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'optimist', 'optimist', 'оптиміст', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Ja sam optimist, sve će biti dobro."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'optimist');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zavičaj', 'zavicaj', 'рідний край', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Često mislim na svoj zavičaj."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zavičaj');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prvi put', 'prvi put', 'уперше', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Prvi put sam vidjela more u Zadru."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prvi put');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'jezična barijera', 'jezicna barijera', 'мовний бар’єр', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Na početku je jezična barijera bila velika."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'jezična barijera');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'uklopiti se', 'uklopiti se', 'влитися (в колектив, спільноту)', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "uklapati se"}'::jsonb, '["Brzo sam se uspjela uklopiti u novu ekipu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'uklopiti se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'truditi se', 'truditi se', 'старатися', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Moram se više truditi ako želim uspjeti."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m11_m13', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'truditi se');

-- 2. Наявні слова, які тепер учать в A1: рівень A1; у частини приклад був не реченням. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset('[{"lemma": "arhitektura", "example": null}, {"lemma": "misa", "example": null}, {"lemma": "lekcija", "example": null}, {"lemma": "rečenica", "example": null}, {"lemma": "prijevod", "example": null}, {"lemma": "napamet", "example": null}, {"lemma": "poštar", "example": null}, {"lemma": "bankovni račun", "example": "Trebam otvoriti bankovni račun."}, {"lemma": "državljanin", "example": null}, {"lemma": "kreativan", "example": null}, {"lemma": "roditi se", "example": null}, {"lemma": "prijateljstvo", "example": null}, {"lemma": "kultura", "example": null}, {"lemma": "želja", "example": null}]'::jsonb) as t(lemma text, example text) loop
    v_id := pg_temp.lex(r.lemma);
    if exists (select 1 from public.lexemes where id = v_id and cefr = 'A1' and (r.example is null or examples = jsonb_build_array(r.example))) then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), 'vocab_a1_to20 m11–m13: рівень A1 / приклад — стара версія' from public.lexemes l where l.id = v_id;
    update public.lexemes set cefr = 'A1', examples = case when r.example is null then examples else jsonb_build_array(r.example) end,
           version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;

-- 3. Уроки
do $$
declare v_lesson constant uuid := 'ec1b7982-c092-5504-a233-4162f92f512a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 85: Що ти думаєш? Mislim da…', array['na primjer']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '32bbb201-44b7-5be0-926e-fb85f4758d5b', '71963eff-3606-59e9-a7af-e967e46ec4be', 'type_answer', 'Напишіть хорватською: «наприклад»', 'na primjer', null, 'na primjer');
end $$;

do $$
declare v_lesson constant uuid := 'd9ef1de4-f4db-590e-bafd-474f84c8e03f';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 94: Дубровник і Спліт: історія й архітектура', array['svjetska baština', 'srednji vijek', 'kralj', 'car', 'arhitektura']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '5a16a0a4-71c3-5a33-ac04-13c62a98676e', '33e7d820-e92a-5647-8c8c-694e94457ddf', 'multiple_choice', 'Що означає «svjetska baština»?', 'світова спадщина', '["архітектура", "ренесансний", "світова спадщина", "вуличка"]'::jsonb, 'svjetska baština');
  perform pg_temp.swap_ex(v_lesson, '4ba2a254-ee91-5b4d-9c77-3b5a6dfa3106', '946a7981-64c6-5f10-8937-b65114ab9d07', 'multiple_choice', 'Як хорватською «середньовіччя»?', 'srednji vijek', '["toranj", "car", "turistički vodič", "srednji vijek"]'::jsonb, 'srednji vijek');
  perform pg_temp.swap_ex(v_lesson, '0ee510ce-a831-5072-b317-705aae0b2bdd', '1accbdb3-b6dd-501b-b5ef-9cfc38dc2db2', 'type_answer', 'Напишіть хорватською: «король»', 'kralj', null, 'kralj');
end $$;

do $$
declare v_lesson constant uuid := 'f1b2093d-9699-59af-92b9-ed7bdf7fad49';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 95: Хорватська кухня', array['travarica', 'orahnjača', 'makovnjača']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '0c638d30-5490-5334-8430-62d58bce73ee', 'e6edf0b6-252d-5563-98b0-8edb7a84b891', 'multiple_choice', 'Що означає «orahnjača»?', 'горіховий рулет', '["чорне різото (з чорнилом каракатиці)", "горіховий рулет", "паґський сир (овечий, з острова Паґ)", "паштицада (далматинська тушкована яловичина)"]'::jsonb, 'orahnjača');
  perform pg_temp.swap_ex(v_lesson, '6fe90a71-80f6-523c-8b95-8178841421f1', '2693abfa-5ca3-5ab8-a6a9-f2bd93d9e727', 'type_answer', 'Напишіть хорватською: «настоянка на травах»', 'travarica', null, 'travarica');
end $$;

do $$
declare v_lesson constant uuid := '2fabcd03-324d-5355-b96e-022723fbeda7';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 96: Хорватські звичаї', array['pučka fešta', 'procesija', 'zaštitnik grada', 'praznovjerje', 'folklor']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'a68599e9-b1c0-533e-b573-23d38c748548', '006c9129-787e-50e1-9a8a-f4b88a223dd1', 'multiple_choice', 'Що означає «praznovjerje»?', 'забобон', '["забобон", "виголосити тост, цокнутися", "роззутися", "фольклор"]'::jsonb, 'praznovjerje');
  perform pg_temp.swap_ex(v_lesson, '7698c4ce-31a7-5c5a-89fd-53fb9ed825b4', '54e7eb9e-4ed5-5857-81d2-d646c3ce005a', 'multiple_choice', 'Як хорватською «святий покровитель міста»?', 'zaštitnik grada', '["domaćica", "zaštitnik grada", "živjeli", "rukovati se"]'::jsonb, 'zaštitnik grada');
  perform pg_temp.swap_ex(v_lesson, '4d9ca1e3-8d2d-5e55-9498-b664a60d1b8a', '37cfd68e-518e-5b5d-a167-6f047986c4e0', 'type_answer', 'Напишіть хорватською: «хресна хода»', 'procesija', null, 'procesija');
end $$;

do $$
declare v_lesson constant uuid := 'f67bd38c-a41c-51df-b9c0-081737600fce';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 97: Святкуємо: Різдво, Великдень', array['Djed Božićnjak', 'medenjak', 'misa']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '0f05f719-acb3-5fce-a7f0-b25184cbed0f', 'faf228b1-c9e5-5f39-80f2-8da4d7cab578', 'multiple_choice', 'Що означає «medenjak»?', 'медове печиво, медяник', '["ялинкова кулька", "традиція", "медове печиво, медяник", "гірлянда, вогники"]'::jsonb, 'medenjak');
  perform pg_temp.swap_ex(v_lesson, 'b61c1b7c-8fbd-5141-9256-1890e8dfe621', '01639e8a-3730-5a08-9891-93d8765be722', 'type_answer', 'Напишіть хорватською: «меса (церковна служба)»', 'misa', null, 'misa');
end $$;

do $$
declare v_lesson constant uuid := '33c041a0-e71a-55c1-94c8-64941876c6d2';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 98: Державні свята й неробочі дні', array['mimohod', 'Silvestrovo', 'neovisnost']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '09deecb9-0b83-56f0-b063-9a5b6cff196d', 'f79b8086-3a18-51bf-b482-08eb91205b91', 'multiple_choice', 'Що означає «mimohod»?', 'парад, урочистий марш', '["День пам’яті жертв Вітчизняної війни, Вуковара й Шкабрні (18 листопада)", "парад, урочистий марш", "гімн", "новорічний вечір (31 грудня)"]'::jsonb, 'mimohod');
  perform pg_temp.swap_ex(v_lesson, '70f33a1c-4c80-5c05-9918-5de63744040b', '6d317c8e-f4e9-5703-8440-03780e7db28b', 'multiple_choice', 'Як хорватською «незалежність»?', 'neovisnost', '["neradni dan", "mimohod", "neovisnost", "doček Nove godine"]'::jsonb, 'neovisnost');
end $$;

do $$
declare v_lesson constant uuid := '42c31cfb-8680-5450-8453-245f3abd475a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 102: Дитячий садок', array['priredba', 'brojalica', 'plastelin', 'bojanka', 'pješčanik', 'crtež']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'd612bbba-c136-566e-8473-a6803e921f61', 'b245303a-273f-5daa-a6ec-e70d84c4c7a2', 'multiple_choice', 'Що означає «priredba»?', 'дитячий виступ, ранок (у садку, школі)', '["лічилка", "дитячий виступ, ранок (у садку, школі)", "медична довідка", "зарахування"]'::jsonb, 'priredba');
  perform pg_temp.swap_ex(v_lesson, '70eb7570-a3a9-5de5-9e0c-43f2b364acb8', '8c76fe60-23b7-5599-9af2-3d1c8bae3896', 'multiple_choice', 'Як хорватською «пісочниця»?', 'pješčanik', '["upisnina", "bojanka", "pješčanik", "plastelin"]'::jsonb, 'pješčanik');
  perform pg_temp.swap_ex(v_lesson, '0d2622d6-0cec-5bdd-8bdb-de9afd3ffde1', 'a79266c7-15ff-550f-b4db-cdaea5251a25', 'type_answer', 'Напишіть хорватською: «пластилін»', 'plastelin', null, 'plastelin');
end $$;

do $$
declare v_lesson constant uuid := '11b565a4-1e2a-50d2-8d9d-c05e84371402';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 105: Навчання й мовні курси', array['lekcija', 'rečenica', 'prijevod', 'napamet']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '07b2de09-86be-5f38-ae8a-25ed0252e849', 'c538194c-5e12-57fd-ac00-810d238039c4', 'multiple_choice', 'Що означає «napamet»?', 'напам''ять', '["речення", "тест на рівень", "заняття; навчання (уроки)", "напам''ять"]'::jsonb, 'napamet');
  perform pg_temp.swap_ex(v_lesson, '921e02a0-f80b-5e4d-b5fe-1b3565f1eef5', 'd16c4d40-d5fc-57b3-baaa-819debb05465', 'multiple_choice', 'Як хорватською «речення»?', 'rečenica', '["učionica", "rečenica", "razina", "upisati se"]'::jsonb, 'rečenica');
  perform pg_temp.swap_ex(v_lesson, 'be088a42-fe06-541b-995a-cf36b3fa2268', '529812cf-9839-5b0c-a005-5b7a91cb3583', 'type_answer', 'Напишіть хорватською: «переклад»', 'prijevod', null, 'prijevod');
end $$;

do $$
declare v_lesson constant uuid := '1c468857-b9aa-5143-aa84-6ea02aa2443c';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 106: Пошта і банкомат', array['razglednica', 'žig', 'poštarina', 'čitljivo', 'poštar']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '6925beae-e183-5b7f-a897-5d1ea3bed253', '21f7798c-4068-59bb-840b-b57b436c992c', 'multiple_choice', 'Що означає «poštarina»?', 'плата за пересилання', '["плата за пересилання", "експрес-пошта", "конверт", "залишок на рахунку"]'::jsonb, 'poštarina');
  perform pg_temp.swap_ex(v_lesson, '141c1fe5-cbf8-5183-87c7-49860ffb6971', 'c95492f3-fe6e-5ef8-8e1b-6487b69d26cf', 'multiple_choice', 'Як хорватською «листівка (з видом міста, моря)»?', 'razglednica', '["razglednica", "obavijest", "provizija", "poštarina"]'::jsonb, 'razglednica');
  perform pg_temp.swap_ex(v_lesson, 'f13ec423-4a1b-518e-b997-4311cb8be371', '0dc48b7d-f198-5e95-a7bd-c42b87c2823b', 'type_answer', 'Напишіть хорватською: «поштар»', 'poštar', null, 'poštar');
end $$;

do $$
declare v_lesson constant uuid := 'fee5b77b-dc3b-5fd5-818a-c5496e95c23b';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 107: У банку', array['poslovnica', 'prebaciti', 'limit', 'bankovni račun']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '74be381f-ce6c-5ccd-96ea-561135a4aed4', '0160cbaa-a445-59bb-8e7b-38ca591165da', 'multiple_choice', 'Що означає «poslovnica»?', 'відділення (банку)', '["плата; комісія; компенсація", "кредитна картка", "ощадний вклад", "відділення (банку)"]'::jsonb, 'poslovnica');
  perform pg_temp.swap_ex(v_lesson, '88802863-c155-5a95-ba38-cea1babcd9a7', 'cfe2cc7d-c829-5294-84aa-f7dc2d4c10bf', 'multiple_choice', 'Як хорватською «переказати (гроші)»?', 'prebaciti', '["debitna kartica", "osobna iskaznica", "prebaciti", "štedni račun"]'::jsonb, 'prebaciti');
end $$;

do $$
declare v_lesson constant uuid := 'fe2839bc-fd72-5e8b-bc0e-937d48a90aa8';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 108: Продовження перебування', array['putna isprava', 'svrha boravka', 'spajanje obitelji', 'državljanin']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '5386ed99-6f67-5f69-9d3c-fb0cf90d60ee', 'e3406edb-1ff4-5830-b322-195a2e8e7145', 'multiple_choice', 'Що означає «putna isprava»?', 'проїзний документ', '["засвідчений переклад", "проїзний документ", "громадянин", "офіційне рішення"]'::jsonb, 'putna isprava');
  perform pg_temp.swap_ex(v_lesson, '5117908a-2b2b-5454-98e1-3e20e820e838', '2a9f3f84-811a-517f-8df0-a3c3fccd4ba5', 'multiple_choice', 'Як хорватською «мета перебування»?', 'svrha boravka', '["upravna pristojba", "javni bilježnik", "sudski tumač", "svrha boravka"]'::jsonb, 'svrha boravka');
  perform pg_temp.swap_ex(v_lesson, '04b8de4a-374b-5050-9c88-8374b7feb1e2', '9a8a0245-c480-5462-add7-dca33ffea444', 'type_answer', 'Напишіть хорватською: «громадянин»', 'državljanin', null, 'državljanin');
end $$;

do $$
declare v_lesson constant uuid := 'fc1baff0-0e48-5676-bd3c-47d88d31e582';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 109: Розкажіть про себе', array['osobnost', 'vedar', 'pričljiv', 'šutljiv', 'organiziran', 'optimist', 'kreativan', 'roditi se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'f8ac40fc-5b44-5050-89a3-6adb311e8e5d', '76d43d54-73d2-5339-b4b9-8b59c483d71a', 'multiple_choice', 'Що означає «vedar»?', 'життєрадісний', '["відчинений; відкритий (про людину)", "народитися", "особистість", "життєрадісний"]'::jsonb, 'vedar');
  perform pg_temp.swap_ex(v_lesson, '8ba9db5c-8f0e-5189-8b5b-17a915c37e4a', 'bbf95c6a-c271-5215-b417-508ac43beb47', 'multiple_choice', 'Що означає «šutljiv»?', 'мовчазний', '["упевнений у собі", "мовчазний", "народитися", "особистість"]'::jsonb, 'šutljiv');
  perform pg_temp.swap_ex(v_lesson, '7f4a2718-02b3-5e29-8589-d5987116d830', '40095557-7987-5804-9d43-aa65c783588f', 'multiple_choice', 'Як хорватською «народитися»?', 'roditi se', '["roditi se", "podrijetlo", "osobina", "samouvjeren"]'::jsonb, 'roditi se');
  perform pg_temp.swap_ex(v_lesson, '00b605f7-0e4b-53f6-8f9c-d02374932176', '46ed9d48-e735-541e-9fd4-feec0f46d1d7', 'type_answer', 'Напишіть хорватською: «креативний»', 'kreativan', null, 'kreativan');
end $$;

do $$
declare v_lesson constant uuid := '4b2bf351-c5fc-57ca-9fd9-24fb8a4bfc0d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 110: Як усе почалося: мій перший рік', array['zavičaj', 'prvi put', 'jezična barijera', 'uklopiti se', 'prijateljstvo', 'kultura']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'e91e0bac-d4a9-5740-bf13-c41b17eb9c45', '041e71cf-f481-522c-9d64-6490d8eb7d3a', 'multiple_choice', 'Що означає «uklopiti se»?', 'влитися (в колектив, спільноту)', '["культура", "менталітет", "мовний бар’єр", "влитися (в колектив, спільноту)"]'::jsonb, 'uklopiti se');
  perform pg_temp.swap_ex(v_lesson, 'cc32682b-a96a-56dd-8f3d-fe07a64fce2d', '91e2c18b-7eb9-5640-8376-f728c7ef1577', 'multiple_choice', 'Як хорватською «мовний бар’єр»?', 'jezična barijera', '["zajednica", "prvi put", "početak", "jezična barijera"]'::jsonb, 'jezična barijera');
  perform pg_temp.swap_ex(v_lesson, 'a9dfceaa-46d6-5831-bb5d-279aa2ad553b', '18e5f0f9-ea1f-5d94-9f13-5fd2ce7bd8b9', 'type_answer', 'Напишіть хорватською: «дружба»', 'prijateljstvo', null, 'prijateljstvo');
end $$;

do $$
declare v_lesson constant uuid := 'dbb91fa1-4a97-5c04-99a8-8ac1d508b952';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 111: Нове життя: мої плани', array['truditi se', 'želja']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '7137c5b3-0d0b-585e-8e15-e785552b7581', 'e5a21a56-d372-5cc0-a42e-d5c1ef80b751', 'multiple_choice', 'Що означає «truditi se»?', 'старатися', '["вдатися, досягти успіху; встигнути", "старатися", "ціль", "батьківщина"]'::jsonb, 'truditi se');
  perform pg_temp.swap_ex(v_lesson, '28c37d8e-71dc-59be-8a77-6669694d665e', '718175e1-3143-5ed9-a2c7-290effbd7828', 'type_answer', 'Напишіть хорватською: «бажання»', 'želja', null, 'želja');
end $$;

-- 4. Самоперевірка
do $$
begin
  if exists (select 1 from (values ('ec1b7982-c092-5504-a233-4162f92f512a'::uuid, 21), ('d9ef1de4-f4db-590e-bafd-474f84c8e03f'::uuid, 20), ('f1b2093d-9699-59af-92b9-ed7bdf7fad49'::uuid, 20), ('2fabcd03-324d-5355-b96e-022723fbeda7'::uuid, 20), ('f67bd38c-a41c-51df-b9c0-081737600fce'::uuid, 20), ('33c041a0-e71a-55c1-94c8-64941876c6d2'::uuid, 20), ('42c31cfb-8680-5450-8453-245f3abd475a'::uuid, 20), ('11b565a4-1e2a-50d2-8d9d-c05e84371402'::uuid, 20), ('1c468857-b9aa-5143-aa84-6ea02aa2443c'::uuid, 19), ('fee5b77b-dc3b-5fd5-818a-c5496e95c23b'::uuid, 20), ('fe2839bc-fd72-5e8b-bc0e-937d48a90aa8'::uuid, 19), ('fc1baff0-0e48-5676-bd3c-47d88d31e582'::uuid, 20), ('4b2bf351-c5fc-57ca-9fd9-24fb8a4bfc0d'::uuid, 20), ('dbb91fa1-4a97-5c04-99a8-8ac1d508b952'::uuid, 20)) t(id, n)
              where (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'lexeme') <> t.n
                 or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'exercise' and li.required) <> 15) then
    raise exception 'Кількість слів або вправ в уроках не та, що очікувалась';
  end if;
  if (select count(*) from public.lexemes where source = 'claude_vocab_a1_to20_m11_m13' and status = 'PUBLISHED' and cefr = 'A1') < 45 then
    raise exception 'Не всі нові слова додано';
  end if;
  raise notice 'Готово: 20261222_vocab_a1_to20_m11_m13.sql — уроків 14, слів 59 (нових 45), вправ 36';
end $$;

commit;

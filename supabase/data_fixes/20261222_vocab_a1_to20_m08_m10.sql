-- =====================================================================
-- Нові слова в 28 уроках A1.8–A1.10 (до 20 на урок) · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_vocab_a1_to20.py m08_m10 (не редагуйте вручну).
--   * 139 нових слів і 36 наявних, яких не було в уроках; слова — у кінець списку уроку.
--   * 91 вправ — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії уроків і слів — у content_versions. Прогрес користувачів не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261222_vocab_a1_to20_m08_m10.sql — …».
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
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = p_lesson and change_reason = 'vocab_a1_to20 m08–m10: стара версія') then
    return false;
  end if;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         'vocab_a1_to20 m08–m10: стара версія'
    from public.lessons l where l.id = p_lesson;
  select max(order_index) into v_pos from public.lesson_items where lesson_id = p_lesson;
  foreach w in array p_words loop
    v_pos := v_pos + 1;
    insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', pg_temp.lex(w), v_pos, 'vocabulary');
  end loop;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', p_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb,
          'vocab_a1_to20 m08–m10: нові слова й вправи на них. Бета, потрібна перевірка носієм.');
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
select 'okulist', 'okulist', 'окуліст, очний лікар', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Moram otići okulistu, slabo vidim."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'okulist');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'tegoba', 'tegoba', 'скарга (на здоров’я)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kakve tegobe imate?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'tegoba');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kućni posjet', 'kucni posjet', 'візит лікаря додому', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Liječnica danas dolazi u kućni posjet."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kućni posjet');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zakazati', 'zakazati', 'призначити (час, зустріч)', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "zakazivati"}'::jsonb, '["Želim zakazati pregled za petak."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zakazati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'organ', 'organ', 'орган (тіла)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Srce je vrlo važan organ."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'organ');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'rebro', 'rebro', 'ребро', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Boli me rebro s lijeve strane."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'rebro');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'mjehur', 'mjehur', 'сечовий міхур', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Imam upalu mjehura."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mjehur');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'krvna žila', 'krvna zila', 'кровоносна судина', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Pušenje šteti krvnim žilama."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'krvna žila');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'lubanja', 'lubanja', 'череп', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Lubanja štiti mozak."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lubanja');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kostur', 'kostur', 'скелет', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["U učionici stoji plastični kostur."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kostur');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'svrbjeti', 'svrbjeti', 'свербіти', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Jako me svrbi koža."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'svrbjeti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'oteklina', 'oteklina', 'набряк, припухлість', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Oteklina na nozi je sve veća."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'oteklina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'drhtati', 'drhtati', 'тремтіти', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Bilo mi je hladno i počela sam drhtati."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'drhtati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ukočen', 'ukocen', 'затерплий, скутий (про шию, спину)', 'adjective', 'A1', 'core', '{}'::jsonb, '["Jutros mi je vrat potpuno ukočen."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ukočen');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'grč', 'grc', 'судома; спазм', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Noću imam grčeve u nogama."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'grč');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'žgaravica', 'zgaravica', 'печія', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Poslije kave često imam žgaravicu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'žgaravica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'bolan', 'bolan', 'болючий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Ubod ose je vrlo bolan."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bolan');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'znoj', 'znoj', 'піт', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Obriši znoj s čela."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'znoj');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pogoršati se', 'pogorsati se', 'погіршитися', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "pogoršavati se"}'::jsonb, '["Kašalj se preko noći pogoršao."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pogoršati se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'astma', 'astma', 'астма', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Daša ima astmu od djetinjstva."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'astma');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'bronhitis', 'bronhitis', 'бронхіт', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Liječnik kaže da imam bronhitis."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bronhitis');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'migrena', 'migrena', 'мігрень', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kad imam migrenu, ležim u mraku."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'migrena');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'bakterija', 'bakterija', 'бактерія', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Antibiotik djeluje na bakterije, a ne na viruse."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bakterija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'komplikacija', 'komplikacija', 'ускладнення', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Nakon gripe je imao komplikacije."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'komplikacija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'blag', 'blag', 'легкий (про хворобу)', 'adjective', 'A1', 'core', '{}'::jsonb, '["To je samo blaga prehlada."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'blag');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ublažiti', 'ublaziti', 'полегшити (біль)', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "ublažavati"}'::jsonb, '["Ovaj lijek će ublažiti bol."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ublažiti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'šumeća tableta', 'sumeca tableta', 'шипуча таблетка', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Otopite šumeću tabletu u čaši vode."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'šumeća tableta');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'namazati', 'namazati', 'намазати', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "mazati"}'::jsonb, '["Kožu treba namazati dvaput dnevno."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'namazati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'grgljati', 'grgljati', 'полоскати горло', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Grgljajte toplu vodu sa soli."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'grgljati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vata', 'vata', 'вата', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Trebam vatu i alkohol."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vata');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prašak', 'prasak', 'порошок', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Ovaj prašak otopite u vodi."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prašak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'umnjak', 'umnjak', 'зуб мудрості', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Umnjak mi jako smeta."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'umnjak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'mliječni zub', 'mlijecni zub', 'молочний зуб', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Sinu je ispao prvi mliječni zub."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mliječni zub');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zubni kamenac', 'zubni kamenac', 'зубний камінь', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Zubarica mi je skinula zubni kamenac."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zubni kamenac');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'aparatić za zube', 'aparatic za zube', 'брекети', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Kći nosi aparatić za zube."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'aparatić za zube');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ortodont', 'ortodont', 'ортодонт', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Idemo sa sinom ortodontu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ortodont');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kutnjak', 'kutnjak', 'кутній зуб', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Boli me kutnjak gore desno."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kutnjak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'čeljust', 'celjust', 'щелепа', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Boli me čeljust kad jedem."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'čeljust');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'isprati', 'isprati', 'прополоскати', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "ispirati"}'::jsonb, '["Sada možete isprati usta."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'isprati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'žvakati', 'zvakati', 'жувати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ne mogu žvakati na lijevoj strani."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'žvakati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'sistematski pregled', 'sistematski pregled', 'профілактичний медогляд', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Jednom godišnje idem na sistematski pregled."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sistematski pregled');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'krvna grupa', 'krvna grupa', 'група крові', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Koja je vaša krvna grupa?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'krvna grupa');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'igla', 'igla', 'голка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Bojim se igle."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'igla');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'negativan', 'negativan', 'негативний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Test na gripu je negativan."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'negativan');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pozitivan', 'pozitivan', 'позитивний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Nažalost, nalaz je pozitivan."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pozitivan');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prva pomoć', 'prva pomoc', 'перша допомога', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Znaš li pružiti prvu pomoć?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prva pomoć');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prijelom', 'prijelom', 'перелом', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Na rendgenu se vidi prijelom ruke."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prijelom');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'poskliznuti se', 'poskliznuti se', 'посковзнутися', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Pazi da se ne poskliznuš, pod je mokar."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poskliznuti se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'dojiti', 'dojiti', 'годувати груддю', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Još uvijek dojim sina."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dojiti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'crvenilo', 'crvenilo', 'почервоніння', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Crvenilo nakon cijepljenja brzo prolazi."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'crvenilo');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ospice', 'ospice', 'кір', 'noun', 'A1', 'core', '{"gender": "f_pl"}'::jsonb, '["Cjepivo štiti dijete od ospica."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ospice');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'adaptirano mlijeko', 'adaptirano mlijeko', 'дитяча молочна суміш', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Beba pije adaptirano mlijeko."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'adaptirano mlijeko');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'narasti', 'narasti', 'вирости (стати вищим)', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "rasti"}'::jsonb, '["Narastao je pet centimetara!"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'narasti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'puzati', 'puzati', 'повзати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Naša beba je počela puzati."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'puzati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prohodati', 'prohodati', 'почати ходити (про дитину)', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Kad je vaša kći prohodala?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prohodati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'novorođenče', 'novorodence', 'новонароджена дитина', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Novorođenče puno spava."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'novorođenče');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'joga', 'joga', 'йога', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Utorkom idem na jogu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'joga');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kondicija', 'kondicija', 'фізична форма', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Trčim jer želim bolju kondiciju."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kondicija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kalorija', 'kalorija', 'калорія', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Koliko kalorija ima ova čokolada?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kalorija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prestati', 'prestati', 'припинити, перестати', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "prestajati"}'::jsonb, '["Marko je prestao pušiti."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prestati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'alarm', 'alarm', 'сигналізація', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Čuješ li alarm? Moramo van."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'alarm');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'broj za hitne slučajeve', 'broj za hitne slucajeve', 'номер екстреної служби', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Broj za hitne slučajeve je 112."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'broj za hitne slučajeve');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vršnjak', 'vrsnjak', 'ровесник', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Marko je moj vršnjak, govorimo na ti."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vršnjak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'odzdraviti', 'odzdraviti', 'відповісти на вітання', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Pozdravila sam ga, ali nije odzdravio."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'odzdraviti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'formalno', 'formalno', 'офіційно', 'adverb', 'A1', 'core', '{}'::jsonb, '["Na razgovoru za posao govorimo formalno."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'formalno');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'neformalno', 'neformalno', 'неофіційно', 'adverb', 'A1', 'core', '{}'::jsonb, '["S kolegama razgovaramo neformalno."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'neformalno');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'predstaviti', 'predstaviti', 'представити (когось)', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "predstavljati"}'::jsonb, '["Želim ti predstaviti svog muža."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'predstaviti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prolaznik', 'prolaznik', 'перехожий', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Pitaj nekog prolaznika gdje je kolodvor."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prolaznik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'oduševljen', 'odusevljen', 'у захваті', 'adjective', 'A1', 'core', '{}'::jsonb, '["Daša je oduševljena poklonom."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'oduševljen');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'nesretan', 'nesretan', 'нещасливий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Marko je bio nesretan na starom poslu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nesretan');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'dosada', 'dosada', 'нудьга', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Umirem od dosade!"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dosada');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'tulum', 'tulum', 'гучна вечірка, тусовка', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["U subotu je tulum kod Marka."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'informal', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'tulum');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pričest', 'pricest', 'причастя', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Moja nećakinja u svibnju ima prvu pričest."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pričest');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'krizma', 'krizma', 'конфірмація (миропомазання)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Pozvani smo na krizmu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'krizma');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'svečanost', 'svecanost', 'урочистість', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Svečanost počinje u šest."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'svečanost');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'slavljenik', 'slavljenik', 'іменинник', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Gdje je naš slavljenik?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'slavljenik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'svjećica', 'svjecica', 'свічечка (на торт)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Na torti je trideset svjećica."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'svjećica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'uzvanik', 'uzvanik', 'запрошений гість', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Na svadbi je bilo sto uzvanika."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'uzvanik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pristati', 'pristati', 'дати згоду', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "pristajati"}'::jsonb, '["Hoće li Daša pristati na taj plan?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pristati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'uspon', 'uspon', 'підйом (на гору)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Uspon traje dva sata."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'uspon');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'planinarske cipele', 'planinarske cipele', 'гірські черевики', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Za ovu stazu trebaš planinarske cipele."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'planinarske cipele');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'putokaz', 'putokaz', 'дорожній вказівник', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Na raskrižju prati putokaz za vidikovac."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'putokaz');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'žičara', 'zicara', 'канатна дорога', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Do vrha vozi žičara."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'žičara');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'popeti se', 'popeti se', 'піднятися, вилізти (вгору)', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "penjati se"}'::jsonb, '["Želimo se popeti na vrh."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'popeti se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'strm', 'strm', 'крутий (про схил)', 'adjective', 'A1', 'core', '{}'::jsonb, '["Pazi, staza je strma!"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'strm');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'umoriti se', 'umoriti se', 'втомитися', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "umarati se"}'::jsonb, '["Umorila sam se, možemo li malo sjesti?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'umoriti se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'gitara', 'gitara', 'гітара', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Marko svira gitaru."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'gitara');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'klavir', 'klavir', 'фортепіано', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Kći uči svirati klavir."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'klavir');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'violina', 'violina', 'скрипка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Violina ima lijep zvuk."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'violina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'plesač', 'plesac', 'танцюрист', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["On je odličan plesač."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'plesač');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'komedija', 'komedija', 'комедія', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Večeras gledamo hrvatsku komediju."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'komedija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'gledatelj', 'gledatelj', 'глядач', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Gledatelji su dugo pljeskali."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'gledatelj');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'itko', 'itko', 'хто-небудь', 'pronoun', 'A1', 'core', '{}'::jsonb, '["Je li itko vidio moje ključeve?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'itko');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'išta', 'ista', 'що-небудь', 'pronoun', 'A1', 'core', '{}'::jsonb, '["Trebaš li išta iz trgovine?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'išta');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'igdje', 'igdje', 'де-небудь', 'adverb', 'A1', 'core', '{}'::jsonb, '["Jesi li igdje vidio moj mobitel?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'igdje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'nikamo', 'nikamo', 'нікуди', 'adverb', 'A1', 'core', '{}'::jsonb, '["Danas ne idem nikamo."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nikamo');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'nekamo', 'nekamo', 'кудись', 'adverb', 'A1', 'core', '{}'::jsonb, '["Idemo li večeras nekamo?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nekamo');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ničiji', 'niciji', 'нічий', 'pronoun', 'A1', 'core', '{}'::jsonb, '["Ovaj pas je ničiji."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ničiji');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'činiti se', 'ciniti se', 'здаватися (мати вигляд)', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Čini mi se da je film predug."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'činiti se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'očito', 'ocito', 'очевидно', 'adverb', 'A1', 'core', '{}'::jsonb, '["Očito nisi pročitao knjigu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'očito');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zagrliti', 'zagrliti', 'обійняти', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "grliti"}'::jsonb, '["Zagrli me!"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zagrliti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'poljubiti', 'poljubiti', 'поцілувати', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "ljubiti"}'::jsonb, '["Poljubio ju je na prvom spoju."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poljubiti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vjeran', 'vjeran', 'вірний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Marko je vjeran muž."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vjeran');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'nježan', 'njezan', 'ніжний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Moj dečko je jako nježan."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nježan');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prekid', 'prekid', 'розрив (стосунків)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Teško joj je nakon prekida."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prekid');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'medeni mjesec', 'medeni mjesec', 'медовий місяць', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Za medeni mjesec idemo na Hvar."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'medeni mjesec');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ruža', 'ruza', 'троянда', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Donio joj je crvenu ružu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ruža');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ljubav na prvi pogled', 'ljubav na prvi pogled', 'кохання з першого погляду', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Bila je to ljubav na prvi pogled."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ljubav na prvi pogled');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'srodna duša', 'srodna dusa', 'споріднена душа', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Ana je moja srodna duša."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'srodna duša');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'mraz', 'mraz', 'мороз', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Noću će biti mraz."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mraz');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'sparno', 'sparno', 'парко, задушливо', 'adverb', 'A1', 'core', '{}'::jsonb, '["Danas je jako sparno."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sparno');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vedro', 'vedro', 'ясно, безхмарно', 'adverb', 'A1', 'core', '{}'::jsonb, '["Sutra će biti vedro i toplo."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vedro');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'duga', 'duga', 'веселка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Pogledaj, duga iznad mora!"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'duga');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ispod nule', 'ispod nule', 'нижче нуля', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Jutros je bilo pet stupnjeva ispod nule."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ispod nule');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prohladno', 'prohladno', 'прохолодно', 'adverb', 'A1', 'core', '{}'::jsonb, '["Navečer je prohladno, uzmi jaknu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prohladno');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'puni pansion', 'puni pansion', 'повний пансіон', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Hotel nudi puni pansion."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'puni pansion');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'skijanje', 'skijanje', 'катання на лижах', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["U siječnju idemo na skijanje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'skijanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zimovanje', 'zimovanje', 'зимовий відпочинок', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Djeca sa školom idu na zimovanje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zimovanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'krstarenje', 'krstarenje', 'круїз', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Krstarenje Jadranom traje tjedan dana."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'krstarenje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vreća za spavanje', 'vreca za spavanje', 'спальний мішок', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Ne zaboravi vreću za spavanje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vreća za spavanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kamper', 'kamper', 'кемпер, автодім', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Putujemo kamperom po Istri."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kamper');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'inozemstvo', 'inozemstvo', 'закордон', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Ljeti često putujemo u inozemstvo."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'inozemstvo');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pogled na more', 'pogled na more', 'вид на море', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Naša soba ima pogled na more."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pogled na more');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'regija', 'regija', 'регіон', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Koja ti se regija najviše sviđa?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'regija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'polje', 'polje', 'поле', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["U Slavoniji su velika polja."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'polje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'višnja', 'visnja', 'вишня', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Ovaj liker je od višnje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'višnja');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'mramor', 'mramor', 'мармур', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Pod u crkvi je od mramora."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mramor');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'hobotnica', 'hobotnica', 'восьминіг', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Ispod stijene živi hobotnica."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'hobotnica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kupaće gaće', 'kupace gace', 'плавки', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Gdje su moje kupaće gaće?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kupaće gaće');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prsluk za spašavanje', 'prsluk za spasavanje', 'рятувальний жилет', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Dijete na brodu mora nositi prsluk za spašavanje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prsluk za spašavanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'grana', 'grana', 'гілка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Na grani sjedi mala ptica."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'grana');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'potok', 'potok', 'струмок', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Voda u potoku je hladna."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'potok');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'mahovina', 'mahovina', 'мох', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Na kamenu raste zelena mahovina."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mahovina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'gljiva', 'gljiva', 'гриб', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["U ovoj šumi ima puno gljiva."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'gljiva');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'tirkizan', 'tirkizan', 'бірюзовий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Voda u jezeru je tirkizna."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'tirkizan');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'jež', 'jez', 'їжак', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Navečer u naš vrt dolazi jež."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'jež');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'šišmiš', 'sismis', 'кажан', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Šišmiš danju spava, a noću leti."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'šišmiš');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'roda', 'roda', 'лелека', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Na krovu stoji roda."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'roda');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'žaba', 'zaba', 'жаба', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Čuješ li žabe pokraj jezera?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m08_m10', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'žaba');

-- 2. Наявні слова, які тепер учать в A1: рівень A1; у частини приклад був не реченням. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset('[{"lemma": "opća bolnica", "example": "Opća bolnica je blizu kolodvora."}, {"lemma": "štaka", "example": "Već tri tjedna hodam sa štakom."}, {"lemma": "energija", "example": null}, {"lemma": "bježati", "example": null}, {"lemma": "tuga", "example": null}, {"lemma": "sreća", "example": null}, {"lemma": "ljutnja", "example": null}, {"lemma": "suza", "example": "Obriši suze, sve će biti dobro."}, {"lemma": "zahvaliti", "example": null}, {"lemma": "pješačiti", "example": null}, {"lemma": "glazba", "example": "Koju glazbu voliš slušati?"}, {"lemma": "baviti se", "example": null}, {"lemma": "medalja", "example": null}, {"lemma": "glazbenik", "example": null}, {"lemma": "pjesma", "example": null}, {"lemma": "ideja", "example": null}, {"lemma": "vjerojatno", "example": null}, {"lemma": "glup", "example": null}, {"lemma": "ocijeniti", "example": null}, {"lemma": "nebo", "example": "Nebo je danas plavo, bez oblaka."}, {"lemma": "padati", "example": null}, {"lemma": "viza", "example": null}, {"lemma": "lokalan", "example": null}, {"lemma": "mediteranska klima", "example": "U Zadru je mediteranska klima."}, {"lemma": "krajolik", "example": null}, {"lemma": "vinograd", "example": "Djed ima mali vinograd u Slavoniji."}, {"lemma": "luka", "example": null}, {"lemma": "svjetionik", "example": "Na otoku je stari svjetionik."}, {"lemma": "ribar", "example": null}, {"lemma": "instalacija", "example": "Ova instalacija noću lijepo svijetli."}, {"lemma": "jahta", "example": null}, {"lemma": "dubok", "example": null}, {"lemma": "plitak", "example": null}, {"lemma": "cvijet", "example": null}, {"lemma": "drvo", "example": "Ispred kuće raste veliko drvo."}, {"lemma": "pješački most", "example": "Preko rijeke vodi pješački most."}]'::jsonb) as t(lemma text, example text) loop
    v_id := pg_temp.lex(r.lemma);
    if exists (select 1 from public.lexemes where id = v_id and cefr = 'A1' and (r.example is null or examples = jsonb_build_array(r.example))) then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), 'vocab_a1_to20 m08–m10: рівень A1 / приклад — стара версія' from public.lexemes l where l.id = v_id;
    update public.lexemes set cefr = 'A1', examples = case when r.example is null then examples else jsonb_build_array(r.example) end,
           version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;

-- 3. Уроки
do $$
declare v_lesson constant uuid := '08e31e8b-f8f7-5a80-89ed-093bc68dae03';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 66: Запис до лікаря', array['okulist', 'tegoba', 'kućni posjet', 'zakazati', 'opća bolnica']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '94c5b1ed-9bda-5868-8cd4-03477ea3d8ff', 'c428d800-7590-5b32-8225-ef51b91ba94e', 'multiple_choice', 'Що означає «tegoba»?', 'скарга (на здоров’я)', '["кабінет лікаря", "скарга (на здоров’я)", "доплата пацієнта (за медичну послугу)", "амбулаторія"]'::jsonb, 'tegoba');
  perform pg_temp.swap_ex(v_lesson, '9cc1c730-5277-53c2-a024-858e145c1f3c', '2943aff0-2baa-5e1e-bd14-2bb6aedddb8a', 'multiple_choice', 'Як хорватською «візит лікаря додому»?', 'kućni posjet', '["simptom", "opisati", "hitan slučaj", "kućni posjet"]'::jsonb, 'kućni posjet');
  perform pg_temp.swap_ex(v_lesson, '9aedf3c9-9c45-5b55-b8dd-72874dbdbde9', 'dba974f1-744c-544c-8894-982a8ae518d7', 'type_answer', 'Напишіть хорватською: «призначити (час, зустріч)»', 'zakazati', null, 'zakazati');
end $$;

do $$
declare v_lesson constant uuid := 'b6859b5e-db71-543a-8d05-db9b43811d8a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 67: Внутрішні органи', array['organ', 'rebro', 'mjehur', 'krvna žila', 'lubanja', 'kostur']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '0d7adee2-dae0-50ef-807f-e84bc67cecfc', '6533fa03-1fa9-5321-b75b-b65b392cd18a', 'multiple_choice', 'Що означає «krvna žila»?', 'кровоносна судина', '["скелет", "кровоносна судина", "щитоподібна залоза", "мозок"]'::jsonb, 'krvna žila');
  perform pg_temp.swap_ex(v_lesson, 'b88332fc-a907-586e-9e14-77c7bf45da0b', 'b1d11ea4-ed4a-5c58-befb-6f1c5bf79610', 'multiple_choice', 'Як хорватською «сечовий міхур»?', 'mjehur', '["zglob", "mjehur", "kralježnica", "kostur"]'::jsonb, 'mjehur');
  perform pg_temp.swap_ex(v_lesson, 'da338cb2-9062-5a11-ac4a-2ae1eb8d4c9b', '80562663-bbef-5d1d-9523-a83a70664e09', 'type_answer', 'Напишіть хорватською: «ребро»', 'rebro', null, 'rebro');
end $$;

do $$
declare v_lesson constant uuid := '878c0712-e4e5-5a7d-aab5-510c781da0c7';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 68: Симптоми: що з вами сталося?', array['svrbjeti', 'oteklina', 'drhtati', 'ukočen', 'grč', 'žgaravica', 'bolan', 'znoj', 'pogoršati se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '54d1e6bf-00ea-5d74-9a81-325e579b0f96', '885ecba7-ef35-5b29-b28c-c41bdec61dea', 'multiple_choice', 'Що означає «ukočen»?', 'затерплий, скутий (про шию, спину)', '["непритомність", "набряк, припухлість", "гарячка", "затерплий, скутий (про шию, спину)"]'::jsonb, 'ukočen');
  perform pg_temp.swap_ex(v_lesson, '079acf5c-a2ee-59d0-a32d-f842dc989b9a', 'e0fa0ef9-f032-59f0-91b8-2f285e9253f9', 'multiple_choice', 'Що означає «žgaravica»?', 'печія', '["набряк, припухлість", "погіршитися", "гарячка", "печія"]'::jsonb, 'žgaravica');
  perform pg_temp.swap_ex(v_lesson, 'bf776171-a946-51a3-b0f6-0f2a90642f55', '0aa13e08-ef69-551c-b4d7-3ea25abbb83d', 'multiple_choice', 'Як хорватською «погіршитися»?', 'pogoršati se', '["pogoršati se", "znojiti se", "curi mi nos", "ukočen"]'::jsonb, 'pogoršati se');
  perform pg_temp.swap_ex(v_lesson, 'cf350600-1191-580d-abcd-b7e10d36e095', 'c58d7c20-e8f4-5d49-b58b-c3d015678eab', 'type_answer', 'Напишіть хорватською: «набряк, припухлість»', 'oteklina', null, 'oteklina');
end $$;

do $$
declare v_lesson constant uuid := '431b51ad-baa3-5387-94ac-a7273fdb9263';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 69: Діагноз і лікування', array['astma', 'bronhitis', 'migrena', 'bakterija', 'komplikacija', 'blag', 'ublažiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '9128f55f-d667-526c-9bda-a36d04ab6bb6', '00bf1908-60ff-5bdb-9299-211b5f703de1', 'multiple_choice', 'Що означає «ublažiti»?', 'полегшити (біль)', '["полегшити (біль)", "вірус", "запалення", "антибіотик"]'::jsonb, 'ublažiti');
  perform pg_temp.swap_ex(v_lesson, '5c5e8854-5bb3-5e8d-9c8a-d04dbe6556b6', '2469b17b-ec17-5bd4-a7c0-efe26a1d556b', 'multiple_choice', 'Як хорватською «ускладнення»?', 'komplikacija', '["terapija", "komplikacija", "bronhitis", "antibiotik"]'::jsonb, 'komplikacija');
  perform pg_temp.swap_ex(v_lesson, '05098a88-ceca-5648-a5a2-442e4eb9f0bd', 'aaa21101-9f3c-5db3-bc63-8e34e7aa3355', 'type_answer', 'Напишіть хорватською: «бактерія»', 'bakterija', null, 'bakterija');
end $$;

do $$
declare v_lesson constant uuid := '123e68fa-291f-5ad6-8403-51db7020d641';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 70: В аптеці: як приймати ліки', array['šumeća tableta', 'namazati', 'grgljati', 'vata', 'prašak']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '09a24fea-bac9-5b93-9a9c-56188a577076', '37dd46f0-8df8-5b47-8ccf-048f8ea8f0bd', 'multiple_choice', 'Що означає «grgljati»?', 'полоскати горло', '["шипуча таблетка", "спрей для носа", "доза", "полоскати горло"]'::jsonb, 'grgljati');
  perform pg_temp.swap_ex(v_lesson, '0712250e-c401-5a7c-b359-0c9380cbee2f', '4a94c50d-684e-52cf-833e-9bd8783d2666', 'multiple_choice', 'Як хорватською «шипуча таблетка»?', 'šumeća tableta', '["grgljati", "šumeća tableta", "uzimati", "kapsula"]'::jsonb, 'šumeća tableta');
  perform pg_temp.swap_ex(v_lesson, '50b49b52-a702-5353-bde6-4e9a4c655a8b', '86bce2f5-3f7a-52e9-a53e-f36ae0b5675a', 'type_answer', 'Напишіть хорватською: «намазати»', 'namazati', null, 'namazati');
end $$;

do $$
declare v_lesson constant uuid := '247c3445-6ba3-50f0-a441-9073d6734451';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 71: У стоматолога', array['umnjak', 'mliječni zub', 'zubni kamenac', 'aparatić za zube', 'ortodont', 'kutnjak', 'čeljust', 'isprati', 'žvakati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '928955d8-ec00-58ad-826c-c805426719b4', '13c667cd-17c8-57a1-b8f6-9e0217a89b9e', 'multiple_choice', 'Що означає «umnjak»?', 'зуб мудрості', '["ремонтувати (процес)", "карієс", "коронка (зубна)", "зуб мудрості"]'::jsonb, 'umnjak');
  perform pg_temp.swap_ex(v_lesson, '4daf70c2-9bee-5999-8ae1-9b439142a08d', 'b4ab91a2-f37a-539f-b9dd-6d45029f51a6', 'multiple_choice', 'Що означає «zubni kamenac»?', 'зубний камінь', '["стоматолог", "укол", "зубний камінь", "коронка (зубна)"]'::jsonb, 'zubni kamenac');
  perform pg_temp.swap_ex(v_lesson, 'e38abe58-5bb6-5d44-af9b-f5e49181af4d', '69091bed-8c31-5c74-9dc5-0b6bf2763914', 'multiple_choice', 'Як хорватською «брекети»?', 'aparatić za zube', '["isprati", "konac za zube", "aparatić za zube", "anestezija"]'::jsonb, 'aparatić za zube');
  perform pg_temp.swap_ex(v_lesson, '73aa8caf-dc3a-575a-bf7a-1643ade26321', '1cfb8f11-fb52-535a-88d1-352655c69eab', 'type_answer', 'Напишіть хорватською: «жувати»', 'žvakati', null, 'žvakati');
end $$;

do $$
declare v_lesson constant uuid := '293af384-4ee2-5746-80a8-e8ffdc7009bc';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 72: Аналізи й обстеження', array['sistematski pregled', 'krvna grupa', 'igla', 'negativan', 'pozitivan']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '33bf0b39-348c-512f-ba76-2603b37adb92', '4b7427e7-a116-573e-a28b-deab29346fe2', 'multiple_choice', 'Що означає «sistematski pregled»?', 'профілактичний медогляд', '["медичний висновок", "спеціаліст", "група крові", "профілактичний медогляд"]'::jsonb, 'sistematski pregled');
  perform pg_temp.swap_ex(v_lesson, '5fc77e4b-a877-573d-a2ae-d4a394c04411', '82dfe281-ffe8-5ca9-b80a-beee3198a8fb', 'multiple_choice', 'Як хорватською «група крові»?', 'krvna grupa', '["uzorak urina", "tlakomjer", "krvna grupa", "kontrola"]'::jsonb, 'krvna grupa');
  perform pg_temp.swap_ex(v_lesson, '88fa72b4-d54e-5b2b-9fb1-4d52ad2a174a', '00bc5bad-69ff-5d39-94be-f6eca566899d', 'type_answer', 'Напишіть хорватською: «голка»', 'igla', null, 'igla');
end $$;

do $$
declare v_lesson constant uuid := 'd5dee6c5-f510-57b9-a1ed-4b0a60e8e09a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 73: Травма й швидка допомога', array['prva pomoć', 'prijelom', 'poskliznuti se', 'štaka']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '86cfe2cb-e746-5478-9359-9a8170c8d8fa', '210356b1-e92c-5f99-b507-780d9336427f', 'multiple_choice', 'Що означає «poskliznuti se»?', 'посковзнутися', '["рана", "кровоточити", "посковзнутися", "набряклий; опухлий"]'::jsonb, 'poskliznuti se');
  perform pg_temp.swap_ex(v_lesson, '87153933-96c0-50c1-9a13-b169008424a2', 'c3d41e09-5494-56c4-a7e5-5464ec129e31', 'multiple_choice', 'Як хорватською «перша допомога»?', 'prva pomoć', '["ozlijediti se", "krvariti", "rana", "prva pomoć"]'::jsonb, 'prva pomoć');
  perform pg_temp.swap_ex(v_lesson, '45f7fa7a-1599-537c-9756-e95d82345b6b', '2a86255c-8e18-50fe-ad6d-3f0de9c3d4dd', 'type_answer', 'Напишіть хорватською: «перелом»', 'prijelom', null, 'prijelom');
end $$;

do $$
declare v_lesson constant uuid := '0df023bb-17fb-5006-91bf-3b911dd30295';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 74: У педіатра', array['dojiti', 'crvenilo', 'ospice', 'adaptirano mlijeko', 'narasti', 'puzati', 'prohodati', 'novorođenče']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '9d5d2fc0-a92a-51d7-ae4f-3c24e1225d2e', '4321cf54-404a-5254-92b6-37c69d2bc8ed', 'multiple_choice', 'Що означає «ospice»?', 'кір', '["свічка (ліки)", "почервоніння", "блювати", "кір"]'::jsonb, 'ospice');
  perform pg_temp.swap_ex(v_lesson, '6040d16e-e832-59a8-b6b1-354c09a2d585', '6c1417be-1224-5eae-a60e-a0be68556a57', 'multiple_choice', 'Що означає «prohodati»?', 'почати ходити (про дитину)', '["повзати", "почати ходити (про дитину)", "годувати груддю", "кір"]'::jsonb, 'prohodati');
  perform pg_temp.swap_ex(v_lesson, 'a38e334d-e5e7-5f4c-9742-f8804b081d5b', '96af4fae-ccda-5790-b421-0d6369028261', 'multiple_choice', 'Як хорватською «почервоніння»?', 'crvenilo', '["pedijatar", "dojiti", "crvenilo", "čepić"]'::jsonb, 'crvenilo');
  perform pg_temp.swap_ex(v_lesson, 'ae8550dd-ba4f-5ef7-a43f-63777c1e68d0', 'add1bca5-46ef-5c02-86ba-8cacd08a6c6f', 'type_answer', 'Напишіть хорватською: «повзати»', 'puzati', null, 'puzati');
end $$;

do $$
declare v_lesson constant uuid := '4bcf3852-7d28-5ceb-80ca-1870222d6834';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 75: Здоровий спосіб життя', array['joga', 'kondicija', 'kalorija', 'prestati', 'energija']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'b763c456-90c7-520b-80d5-0a65888e06df', 'cd2e2f2c-d06b-5d33-b1a9-42f7b09a60ec', 'multiple_choice', 'Що означає «kondicija»?', 'фізична форма', '["свіже повітря", "фізична форма", "спати", "енергія"]'::jsonb, 'kondicija');
  perform pg_temp.swap_ex(v_lesson, 'af8c51b0-4de7-5bfc-b3d1-c2916533fe0f', '39851394-9e68-5d48-a740-de23e79222e8', 'multiple_choice', 'Як хорватською «припинити, перестати»?', 'prestati', '["prestati", "težina", "vježbati", "spavati"]'::jsonb, 'prestati');
  perform pg_temp.swap_ex(v_lesson, 'a9f58a17-6806-5144-b281-e0a5a4df66b3', '0278ce3a-abb4-529e-b56f-0e80ebb1fabe', 'type_answer', 'Напишіть хорватською: «енергія»', 'energija', null, 'energija');
end $$;

do $$
declare v_lesson constant uuid := '692e9310-7a5b-5adf-9f0a-a66b72fc5459';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 76: Надзвичайні ситуації', array['alarm', 'broj za hitne slučajeve', 'bježati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '990744bd-8f82-5a51-b3ed-890afb736dca', '865c7660-6ee9-5f17-b4ba-3075301b2cdb', 'multiple_choice', 'Що означає «bježati»?', 'тікати', '["аварійний вихід", "сигналізація", "номер екстреної служби", "тікати"]'::jsonb, 'bježati');
  perform pg_temp.swap_ex(v_lesson, '38f86fca-90e4-55d8-a156-211b07c83f68', 'f2c7706e-eb24-580b-b75c-20f42cf1df5d', 'type_answer', 'Напишіть хорватською: «сигналізація»', 'alarm', null, 'alarm');
end $$;

do $$
declare v_lesson constant uuid := '6df343ef-4a40-5dfb-9100-7ab47fb1667d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 77: Як звернутися? Dašo! Gospodine!', array['vršnjak', 'odzdraviti', 'formalno', 'neformalno', 'predstaviti', 'prolaznik']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '342817e0-e856-5288-934d-2840eb49d5df', 'c00c052b-e1e2-5ca0-9e92-cc44059c50f5', 'multiple_choice', 'Що означає «odzdraviti»?', 'відповісти на вітання', '["лікар", "невідомий", "знайомий", "відповісти на вітання"]'::jsonb, 'odzdraviti');
  perform pg_temp.swap_ex(v_lesson, 'acbbcce6-e576-5574-b96e-394bde75f1ac', '1a60c4d7-136d-5014-84b6-11d116be7d99', 'multiple_choice', 'Що означає «prolaznik»?', 'перехожий', '["шановний (у листі, зверненні)", "ровесник", "неофіційно", "перехожий"]'::jsonb, 'prolaznik');
  perform pg_temp.swap_ex(v_lesson, 'ed7879e8-a737-5ecd-b34c-08aca6a85499', '46a493ef-658f-5c72-9074-bbcda30727ab', 'multiple_choice', 'Як хорватською «офіційно»?', 'formalno', '["vršnjak", "prolaznik", "formalno", "čika"]'::jsonb, 'formalno');
  perform pg_temp.swap_ex(v_lesson, '6f63d848-b9ec-5595-a1bd-2ee5995ea061', '242aaa87-4866-57ae-817f-3a9669dca241', 'type_answer', 'Напишіть хорватською: «ровесник»', 'vršnjak', null, 'vršnjak');
end $$;

do $$
declare v_lesson constant uuid := 'fac55dd6-0020-5997-8461-45ee2f94d3c5';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 78: Почуття і настрій', array['oduševljen', 'nesretan', 'dosada', 'tuga', 'sreća', 'ljutnja', 'suza']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '44f62a36-9c4d-5b94-95ae-98d52ea55a79', 'a2e864e5-0dd1-51b4-a965-f2f664b7e318', 'multiple_choice', 'Що означає «suza»?', 'сльоза', '["сльоза", "турбуватися", "у захваті", "наляканий"]'::jsonb, 'suza');
  perform pg_temp.swap_ex(v_lesson, 'ebe6a674-5e9f-5dab-acd3-b4ebf570e881', 'c09f8c3c-58a9-52a2-a996-37e89345149f', 'multiple_choice', 'Що означає «ljutnja»?', 'гнів / злість', '["гнів / злість", "у захваті", "щастя / удача", "наляканий"]'::jsonb, 'ljutnja');
  perform pg_temp.swap_ex(v_lesson, '682795ce-e8f8-5cab-b3e4-a1747817af57', 'b0931fdf-c04e-5985-8a60-bc1075a1740b', 'multiple_choice', 'Як хорватською «у захваті»?', 'oduševljen', '["oduševljen", "bijesan", "nesretan", "ljutnja"]'::jsonb, 'oduševljen');
  perform pg_temp.swap_ex(v_lesson, 'b14e2298-dce3-56c4-80b3-ba5b261594dd', '40ab4c16-934d-52f3-99d5-f575d9d52e9e', 'type_answer', 'Напишіть хорватською: «сум»', 'tuga', null, 'tuga');
end $$;

do $$
declare v_lesson constant uuid := '3ed8282d-b9fa-5151-b184-73fd352f8ba7';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 79: Запрошення', array['tulum', 'pričest', 'krizma', 'svečanost', 'slavljenik', 'svjećica', 'uzvanik', 'zahvaliti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'f31817af-a6d1-59d0-bf51-04de78bdb825', '357368e4-9ee4-55d8-a6ec-ebeda441e299', 'multiple_choice', 'Що означає «uzvanik»?', 'запрошений гість', '["причастя", "запрошений гість", "відсвяткувати", "охоче; із задоволенням"]'::jsonb, 'uzvanik');
  perform pg_temp.swap_ex(v_lesson, 'fa7582f2-7f6c-5ea5-86ff-314450b9d85e', 'bf6f3c90-3703-5532-a2c6-237101040da9', 'multiple_choice', 'Що означає «svečanost»?', 'урочистість', '["супровід; партнер (на захід)", "хотіти", "конфірмація (миропомазання)", "урочистість"]'::jsonb, 'svečanost');
  perform pg_temp.swap_ex(v_lesson, 'e3a1cb33-fc94-5040-9555-5395c0d1e56e', '94d15ea8-26d4-52cc-a829-fd5e7ea57d7b', 'multiple_choice', 'Як хорватською «свічечка (на торт)»?', 'svjećica', '["svjećica", "domjenak", "pričest", "rado"]'::jsonb, 'svjećica');
  perform pg_temp.swap_ex(v_lesson, 'bc795b0b-20c1-5355-b231-bbd3afbf8547', '96c041a5-c747-5803-a6b2-b461ff1fbff0', 'type_answer', 'Напишіть хорватською: «іменинник»', 'slavljenik', null, 'slavljenik');
end $$;

do $$
declare v_lesson constant uuid := 'dde31f54-28b8-505b-aba6-3e578601fccb';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 80: Домовляємося про зустріч', array['pristati', 'uspon', 'planinarske cipele', 'putokaz', 'žičara', 'popeti se', 'strm', 'umoriti se', 'pješačiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '83d511d2-520f-50a4-858c-45ed7388a9ac', '6508f1b3-fc24-5a68-b35b-a8ed142bf09e', 'multiple_choice', 'Що означає «putokaz»?', 'дорожній вказівник', '["місце зустрічі", "дорожній вказівник", "дати згоду", "повідомити"]'::jsonb, 'putokaz');
  perform pg_temp.swap_ex(v_lesson, '2cedafdf-f084-5aca-bb7e-455c3f80b151', '629149dd-02e7-5331-93ba-45ff224138c2', 'multiple_choice', 'Що означає «pristati»?', 'дати згоду', '["втомитися", "крутий (про схил)", "вершина", "дати згоду"]'::jsonb, 'pristati');
  perform pg_temp.swap_ex(v_lesson, '6127c889-7b0e-5943-ae66-334048659c18', 'e5ba13c0-ddc3-508d-a3e2-f4b7868684c0', 'multiple_choice', 'Як хорватською «канатна дорога»?', 'žičara', '["pješačiti", "pristati", "žičara", "okupiti se"]'::jsonb, 'žičara');
  perform pg_temp.swap_ex(v_lesson, '8574e311-5f3f-576d-aae5-d780781aefde', 'b7efc0f1-c729-5409-b362-f5bf09fd8b91', 'type_answer', 'Напишіть хорватською: «підйом (на гору)»', 'uspon', null, 'uspon');
end $$;

do $$
declare v_lesson constant uuid := '1c16ceee-5f42-536a-98b4-7dcabaa3be6d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 81: Хобі', array['gitara', 'klavir', 'violina', 'glazba', 'baviti se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'c8817073-b92d-5672-b11a-edcf62719f76', '8ddddc2a-5527-57db-81e3-e1aa3c9ee560', 'multiple_choice', 'Що означає «baviti se»?', 'займатися', '["фортепіано", "малювати", "займатися", "рибалити, ловити рибу (вудкою)"]'::jsonb, 'baviti se');
  perform pg_temp.swap_ex(v_lesson, 'e92669b8-007e-58ef-822b-f133be71290a', 'b01577b5-d2d8-5f5f-b842-bff5f18aecc8', 'multiple_choice', 'Як хорватською «скрипка»?', 'violina', '["vrtlarenje", "violina", "baviti se", "šah"]'::jsonb, 'violina');
  perform pg_temp.swap_ex(v_lesson, '0ce89c87-864d-5feb-b635-8cfde4e99e0d', 'bd1599b8-fa28-5a40-88c2-e186eb36aba7', 'type_answer', 'Напишіть хорватською: «музика»', 'glazba', null, 'glazba');
end $$;

do $$
declare v_lesson constant uuid := 'e61e3942-cd86-5f75-9eb5-d878242125bf';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 82: Спорт і матчі', array['medalja']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'f480be5c-0ca3-5f27-93c7-7d6e3d6ff828', '114f2918-5b60-5b3c-a740-68528d67bacb', 'multiple_choice', 'Що означає «medalja»?', 'медаль', '["тренер", "волейбол", "медаль", "нічия (у грі)"]'::jsonb, 'medalja');
end $$;

do $$
declare v_lesson constant uuid := '631c7f59-de43-5081-adb7-77bdf23ce805';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 83: Театр, кіно й концерти', array['plesač', 'komedija', 'gledatelj', 'glazbenik', 'pjesma']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '7130c675-535d-5272-b0d1-6a2e20ea49a9', 'df9cb1a6-8264-5305-811b-9a555c05eabd', 'multiple_choice', 'Що означає «gledatelj»?', 'глядач', '["глядач", "балет", "вхідний квиток", "концерт"]'::jsonb, 'gledatelj');
  perform pg_temp.swap_ex(v_lesson, 'eaaab486-7b0e-5b0f-bae5-c81ec206aa60', '5316b7c5-afe8-5219-8fea-edcd1e93475f', 'multiple_choice', 'Як хорватською «танцюрист»?', 'plesač', '["bend", "plesač", "ulaznica", "koncert"]'::jsonb, 'plesač');
  perform pg_temp.swap_ex(v_lesson, '8c1aedd2-a55f-57f4-9a6f-3fb8adb710ad', '46007895-0bad-5262-b7b6-d947bf88c581', 'type_answer', 'Напишіть хорватською: «музикант»', 'glazbenik', null, 'glazbenik');
end $$;

do $$
declare v_lesson constant uuid := '3f440ad8-f057-5898-b773-6aa8816fa8a3';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 84: Хтось, щось, десь', array['itko', 'išta', 'igdje', 'nikamo', 'nekamo', 'ničiji']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'ddbc18a8-6a6c-5123-8d1d-8c6f0b1c8125', '8e906ef1-fc54-5488-a09a-29e78b1234b1', 'multiple_choice', 'Що означає «nikamo»?', 'нікуди', '["якось", "нікуди", "коли-небудь", "кожен, будь-хто"]'::jsonb, 'nikamo');
  perform pg_temp.swap_ex(v_lesson, 'ee13144e-a0d2-5556-bc72-c5696809d235', '0a04458c-d1cb-557c-8502-00e00bedfae9', 'multiple_choice', 'Як хорватською «нічий»?', 'ničiji', '["ničiji", "išta", "nikamo", "ništa"]'::jsonb, 'ničiji');
  perform pg_temp.swap_ex(v_lesson, 'f077fd81-dfc8-55f8-a1bf-e303cd94108c', '6e2515d9-f352-5a2d-a02a-2c3f36f17f29', 'type_answer', 'Напишіть хорватською: «кудись»', 'nekamo', null, 'nekamo');
end $$;

do $$
declare v_lesson constant uuid := 'ec1b7982-c092-5504-a233-4162f92f512a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 85: Що ти думаєш? Mislim da…', array['činiti se', 'očito', 'ideja', 'vjerojatno', 'glup', 'ocijeniti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '205341c6-457b-52ac-a8bb-829765f0fba8', 'e0cc5a0e-3096-5f1a-a0c0-adfc82456700', 'multiple_choice', 'Що означає «činiti se»?', 'здаватися (мати вигляд)', '["на мою думку", "здаватися (мати вигляд)", "правий (бути правим)", "фільм"]'::jsonb, 'činiti se');
  perform pg_temp.swap_ex(v_lesson, '2dfff591-2236-5602-b60e-c73fe9e73d32', 'd42b3b5f-7872-5302-9b81-ea0ad812eb69', 'multiple_choice', 'Як хорватською «вірогідно»?', 'vjerojatno', '["vjerojatno", "u pravu", "složiti se", "vjerovati"]'::jsonb, 'vjerojatno');
  perform pg_temp.swap_ex(v_lesson, '9cae71a3-5291-52bd-9339-a8a4df172167', 'f8f4786e-72a9-51bf-abe2-ac3bc09c4dab', 'type_answer', 'Напишіть хорватською: «ідея»', 'ideja', null, 'ideja');
end $$;

do $$
declare v_lesson constant uuid := '0d0547ed-c0ef-53bd-bfe4-c482c84c40f4';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 86: Кохання й стосунки', array['zagrliti', 'poljubiti', 'vjeran', 'nježan', 'prekid', 'medeni mjesec', 'ruža', 'ljubav na prvi pogled', 'srodna duša']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'a24bc55f-f3fb-5574-a73d-a39f3000f554', '34df0c09-5c95-58b0-89d4-a3b2f9f1684f', 'multiple_choice', 'Що означає «prekid»?', 'розрив (стосунків)', '["закоханий", "кохання з першого погляду", "споріднена душа", "розрив (стосунків)"]'::jsonb, 'prekid');
  perform pg_temp.swap_ex(v_lesson, '4a0e544e-9822-5ea9-9132-a94b0944d3a7', '8d3e8970-44b4-528c-a18c-c38d14e04502', 'multiple_choice', 'Що означає «vjeran»?', 'вірний', '["дівчина (романтично)", "обійняти", "побачення; з''єднання", "вірний"]'::jsonb, 'vjeran');
  perform pg_temp.swap_ex(v_lesson, 'ff914be2-a882-5255-9f74-473fa32899ed', '92c14bbb-612f-515d-82a4-720fecd8c50c', 'multiple_choice', 'Як хорватською «медовий місяць»?', 'medeni mjesec', '["ljubav na prvi pogled", "zagrliti", "veza", "medeni mjesec"]'::jsonb, 'medeni mjesec');
  perform pg_temp.swap_ex(v_lesson, 'ad58f8f3-99e3-5ae4-9002-512cea9a5750', 'b5426594-2eae-58ef-b7ac-d64755816b1d', 'type_answer', 'Напишіть хорватською: «троянда»', 'ruža', null, 'ruža');
end $$;

do $$
declare v_lesson constant uuid := '0cb42e87-0ece-5e12-a07c-05cb5c370157';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 87: Прогноз погоди', array['mraz', 'sparno', 'vedro', 'duga', 'ispod nule', 'prohladno', 'nebo', 'padati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '2825fe77-1000-5ab7-9039-ab6834e512b6', '62dd53b7-d76f-5944-8d12-01d7b1bc6e75', 'multiple_choice', 'Що означає «duga»?', 'веселка', '["дощовий", "вітряний", "веселка", "прохолодно"]'::jsonb, 'duga');
  perform pg_temp.swap_ex(v_lesson, '2c8f4699-a620-5bc2-a75d-c40cdc507ddd', 'd9e998a9-a20a-55e4-baf8-9a07a87c4e4e', 'multiple_choice', 'Що означає «sparno»?', 'парко, задушливо', '["нижче нуля", "парко, задушливо", "злива", "проясниться (про небо)"]'::jsonb, 'sparno');
  perform pg_temp.swap_ex(v_lesson, 'd731fe23-a25f-5f47-b127-f0df3d887917', 'e86d57ac-d0a5-5c69-b391-f8237c466cee', 'multiple_choice', 'Як хорватською «нижче нуля»?', 'ispod nule', '["bura", "ispod nule", "padati", "naoblačiti se"]'::jsonb, 'ispod nule');
  perform pg_temp.swap_ex(v_lesson, '19180c87-6e1f-5319-a70f-37de53d563e5', '3e81cfe2-aefc-58b8-9078-9b936ededb48', 'type_answer', 'Напишіть хорватською: «мороз»', 'mraz', null, 'mraz');
end $$;

do $$
declare v_lesson constant uuid := '373074e1-3c4b-5d0f-a4f3-3ed06e0904f2';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 88: Плани на відпустку', array['puni pansion', 'skijanje', 'zimovanje', 'krstarenje', 'vreća za spavanje', 'kamper', 'inozemstvo', 'pogled na more', 'viza']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'b4632931-d5ba-5f90-9a1f-e5558bba03f3', '4d51bcbb-49ab-5ee5-a036-3e30467b5876', 'multiple_choice', 'Що означає «krstarenje»?', 'круїз', '["катання на лижах", "кемпінг", "круїз", "огляд визначних місць, екскурсія"]'::jsonb, 'krstarenje');
  perform pg_temp.swap_ex(v_lesson, '3f4bc640-5828-5707-b4ed-572563e4d61c', 'd526def3-945a-54e4-a8d5-47f2193b3e2a', 'multiple_choice', 'Що означає «inozemstvo»?', 'закордон', '["намет", "закордон", "повний пансіон", "круїз"]'::jsonb, 'inozemstvo');
  perform pg_temp.swap_ex(v_lesson, 'de1f2912-9c22-5192-a998-4fcc8b25b04c', '69627e0d-5160-5c51-af69-376ed3f3291d', 'multiple_choice', 'Як хорватською «спальний мішок»?', 'vreća za spavanje', '["zimovanje", "kampirati", "boravak", "vreća za spavanje"]'::jsonb, 'vreća za spavanje');
  perform pg_temp.swap_ex(v_lesson, '302281af-f5df-5d14-bd0c-63f74eee6699', '945f8f75-a6e8-5984-8e67-c12fd948fef1', 'type_answer', 'Напишіть хорватською: «катання на лижах»', 'skijanje', null, 'skijanje');
end $$;

do $$
declare v_lesson constant uuid := '8633c234-d638-57f1-ad92-1c78be43fb07';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 89: Краї Хорватії', array['regija', 'polje', 'lokalan', 'mediteranska klima', 'krajolik', 'vinograd']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '32c72706-8e63-56df-884d-10acf8fdfb56', 'eb9e7be1-2e9f-599d-8442-9f0b4a8159d1', 'multiple_choice', 'Що означає «krajolik»?', 'краєвид', '["Істрія", "краєвид", "річка", "континентальний"]'::jsonb, 'krajolik');
  perform pg_temp.swap_ex(v_lesson, 'e2bf4765-ebf9-5ca4-ad69-47da863300b2', 'b9933d27-6f31-5016-9e4e-7f133c2f1449', 'multiple_choice', 'Як хорватською «місцевий»?', 'lokalan', '["Zagorje", "rijeka", "krajolik", "lokalan"]'::jsonb, 'lokalan');
  perform pg_temp.swap_ex(v_lesson, '6fcaefbb-74d7-50da-96a0-fa671a664833', '02638f4f-e2e4-52bd-b0e1-315d12f93f60', 'type_answer', 'Напишіть хорватською: «виноградник»', 'vinograd', null, 'vinograd');
end $$;

do $$
declare v_lesson constant uuid := '9a44edc5-7e46-5377-bfcb-20cd93ac333b';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 90: Далмація: Задар', array['višnja', 'mramor', 'luka', 'svjetionik', 'ribar', 'instalacija']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '5c9e122b-2cf7-58ca-ad6e-e662088128b4', 'a3778cfc-1b3b-53ce-a260-37f7784f516e', 'multiple_choice', 'Що означає «svjetionik»?', 'маяк', '["мармур", "форум (давня площа)", "маяк", "римський"]'::jsonb, 'svjetionik');
  perform pg_temp.swap_ex(v_lesson, 'a7bcfc23-0579-5d0f-b8d0-ad3af6bcd7c1', '6a48e591-3f91-5151-82ed-d650d9f57011', 'multiple_choice', 'Як хорватською «мармур»?', 'mramor', '["luka", "maraskino", "mramor", "otočje"]'::jsonb, 'mramor');
  perform pg_temp.swap_ex(v_lesson, '60b47c54-d531-589b-86fa-fc795bba4482', '17c94eaf-ebbc-5432-a5d8-8e035fbf1f1d', 'type_answer', 'Напишіть хорватською: «рибалка»', 'ribar', null, 'ribar');
end $$;

do $$
declare v_lesson constant uuid := '71ab330d-abbe-57a7-870e-77e59daf3627';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 91: На острів: пором і море', array['hobotnica', 'kupaće gaće', 'prsluk za spašavanje', 'jahta', 'dubok', 'plitak']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'b03a80f8-4aba-5d0f-aa21-808c13a5be54', '581735c0-1267-5f71-9734-c6223ef461b7', 'multiple_choice', 'Що означає «plitak»?', 'мілкий', '["шезлонг", "посадка (на судно, літак)", "бухта", "мілкий"]'::jsonb, 'plitak');
  perform pg_temp.swap_ex(v_lesson, '694a8664-ebf8-51ef-a5e9-50bfb7297a73', '291a84e2-83b2-57a7-ba51-258f3019b09e', 'multiple_choice', 'Як хорватською «рятувальний жилет»?', 'prsluk za spašavanje', '["prsluk za spašavanje", "ukrcaj", "kupaće gaće", "otok"]'::jsonb, 'prsluk za spašavanje');
  perform pg_temp.swap_ex(v_lesson, '32eba7a7-b50f-566e-8372-52ac54c7058d', 'c1bf89a3-7871-5ba2-a5ea-a412a707a1a6', 'type_answer', 'Напишіть хорватською: «глибокий»', 'dubok', null, 'dubok');
end $$;

do $$
declare v_lesson constant uuid := '84a20a00-701a-5ce5-a3c8-fca72986f912';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 92: Національні парки', array['grana', 'potok', 'mahovina', 'gljiva', 'tirkizan', 'cvijet', 'drvo', 'pješački most']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '93c01db5-3dbc-57cf-b377-c800f6706413', '1d0c5881-ccb7-59d8-8207-d8c5e9f89386', 'multiple_choice', 'Що означає «grana»?', 'гілка', '["захищений; заповідний", "гілка", "купатися заборонено", "природа"]'::jsonb, 'grana');
  perform pg_temp.swap_ex(v_lesson, 'e93aec2b-a0a0-58e4-8274-ed28106c7cc7', 'e77b14fb-1723-5321-898a-379f5ec26d2d', 'multiple_choice', 'Що означає «potok»?', 'струмок', '["природний парк", "купатися заборонено", "струмок", "дерево"]'::jsonb, 'potok');
  perform pg_temp.swap_ex(v_lesson, '41d4d6b1-0b40-5812-802a-6a62fb421aae', '04bbfbdb-38bb-5672-a33c-5d86fe0e30d1', 'multiple_choice', 'Як хорватською «бірюзовий»?', 'tirkizan', '["mahovina", "šuma", "drvo", "tirkizan"]'::jsonb, 'tirkizan');
  perform pg_temp.swap_ex(v_lesson, '3fa4a485-e298-583b-ba87-fbf070dc9b05', '47063ebd-4a93-5bfb-b990-fedf376d36bf', 'type_answer', 'Напишіть хорватською: «квітка»', 'cvijet', null, 'cvijet');
end $$;

do $$
declare v_lesson constant uuid := '88e6f563-29dd-5e5d-865b-67fa47474b07';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 93: Дикі тварини', array['jež', 'šišmiš', 'roda', 'žaba']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '82c7a174-c672-53d5-94aa-c989f6277d63', 'f429a680-ff48-55c1-923c-708852fa70b5', 'multiple_choice', 'Що означає «šišmiš»?', 'кажан', '["жаба", "чайка", "білка", "кажан"]'::jsonb, 'šišmiš');
  perform pg_temp.swap_ex(v_lesson, '6b656506-31a6-5287-b3d1-b31784de64e2', 'adae07c7-f321-5692-925c-9c0c08394266', 'type_answer', 'Напишіть хорватською: «їжак»', 'jež', null, 'jež');
end $$;

-- 4. Самоперевірка
do $$
begin
  if exists (select 1 from (values ('08e31e8b-f8f7-5a80-89ed-093bc68dae03'::uuid, 18), ('b6859b5e-db71-543a-8d05-db9b43811d8a'::uuid, 20), ('878c0712-e4e5-5a7d-aab5-510c781da0c7'::uuid, 20), ('431b51ad-baa3-5387-94ac-a7273fdb9263'::uuid, 20), ('123e68fa-291f-5ad6-8403-51db7020d641'::uuid, 20), ('247c3445-6ba3-50f0-a441-9073d6734451'::uuid, 20), ('293af384-4ee2-5746-80a8-e8ffdc7009bc'::uuid, 20), ('d5dee6c5-f510-57b9-a1ed-4b0a60e8e09a'::uuid, 20), ('0df023bb-17fb-5006-91bf-3b911dd30295'::uuid, 20), ('4bcf3852-7d28-5ceb-80ca-1870222d6834'::uuid, 20), ('692e9310-7a5b-5adf-9f0a-a66b72fc5459'::uuid, 20), ('6df343ef-4a40-5dfb-9100-7ab47fb1667d'::uuid, 18), ('fac55dd6-0020-5997-8461-45ee2f94d3c5'::uuid, 20), ('3ed8282d-b9fa-5151-b184-73fd352f8ba7'::uuid, 20), ('dde31f54-28b8-505b-aba6-3e578601fccb'::uuid, 20), ('1c16ceee-5f42-536a-98b4-7dcabaa3be6d'::uuid, 20), ('e61e3942-cd86-5f75-9eb5-d878242125bf'::uuid, 20), ('631c7f59-de43-5081-adb7-77bdf23ce805'::uuid, 20), ('3f440ad8-f057-5898-b773-6aa8816fa8a3'::uuid, 20), ('ec1b7982-c092-5504-a233-4162f92f512a'::uuid, 20), ('0d0547ed-c0ef-53bd-bfe4-c482c84c40f4'::uuid, 20), ('0cb42e87-0ece-5e12-a07c-05cb5c370157'::uuid, 20), ('373074e1-3c4b-5d0f-a4f3-3ed06e0904f2'::uuid, 20), ('8633c234-d638-57f1-ad92-1c78be43fb07'::uuid, 20), ('9a44edc5-7e46-5377-bfcb-20cd93ac333b'::uuid, 20), ('71ab330d-abbe-57a7-870e-77e59daf3627'::uuid, 20), ('84a20a00-701a-5ce5-a3c8-fca72986f912'::uuid, 20), ('88e6f563-29dd-5e5d-865b-67fa47474b07'::uuid, 20)) t(id, n)
              where (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'lexeme') <> t.n
                 or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'exercise' and li.required) <> 15) then
    raise exception 'Кількість слів або вправ в уроках не та, що очікувалась';
  end if;
  if (select count(*) from public.lexemes where source = 'claude_vocab_a1_to20_m08_m10' and status = 'PUBLISHED' and cefr = 'A1') < 139 then
    raise exception 'Не всі нові слова додано';
  end if;
  raise notice 'Готово: 20261222_vocab_a1_to20_m08_m10.sql — уроків 28, слів 175 (нових 139), вправ 91';
end $$;

commit;

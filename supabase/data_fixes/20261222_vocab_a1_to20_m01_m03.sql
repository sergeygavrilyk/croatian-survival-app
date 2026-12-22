-- =====================================================================
-- Нові слова в 25 уроках A1.1–A1.3 (до 20 на урок) · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_vocab_a1_to20.py (не редагуйте вручну).
--   * 90 нових слів і 17 наявних, яких не було в уроках; слова — у кінець списку уроку.
--   * 58 вправ — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії уроків і слів — у content_versions. Прогрес користувачів не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261222_vocab_a1_to20_m01_m03.sql — …».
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
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = p_lesson and change_reason = 'vocab_a1_to20 m01–m03: стара версія') then
    return false;
  end if;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         'vocab_a1_to20 m01–m03: стара версія'
    from public.lessons l where l.id = p_lesson;
  select max(order_index) into v_pos from public.lesson_items where lesson_id = p_lesson;
  foreach w in array p_words loop
    v_pos := v_pos + 1;
    insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', pg_temp.lex(w), v_pos, 'vocabulary');
  end loop;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', p_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb,
          'vocab_a1_to20 m01–m03: нові слова й вправи на них. Бета, потрібна перевірка носієм.');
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
select 'namjestiti krevet', 'namjestiti krevet', 'застелити ліжко', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Svako jutro prvo namjestim krevet."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'namjestiti krevet');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'četka za kosu', 'cetka za kosu', 'щітка для волосся', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Gdje je moja četka za kosu?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'četka za kosu');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'osušiti se', 'osusiti se', 'висохнути; обсушитися', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "sušiti se"}'::jsonb, '["Kosa mi se još nije osušila."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'osušiti se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zakopčati', 'zakopcati', 'застебнути', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "zakopčavati"}'::jsonb, '["Zakopčaj jaknu, vani je hladno."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zakopčati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'gel za kosu', 'gel za kosu', 'гель для волосся', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Marko svako jutro stavlja gel za kosu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'gel za kosu');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'njuška', 'njuska', 'морда, ніс (тварини)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Naš pas ima crnu njušku."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'njuška');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'linjati se', 'linjati se', 'линяти (про шерсть)', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Mačka se u proljeće jako linja."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'linjati se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'izlazak', 'izlazak', 'вихід (кудись увечері: у кафе, клуб)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Subotom navečer planiramo izlazak s prijateljima."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'izlazak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kuglanje', 'kuglanje', 'боулінг', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["U petak idemo na kuglanje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kuglanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'budan', 'budan', 'який не спить', 'adjective', 'A1', 'core', '{}'::jsonb, '["Jesi li još budna, Dašo?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'budan');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'spavanje', 'spavanje', 'сон, спання', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Osam sati spavanja mi je dovoljno."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'spavanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'rokovnik', 'rokovnik', 'щоденник (для планів і зустрічей)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Sve sastanke zapisujem u rokovnik."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'rokovnik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'užurban', 'uzurban', 'заклопотаний, який поспішає', 'adjective', 'A1', 'core', '{}'::jsonb, '["Ovaj tjedan sam stalno užurbana."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'užurban');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ionako', 'ionako', 'і так, і без того', 'adverb', 'A1', 'core', '{}'::jsonb, '["Ne žuri se, ionako kasnimo."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ionako');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pogotovo', 'pogotovo', 'особливо, тим паче', 'adverb', 'A1', 'core', '{}'::jsonb, '["Volim more, pogotovo ujutro."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pogotovo');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'hrenovka', 'hrenovka', 'сосиска (варена)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Djeca za doručak žele hrenovke i kruh."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'hrenovka');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'margarin', 'margarin', 'маргарин', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Umjesto maslaca imamo samo margarin."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'margarin');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'palačinka', 'palacinka', 'млинець', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Nedjeljom pečemo palačinke s pekmezom."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'palačinka');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kukuruzne pahuljice', 'kukuruzne pahuljice', 'кукурудзяні пластівці', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Jedem kukuruzne pahuljice s mlijekom."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kukuruzne pahuljice');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'musli', 'musli', 'мюслі', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Daša uvijek doručkuje musli s jogurtom."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'musli');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'omlet', 'omlet', 'омлет', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Želiš li omlet sa sirom?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'omlet');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'slanina', 'slanina', 'бекон; сало', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Jaja sa slaninom su moj omiljeni doručak."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'slanina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'samoposluga', 'samoposluga', 'магазин самообслуговування', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kupi kruh u samoposluzi na uglu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'samoposluga');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'artikl', 'artikl', 'товар (окрема позиція)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Ovaj artikl je danas na akciji."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'artikl');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'deklaracija', 'deklaracija', 'етикетка зі складом товару', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Na deklaraciji piše da ima šećera."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'deklaracija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kartica vjernosti', 'kartica vjernosti', 'картка постійного клієнта', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Imate li našu karticu vjernosti?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kartica vjernosti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'proizvođač', 'proizvodac', 'виробник', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Tko je proizvođač ovog sira?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'proizvođač');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kvasac', 'kvasac', 'дріжджі', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Za kruh trebam brašno i kvasac."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kvasac');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'dekagram', 'dekagram', 'десять грамів', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Dvadeset dekagrama sira, molim."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dekagram');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'špinat', 'spinat', 'шпинат', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Je li ovaj špinat domaći?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'špinat');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'cikla', 'cikla', 'буряк (столовий)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kupila sam ciklu za salatu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'cikla');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'marelica', 'marelica', 'абрикос', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kilogram marelica, molim vas."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'marelica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'malina', 'malina', 'малина', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Maline su ljeti najslađe."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'malina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kelj', 'kelj', 'савойська капуста', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Baka kuha varivo od kelja."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kelj');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'teletina', 'teletina', 'телятина', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Trebam pola kile teletine."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'teletina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pastrva', 'pastrva', 'форель', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Pastrva je slatkovodna riba."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pastrva');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'losos', 'losos', 'лосось', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Imate li svježeg lososa?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'losos');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kapučino', 'kapucino', 'капучино', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Jedan kapučino, molim."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array['italianism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kapučino');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'raženi kruh', 'razeni kruh', 'житній хліб', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Imate li još raženog kruha?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'raženi kruh');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'cijeđena naranča', 'cijedena naranca', 'свіжовичавлений апельсиновий сік', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Za mene cijeđenu naranču, molim."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'cijeđena naranča');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pekar', 'pekar', 'пекар', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Pekar počinje raditi u tri ujutro."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pekar');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pizza', 'pizza', 'піца', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Pizza je još vruća."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array['italianism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pizza');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'espresso', 'espresso', 'еспресо', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Poslije ručka uvijek popijem espresso."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array['italianism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'espresso');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'makijato', 'makijato', 'макіато (кава з краплею молока)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Daša pije makijato bez šećera."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array['italianism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'makijato');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'bageta', 'bageta', 'багет', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Uzmi jednu bagetu za sendviče."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bageta');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kava bez kofeina', 'kava bez kofeina', 'кава без кофеїну', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Imate li kavu bez kofeina?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kava bez kofeina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'termos', 'termos', 'термос', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Čaj je u termosu, još je topao."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'termos');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'cjedilo', 'cjedilo', 'друшляк, сито', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Tjesteninu ocijedi u cjedilu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'cjedilo');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'servirati', 'servirati', 'подавати (страву на стіл)', 'verb', 'A1', 'core', '{"aspect": "biasp"}'::jsonb, '["Juhu serviramo u dubokim tanjurima."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'servirati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prstohvat', 'prstohvat', 'щіпка (солі)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Na kraju dodaj prstohvat soli."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prstohvat');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pirjati', 'pirjati', 'тушкувати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Luk treba pirjati deset minuta."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pirjati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'umutiti', 'umutiti', 'збити (яйця, вершки)', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "mutiti"}'::jsonb, '["Prvo umuti tri jaja."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'umutiti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pileća juha', 'pileca juha', 'курячий суп', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Kad sam prehlađena, jedem pileću juhu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pileća juha');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'temeljac', 'temeljac', 'бульйон (основа для супу)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Dobar temeljac kuha se dva sata."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'temeljac');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kutlača', 'kutlaca', 'ополоник', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Uzmi kutlaču i nalij juhu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kutlača');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'lovorov list', 'lovorov list', 'лавровий лист', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["U juhu stavi jedan lovorov list."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lovorov list');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'poriluk', 'poriluk', 'цибуля-порей', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Nareži poriluk na kolutiće."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poriluk');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ječam', 'jecam', 'ячмінь; перлова крупа', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Ova juha je gusta jer ima ječma."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ječam');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'dječja stolica', 'djecja stolica', 'дитячий стілець', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Imate li dječju stolicu?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dječja stolica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'nepušački dio', 'nepusacki dio', 'зал для некурців', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Želimo stol u nepušačkom dijelu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nepušački dio');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'šank', 'sank', 'барна стійка', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Možemo pričekati za šankom."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array['germanism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'šank');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'posebna prilika', 'posebna prilika', 'особлива нагода', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Taj restoran je za posebne prilike."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'posebna prilika');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'lješnjak', 'ljesnjak', 'фундук', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Ovaj keks ima lješnjake."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lješnjak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'badem', 'badem', 'мигдаль', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Pijem mlijeko od badema."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'badem');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'soja', 'soja', 'соя', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Daša ne smije jesti soju."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'soja');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vegetarijanski', 'vegetarijanski', 'вегетаріанський', 'adjective', 'A1', 'core', '{}'::jsonb, '["Koja jela su vegetarijanska?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vegetarijanski');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'bez laktoze', 'bez laktoze', 'без лактози', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Imate li jogurt bez laktoze?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bez laktoze');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'alergen', 'alergen', 'алерген', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Popis alergena je na jelovniku."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'alergen');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'orašasti plodovi', 'orasasti plodovi', 'горіхи (усі види)', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Alergična sam na orašaste plodove."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'orašasti plodovi');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'sezam', 'sezam', 'кунжут', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Na pecivu ima sezama."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sezam');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'školjka', 'skoljka', 'мушля; молюск', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Ne jedem školjke jer sam alergičan."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'školjka');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'gulaš', 'gulas', 'гуляш', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Danas je na meniju gulaš s tjesteninom."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'gulaš');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'punjena paprika', 'punjena paprika', 'фарширований перець', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Mama je skuhala punjene paprike."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'punjena paprika');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'rižoto', 'rizoto', 'різото', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Naručila sam rižoto s gljivama."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array['italianism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'rižoto');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'lazanje', 'lazanje', 'лазанья', 'noun', 'A1', 'core', '{"gender": "f_pl"}'::jsonb, '["Lazanje su ostale od jučer."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array['italianism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lazanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'poslovni ručak', 'poslovni rucak', 'діловий обід', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Šef ima poslovni ručak u jedan."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poslovni ručak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kotlovina', 'kotlovina', 'котловина (м’ясо з овочами на великій пательні)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Za kraj sezone firma je napravila kotlovinu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kotlovina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'palenta', 'palenta', 'полента (кукурудзяна каша)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Uz gulaš najviše volim palentu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array['italianism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'palenta');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kariran', 'kariran', 'картатий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Sviđa mi se ova karirana košulja."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kariran');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'moda', 'moda', 'мода', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Moda me uopće ne zanima."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'moda');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'otmjen', 'otmjen', 'вишуканий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Večera je bila u otmjenom hotelu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'otmjen');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vesta', 'vesta', 'кофта (на ґудзиках)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Ponesi vestu, navečer je svježe."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vesta');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'biser', 'biser', 'перлина', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Baka mi je dala ogrlicu od bisera."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'biser');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'izdržljiv', 'izdrzljiv', 'витривалий, зносостійкий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Ove cipele su jako izdržljive."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'izdržljiv');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ekološki', 'ekoloski', 'екологічний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Kupujem ekološke proizvode."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ekološki');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'uvozni', 'uvozni', 'імпортний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Domaće jabuke su bolje od uvoznih."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'uvozni');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'defekt', 'defekt', 'дефект', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Hladnjak ima defekt i ne hladi dobro."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'defekt');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'servisni centar', 'servisni centar', 'сервісний центр', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Mobitel morate poslati u servisni centar."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'servisni centar');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vaučer', 'vaucer', 'ваучер', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Umjesto novca dobila sam vaučer."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vaučer');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'nekorišten', 'nekoristen', 'невикористаний, не вживаний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Vraćam nekorištenu torbu s etiketom."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nekorišten');

-- 2. Наявні слова, які тепер учать в A1: рівень A1; у частини приклад був не реченням. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset('[{"lemma": "bar", "example": null}, {"lemma": "dnevni raspored", "example": "Moj dnevni raspored je danas pun."}, {"lemma": "gostionica", "example": "U ovoj gostionici kuhaju domaća jela."}, {"lemma": "kavana", "example": "Nađimo se u kavani na trgu."}, {"lemma": "kuharica", "example": "Ovaj recept je iz bakine kuharice."}, {"lemma": "kupnja", "example": null}, {"lemma": "neobičan", "example": null}, {"lemma": "odmoriti se", "example": null}, {"lemma": "pizzerija", "example": "Večeras idemo u pizzeriju."}, {"lemma": "plaćanje", "example": null}, {"lemma": "praktičan", "example": null}, {"lemma": "prespavati", "example": null}, {"lemma": "restoran brze hrane", "example": "Djeca žele ručati u restoranu brze hrane."}, {"lemma": "roba", "example": null}, {"lemma": "svejedno", "example": null}, {"lemma": "toaletni papir", "example": null}, {"lemma": "u principu", "example": null}]'::jsonb) as t(lemma text, example text) loop
    v_id := pg_temp.lex(r.lemma);
    if exists (select 1 from public.lexemes where id = v_id and cefr = 'A1' and (r.example is null or examples = jsonb_build_array(r.example))) then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), 'vocab_a1_to20 m01–m03: рівень A1 / приклад — стара версія' from public.lexemes l where l.id = v_id;
    update public.lexemes set cefr = 'A1', examples = case when r.example is null then examples else jsonb_build_array(r.example) end,
           version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;

-- 3. Уроки
do $$
declare v_lesson constant uuid := '4bf48151-be83-5108-bc92-645c0603a1a3';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 1: Мій звичайний день', array['namjestiti krevet']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '3012bcab-85cb-5c49-8208-2dcb087d815a', 'fa26582a-71a9-574a-8e17-08f7867ae099', 'multiple_choice', 'Що означає «namjestiti krevet»?', 'застелити ліжко', '["застелити ліжко", "приходити", "повертатися", "прокинутися"]'::jsonb, 'namjestiti krevet');
end $$;

do $$
declare v_lesson constant uuid := '54f17cf7-3c17-5978-b400-b6b6888c9f84';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 2: Збираємося зранку', array['četka za kosu', 'osušiti se', 'zakopčati', 'gel za kosu']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '6f4c797c-a031-513d-90e0-168a7235d5fc', 'c62f415c-ac02-59d3-9d57-7f064ef61f4f', 'multiple_choice', 'Що означає «gel za kosu»?', 'гель для волосся', '["гель для волосся", "зубна паста", "готовий", "чистити зуби"]'::jsonb, 'gel za kosu');
  perform pg_temp.swap_ex(v_lesson, 'd5430efe-0a2c-5905-840f-8950a148c002', '5e4b9d68-60d9-5785-843f-82261dd1232f', 'type_answer', 'Напишіть хорватською: «застебнути»', 'zakopčati', null, 'zakopčati');
end $$;

do $$
declare v_lesson constant uuid := '1968c7d5-4e3a-5b1e-92f6-88df711e9c54';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 6: Догляд за улюбленцем', array['njuška', 'linjati se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '410158be-47fe-562c-87c0-cea765f2d459', '99380aff-be4c-5a98-8dd9-c4773d451b21', 'multiple_choice', 'Що означає «njuška»?', 'морда, ніс (тварини)', '["морда, ніс (тварини)", "вивести собаку (на прогулянку)", "клітка", "мисочка"]'::jsonb, 'njuška');
end $$;

do $$
declare v_lesson constant uuid := '458b73de-d6b3-5bd3-98ad-c243a2fff03f';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 7: Вихідні', array['izlazak', 'kuglanje', 'odmoriti se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '80a02536-20eb-58a2-9799-6d287d147bda', '96b12929-219f-55d5-a925-7a1a88dc6fb4', 'multiple_choice', 'Що означає «izlazak»?', 'вихід (кудись увечері: у кафе, клуб)', '["село", "гриль; барбекю", "вихід (кудись увечері: у кафе, клуб)", "відпочити"]'::jsonb, 'izlazak');
  perform pg_temp.swap_ex(v_lesson, '160f904d-ec3b-5993-b99a-a27eab034274', '253cffe0-edfe-565d-aa5a-aecee6669da1', 'type_answer', 'Напишіть хорватською: «боулінг»', 'kuglanje', null, 'kuglanje');
end $$;

do $$
declare v_lesson constant uuid := '63a4a6d8-1cae-5e0e-90ff-98efcfe8b4c7';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 8: Сон і відпочинок', array['budan', 'spavanje', 'prespavati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '099ab5de-ab72-5d3f-9fab-92f1d0814f9e', '61d44d38-2bb6-5c12-8e06-bcad26c2c66c', 'multiple_choice', 'Що означає «budan»?', 'який не спить', '["заснути", "який не спить", "виснажений", "дрімати"]'::jsonb, 'budan');
  perform pg_temp.swap_ex(v_lesson, '26f91c8f-9529-51d0-a23c-e3fa62881d17', '02717af6-d54f-54e5-9561-c01bf9dddbb6', 'multiple_choice', 'Що означає «prespavati»?', 'переночувати', '["нічний кошмар", "переночувати", "дрімати", "піжама"]'::jsonb, 'prespavati');
end $$;

do $$
declare v_lesson constant uuid := '3365f423-e694-5b55-baa1-3205fba11aff';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 9: Мій тиждень', array['rokovnik', 'užurban', 'dnevni raspored']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '06fd09fa-0a64-537b-a7b1-5d1e3511e902', 'd26427ab-e2ca-5977-a5bb-9bfc22f0911a', 'multiple_choice', 'Що означає «užurban»?', 'заклопотаний, який поспішає', '["заклопотаний, який поспішає", "відкласти", "домовленість", "нагадування"]'::jsonb, 'užurban');
  perform pg_temp.swap_ex(v_lesson, 'e5d9bb8c-e24a-553d-b85c-ae938d76f44c', '5a79b7dc-4e64-51d6-8109-65bf4bf90054', 'multiple_choice', 'Як хорватською «щоденник (для планів і зустрічей)»?', 'rokovnik', '["prošli tjedan", "rokovnik", "dogovoriti se", "dnevni raspored"]'::jsonb, 'rokovnik');
end $$;

do $$
declare v_lesson constant uuid := 'ad0bc1f4-2808-5b24-969d-9da64d4a7a4d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 10: Корисні слова: навіть, саме, знову, ще не', array['ionako', 'pogotovo', 'svejedno', 'u principu']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'bf11aed8-7bc1-555e-b198-97787553ae9d', '9929cf97-cabc-529d-9912-bdafb766f7c3', 'multiple_choice', 'Що означає «pogotovo»?', 'особливо, тим паче', '["більше не; уже ні", "однаково / все одно", "особливо, тим паче", "майже; скоро"]'::jsonb, 'pogotovo');
  perform pg_temp.swap_ex(v_lesson, '6c1dce94-97e0-59a0-beb3-881bc34291f3', '921daea7-0a75-5d1e-aeec-c2d437a1b7f5', 'type_answer', 'Напишіть хорватською: «в принципі»', 'u principu', null, 'u principu');
end $$;

do $$
declare v_lesson constant uuid := 'bb7bc159-cb40-5a8a-91b7-c6da05c6342a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 11: Що на сніданок?', array['hrenovka', 'margarin', 'palačinka', 'kukuruzne pahuljice', 'musli', 'omlet', 'slanina']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '269d0eee-d520-5427-9d6d-ef06cd9db246', '0d656529-d1ce-53f5-bba6-b63412f368ab', 'multiple_choice', 'Що означає «slanina»?', 'бекон; сало', '["яєчня-бовтанка", "цільнозерновий", "бекон; сало", "сосиска (варена)"]'::jsonb, 'slanina');
  perform pg_temp.swap_ex(v_lesson, '51856c95-794b-5404-9251-1fedf5bccc54', 'ba8d4f36-3018-5d21-947b-c35694b24c36', 'multiple_choice', 'Що означає «kukuruzne pahuljice»?', 'кукурудзяні пластівці', '["кукурудзяні пластівці", "бекон; сало", "варене яйце", "сметана; вершки"]'::jsonb, 'kukuruzne pahuljice');
  perform pg_temp.swap_ex(v_lesson, '50335ee0-162e-5f12-8e20-4ce28fce9f91', 'a9ab34e3-c728-5ca0-8f64-f28cea215c93', 'multiple_choice', 'Як хорватською «сосиска (варена)»?', 'hrenovka', '["hrenovka", "kuhano jaje", "čokoladni namaz", "palačinka"]'::jsonb, 'hrenovka');
  perform pg_temp.swap_ex(v_lesson, '53745f42-632a-5ad5-97fe-8aa34f8e58e2', '8d722964-7bac-5a49-b668-25795f4efbfc', 'type_answer', 'Напишіть хорватською: «омлет»', 'omlet', null, 'omlet');
end $$;

do $$
declare v_lesson constant uuid := '0c19643d-57ff-5030-820f-ba330833ea88';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 12: Список покупок у супермаркеті', array['samoposluga', 'artikl', 'deklaracija', 'kartica vjernosti', 'proizvođač', 'kvasac']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'ba65f6fa-52a0-5b06-9053-09cd488ccd93', 'e330a1da-977f-594c-b7f7-71ae67fe29a4', 'multiple_choice', 'Що означає «kartica vjernosti»?', 'картка постійного клієнта', '["товар (окрема позиція)", "картка постійного клієнта", "етикетка зі складом товару", "сіль"]'::jsonb, 'kartica vjernosti');
  perform pg_temp.swap_ex(v_lesson, '2c6431ab-e1ce-51fa-9ea3-4ff17c923bf6', 'be9da44a-56df-54d6-addf-01d8caa157e8', 'multiple_choice', 'Як хорватською «дріжджі»?', 'kvasac', '["kvasac", "sol", "proizvođač", "brašno"]'::jsonb, 'kvasac');
  perform pg_temp.swap_ex(v_lesson, '5391d05d-4835-5275-bbb0-47975379d7ae', '03357522-361f-5c94-a417-b280b779fbef', 'type_answer', 'Напишіть хорватською: «виробник»', 'proizvođač', null, 'proizvođač');
end $$;

do $$
declare v_lesson constant uuid := '46a89cf5-41e0-50a2-99b1-f4e66a5ff146';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 13: Ринок на тиждень: скільки чого?', array['dekagram', 'špinat', 'cikla', 'marelica', 'malina', 'kelj']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '3df15f23-19c5-5eb0-adf2-5353d87a5782', '1f7554ba-95c6-52fc-896f-a7a99679090e', 'multiple_choice', 'Що означає «cikla»?', 'буряк (столовий)', '["диня", "буряк (столовий)", "баклажан", "зелена цибуля"]'::jsonb, 'cikla');
  perform pg_temp.swap_ex(v_lesson, '8a6e4d41-ba1d-5c32-bb3f-05e751307e73', 'fe7c6927-1c30-5bba-967e-d26fa98695bd', 'multiple_choice', 'Як хорватською «абрикос»?', 'marelica', '["marelica", "tikvica", "dekagram", "cikla"]'::jsonb, 'marelica');
  perform pg_temp.swap_ex(v_lesson, '8c5a751a-3d2c-5973-9ddc-e4811d52f891', 'ba913978-3f62-5046-a435-7a562b92d360', 'type_answer', 'Напишіть хорватською: «малина»', 'malina', null, 'malina');
end $$;

do $$
declare v_lesson constant uuid := 'ae33e31a-f937-5305-908e-3d957df15f6a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 14: У м’ясника й на рибному ринку', array['teletina', 'pastrva', 'losos']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'd321f7cd-43ec-550c-844c-da61a30ff6c1', 'e33bff08-d99c-5814-9dbc-05e63bfa9c0e', 'multiple_choice', 'Що означає «pastrva»?', 'форель', '["хек", "ринок риби", "форель", "м’ясник"]'::jsonb, 'pastrva');
  perform pg_temp.swap_ex(v_lesson, 'a79939bb-2553-571e-9ac6-8c01b36efd4a', '45c22398-4acd-5136-8a48-730c68991ea4', 'type_answer', 'Напишіть хорватською: «телятина»', 'teletina', null, 'teletina');
end $$;

do $$
declare v_lesson constant uuid := '1e8c2d0e-28f6-5873-aa9f-5d0ad2567fb8';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 15: У кафе й пекарні', array['kapučino', 'raženi kruh', 'cijeđena naranča', 'pekar', 'pizza', 'espresso', 'makijato', 'bageta', 'kava bez kofeina', 'kavana']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '4bd41e6e-0702-5edc-a439-146d78f5b64b', '5fd244fb-dce3-5b4d-80bb-d809687cff0b', 'multiple_choice', 'Що означає «kavana»?', 'кав''ярня', '["пекар", "пончик", "кава з собою", "кав''ярня"]'::jsonb, 'kavana');
  perform pg_temp.swap_ex(v_lesson, 'cce0c029-b3dd-5ce8-a6a8-b16089331ce0', 'd287695b-f0b9-5703-ad1f-ef593847fd7e', 'multiple_choice', 'Що означає «raženi kruh»?', 'житній хліб', '["житній хліб", "свіжовичавлений апельсиновий сік", "кава без кофеїну", "кав''ярня"]'::jsonb, 'raženi kruh');
  perform pg_temp.swap_ex(v_lesson, '69823502-de5d-5526-8be8-adc4f8518fd6', '331d7e51-ae73-59b0-ad8a-4d3df786cd78', 'multiple_choice', 'Як хорватською «багет»?', 'bageta', '["kapučino", "krafna", "kavana", "bageta"]'::jsonb, 'bageta');
  perform pg_temp.swap_ex(v_lesson, '6edb4028-105a-5e44-8d94-9608da08537a', 'd249c5b5-1686-5423-853f-dc8d60fb6e0e', 'type_answer', 'Напишіть хорватською: «пекар»', 'pekar', null, 'pekar');
end $$;

do $$
declare v_lesson constant uuid := '213ab10f-63a4-5e1c-8b2e-156c433de874';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 16: Посуд і сервірування', array['termos', 'cjedilo', 'servirati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '6633c262-eb8d-5ec0-947a-39d2c92724ab', '583ac6a5-5b73-55c2-932e-583ee5a37915', 'multiple_choice', 'Що означає «cjedilo»?', 'друшляк, сито', '["прибрати зі столу", "накрити на стіл", "таця", "друшляк, сито"]'::jsonb, 'cjedilo');
  perform pg_temp.swap_ex(v_lesson, 'b18345b7-f7c5-582b-a03b-36260bbc34fc', 'ce53f29d-841e-5772-9f4e-edeb3584c27c', 'type_answer', 'Напишіть хорватською: «термос»', 'termos', null, 'termos');
end $$;

do $$
declare v_lesson constant uuid := '3e652232-866b-5edf-ac05-d61ee7a325fe';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 17: Готуємо вдома: рецепт', array['prstohvat', 'pirjati', 'umutiti', 'kuharica']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'da23e2ea-0671-542b-ac9f-55985f56f17e', 'cf9f5e84-ba4a-5783-8cf6-08f34cc08cc2', 'multiple_choice', 'Що означає «pirjati»?', 'тушкувати', '["збити (яйця, вершки)", "пекти; запікати", "щіпка (солі)", "тушкувати"]'::jsonb, 'pirjati');
  perform pg_temp.swap_ex(v_lesson, '80f7cec1-7846-54eb-964a-3144e1ebd219', '5c873c1d-41bb-51e0-bcfc-ce37ea8fd05c', 'type_answer', 'Напишіть хорватською: «збити (яйця, вершки)»', 'umutiti', null, 'umutiti');
end $$;

do $$
declare v_lesson constant uuid := '17fcd38a-e295-5849-9ba3-1ef240c6be78';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 18: Готуємо суп', array['pileća juha', 'temeljac', 'kutlača', 'lovorov list', 'poriluk', 'ječam']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '1ecd24dc-fe8e-5bdb-b75c-605ebe07269a', '7d5bdd03-58f2-59e3-a1a7-98b5cc61c667', 'multiple_choice', 'Що означає «kutlača»?', 'ополоник', '["кришка", "гарячий", "прокип’ятити; прокипіти", "ополоник"]'::jsonb, 'kutlača');
  perform pg_temp.swap_ex(v_lesson, '43a844bc-714b-5093-995e-2f8dbf5cf7bd', 'f3bd921e-4fcb-5994-8314-bdd89203c07c', 'multiple_choice', 'Як хорватською «лавровий лист»?', 'lovorov list', '["lonac", "lovorov list", "kuhati", "zakuhati"]'::jsonb, 'lovorov list');
  perform pg_temp.swap_ex(v_lesson, '405c32bf-375a-5e9b-a1a8-5048f89f60bc', '3a4a1cce-2c19-59a2-b7f2-28cdbb772f74', 'type_answer', 'Напишіть хорватською: «цибуля-порей»', 'poriluk', null, 'poriluk');
end $$;

do $$
declare v_lesson constant uuid := '5e4a1c56-3931-58bb-81af-cb598966da77';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 19: Столик на двох: бронювання', array['dječja stolica', 'nepušački dio', 'šank', 'posebna prilika', 'gostionica', 'pizzerija', 'restoran brze hrane', 'bar']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '95695755-6633-5fc5-93ef-55c1f6579965', 'dc191b0d-a42d-541f-b40e-0c48e378a84a', 'multiple_choice', 'Що означає «dječja stolica»?', 'дитячий стілець', '["заздалегідь, наперед", "дитячий стілець", "на скільки осіб", "вільний столик"]'::jsonb, 'dječja stolica');
  perform pg_temp.swap_ex(v_lesson, '262f7283-ef99-5ca2-bdbd-b52d64409137', '045e99d1-44af-5775-b56b-1c92ac08364d', 'multiple_choice', 'Що означає «nepušački dio»?', 'зал для некурців', '["зал для некурців", "корчма", "на ім’я", "бар; кафе"]'::jsonb, 'nepušački dio');
  perform pg_temp.swap_ex(v_lesson, 'd1026f66-2066-588d-8499-a43030282dcb', 'f4dda3ec-3165-5f73-a4e5-70edd907e3f6', 'multiple_choice', 'Як хорватською «барна стійка»?', 'šank', '["stol uz prozor", "šank", "dječja stolica", "gostionica"]'::jsonb, 'šank');
  perform pg_temp.swap_ex(v_lesson, '49e6b37c-9ce5-5f81-a0b7-e2309e130f6b', 'ddf68653-883f-507d-9239-2f82d2babe0c', 'type_answer', 'Напишіть хорватською: «піцерія»', 'pizzerija', null, 'pizzerija');
end $$;

do $$
declare v_lesson constant uuid := '6af82dd3-beb1-54cf-9c1b-44ec3cb12a35';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 20: Алергія і смаки', array['lješnjak', 'badem', 'soja', 'vegetarijanski', 'bez laktoze', 'alergen', 'orašasti plodovi', 'sezam', 'školjka']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '1c21b8a8-c81c-5ddd-8a94-657fbe894e2a', 'ca724854-bcb7-5d84-9829-cd1fff87a09e', 'multiple_choice', 'Що означає «lješnjak»?', 'фундук', '["я не переношу, мені не підходить", "фундук", "без лактози", "арахіс"]'::jsonb, 'lješnjak');
  perform pg_temp.swap_ex(v_lesson, '1f9de690-a947-5bae-92b9-71cebef680ff', '381ed80a-c511-563d-a22b-05fcf8c496c4', 'multiple_choice', 'Що означає «orašasti plodovi»?', 'горіхи (усі види)', '["алерген", "горіхи (усі види)", "без глютену", "фундук"]'::jsonb, 'orašasti plodovi');
  perform pg_temp.swap_ex(v_lesson, 'bd2620ad-ae30-574f-a321-d10355bccfd7', 'c898c51b-ca7c-5a23-9d75-eb798222096d', 'multiple_choice', 'Як хорватською «мигдаль»?', 'badem', '["bljutav", "vegetarijanski", "badem", "netolerancija"]'::jsonb, 'badem');
  perform pg_temp.swap_ex(v_lesson, '839f2b7e-9136-5c0f-b05e-7f152f15679a', '21afa8d1-64f4-5225-b78b-93a293a235db', 'type_answer', 'Напишіть хорватською: «кунжут»', 'sezam', null, 'sezam');
end $$;

do $$
declare v_lesson constant uuid := '2c192d05-f259-53b6-a6ec-55ebfb25ec01';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 21: Обід на роботі', array['gulaš', 'punjena paprika', 'rižoto', 'lazanje', 'poslovni ručak', 'kotlovina', 'palenta']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'b6d1b6fb-cccd-52dc-8047-0786a7363ee6', '685d3022-1608-53b2-ac25-2b95bc3541bb', 'multiple_choice', 'Що означає «punjena paprika»?', 'фарширований перець', '["ланч-бокс, контейнер для обіду", "у паніровці", "підігріти", "фарширований перець"]'::jsonb, 'punjena paprika');
  perform pg_temp.swap_ex(v_lesson, 'b42f860d-98e7-548d-81f2-0ed9ad57ecc4', '39c35d66-840a-5999-b816-3450b3b264ab', 'multiple_choice', 'Що означає «poslovni ručak»?', 'діловий обід', '["у паніровці", "діловий обід", "перекус / пізній сніданок", "доставка їжі"]'::jsonb, 'poslovni ručak');
  perform pg_temp.swap_ex(v_lesson, 'c8bfb3cc-5c2c-5115-8b61-79a3353de699', '99aa7bec-61e0-51ca-a07a-dae2d5dc6646', 'multiple_choice', 'Як хорватською «гуляш»?', 'gulaš', '["gulaš", "dnevni meni", "podgrijati", "pire"]'::jsonb, 'gulaš');
  perform pg_temp.swap_ex(v_lesson, '494f1869-30fd-5f7c-8fbf-17e9ddad0a49', '51f1d838-ca87-5ef5-9911-dca28d90a469', 'type_answer', 'Напишіть хорватською: «полента (кукурудзяна каша)»', 'palenta', null, 'palenta');
end $$;

do $$
declare v_lesson constant uuid := '9a979d32-2f4b-5127-bc22-7292763c7de4';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 22: Подобається чи ні?', array['kariran', 'moda', 'otmjen', 'neobičan']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '064b550c-0cef-5383-8eba-95f1fd7cb72f', '9b14c09d-d2d8-550a-918f-c3f8f5a74c5b', 'multiple_choice', 'Що означає «kariran»?', 'картатий', '["віддавати перевагу", "жахливий", "старомодний", "картатий"]'::jsonb, 'kariran');
  perform pg_temp.swap_ex(v_lesson, 'b9ed1c9e-9713-5378-af34-24b2782aef49', 'e3cc5dad-2928-51ce-aaee-23135303c092', 'type_answer', 'Напишіть хорватською: «незвичайний»', 'neobičan', null, 'neobičan');
end $$;

do $$
declare v_lesson constant uuid := 'c8297811-44ed-55a2-8cb5-d1bd9b8a6a73';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 23: Одяг на сезон', array['vesta']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'b9862aaa-95be-5ae0-bebf-245c07b6cef0', '4456bedb-3163-55bf-9701-991d4952d93b', 'multiple_choice', 'Що означає «vesta»?', 'кофта (на ґудзиках)', '["купальник", "зимовий", "бавовна", "кофта (на ґудзиках)"]'::jsonb, 'vesta');
end $$;

do $$
declare v_lesson constant uuid := '9ba8e62a-83fd-5b08-9e01-760bc0f7219f';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 25: Дрогерія й косметика', array['toaletni papir']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '71bde360-fb2b-54a9-bbce-cd54375dde6a', '43a716ac-5feb-5cb9-88cd-06854d80b7b3', 'multiple_choice', 'Що означає «toaletni papir»?', 'туалетний папір', '["крем", "туалетний папір", "чутливий", "лак для нігтів"]'::jsonb, 'toaletni papir');
end $$;

do $$
declare v_lesson constant uuid := '86d268a5-7193-53c5-955b-cf6cc69116f1';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 26: Прикраси й подарунки', array['biser']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '543d500a-61b6-5e19-9316-cc517e20bef9', '6fc36958-8b95-51bd-94d2-d1dab2ae9b6f', 'multiple_choice', 'Що означає «biser»?', 'перлина', '["перлина", "браслет", "золото", "подарунок"]'::jsonb, 'biser');
end $$;

do $$
declare v_lesson constant uuid := '7042ff57-9a20-514a-ab80-71b6f63579f7';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 27: Яка краща? Порівнюємо товари', array['izdržljiv', 'ekološki', 'uvozni', 'praktičan']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '6ec18dd1-aded-57ae-af06-e1c8720f6eee', 'b26a5ed3-0e45-588a-abcd-fff6392319bc', 'multiple_choice', 'Що означає «izdržljiv»?', 'витривалий, зносостійкий', '["обрати", "імпортний", "практичний", "витривалий, зносостійкий"]'::jsonb, 'izdržljiv');
  perform pg_temp.swap_ex(v_lesson, '56042d51-86d3-5f57-8d6d-1ead86f9d74b', '68219217-3af2-563a-9367-3b19f0572c2e', 'type_answer', 'Напишіть хорватською: «практичний»', 'praktičan', null, 'praktičan');
end $$;

do $$
declare v_lesson constant uuid := '6a7b0f42-510b-521e-9cc0-f77b2659d838';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 28: Повернення товару', array['defekt', 'servisni centar', 'vaučer', 'nekorišten', 'roba']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '5c962e17-70db-52f3-9e00-e2fc4ecc62b4', 'b8c2b2a9-39dd-59b3-99bb-bd18f4d30d12', 'multiple_choice', 'Що означає «roba»?', 'товар', '["дірка, отвір", "товар", "інструкції", "етикетка, бирка"]'::jsonb, 'roba');
  perform pg_temp.swap_ex(v_lesson, '33395943-4204-52d9-8d00-24d4bc57a5c3', 'c90c35d0-491d-5895-bbeb-284e8874f0ea', 'multiple_choice', 'Як хорватською «сервісний центр»?', 'servisni centar', '["vaučer", "služba za korisnike", "servisni centar", "defekt"]'::jsonb, 'servisni centar');
  perform pg_temp.swap_ex(v_lesson, '51b93bdf-25cb-56da-b6e7-335c0a59ad67', 'a4730a4c-5495-5eb5-96f8-4dbff668224b', 'type_answer', 'Напишіть хорватською: «невикористаний, не вживаний»', 'nekorišten', null, 'nekorišten');
end $$;

do $$
declare v_lesson constant uuid := '91d4c9b3-c9a8-5e94-8691-6683835c375b';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 29: Покупки в інтернеті', array['plaćanje', 'kupnja']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'f3819c43-b99b-5ffb-a0f8-3582d9085221', '7bfa15a5-9a56-533f-8607-570a21971efc', 'multiple_choice', 'Що означає «kupnja»?', 'покупка', '["додати в кошик", "покупка", "безкоштовна доставка", "поштове відправлення"]'::jsonb, 'kupnja');
end $$;

-- 4. Самоперевірка
do $$
begin
  if exists (select 1 from (values ('4bf48151-be83-5108-bc92-645c0603a1a3'::uuid, 20), ('54f17cf7-3c17-5978-b400-b6b6888c9f84'::uuid, 20), ('1968c7d5-4e3a-5b1e-92f6-88df711e9c54'::uuid, 17), ('458b73de-d6b3-5bd3-98ad-c243a2fff03f'::uuid, 20), ('63a4a6d8-1cae-5e0e-90ff-98efcfe8b4c7'::uuid, 20), ('3365f423-e694-5b55-baa1-3205fba11aff'::uuid, 18), ('ad0bc1f4-2808-5b24-969d-9da64d4a7a4d'::uuid, 20), ('bb7bc159-cb40-5a8a-91b7-c6da05c6342a'::uuid, 20), ('0c19643d-57ff-5030-820f-ba330833ea88'::uuid, 20), ('46a89cf5-41e0-50a2-99b1-f4e66a5ff146'::uuid, 20), ('ae33e31a-f937-5305-908e-3d957df15f6a'::uuid, 20), ('1e8c2d0e-28f6-5873-aa9f-5d0ad2567fb8'::uuid, 20), ('213ab10f-63a4-5e1c-8b2e-156c433de874'::uuid, 20), ('3e652232-866b-5edf-ac05-d61ee7a325fe'::uuid, 20), ('17fcd38a-e295-5849-9ba3-1ef240c6be78'::uuid, 19), ('5e4a1c56-3931-58bb-81af-cb598966da77'::uuid, 20), ('6af82dd3-beb1-54cf-9c1b-44ec3cb12a35'::uuid, 20), ('2c192d05-f259-53b6-a6ec-55ebfb25ec01'::uuid, 20), ('9a979d32-2f4b-5127-bc22-7292763c7de4'::uuid, 20), ('c8297811-44ed-55a2-8cb5-d1bd9b8a6a73'::uuid, 20), ('9ba8e62a-83fd-5b08-9e01-760bc0f7219f'::uuid, 20), ('86d268a5-7193-53c5-955b-cf6cc69116f1'::uuid, 20), ('7042ff57-9a20-514a-ab80-71b6f63579f7'::uuid, 20), ('6a7b0f42-510b-521e-9cc0-f77b2659d838'::uuid, 19), ('91d4c9b3-c9a8-5e94-8691-6683835c375b'::uuid, 19)) t(id, n)
              where (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'lexeme') <> t.n
                 or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'exercise' and li.required) <> 15) then
    raise exception 'Кількість слів або вправ в уроках не та, що очікувалась';
  end if;
  if (select count(*) from public.lexemes where source = 'claude_vocab_a1_to20' and status = 'PUBLISHED' and cefr = 'A1') < 90 then
    raise exception 'Не всі нові слова додано';
  end if;
  raise notice 'Готово: 20261222_vocab_a1_to20_m01_m03.sql — уроків 25, слів 107 (нових 90), вправ 58';
end $$;

commit;

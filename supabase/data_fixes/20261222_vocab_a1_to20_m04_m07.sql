-- =====================================================================
-- Нові слова в 35 уроках A1.4–A1.7 (до 20 на урок) · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_vocab_a1_to20.py m04_m07 (не редагуйте вручну).
--   * 129 нових слів і 42 наявних, яких не було в уроках; слова — у кінець списку уроку.
--   * 95 вправ — нові на місці старих того самого виду; у кожному уроці, як і було, 15 обов'язкових.
--   * Нічого не видаляється: старі вправи — DEPRECATED, старі версії уроків і слів — у content_versions. Прогрес користувачів не змінюється.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261222_vocab_a1_to20_m04_m07.sql — …».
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
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = p_lesson and change_reason = 'vocab_a1_to20 m04–m07: стара версія') then
    return false;
  end if;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         'vocab_a1_to20 m04–m07: стара версія'
    from public.lessons l where l.id = p_lesson;
  select max(order_index) into v_pos from public.lesson_items where lesson_id = p_lesson;
  foreach w in array p_words loop
    v_pos := v_pos + 1;
    insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', pg_temp.lex(w), v_pos, 'vocabulary');
  end loop;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', p_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb,
          'vocab_a1_to20 m04–m07: нові слова й вправи на них. Бета, потрібна перевірка носієм.');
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
select 'odavde', 'odavde', 'звідси', 'adverb', 'A1', 'core', '{}'::jsonb, '["Odavde do plaže ima deset minuta."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'odavde');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'odande', 'odande', 'звідти', 'adverb', 'A1', 'core', '{}'::jsonb, '["Vraćamo se odande u nedjelju."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'odande');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'onamo', 'onamo', 'туди', 'adverb', 'A1', 'core', '{}'::jsonb, '["Ne idi onamo, tamo je zatvoreno."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'onamo');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'izvana', 'izvana', 'ззовні', 'adverb', 'A1', 'core', '{}'::jsonb, '["Kuća je izvana lijepa, ali je stara."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'izvana');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'iznutra', 'iznutra', 'зсередини', 'adverb', 'A1', 'core', '{}'::jsonb, '["Vrata su zaključana iznutra."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'iznutra');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'nagore', 'nagore', 'вгору', 'adverb', 'A1', 'core', '{}'::jsonb, '["Ove stepenice vode nagore."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nagore');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'nadolje', 'nadolje', 'вниз', 'adverb', 'A1', 'core', '{}'::jsonb, '["Pogledaj nadolje, vidi se more."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nadolje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'rukohvat', 'rukohvat', 'поручень', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Drži rukohvat dok tramvaj vozi."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'rukohvat');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'držati se', 'drzati se', 'триматися', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Drži se, autobus naglo koči!"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'držati se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'sići', 'sici', 'вийти (з транспорту); спуститися', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "silaziti"}'::jsonb, '["Moramo sići na idućoj stanici."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sići');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'silaziti', 'silaziti', 'виходити (з транспорту); спускатися', 'verb', 'A1', 'core', '{"aspect": "ipfv", "pair": "sići"}'::jsonb, '["Silazite li na sljedećoj stanici?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'silaziti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prigradski vlak', 'prigradski vlak', 'приміський поїзд', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Prigradski vlak vozi svakih pola sata."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prigradski vlak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pruga', 'pruga', 'залізнична лінія', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Živimo blizu pruge i čujemo vlakove."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pruga');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'tračnice', 'tracnice', 'рейки', 'noun', 'A1', 'core', '{"gender": "f_pl"}'::jsonb, '["Ne hodaj po tračnicama!"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'tračnice');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'lokomotiva', 'lokomotiva', 'локомотив', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Dijete želi vidjeti lokomotivu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lokomotiva');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'spavaća kola', 'spavaca kola', 'спальний вагон', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Rezervirali smo spavaća kola do Splita."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'spavaća kola');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prijevoznik', 'prijevoznik', 'перевізник', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Koji prijevoznik vozi do Zadra?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prijevoznik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'polazište', 'polaziste', 'пункт відправлення', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Polazište je Zagreb, a odredište Split."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'polazište');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'povratak', 'povratak', 'повернення (додому)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Povratak kući planiramo u nedjelju."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'povratak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'naslon', 'naslon', 'спинка (сидіння)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Mogu li spustiti naslon?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'naslon');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'taksi stajalište', 'taksi stajaliste', 'стоянка таксі', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Gdje je najbliže taksi stajalište?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'taksi stajalište');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'startna cijena', 'startna cijena', 'початкова ціна (в таксі)', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Kolika je startna cijena?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'startna cijena');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'noćna tarifa', 'nocna tarifa', 'нічний тариф', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Poslije deset vrijedi noćna tarifa."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'noćna tarifa');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prečac', 'precac', 'коротша дорога, навпростець', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Znam prečac do kolodvora."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prečac');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'brdski bicikl', 'brdski bicikl', 'гірський велосипед', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Za ovu stazu trebaš brdski bicikl."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'brdski bicikl');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'upravljač', 'upravljac', 'кермо (велосипеда, самоката)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Drži upravljač s obje ruke."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'upravljač');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'blatobran', 'blatobran', 'крило (велосипеда, авто)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Zadnji blatobran je slomljen."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'blatobran');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zračnica', 'zracnica', 'камера (колеса)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Moram promijeniti zračnicu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zračnica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'sajla', 'sajla', 'трос (гальма)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Pukla je sajla kočnice."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array['germanism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sajla');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'autopraonica', 'autopraonica', 'автомийка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Auto je prljav, idem u autopraonicu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'autopraonica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ulje za motor', 'ulje za motor', 'моторна олива', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Treba li doliti ulje za motor?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ulje za motor');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prestrojiti se', 'prestrojiti se', 'перелаштуватися (в інший ряд)', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Moraš se prestrojiti u desnu traku."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prestrojiti se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'razmak', 'razmak', 'дистанція, відстань (між авто)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Drži veći razmak, pada kiša."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'razmak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'jednosoban', 'jednosoban', 'однокімнатний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Tražimo jednosoban stan u centru."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'jednosoban');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'četverosoban', 'cetverosoban', 'чотирикімнатний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Četverosoban stan je prevelik za nas."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'četverosoban');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'opremljen', 'opremljen', 'обладнаний', 'adjective', 'A1', 'core', '{}'::jsonb, '["Kuhinja je potpuno opremljena."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'opremljen');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'nenamješten', 'nenamjesten', 'без меблів', 'adjective', 'A1', 'core', '{}'::jsonb, '["Stan se iznajmljuje nenamješten."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nenamješten');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prostran', 'prostran', 'просторий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Dnevni boravak je svijetao i prostran."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prostran');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'renoviran', 'renoviran', 'після ремонту, оновлений', 'adjective', 'A1', 'core', '{}'::jsonb, '["Kupaonica je renovirana prošle godine."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'renoviran');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'useljenje', 'useljenje', 'заселення, в’їзд', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Useljenje je moguće od prvog svibnja."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'useljenje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'drvored', 'drvored', 'ряд дерев (уздовж вулиці)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["U našoj ulici je lijep drvored."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'drvored');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'slijepa ulica', 'slijepa ulica', 'тупик', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Ne možeš dalje, ovo je slijepa ulica."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'slijepa ulica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'cipelarnik', 'cipelarnik', 'взуттєва шафка', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Stavi cipele u cipelarnik."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'cipelarnik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'bračni krevet', 'bracni krevet', 'двоспальне ліжко', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["U sobi je bračni krevet."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bračni krevet');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'krevet na kat', 'krevet na kat', 'двоярусне ліжко', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Djeca spavaju u krevetu na kat."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'krevet na kat');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'regal', 'regal', 'стелаж', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Knjige stoje na regalu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'regal');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vitrina', 'vitrina', 'скляна шафа, сервант', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Čaše su u vitrini."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vitrina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kamion', 'kamion', 'вантажівка', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Kamion dolazi u osam ujutro."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kamion');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'utovariti', 'utovariti', 'завантажити (речі в машину)', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Prvo ćemo utovariti ormar."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'utovariti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'istovariti', 'istovariti', 'вивантажити', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Možete li nam pomoći istovariti stvari?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'istovariti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zapakirati', 'zapakirati', 'запакувати (у коробки)', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "pakirati"}'::jsonb, '["Jesi li zapakirala knjige?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zapakirati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'mjehurasta folija', 'mjehurasta folija', 'плівка з бульбашками', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Zamotaj čaše u mjehurastu foliju."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mjehurasta folija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'teret', 'teret', 'вантаж; тягар', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Ovaj kombi može voziti tonu tereta."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'teret');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kilovatsat', 'kilovatsat', 'кіловат-година', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Koliko stoji jedan kilovatsat?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kilovatsat');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vodovod', 'vodovod', 'водопровід', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Vodovod nam šalje račun svaki mjesec."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vodovod');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'isključenje', 'iskljucenje', 'відключення', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Ako ne platite, slijedi isključenje struje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'isključenje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'dugovanje', 'dugovanje', 'заборгованість', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Imate dugovanje od trideset eura."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dugovanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kabelska televizija', 'kabelska televizija', 'кабельне телебачення', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Kabelska televizija je uključena u cijenu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kabelska televizija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prekidač', 'prekidac', 'вимикач', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Prekidač je pokraj vrata."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prekidač');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'cijev', 'cijev', 'труба', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Pukla je cijev ispod umivaonika."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'cijev');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'smrdjeti', 'smrdjeti', 'смердіти', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Odvod jako smrdi."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'smrdjeti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ventil', 'ventil', 'вентиль', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Zatvori ventil, voda curi!"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ventil');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pila', 'pila', 'пилка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Trebam pilu za drvo."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pila');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zalijepiti', 'zalijepiti', 'приклеїти; склеїти', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "lijepiti"}'::jsonb, '["Možeš li zalijepiti ovu pločicu?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zalijepiti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kvaka', 'kvaka', 'дверна ручка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kvaka na vratima se klima."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kvaka');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'učvrstiti', 'ucvrstiti', 'закріпити', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "učvršćivati"}'::jsonb, '["Policu treba dobro učvrstiti."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'učvrstiti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kamin', 'kamin', 'камін', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Zimi sjedimo pokraj kamina."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kamin');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'dimnjak', 'dimnjak', 'димар', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Dimnjak treba čistiti jednom godišnje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dimnjak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'grijati', 'grijati', 'гріти, обігрівати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ova peć dobro grije cijelu sobu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'grijati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'osvježiti se', 'osvjeziti se', 'освіжитися', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "osvježavati se"}'::jsonb, '["Idem se osvježiti pod tušem."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'osvježiti se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'interfon', 'interfon', 'домофон', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Pozvoni na interfon, otvorit ću ti."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'interfon');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'susretljiv', 'susretljiv', 'привітний, готовий допомогти', 'adjective', 'A1', 'core', '{}'::jsonb, '["Nova susjeda je vrlo susretljiva."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'susretljiv');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prijateljski', 'prijateljski', 'дружній', 'adjective', 'A1', 'core', '{}'::jsonb, '["Imamo prijateljski odnos sa susjedima."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prijateljski');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zamoliti', 'zamoliti', 'попросити', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "moliti"}'::jsonb, '["Zamolila sam susjeda za pomoć."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zamoliti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'sortirati', 'sortirati', 'сортувати', 'verb', 'A1', 'core', '{"aspect": "biasp"}'::jsonb, '["U našoj zgradi svi sortiramo otpad."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sortirati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'održavanje', 'odrzavanje', 'обслуговування, утримання (будинку)', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Tko plaća održavanje dizala?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'održavanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'vrtlar', 'vrtlar', 'садівник', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Vrtlar uređuje park."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vrtlar');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'poljoprivrednik', 'poljoprivrednik', 'фермер, аграрій', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Moj ujak je poljoprivrednik u Slavoniji."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poljoprivrednik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'telefonirati', 'telefonirati', 'розмовляти по телефону', 'verb', 'A1', 'core', '{"aspect": "biasp"}'::jsonb, '["Šefica upravo telefonira."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'telefonirati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'poslovni partner', 'poslovni partner', 'діловий партнер', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Danas dolazi naš poslovni partner."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poslovni partner');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'agencija za zapošljavanje', 'agencija za zaposljavanje', 'агентство з працевлаштування', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Prijavila sam se u agenciju za zapošljavanje."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'agencija za zapošljavanje');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pripravnik', 'pripravnik', 'стажер, практикант', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Radim kao pripravnik šest mjeseci."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pripravnik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'jaka strana', 'jaka strana', 'сильна сторона', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Koja je vaša jaka strana?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'jaka strana');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'slaba strana', 'slaba strana', 'слабка сторона', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Matematika je moja slaba strana."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'slaba strana');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kvalifikacija', 'kvalifikacija', 'кваліфікація', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Imate li kvalifikaciju za ovaj posao?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kvalifikacija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pripremiti se', 'pripremiti se', 'підготуватися', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "pripremati se"}'::jsonb, '["Dobro sam se pripremila za razgovor."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pripremiti se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zbunjen', 'zbunjen', 'розгублений', 'adjective', 'A1', 'core', '{}'::jsonb, '["Prvi dan sam bila malo zbunjena."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zbunjen');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ulazna kartica', 'ulazna kartica', 'картка-перепустка', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Bez ulazne kartice ne možete ući."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ulazna kartica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zapamtiti', 'zapamtiti', 'запам’ятати', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "pamtiti"}'::jsonb, '["Ne mogu zapamtiti sva imena."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zapamtiti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kombinezon', 'kombinezon', 'комбінезон', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["U radionici nosimo plavi kombinezon."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kombinezon');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'evidencija', 'evidencija', 'облік', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Šef vodi evidenciju radnog vremena."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'evidencija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'točnost', 'tocnost', 'пунктуальність; точність', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Na ovom poslu je važna točnost."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'točnost');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zaštitne naočale', 'zastitne naocale', 'захисні окуляри', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Stavi zaštitne naočale!"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zaštitne naočale');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'zaštitna kaciga', 'zastitna kaciga', 'захисна каска', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Na gradilištu je obvezna zaštitna kaciga."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zaštitna kaciga');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'upozoriti', 'upozoriti', 'попередити, застерегти', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "upozoravati"}'::jsonb, '["Šef nas je upozorio na opasnost."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'upozoriti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'disciplina', 'disciplina', 'дисципліна', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["U tvornici je stroga disciplina."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'disciplina');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'promukao', 'promukao', 'захриплий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Promukla sam i jedva govorim."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'promukao');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'povišena temperatura', 'povisena temperatura', 'підвищена температура', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Od sinoć imam povišenu temperaturu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'povišena temperatura');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'šmrcati', 'smrcati', 'шмигати носом', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Cijeli dan kišem i šmrcam."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'šmrcati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'pozliti', 'pozliti', 'стати зле (про самопочуття)', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Pozlilo mi je na poslu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pozliti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ostati kod kuće', 'ostati kod kuce', 'залишитися вдома', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Danas moram ostati kod kuće."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ostati kod kuće');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'bušač', 'busac', 'діркопробивач', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Gdje je bušač za papir?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bušač');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'uredski pribor', 'uredski pribor', 'канцелярське приладдя', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Naručili smo novi uredski pribor."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'uredski pribor');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'toner', 'toner', 'тонер (для принтера)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["U pisaču nema tonera."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'toner');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ljepljivi papirić', 'ljepljivi papiric', 'стікер', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Napiši broj na ljepljivi papirić."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ljepljivi papirić');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'marker', 'marker', 'маркер', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Podcrtaj to žutim markerom."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'marker');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'fotoaparat', 'fotoaparat', 'фотоапарат', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Ovaj fotoaparat snima i video."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'fotoaparat');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'kućanski aparat', 'kucanski aparat', 'побутовий прилад', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Kućanski aparati su na prvom katu."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kućanski aparat');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'igraća konzola', 'igraca konzola', 'ігрова приставка', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Sin želi igraću konzolu za rođendan."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'igraća konzola');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'e-čitač', 'e-citac', 'електронна книжка (пристрій)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Na e-čitaču imam sto knjiga."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'e-čitač');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'SMS', 'sms', 'есемеска', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Poslat ću ti SMS."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sms');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'domet', 'domet', 'зона дії (сигналу)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Na otoku smo bili izvan dometa mreže."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'domet');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'glasovna poruka', 'glasovna poruka', 'голосове повідомлення', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Pošalji mi glasovnu poruku."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'glasovna poruka');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'imenik', 'imenik', 'телефонна книга, контакти', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Spremi moj broj u imenik."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'imenik');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'ulazna pošta', 'ulazna posta', 'вхідні (папка з листами)', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Tvoj mail je u ulaznoj pošti."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ulazna pošta');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'slijepa kopija', 'slijepa kopija', 'прихована копія (листа)', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Stavi me u slijepu kopiju."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'slijepa kopija');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'skica', 'skica', 'чернетка; ескіз', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Mail je još u skicama."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'skica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'registrirati se', 'registrirati se', 'створити акаунт, зареєструватися', 'verb', 'A1', 'core', '{"aspect": "biasp"}'::jsonb, '["Prvo se moraš registrirati."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'registrirati se');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'prepoznavanje lica', 'prepoznavanje lica', 'розпізнавання обличчя', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Mobitel ima prepoznavanje lica."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prepoznavanje lica');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'gradska uprava', 'gradska uprava', 'міська адміністрація', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Gradska uprava radi do tri."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'gradska uprava');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'potvrda o uplati', 'potvrda o uplati', 'підтвердження оплати', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Pošaljite nam potvrdu o uplati."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'potvrda o uplati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'izvadak', 'izvadak', 'витяг (з реєстру)', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Trebam izvadak iz matice rođenih."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'izvadak');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'online', 'online', 'онлайн', 'adverb', 'A1', 'core', '{}'::jsonb, '["Termin možete rezervirati online."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array['anglicism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'online');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'označiti', 'oznaciti', 'позначити', 'verb', 'A1', 'core', '{"aspect": "pfv", "pair": "označavati"}'::jsonb, '["Daša me označila na slici."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'označiti');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'oznaka', 'oznaka', 'позначка; тег', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Dodaj oznaku ispod slike."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'oznaka');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'platforma', 'platforma', 'платформа', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Na kojoj platformi objavljuješ?"]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'platforma');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'lajkati', 'lajkati', 'лайкнути, ставити лайк', 'verb', 'A1', 'core', '{"aspect": "biasp"}'::jsonb, '["Marko je lajkao moju sliku."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'colloquial', 'general', array['anglicism', 'internet_slang']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lajkati');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'emotikon', 'emotikon', 'смайлик', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Stavi neki smiješan emotikon."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array[]::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'emotikon');
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, status, source, register, regionality, usage_tags)
select 'influencer', 'influencer', 'інфлюенсер, блогер', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Ovaj influencer ima milijun pratitelja."]'::jsonb, 'PUBLISHED', 'claude_vocab_a1_to20_m04_m07', 'standard', 'general', array['anglicism']::text[]
 where not exists (select 1 from public.lexemes where lower(lemma) = 'influencer');

-- 2. Наявні слова, які тепер учать в A1: рівень A1; у частини приклад був не реченням. Стара версія — у content_versions
do $$
declare r record; v_id uuid;
begin
  for r in select * from jsonb_to_recordset('[{"lemma": "praksa", "example": null}, {"lemma": "arhitekt", "example": null}, {"lemma": "cvjećarnica", "example": "Kupi buket ruža u cvjećarnici."}, {"lemma": "direktor", "example": "Direktor je danas na putu."}, {"lemma": "domovnica", "example": "Za putovnicu trebate domovnicu."}, {"lemma": "ekonomska klasa", "example": "Kupila sam kartu za ekonomsku klasu."}, {"lemma": "elektronika", "example": null}, {"lemma": "iskaznica", "example": null}, {"lemma": "kanalizacija", "example": "Kanalizacija je opet začepljena."}, {"lemma": "kandidat", "example": null}, {"lemma": "knjižara", "example": "Ovaj rječnik imaju u knjižari."}, {"lemma": "lupati", "example": null}, {"lemma": "mokar", "example": null}, {"lemma": "monitor", "example": "Ovaj monitor je prevelik za moj stol."}, {"lemma": "mreža", "example": null}, {"lemma": "napisati", "example": null}, {"lemma": "nezaposlenost", "example": null}, {"lemma": "noćna lampa", "example": "Upali noćnu lampu, molim te."}, {"lemma": "paziti", "example": null}, {"lemma": "poslovni sastanak", "example": "U podne imam poslovni sastanak."}, {"lemma": "pravo", "example": null}, {"lemma": "prevoditelj", "example": null}, {"lemma": "pristupni kod", "example": null}, {"lemma": "pritisnuti", "example": null}, {"lemma": "produžni kabel", "example": "Treba nam duži produžni kabel."}, {"lemma": "program", "example": "Ne mogu instalirati ovaj program."}, {"lemma": "projekt", "example": "Radimo na novom projektu."}, {"lemma": "putovanje", "example": null}, {"lemma": "robna kuća", "example": "Robna kuća je otvorena do devet."}, {"lemma": "sigurnosna kopija", "example": "Napravi sigurnosnu kopiju slika."}, {"lemma": "sjesti", "example": null}, {"lemma": "trgovac", "example": null}, {"lemma": "trošiti", "example": null}, {"lemma": "uputiti", "example": null}, {"lemma": "usluga", "example": null}, {"lemma": "volan", "example": null}, {"lemma": "vozilo", "example": null}, {"lemma": "zaposlen", "example": null}, {"lemma": "zaposlenik", "example": null}, {"lemma": "zaštita", "example": null}, {"lemma": "znanje", "example": null}, {"lemma": "čistoća", "example": null}]'::jsonb) as t(lemma text, example text) loop
    v_id := pg_temp.lex(r.lemma);
    if exists (select 1 from public.lexemes where id = v_id and cefr = 'A1' and (r.example is null or examples = jsonb_build_array(r.example))) then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'lexeme', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = l.id), 0) + 1,
           to_jsonb(l), 'vocab_a1_to20 m04–m07: рівень A1 / приклад — стара версія' from public.lexemes l where l.id = v_id;
    update public.lexemes set cefr = 'A1', examples = case when r.example is null then examples else jsonb_build_array(r.example) end,
           version = coalesce(version, 1) + 1 where id = v_id;
  end loop;
end $$;

-- 3. Уроки
do $$
declare v_lesson constant uuid := '12012395-7359-503b-89c9-ee1807f89d6b';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 30: Куди йдемо? Kamo чи gdje?', array['odavde', 'odande', 'onamo', 'izvana', 'iznutra', 'nagore', 'nadolje']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '97a1ae42-44ea-5888-8b5e-bc72c4ee7d27', '0b2987b5-e8b5-5331-9e9a-3c1d53fc5bc9', 'multiple_choice', 'Що означає «odande»?', 'звідти', '["куди, якою дорогою", "звідти", "відвезти; відвести", "зсередини"]'::jsonb, 'odande');
  perform pg_temp.swap_ex(v_lesson, 'ba6bf950-c80d-527b-b76d-fcd7dc00ec64', '5e92e926-e027-58ff-bfab-7cd3b721d842', 'multiple_choice', 'Що означає «izvana»?', 'ззовні', '["сюди", "ззовні", "заскочити, зайти ненадовго", "звідти"]'::jsonb, 'izvana');
  perform pg_temp.swap_ex(v_lesson, '113f413d-9af7-58df-a6d0-8359fb4da299', '5e1e75ff-eaea-513c-8bdb-37930543bb22', 'multiple_choice', 'Як хорватською «вгору»?', 'nagore', '["nagore", "kamo", "odvesti", "izvana"]'::jsonb, 'nagore');
  perform pg_temp.swap_ex(v_lesson, 'f8365485-e64d-5079-999c-36c646034da0', '4ac17372-9b52-5ec6-a81c-1656322e9c7a', 'type_answer', 'Напишіть хорватською: «звідси»', 'odavde', null, 'odavde');
end $$;

do $$
declare v_lesson constant uuid := '0ef458c5-53cf-530a-99cf-4ccd6e0132e5';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 31: У трамваї й автобусі: проїзний', array['rukohvat', 'držati se', 'sići', 'silaziti', 'pritisnuti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '7d8a11a0-dc97-5e3c-b5a4-7328d9bd3b02', '6e1a93a5-25eb-54bc-a5a6-ed3edc367538', 'multiple_choice', 'Що означає «sići»?', 'вийти (з транспорту); спуститися', '["вийти (з транспорту); спуститися", "робити пересадку", "поручень", "контролер"]'::jsonb, 'sići');
  perform pg_temp.swap_ex(v_lesson, '72d84c1d-46f4-5b06-9bb2-ec42394032f1', '3e584cd4-d068-5088-b991-a5c5bc9c41dd', 'multiple_choice', 'Як хорватською «натиснути»?', 'pritisnuti', '["pritisnuti", "gurati se", "ustupiti mjesto", "presjedati"]'::jsonb, 'pritisnuti');
  perform pg_temp.swap_ex(v_lesson, '9441ef25-df4d-5874-b337-fdbf997af6d7', '3f5e1a00-2fc8-5a71-bf98-bc9f1f7efcd0', 'type_answer', 'Напишіть хорватською: «поручень»', 'rukohvat', null, 'rukohvat');
end $$;

do $$
declare v_lesson constant uuid := 'cae7a47d-7fb4-5b03-a8cc-5a0df2ccd92f';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 32: Розклад поїздів', array['prigradski vlak', 'pruga', 'tračnice', 'lokomotiva', 'spavaća kola', 'putovanje']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '791f62cf-8aeb-5157-806e-fc224f63cb91', 'cb999b90-4334-5f35-8d5d-0990b728a5f4', 'multiple_choice', 'Що означає «pruga»?', 'залізнична лінія', '["спальний вагон", "кондуктор", "залізнична лінія", "відправлятися"]'::jsonb, 'pruga');
  perform pg_temp.swap_ex(v_lesson, '20cee968-1dd1-593f-acb5-618775fbb174', '40701a79-9154-5fe9-b061-9662bbb99206', 'multiple_choice', 'Як хорватською «рейки»?', 'tračnice', '["drugi razred", "polaziti", "tračnice", "lokomotiva"]'::jsonb, 'tračnice');
  perform pg_temp.swap_ex(v_lesson, '21e8465d-a7b5-5019-ac82-f7617e38778b', '8bd02d57-fec8-5e3a-a522-447138b5da6e', 'type_answer', 'Напишіть хорватською: «подорож»', 'putovanje', null, 'putovanje');
end $$;

do $$
declare v_lesson constant uuid := 'c1b32b15-8f3c-5f75-bba9-e831d544ec7b';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 33: Міжміський автобус', array['prijevoznik', 'polazište', 'povratak', 'naslon']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '86a82976-9220-5604-a80d-d0592753db10', '986cb072-2176-5da6-bc71-bf500f8cb15b', 'multiple_choice', 'Що означає «polazište»?', 'пункт відправлення', '["тривати", "повернення (додому)", "нічний", "пункт відправлення"]'::jsonb, 'polazište');
  perform pg_temp.swap_ex(v_lesson, 'a512e4eb-19b8-59e0-a1dd-49a1f6c1deb4', '68f8ac9e-52fd-5476-93fa-ad7cecff07eb', 'type_answer', 'Напишіть хорватською: «перевізник»', 'prijevoznik', null, 'prijevoznik');
end $$;

do $$
declare v_lesson constant uuid := '69ec0776-4f69-5f86-afac-6652234a7da5';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 34: В аеропорту', array['ekonomska klasa']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '18d9c499-6b73-5d87-95a7-5ba944993f7c', 'a7c51ea4-f2a7-595a-be48-f083d908b268', 'multiple_choice', 'Що означає «ekonomska klasa»?', 'економклас', '["багаж", "митниця; мито", "економклас", "рейс / політ"]'::jsonb, 'ekonomska klasa');
end $$;

do $$
declare v_lesson constant uuid := '458ee6ec-31d1-5758-adef-03612626088a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 35: Таксі: адреса й багаж', array['taksi stajalište', 'startna cijena', 'noćna tarifa', 'prečac', 'sjesti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'fcecb9a1-9f6f-5bbe-a982-0dba741f8e4a', '99282365-b69b-5197-94d6-5bddecab655e', 'multiple_choice', 'Що означає «prečac»?', 'коротша дорога, навпростець', '["почекати", "платити", "стоянка таксі", "коротша дорога, навпростець"]'::jsonb, 'prečac');
  perform pg_temp.swap_ex(v_lesson, '05a8ad33-e122-56c5-ba9c-9ab53c3ce917', '48a3c788-1fff-507e-9487-a39f11af1af2', 'multiple_choice', 'Як хорватською «стоянка таксі»?', 'taksi stajalište', '["klima", "pričekati", "prednje sjedalo", "taksi stajalište"]'::jsonb, 'taksi stajalište');
  perform pg_temp.swap_ex(v_lesson, 'e4f7c97b-ccf5-5f34-af03-fc789d90f566', '91ca19f2-6f5f-5aa6-a6dc-0450723c48ef', 'type_answer', 'Напишіть хорватською: «сісти»', 'sjesti', null, 'sjesti');
end $$;

do $$
declare v_lesson constant uuid := '0b04119b-4d38-5d99-8237-caa95fdcfd95';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 36: Велосипед і самокат', array['brdski bicikl', 'upravljač', 'blatobran', 'zračnica', 'sajla']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'de1329a5-fe63-52ba-a21a-1d7863a24cfb', '7f14cb25-c2ee-50de-b309-5082d6521d14', 'multiple_choice', 'Що означає «zračnica»?', 'камера (колеса)', '["прокат, оренда", "гірський велосипед", "гальмувати", "камера (колеса)"]'::jsonb, 'zračnica');
  perform pg_temp.swap_ex(v_lesson, '74aa4491-28bf-5057-bd92-9dafa55044ab', '1c53db04-5acb-571a-94de-a095e9c71c1b', 'multiple_choice', 'Як хорватською «гірський велосипед»?', 'brdski bicikl', '["napumpati", "električni", "lanac", "brdski bicikl"]'::jsonb, 'brdski bicikl');
  perform pg_temp.swap_ex(v_lesson, 'c9584c97-702e-5346-930d-6deb770190b8', '7806b6d9-ca01-55ed-aba8-cbd135f4a2c7', 'type_answer', 'Напишіть хорватською: «кермо (велосипеда, самоката)»', 'upravljač', null, 'upravljač');
end $$;

do $$
declare v_lesson constant uuid := 'd6ca64d8-4c71-5936-a930-51e400f5681d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 37: Заправка й паркування', array['autopraonica', 'ulje za motor']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'ffe34e9c-b412-51de-9ff8-a30acfd37292', '0d5e5b0e-cfba-5995-bac8-1b8bdf1ce64a', 'type_answer', 'Напишіть хорватською: «автомийка»', 'autopraonica', null, 'autopraonica');
end $$;

do $$
declare v_lesson constant uuid := '06f927cf-f38c-51b5-a1f9-696698ad23fb';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 38: На автомагістралі', array['prestrojiti se', 'razmak', 'vozilo']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '9f90f41d-469d-5c9e-9adc-1ad2949b74af', '603e9f5d-eca5-5641-a62f-a04cceb9d6de', 'multiple_choice', 'Що означає «prestrojiti se»?', 'перелаштуватися (в інший ряд)', '["смуга (руху); стрічка", "дистанція, відстань (між авто)", "зіткнення (ДТП)", "перелаштуватися (в інший ряд)"]'::jsonb, 'prestrojiti se');
  perform pg_temp.swap_ex(v_lesson, '6f0dfdbf-6ab3-5775-bc54-d194f13a19e4', 'c0c6aa0c-4f4f-5d02-8067-617bf461771e', 'type_answer', 'Напишіть хорватською: «транспортний засіб»', 'vozilo', null, 'vozilo');
end $$;

do $$
declare v_lesson constant uuid := 'cd5db261-a421-511d-8100-f86bf2335bbe';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 39: В автосервісі', array['volan']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '2625ea1d-f385-5fad-ae74-ffe7ff3519ff', 'c2ea499f-5ac2-5656-abda-8ba450efdba0', 'multiple_choice', 'Що означає «volan»?', 'кермо', '["акумулятор", "двигун", "кермо", "міняти; змінювати"]'::jsonb, 'volan');
end $$;

do $$
declare v_lesson constant uuid := '278947e3-ae50-5818-abd7-7f07b8ab5c44';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 40: Шукаю квартиру: оголошення', array['jednosoban', 'četverosoban', 'opremljen', 'nenamješten', 'prostran', 'renoviran', 'useljenje']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'ae1181f0-8535-5dd3-a1db-1cd0d327736e', '2e91d550-aec2-5d15-8983-a4f9459bc37e', 'multiple_choice', 'Що означає «nenamješten»?', 'без меблів', '["без меблів", "готовий до заселення", "однокімнатний", "подвір''я"]'::jsonb, 'nenamješten');
  perform pg_temp.swap_ex(v_lesson, 'ad5a094d-b9c6-5c0a-aff4-939906114841', 'bf841e8a-3246-5708-b233-066654e7309d', 'multiple_choice', 'Що означає «useljenje»?', 'заселення, в’їзд', '["агентство нерухомості", "заселення, в’їзд", "подвір''я", "нерухомість (об’єкт)"]'::jsonb, 'useljenje');
  perform pg_temp.swap_ex(v_lesson, '9fd7f9ce-bd17-5a18-8d6c-476214199369', '3a7300e3-4c1c-5348-bb23-dc0cef68d08b', 'multiple_choice', 'Як хорватською «обладнаний»?', 'opremljen', '["trosoban stan", "opremljen", "useljiv", "dizalo"]'::jsonb, 'opremljen');
  perform pg_temp.swap_ex(v_lesson, '62434241-cbd2-5eef-8ce7-bf3e7c63d05e', 'e2e27880-7f74-5d24-b27e-e50378ccc0d5', 'type_answer', 'Напишіть хорватською: «просторий»', 'prostran', null, 'prostran');
end $$;

do $$
declare v_lesson constant uuid := '3ea9520d-2baa-56b2-aa85-402e3e3ecb9b';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 41: Мій район: що поруч?', array['drvored', 'slijepa ulica', 'cvjećarnica', 'knjižara', 'robna kuća']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '6d8399db-09c6-58b1-b745-e7ba5d9cb61f', 'ab10bd12-bf84-59e8-bbcf-94c7494752f0', 'multiple_choice', 'Що означає «slijepa ulica»?', 'тупик', '["тупик", "ряд дерев (уздовж вулиці)", "спортивний центр", "зелень, зелені насадження"]'::jsonb, 'slijepa ulica');
  perform pg_temp.swap_ex(v_lesson, '17f26d92-62bf-5176-8925-a27cbff43835', '1e8b9f06-7eea-5407-89b9-4a75f871d80a', 'multiple_choice', 'Як хорватською «універмаг»?', 'robna kuća', '["nasuprot", "robna kuća", "fontana", "pješačka zona"]'::jsonb, 'robna kuća');
  perform pg_temp.swap_ex(v_lesson, '54e54846-4b88-5021-ad2e-2e9af877b360', '4eafc3d5-c7b8-5e3d-b4a8-e6d13e7b86f6', 'type_answer', 'Напишіть хорватською: «книгарня»', 'knjižara', null, 'knjižara');
end $$;

do $$
declare v_lesson constant uuid := 'de93d3ab-6769-5daf-9560-8858285a8136';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 42: Меблі для квартири', array['cipelarnik', 'bračni krevet', 'krevet na kat', 'regal', 'vitrina', 'noćna lampa']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '5c6aea95-910e-5cec-b002-e5a6b1cf578c', '01d77a3c-b3f2-5b56-b1c2-f571bd4fff59', 'multiple_choice', 'Що означає «krevet na kat»?', 'двоярусне ліжко', '["двоярусне ліжко", "гвинт; шуруп", "зібрати (меблі); скласти", "нічна лампа"]'::jsonb, 'krevet na kat');
  perform pg_temp.swap_ex(v_lesson, 'd3c3708c-25b7-5c86-a719-d31a77aa7ee8', '3ee7179e-5047-5dc6-8018-f69398e00e95', 'multiple_choice', 'Як хорватською «двоспальне ліжко»?', 'bračni krevet', '["dostaviti", "jastučnica", "pokrivač", "bračni krevet"]'::jsonb, 'bračni krevet');
  perform pg_temp.swap_ex(v_lesson, '1f0a1d6d-d572-5739-a6c6-050d6b23bae9', '5849ad56-b8f6-5c90-9621-c7bdd89b34dc', 'type_answer', 'Напишіть хорватською: «стелаж»', 'regal', null, 'regal');
end $$;

do $$
declare v_lesson constant uuid := '23f3aad6-4447-5b75-9dd1-891773457f7e';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 43: Переїзд', array['kamion', 'utovariti', 'istovariti', 'zapakirati', 'mjehurasta folija', 'teret']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '92be4135-a703-557b-99a6-2464bccf3b28', '4979c7a2-0f96-5793-a4b3-dc7bf4e3dc2b', 'multiple_choice', 'Що означає «teret»?', 'вантаж; тягар', '["переїзд", "вантаж; тягар", "підняти; зняти гроші", "переїжджати"]'::jsonb, 'teret');
  perform pg_temp.swap_ex(v_lesson, '19051b8a-11bd-5f7f-8ede-4958bc9f4100', '7df52714-d8a3-5af2-8793-fc435f2af2e0', 'multiple_choice', 'Як хорватською «вивантажити»?', 'istovariti', '["kombi", "selidba", "lomljiv", "istovariti"]'::jsonb, 'istovariti');
  perform pg_temp.swap_ex(v_lesson, '796875c6-7c6b-5020-901a-ab166ccb39f3', 'a95b358e-f0ca-5bef-a83d-7c1b1ebbfa55', 'type_answer', 'Напишіть хорватською: «вантажівка»', 'kamion', null, 'kamion');
end $$;

do $$
declare v_lesson constant uuid := 'b69a8cca-4918-562f-8ae5-22f8d7ba2f76';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 44: Рахунки й комунальні послуги', array['kilovatsat', 'vodovod', 'isključenje', 'dugovanje', 'kabelska televizija', 'trošiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '9145c5a4-519e-5402-ac21-6d0b450382f0', '5a39ac5a-8bdf-5723-8f79-cd3e05f98f1b', 'multiple_choice', 'Що означає «dugovanje»?', 'заборгованість', '["роутер", "заборгованість", "показання (лічильника)", "автоплатіж, постійне доручення (у банку)"]'::jsonb, 'dugovanje');
  perform pg_temp.swap_ex(v_lesson, '0541430a-cf6c-5ff4-bcbd-cedfd84a63a1', '3edb07ab-1dd0-5bdb-b42e-37200c51abaa', 'multiple_choice', 'Як хорватською «кабельне телебачення»?', 'kabelska televizija', '["kabelska televizija", "tehničar", "vodovod", "račun za vodu"]'::jsonb, 'kabelska televizija');
  perform pg_temp.swap_ex(v_lesson, '9c4b771b-9f5f-5e5f-a9ac-ee8d6973bfc7', '389eeddd-a017-53c6-ad45-80236703d13a', 'type_answer', 'Напишіть хорватською: «водопровід»', 'vodovod', null, 'vodovod');
end $$;

do $$
declare v_lesson constant uuid := '8fc3399d-0405-5517-9358-d3ad6308d860';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 45: Щось не працює', array['prekidač', 'cijev', 'smrdjeti', 'ventil', 'kanalizacija', 'mokar']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '4a8f399f-905d-5a9a-8f57-2a8f3a1ec8ba', 'c3523c8d-b8c4-5b02-b1e2-a29b0df00cd5', 'multiple_choice', 'Що означає «prekidač»?', 'вимикач', '["текти; протікати", "вимикач", "душ", "вентиль"]'::jsonb, 'prekidač');
  perform pg_temp.swap_ex(v_lesson, 'fd470327-861b-5b58-8849-b7697781594a', '514be4d2-4f4e-5c20-b4f4-4516c5938009', 'multiple_choice', 'Як хорватською «труба»?', 'cijev', '["cijev", "vodoinstalater", "pregorjeti", "vodokotlić"]'::jsonb, 'cijev');
  perform pg_temp.swap_ex(v_lesson, 'ba58ee5f-4fc3-59eb-80ca-5bf32e52cbe8', '91f5d0f3-a890-5ab0-b361-e1368fe611af', 'type_answer', 'Напишіть хорватською: «мокрий»', 'mokar', null, 'mokar');
end $$;

do $$
declare v_lesson constant uuid := 'dd2c0f3c-19f2-5c73-b448-a0631cd97e69';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 46: Дрібний ремонт', array['pila', 'zalijepiti', 'kvaka', 'učvrstiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '49b3d745-b37b-5697-87ea-1f42dba82460', '41e8faab-ab1d-50a9-9694-3436eb7c9218', 'multiple_choice', 'Що означає «kvaka»?', 'дверна ручка', '["дверна ручка", "дриль", "закріпити", "молоток"]'::jsonb, 'kvaka');
  perform pg_temp.swap_ex(v_lesson, '63ea5a67-0f51-5d8c-abda-cff7a0fa184e', '2d213437-b334-5219-9508-71f2d36a0af1', 'type_answer', 'Напишіть хорватською: «пилка»', 'pila', null, 'pila');
end $$;

do $$
declare v_lesson constant uuid := '62b118f9-a5e0-587b-82f8-39de181ddeba';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 47: Опалення, холод і спека', array['kamin', 'dimnjak', 'grijati', 'osvježiti se']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'da732bc0-56e7-5d5c-8fce-9a14c364b02d', '38171f89-56ed-5f38-a2ed-1876e66f5e11', 'multiple_choice', 'Що означає «dimnjak»?', 'димар', '["піч", "гріти, обігрівати", "димар", "термостат"]'::jsonb, 'dimnjak');
  perform pg_temp.swap_ex(v_lesson, 'a7f43859-c6b4-5faf-bdf6-89b34e6926a5', '9089da55-508b-5140-98b1-6b29a3aa202c', 'type_answer', 'Напишіть хорватською: «камін»', 'kamin', null, 'kamin');
end $$;

do $$
declare v_lesson constant uuid := 'a42b9121-2ec0-5064-909b-f59f315b3c4a';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 48: Новий сусід', array['interfon', 'susretljiv', 'prijateljski', 'zamoliti', 'paziti', 'lupati', 'usluga']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '1c017e7c-fcc5-5f12-8ef9-b7d943bc169b', 'aec89868-b908-598b-9327-dc997bd4234d', 'multiple_choice', 'Що означає «lupati»?', 'грюкати, стукати', '["заважати", "грюкати, стукати", "мешканець / орендар", "позичити"]'::jsonb, 'lupati');
  perform pg_temp.swap_ex(v_lesson, '5bce1769-7c17-561c-9a58-1b2a5ad37159', '085354b3-03af-5b41-a3ba-18989801f331', 'multiple_choice', 'Що означає «susretljiv»?', 'привітний, готовий допомогти', '["привітний, готовий допомогти", "поливати", "вибачитися", "постукати"]'::jsonb, 'susretljiv');
  perform pg_temp.swap_ex(v_lesson, '0e429592-f564-5f60-9263-e898422279e4', '1474068b-1a71-52c4-9245-f6de5f5d4fb1', 'multiple_choice', 'Як хорватською «попросити»?', 'zamoliti', '["zamoliti", "susretljiv", "stanar", "glasno"]'::jsonb, 'zamoliti');
  perform pg_temp.swap_ex(v_lesson, '74ae018f-cfd1-5030-be08-bc5d349f9c19', '7c2ef1e8-75c4-555c-adfb-348c73b4178d', 'type_answer', 'Напишіть хорватською: «домофон»', 'interfon', null, 'interfon');
end $$;

do $$
declare v_lesson constant uuid := 'f296bc84-8059-5981-a5b9-9d4531627e18';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 49: Правила будинку', array['sortirati', 'održavanje', 'čistoća']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'fc662495-e447-5180-bc8e-6fd43ae719e4', '19b5f912-54a9-5a25-a471-d6f3fe6ba4ba', 'multiple_choice', 'Що означає «čistoća»?', 'чистота', '["сортувати", "чистота", "переробка", "співвласник"]'::jsonb, 'čistoća');
  perform pg_temp.swap_ex(v_lesson, '37a50925-54ec-5965-94f5-fc9fb0e076cd', 'a9b129bd-3743-53f6-8a41-9ddf4bd4bcd8', 'type_answer', 'Напишіть хорватською: «сортувати»', 'sortirati', null, 'sortirati');
end $$;

do $$
declare v_lesson constant uuid := 'b369f01f-4a84-57b4-98cb-150d236f4d7f';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 50: Професії: хто де працює', array['vrtlar', 'poljoprivrednik', 'arhitekt', 'trgovac', 'prevoditelj']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'ba97e9ac-a674-5878-a078-df7a5178fcc2', 'c4f63817-cb81-594a-9c53-97f7b95c6498', 'multiple_choice', 'Що означає «poljoprivrednik»?', 'фермер, аграрій', '["охоронець; сторож", "фабрика, завод", "лікарка", "фермер, аграрій"]'::jsonb, 'poljoprivrednik');
  perform pg_temp.swap_ex(v_lesson, '6601dd24-5724-5442-a09f-392ddce5b0d8', 'e5e71dd8-e6a3-51e4-8b9e-ccd357bb2ef6', 'multiple_choice', 'Як хорватською «перекладач»?', 'prevoditelj', '["skladištar", "prevoditelj", "frizerka", "medicinska sestra"]'::jsonb, 'prevoditelj');
  perform pg_temp.swap_ex(v_lesson, '85a735b1-3c13-5213-826e-ea71f8ed270c', 'be8cd1fd-5202-5f5e-bb50-a8280cff71cf', 'type_answer', 'Напишіть хорватською: «садівник»', 'vrtlar', null, 'vrtlar');
end $$;

do $$
declare v_lesson constant uuid := 'd813e9c0-2331-59d8-90f1-cea7e9a61c7d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 51: Мій робочий день', array['telefonirati', 'poslovni partner', 'projekt', 'poslovni sastanak', 'direktor', 'zaposlenik']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '5e1050a8-ec49-5669-936a-057a5849ead5', '7f3c7393-9542-5c5f-af82-25116ad3000e', 'multiple_choice', 'Що означає «zaposlenik»?', 'працівник / співробітник', '["починати", "ділова зустріч", "проєкт", "працівник / співробітник"]'::jsonb, 'zaposlenik');
  perform pg_temp.swap_ex(v_lesson, '78a3e5c1-cf18-54ee-8983-cca2c638c394', '9ccca90c-842e-510d-ba12-fb6dd3083634', 'multiple_choice', 'Як хорватською «розмовляти по телефону»?', 'telefonirati', '["telefonirati", "zaposlenik", "mail", "počinjati"]'::jsonb, 'telefonirati');
  perform pg_temp.swap_ex(v_lesson, 'a376e907-74a2-5134-a28a-775943a82018', '9dfca9ea-5676-5515-9cd7-70eed56eb78b', 'type_answer', 'Напишіть хорватською: «проєкт»', 'projekt', null, 'projekt');
end $$;

do $$
declare v_lesson constant uuid := 'c9b87882-5e31-5485-aea7-0169216466a8';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 52: Шукаю роботу', array['agencija za zapošljavanje', 'pripravnik', 'zaposlen', 'kandidat', 'nezaposlenost', 'praksa']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '20ba5677-9476-55b8-88c7-51a75ef55e13', '7b30daab-be02-5a9b-b716-38eed5453727', 'multiple_choice', 'Що означає «pripravnik»?', 'стажер, практикант', '["зайнятий (на роботі) / працевлаштований", "мотиваційний лист", "кандидат", "стажер, практикант"]'::jsonb, 'pripravnik');
  perform pg_temp.swap_ex(v_lesson, '83dab523-168c-53ff-a275-37ccc56150c5', '7a2efa6b-3d0c-5eea-9550-80ab378b2375', 'multiple_choice', 'Як хорватською «безробіття»?', 'nezaposlenost', '["nepuno radno vrijeme", "natječaj", "nezaposlenost", "prijaviti se"]'::jsonb, 'nezaposlenost');
  perform pg_temp.swap_ex(v_lesson, '7fd2e9d7-422d-5212-b33b-d15c23455abe', 'a19b32a9-c676-5aad-a459-2d7a162da1d8', 'type_answer', 'Напишіть хорватською: «кандидат»', 'kandidat', null, 'kandidat');
end $$;

do $$
declare v_lesson constant uuid := '92858dbe-ede1-5bc5-b80a-c796c5598019';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 53: Співбесіда: де ви працювали?', array['jaka strana', 'slaba strana', 'kvalifikacija', 'pripremiti se', 'znanje']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '7b71c822-9c8e-5579-aace-f65e4331b3ce', '466f636d-8df8-5605-811e-6c9f251e0fe2', 'multiple_choice', 'Що означає «pripremiti se»?', 'підготуватися', '["підготуватися", "закінчити", "слабка сторона", "знання"]'::jsonb, 'pripremiti se');
  perform pg_temp.swap_ex(v_lesson, '1f6f2153-c00a-5dd0-a178-66ee63d1b823', 'e129d528-029e-5a8c-a443-5dbb98763fd6', 'multiple_choice', 'Як хорватською «сильна сторона»?', 'jaka strana', '["jaka strana", "razgovor za posao", "fakultet", "znanje"]'::jsonb, 'jaka strana');
  perform pg_temp.swap_ex(v_lesson, 'a493b564-b7a9-5ce1-924c-cc5363edbdb8', '516038b2-7331-519c-8f98-5076d3dc7107', 'type_answer', 'Напишіть хорватською: «знання»', 'znanje', null, 'znanje');
end $$;

do $$
declare v_lesson constant uuid := '2c56a486-dbbb-5102-b7cb-754c59cf94c3';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 55: Перший робочий день: як було?', array['zbunjen', 'ulazna kartica', 'zapamtiti', 'kombinezon', 'iskaznica', 'uputiti']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '8929d5fc-1d21-551c-a152-a6448f3fcaa1', '7e71b81e-286b-501c-8168-594d3eb733be', 'multiple_choice', 'Що означає «zbunjen»?', 'розгублений', '["комбінезон", "розгублений", "роздягальня", "запам’ятати"]'::jsonb, 'zbunjen');
  perform pg_temp.swap_ex(v_lesson, 'fe517a5a-d8ce-5ad6-a109-d2f0bc49bf4f', '1eac822a-e0a6-5b56-932f-b99c6d9686ea', 'multiple_choice', 'Як хорватською «картка-перепустка»?', 'ulazna kartica', '["zapamtiti", "ulazna kartica", "sigurnost", "radna odjeća"]'::jsonb, 'ulazna kartica');
  perform pg_temp.swap_ex(v_lesson, 'd9ee8118-98fe-551f-8b64-1813ed6da37b', '0b4c7a35-906d-5b84-8dd1-7f8cb546645e', 'type_answer', 'Напишіть хорватською: «запам’ятати»', 'zapamtiti', null, 'zapamtiti');
end $$;

do $$
declare v_lesson constant uuid := '99088d92-0f0c-52c2-b51f-548d903fc9ef';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 56: Правила на роботі', array['evidencija', 'točnost', 'zaštitne naočale', 'zaštitna kaciga', 'upozoriti', 'disciplina', 'pravo']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'e8b8b6f0-d600-5011-88bf-2d10e19a11b2', '545db097-f4d4-569b-b965-273a30280009', 'multiple_choice', 'Що означає «upozoriti»?', 'попередити, застерегти', '["право / правда", "сміти, мати дозвіл", "курити", "попередити, застерегти"]'::jsonb, 'upozoriti');
  perform pg_temp.swap_ex(v_lesson, '6539b475-19cd-5e90-bdcf-8733df1170b1', 'a0973584-419b-5d7a-9fe4-f98a92ad05e2', 'multiple_choice', 'Що означає «evidencija»?', 'облік', '["відсутність", "курити", "мусити / бути зобов''язаним", "облік"]'::jsonb, 'evidencija');
  perform pg_temp.swap_ex(v_lesson, '77d9d2cf-165d-53dc-b64a-46759261465b', 'fc07cbdd-9678-50e3-84d8-cec98ccb9a78', 'multiple_choice', 'Як хорватською «захисні окуляри»?', 'zaštitne naočale', '["plaćeni dopust", "najaviti", "zaštitne naočale", "zabrana pušenja"]'::jsonb, 'zaštitne naočale');
  perform pg_temp.swap_ex(v_lesson, '3a0f7eef-b889-5643-ae15-27cb56e293bf', 'ff85d724-d001-5a72-a7fe-56affe98dfe5', 'type_answer', 'Напишіть хорватською: «дисципліна»', 'disciplina', null, 'disciplina');
end $$;

do $$
declare v_lesson constant uuid := 'e806dd39-4d38-5781-ad2d-949961dd95f9';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 57: Дзвінок на роботу: я захворів', array['promukao', 'povišena temperatura', 'šmrcati', 'pozliti', 'ostati kod kuće']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '4fd12cd2-f757-544f-aca3-72dfb28d8b50', '42105e91-83d3-5023-8812-83e84822f8ba', 'multiple_choice', 'Що означає «promukao»?', 'захриплий', '["відеодзвінок", "стати зле (про самопочуття)", "захриплий", "одужати"]'::jsonb, 'promukao');
  perform pg_temp.swap_ex(v_lesson, 'dea42cf8-91ad-592f-846e-8ff4a3e5b3f5', '2a2d5b2d-cb15-5625-8346-8ecd45776496', 'multiple_choice', 'Як хорватською «підвищена температура»?', 'povišena temperatura', '["odsutan", "povišena temperatura", "link", "prehlađen"]'::jsonb, 'povišena temperatura');
  perform pg_temp.swap_ex(v_lesson, 'bad95506-f919-5e5c-9413-96b228ba4581', '535d7482-5da2-579d-83c1-cc6106dbd7a2', 'type_answer', 'Напишіть хорватською: «шмигати носом»', 'šmrcati', null, 'šmrcati');
end $$;

do $$
declare v_lesson constant uuid := 'ee016ba8-5160-581d-b440-1bcb7647173d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 58: В офісі', array['bušač', 'uredski pribor', 'toner', 'ljepljivi papirić', 'marker']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'd7f951c5-2e15-5e4d-98c5-a3464d2555a2', 'ce587a74-df45-5744-83d3-da1dddd0b4e8', 'multiple_choice', 'Що означає «bušač»?', 'діркопробивач', '["степлер", "діркопробивач", "копіювати", "копіювальний апарат, ксерокс"]'::jsonb, 'bušač');
  perform pg_temp.swap_ex(v_lesson, 'c53eee87-7f1b-57be-bd61-0f16b5f2bab7', 'c525f1c2-083a-5d44-b8ea-03deaad57148', 'multiple_choice', 'Як хорватською «стікер»?', 'ljepljivi papirić', '["kopirati", "aparat za kavu", "prezentacija", "ljepljivi papirić"]'::jsonb, 'ljepljivi papirić');
  perform pg_temp.swap_ex(v_lesson, '23371d42-e6e2-557d-83ea-a9cd19d0043d', '98211c0d-1e61-531f-9533-fb589f6c8222', 'type_answer', 'Напишіть хорватською: «маркер»', 'marker', null, 'marker');
end $$;

do $$
declare v_lesson constant uuid := '8e08a8e3-8969-52fc-bc82-5a403dd7ad35';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 59: Комп’ютер і телефон', array['monitor', 'mreža', 'program']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'cc3b048f-bd9a-5037-a173-10e036f5d528', '42ab4c05-b65d-56d2-b79b-ebfd0f087035', 'multiple_choice', 'Що означає «mreža»?', 'мережа', '["оновлення", "клікнути, клацнути (мишкою)", "мережа", "налаштування"]'::jsonb, 'mreža');
  perform pg_temp.swap_ex(v_lesson, 'eb03b0fe-5d68-56bb-9ee3-ac1d6456c498', 'e39464ed-60ce-5a6c-9e1c-a8a4dd2768fa', 'type_answer', 'Напишіть хорватською: «програма»', 'program', null, 'program');
end $$;

do $$
declare v_lesson constant uuid := '31bbedca-4b51-5478-8513-df5cb996ffd9';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 60: Магазин електроніки', array['fotoaparat', 'kućanski aparat', 'igraća konzola', 'e-čitač', 'elektronika', 'produžni kabel']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'c2deb70c-df53-5205-97a1-e4a27f066909', 'b3e7e750-82a6-53b8-898d-bc6d36d38964', 'multiple_choice', 'Що означає «kućanski aparat»?', 'побутовий прилад', '["побутовий прилад", "адаптер, перехідник", "екран; дисплей", "ігрова приставка"]'::jsonb, 'kućanski aparat');
  perform pg_temp.swap_ex(v_lesson, 'fe19bbf5-9fae-5af6-9716-4a47a6bab4f5', '876fa45d-b3d6-51f8-9cb2-687deb650b2c', 'multiple_choice', 'Як хорватською «подовжувач»?', 'produžni kabel', '["USB ključić", "produžni kabel", "zaštitno staklo", "zvučnik"]'::jsonb, 'produžni kabel');
  perform pg_temp.swap_ex(v_lesson, 'f1e8ed3e-5607-516a-9f5c-51b357af7fdf', '1eb38406-581b-5ee2-9a8f-6c07d8808b42', 'type_answer', 'Напишіть хорватською: «фотоапарат»', 'fotoaparat', null, 'fotoaparat');
end $$;

do $$
declare v_lesson constant uuid := '35203547-5f9a-5857-95a0-3a0d596f715d';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 61: Мобільний зв’язок', array['SMS', 'domet', 'glasovna poruka', 'imenik']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '04d73de3-1ea8-5545-8728-ab071f982ca1', 'fb3b1403-fdb3-52e1-82d4-ece8828b2ab5', 'multiple_choice', 'Що означає «imenik»?', 'телефонна книга, контакти', '["оператор (зв’язку)", "тариф", "телефонна книга, контакти", "покриття (мережі)"]'::jsonb, 'imenik');
  perform pg_temp.swap_ex(v_lesson, 'a1dc445c-2942-50c4-ad7a-34be41bcff1d', 'c9e313f0-7e4d-58d1-9d30-11fb01dd0cee', 'multiple_choice', 'Як хорватською «голосове повідомлення»?', 'glasovna poruka', '["glasovna poruka", "domet", "broj mobitela", "tarifa"]'::jsonb, 'glasovna poruka');
end $$;

do $$
declare v_lesson constant uuid := '71537166-9f48-503f-b564-3a4f99a192c5';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 62: Електронна пошта й повідомлення', array['ulazna pošta', 'slijepa kopija', 'skica', 'napisati']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, '933ffea4-672a-525b-831a-c58062967fc0', '375a8860-255c-5c6a-9030-c1eac09fa966', 'multiple_choice', 'Що означає «skica»?', 'чернетка; ескіз', '["одержувач", "прочитати", "чернетка; ескіз", "написати"]'::jsonb, 'skica');
  perform pg_temp.swap_ex(v_lesson, '579f234d-4fb4-527c-8d80-03d0f12aa2ac', '006e5f21-8b5e-529a-aa9e-995d3b751094', 'type_answer', 'Напишіть хорватською: «написати»', 'napisati', null, 'napisati');
end $$;

do $$
declare v_lesson constant uuid := 'f355be7d-c423-5651-938e-71b8ca970a62';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 63: Акаунт і пароль: я забув пароль', array['registrirati se', 'prepoznavanje lica', 'pristupni kod', 'sigurnosna kopija', 'zaštita']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'eebc4d51-ce82-5b55-bca4-ede8ca45d4f6', '0ee6d283-0ff3-5d0f-a825-3325fbff4bff', 'multiple_choice', 'Що означає «sigurnosna kopija»?', 'резервна копія', '["пароль", "ім''я користувача", "код доступу", "резервна копія"]'::jsonb, 'sigurnosna kopija');
  perform pg_temp.swap_ex(v_lesson, '6377cd06-f130-551d-a0a1-25f015055360', '55de54f0-8d81-560a-b39f-95a3b3b74fe6', 'multiple_choice', 'Як хорватською «розпізнавання обличчя»?', 'prepoznavanje lica', '["korisnički račun", "odjaviti se", "prepoznavanje lica", "zaštita"]'::jsonb, 'prepoznavanje lica');
  perform pg_temp.swap_ex(v_lesson, 'f8566bb3-867c-500b-b1f6-617ee9ffb0b6', '1c72931f-e209-59de-b8e0-9c0cdf6c1b9d', 'type_answer', 'Напишіть хорватською: «захист»', 'zaštita', null, 'zaštita');
end $$;

do $$
declare v_lesson constant uuid := '953e12fb-a6f6-5ae5-aa7a-ebfe248d24da';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 64: Онлайн-послуги: запис, оплата, e-Građani', array['gradska uprava', 'potvrda o uplati', 'izvadak', 'online', 'domovnica']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'c6e3afd9-45e0-58ca-83f2-d19996a1204e', 'da2a7820-6521-5a89-bdf0-8a1a20699590', 'multiple_choice', 'Що означає «izvadak»?', 'витяг (з реєстру)', '["пошуковик, рядок пошуку", "витяг (з реєстру)", "система", "міська адміністрація"]'::jsonb, 'izvadak');
  perform pg_temp.swap_ex(v_lesson, 'effb6239-5fb9-54bd-aed1-7fcc27a346b4', '81ffe71e-63e2-5b99-ab1a-447f0c30688e', 'multiple_choice', 'Як хорватською «підтвердження оплати»?', 'potvrda o uplati', '["web-stranica", "domovnica", "potvrda o uplati", "pristup"]'::jsonb, 'potvrda o uplati');
  perform pg_temp.swap_ex(v_lesson, '8e0a2579-4c70-5b7c-8e3d-85a4e3c6efa5', '81c3eba8-be08-5373-b859-8ec68b977f80', 'type_answer', 'Напишіть хорватською: «свідоцтво про громадянство»', 'domovnica', null, 'domovnica');
end $$;

do $$
declare v_lesson constant uuid := '4edd1556-f088-5d14-8f59-529b35747609';
begin
  if not pg_temp.add_words(v_lesson, 'Урок 65: Соцмережі', array['označiti', 'oznaka', 'platforma', 'lajkati', 'emotikon', 'influencer']) then return; end if;
  perform pg_temp.swap_ex(v_lesson, 'd6d6e633-e67c-5126-82d4-a609209cddc6', 'fcd84e18-aac7-578f-b182-36f69b691b3b', 'multiple_choice', 'Що означає «oznaka»?', 'позначка; тег', '["приватний", "підписник", "позначка; тег", "опублікувати"]'::jsonb, 'oznaka');
  perform pg_temp.swap_ex(v_lesson, '720eddec-f4e7-5c73-815e-bdad367fee5b', 'e1787297-63d3-57db-a6a4-3cb4e11586cd', 'multiple_choice', 'Як хорватською «смайлик»?', 'emotikon', '["označiti", "emotikon", "javan", "lajkati"]'::jsonb, 'emotikon');
  perform pg_temp.swap_ex(v_lesson, '1b160453-7dfb-554b-90b9-c2f6cbc00805', 'bbd7d387-683d-51af-809e-50ea7fa9dcb1', 'type_answer', 'Напишіть хорватською: «позначити»', 'označiti', null, 'označiti');
end $$;

-- 4. Самоперевірка
do $$
begin
  if exists (select 1 from (values ('12012395-7359-503b-89c9-ee1807f89d6b'::uuid, 20), ('0ef458c5-53cf-530a-99cf-4ccd6e0132e5'::uuid, 19), ('cae7a47d-7fb4-5b03-a8cc-5a0df2ccd92f'::uuid, 20), ('c1b32b15-8f3c-5f75-bba9-e831d544ec7b'::uuid, 18), ('69ec0776-4f69-5f86-afac-6652234a7da5'::uuid, 20), ('458ee6ec-31d1-5758-adef-03612626088a'::uuid, 18), ('0b04119b-4d38-5d99-8237-caa95fdcfd95'::uuid, 20), ('d6ca64d8-4c71-5936-a930-51e400f5681d'::uuid, 20), ('06f927cf-f38c-51b5-a1f9-696698ad23fb'::uuid, 20), ('cd5db261-a421-511d-8100-f86bf2335bbe'::uuid, 20), ('278947e3-ae50-5818-abd7-7f07b8ab5c44'::uuid, 19), ('3ea9520d-2baa-56b2-aa85-402e3e3ecb9b'::uuid, 20), ('de93d3ab-6769-5daf-9560-8858285a8136'::uuid, 20), ('23f3aad6-4447-5b75-9dd1-891773457f7e'::uuid, 19), ('b69a8cca-4918-562f-8ae5-22f8d7ba2f76'::uuid, 20), ('8fc3399d-0405-5517-9358-d3ad6308d860'::uuid, 20), ('dd2c0f3c-19f2-5c73-b448-a0631cd97e69'::uuid, 20), ('62b118f9-a5e0-587b-82f8-39de181ddeba'::uuid, 20), ('a42b9121-2ec0-5064-909b-f59f315b3c4a'::uuid, 20), ('f296bc84-8059-5981-a5b9-9d4531627e18'::uuid, 19), ('b369f01f-4a84-57b4-98cb-150d236f4d7f'::uuid, 20), ('d813e9c0-2331-59d8-90f1-cea7e9a61c7d'::uuid, 19), ('c9b87882-5e31-5485-aea7-0169216466a8'::uuid, 20), ('92858dbe-ede1-5bc5-b80a-c796c5598019'::uuid, 20), ('2c56a486-dbbb-5102-b7cb-754c59cf94c3'::uuid, 19), ('99088d92-0f0c-52c2-b51f-548d903fc9ef'::uuid, 19), ('e806dd39-4d38-5781-ad2d-949961dd95f9'::uuid, 17), ('ee016ba8-5160-581d-b440-1bcb7647173d'::uuid, 20), ('8e08a8e3-8969-52fc-bc82-5a403dd7ad35'::uuid, 20), ('31bbedca-4b51-5478-8513-df5cb996ffd9'::uuid, 20), ('35203547-5f9a-5857-95a0-3a0d596f715d'::uuid, 20), ('71537166-9f48-503f-b564-3a4f99a192c5'::uuid, 18), ('f355be7d-c423-5651-938e-71b8ca970a62'::uuid, 19), ('953e12fb-a6f6-5ae5-aa7a-ebfe248d24da'::uuid, 20), ('4edd1556-f088-5d14-8f59-529b35747609'::uuid, 20)) t(id, n)
              where (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id and x.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'lexeme') <> t.n
                 or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
                      where li.lesson_id = t.id and li.item_type = 'exercise' and li.required) <> 15) then
    raise exception 'Кількість слів або вправ в уроках не та, що очікувалась';
  end if;
  if (select count(*) from public.lexemes where source = 'claude_vocab_a1_to20_m04_m07' and status = 'PUBLISHED' and cefr = 'A1') < 129 then
    raise exception 'Не всі нові слова додано';
  end if;
  raise notice 'Готово: 20261222_vocab_a1_to20_m04_m07.sql — уроків 35, слів 171 (нових 129), вправ 95';
end $$;

commit;

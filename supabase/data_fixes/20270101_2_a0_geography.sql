-- =====================================================================
-- Модуль A0.13 «Učenje: prvi koraci»: два уроки географії
-- Згенеровано: python3 -B scripts/gen_a0_geography.py (не редагуйте вручну).
--   * «Навчання 6: Країни, столиці й народи», «Навчання 7: Карта: море, гори, річки»; 35 нових слів, 1 текст.
--   * Češka, Slovačka, Rumunjska, Grčka, ocean, gora, županija — рівень A0 (вперше вчать тут); стара версія — у content_versions.
--   * Інші уроки, їхні номери й перевірки не змінюються; нічого не видаляється. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20270101_2_a0_geography.sql — …».
-- =====================================================================

begin;

-- Допоміжні функції (тимчасові: зникають після запуску)
create or replace function pg_temp.word(p_lesson uuid, p_lemma text, p_pos int) returns int language plpgsql as $f$
declare v_id uuid;
begin
  select id into v_id from public.lexemes where lower(lemma) = lower(p_lemma) and status = 'PUBLISHED' order by created_at limit 1;
  if v_id is null then raise exception 'Немає опублікованого слова «%»', p_lemma; end if;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', v_id, p_pos + 1, 'vocabulary');
  return p_pos + 1;
end $f$;

create or replace function pg_temp.ex(p_lesson uuid, p_pos int, p_id uuid, p_type text, p_question text, p_answer text, p_options jsonb,
                                      p_level text, p_order int, p_status text, p_lemma text, p_skill text) returns int language plpgsql as $f$
declare v_id uuid;
begin
  if p_lemma is not null then
    select id into v_id from public.lexemes where lower(lemma) = lower(p_lemma) and status = 'PUBLISHED' order by created_at limit 1;
  end if;
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, lexeme_id)
  values (p_id, p_type, p_question, p_answer, p_options, p_level, p_order, p_status, v_id) on conflict (id) do nothing;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'exercise', p_id, p_pos + 1, p_skill);
  return p_pos + 1;
end $f$;

create or replace function pg_temp.turn(p_id uuid, p_conv uuid, p_speaker text, p_hr text, p_ua text, p_order int) returns void language sql as $f$
  insert into public.conversation_turns (id, conversation_id, speaker_name, hr_text, ua_translation, order_index)
  values (p_id, p_conv, p_speaker, p_hr, p_ua, p_order) on conflict (id) do nothing;
$f$;

create or replace function pg_temp.ex_task(p_lesson uuid, p_pos int, p_id uuid, p_type text, p_question text, p_answer text,
                                          p_level text, p_status text, p_task jsonb, p_required boolean, p_skill text) returns int language plpgsql as $f$
begin
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, task)
  values (p_id, p_type, p_question, p_answer, null, p_level, 0, p_status, p_task) on conflict (id) do nothing;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, required, target_skill)
  values (p_lesson, 'exercise', p_id, p_pos + 1, p_required, p_skill);
  return p_pos + 1;
end $f$;

-- 1. Нові слова (35)
insert into public.lexemes (lemma, normalized, language, part_of_speech, cefr, ukrainian_translation, vocabulary_type, forms, examples,
                            register, regionality, usage_tags, status, source)
select t.lemma, t.normalized, 'hr', t.part_of_speech, 'A0', t.ukrainian_translation, t.vocabulary_type, t.forms, t.examples,
       t.register, t.regionality, t.usage_tags, 'PUBLISHED', 'claude_curriculum_a0_geography'
  from jsonb_to_recordset('[{"lemma": "Turska", "normalized": "turska", "ukrainian_translation": "Туреччина", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Ankara je glavni grad Turske."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Švicarska", "normalized": "svicarska", "ukrainian_translation": "Швейцарія", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Švicarska nema more, ali ima lijepa jezera."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Velika Britanija", "normalized": "velika britanija", "ukrainian_translation": "Велика Британія", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["London je glavni grad Velike Britanije."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Sjedinjene Američke Države", "normalized": "sjedinjene americke drzave", "ukrainian_translation": "Сполучені Штати Америки", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f_pl"}, "examples": ["Moj brat živi u Sjedinjenim Američkim Državama."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Crna Gora", "normalized": "crna gora", "ukrainian_translation": "Чорногорія", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Crna Gora je južno od Dubrovnika."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Nijemac", "normalized": "nijemac", "ukrainian_translation": "німець", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Naš susjed je Nijemac, iz Berlina."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Njemica", "normalized": "njemica", "ukrainian_translation": "німкеня", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Moja kolegica je Njemica."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Talijan", "normalized": "talijan", "ukrainian_translation": "італієць", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Marco je Talijan i dobro kuha."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Talijanka", "normalized": "talijanka", "ukrainian_translation": "італійка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Ova Talijanka uči hrvatski."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Poljak", "normalized": "poljak", "ukrainian_translation": "поляк", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Taj Poljak svako ljeto dolazi u Zadar."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Poljakinja", "normalized": "poljakinja", "ukrainian_translation": "полька", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Moja prijateljica je Poljakinja, iz Krakova."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Slovenac", "normalized": "slovenac", "ukrainian_translation": "словенець", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Njezin muž je Slovenac."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Slovenka", "normalized": "slovenka", "ukrainian_translation": "словенка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Slovenka iz Ljubljane radi u našem uredu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Englez", "normalized": "englez", "ukrainian_translation": "англієць", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Je li on Englez ili Amerikanac?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Engleskinja", "normalized": "engleskinja", "ukrainian_translation": "англійка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Naša učiteljica je Engleskinja."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Amerikanac", "normalized": "amerikanac", "ukrainian_translation": "американець", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Moj šef je Amerikanac."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Amerikanka", "normalized": "amerikanka", "ukrainian_translation": "американка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Amerikanka iz New Yorka stanuje pored nas."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Europljanin", "normalized": "europljanin", "ukrainian_translation": "європеєць", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Svaki Hrvat je i Europljanin."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Europljanka", "normalized": "europljanka", "ukrainian_translation": "європейка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Ja sam Ukrajinka i Europljanka."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "susjedna zemlja", "normalized": "susjedna zemlja", "ukrainian_translation": "сусідня країна", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Slovenija je susjedna zemlja Hrvatske."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "zemljopis", "normalized": "zemljopis", "ukrainian_translation": "географія", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Danas u školi imamo zemljopis."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "karta svijeta", "normalized": "karta svijeta", "ukrainian_translation": "карта світу", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Na zidu je velika karta svijeta."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "globus", "normalized": "globus", "ukrainian_translation": "глобус", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Djeca traže Hrvatsku na globusu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Jadransko more", "normalized": "jadransko more", "ukrainian_translation": "Адріатичне море", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Zadar je grad na Jadranskom moru."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "zaljev", "normalized": "zaljev", "ukrainian_translation": "затока", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Brod je u zaljevu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ušće", "normalized": "usce", "ukrainian_translation": "гирло (річки)", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "n"}, "examples": ["Ušće rijeke Neretve je na jugu Hrvatske."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pustinja", "normalized": "pustinja", "ukrainian_translation": "пустеля", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["U pustinji je danju jako vruće."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "vulkan", "normalized": "vulkan", "ukrainian_translation": "вулкан", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Etna je vulkan u Italiji."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pokrajina", "normalized": "pokrajina", "ukrainian_translation": "край, область (частина країни)", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Slavonija je pokrajina na istoku Hrvatske."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "republika", "normalized": "republika", "ukrainian_translation": "республіка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Hrvatska je republika."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "površina", "normalized": "povrsina", "ukrainian_translation": "площа; поверхня", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Površina otoka Paga je gotovo tristo kvadratnih kilometara."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "broj stanovnika", "normalized": "broj stanovnika", "ukrainian_translation": "кількість населення", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Koliki je broj stanovnika Splita?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ekvator", "normalized": "ekvator", "ukrainian_translation": "екватор", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Na ekvatoru nema zime."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "najduža rijeka", "normalized": "najduza rijeka", "ukrainian_translation": "найдовша річка", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Dunav je najduža rijeka u Europskoj uniji."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "najviši vrh", "normalized": "najvisi vrh", "ukrainian_translation": "найвища вершина", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Hoverla je najviši vrh u Ukrajini."], "register": "standard", "regionality": "general", "usage_tags": []}]'::jsonb)
    as t(lemma text, normalized text, ukrainian_translation text, part_of_speech text, vocabulary_type text, forms jsonb, examples jsonb,
         register text, regionality text, usage_tags text[])
 where not exists (select 1 from public.lexemes x where lower(x.lemma) = lower(t.lemma))
on conflict do nothing;

-- 1а. Слова словника: точніший переклад чи приклад (1); рівень A0 — словам, які вперше вчать у цьому модулі (7)
do $$
declare r record; v public.lexemes%rowtype; v_examples jsonb; v_cefr text;
begin
  for r in select x.id, f.ua, f.ex, f.old, lower(x.lemma) in ('češka', 'slovačka', 'rumunjska', 'grčka', 'ocean', 'gora', 'županija') as first_here
             from public.lexemes x left join jsonb_to_recordset('[{"lemma": "gora", "ua": "гора (невисока, вкрита лісом)", "ex": null}]'::jsonb) as f(lemma text, ua text, ex text, old text) on f.lemma = lower(x.lemma)
            where x.status = 'PUBLISHED' and (f.lemma is not null or lower(x.lemma) in ('češka', 'slovačka', 'rumunjska', 'grčka', 'ocean', 'gora', 'županija')) loop
    select * into v from public.lexemes where id = r.id;
    v_examples := v.examples - coalesce(r.old, '');  -- приклад з одруківкою
    v_examples := case when r.ex is null or v_examples ? r.ex then v_examples else v_examples || to_jsonb(r.ex) end;
    v_cefr := case when r.first_here then 'A0' else v.cefr end;
    if coalesce(r.ua, v.ukrainian_translation) = v.ukrainian_translation and v_examples = v.examples and v_cefr is not distinct from v.cefr then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', v.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = v.id), 0) + 1,
            to_jsonb(v), 'a0_geography: переклад чи рівень слова для уроків географії — стара версія');
    update public.lexemes set ukrainian_translation = coalesce(r.ua, ukrainian_translation), examples = v_examples, cefr = v_cefr,
           version = version + 1 where id = v.id;
  end loop;
end $$;

-- 2. Уроки
-- Навчання 6: Країни, столиці й народи — 24 слів
do $$
declare
  v_lesson constant uuid := 'deac3708-02b5-56ed-bfba-20f24118497b';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Особові займенники та дієслово BITI' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Особові займенники та дієслово BITI»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '9e901671-ff6b-5466-b890-e10caf4295cd', 'A0', 'Навчання 6: Країни, столиці й народи', 'Učenje 6: Zemlje, glavni gradovi i narodi', '["Сказати, хто звідки: Ona je Talijanka, iz Rima", "Назвати країни Європи та їхні столиці", "Назвати сусідні країни Хорватії"]'::jsonb, 15, 'PUBLISHED', 6);
  v_pos := pg_temp.word(v_lesson, 'Turska', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Švicarska', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Velika Britanija', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Sjedinjene Američke Države', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Crna Gora', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Nijemac', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Njemica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Talijan', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Talijanka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Poljak', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Poljakinja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Slovenac', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Slovenka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Englez', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Engleskinja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Amerikanac', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Amerikanka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Europljanin', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Europljanka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'susjedna zemlja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Češka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Slovačka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Rumunjska', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Grčka', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '372bf042-df47-5306-a315-1d02d8e165d8', 'fill_in_the_blank', 'Moja susjeda je ___, iz Berlina.', 'Njemica', '["Talijanka", "Njemica", "Njemačka", "Nijemac"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '96badb35-e7b8-50ac-80bc-c5a3d8cffbf6', 'multiple_choice', 'Що означає «Grčka»?', 'Греція', '["Велика Британія", "Греція", "німкеня", "словенка"]'::jsonb, 'A0', 2, 'PUBLISHED', 'Grčka', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '6741344a-a059-5c41-9117-fa543d02ae29', 'multiple_choice', 'Що означає «Engleskinja»?', 'англійка', '["сусідня країна", "німкеня", "Словаччина", "англійка"]'::jsonb, 'A0', 3, 'PUBLISHED', 'Engleskinja', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ebc7be5c-8c0d-5ff1-b5e4-527c90464119', 'multiple_choice', 'Що означає «Talijan»?', 'італієць', '["Греція", "американець", "італієць", "Словаччина"]'::jsonb, 'A0', 4, 'PUBLISHED', 'Talijan', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cf8c1bae-052a-5ff0-9db5-a7ba222b301a', 'multiple_choice', 'Як хорватською «полька»?', 'Poljakinja', '["susjedna zemlja", "Poljakinja", "Slovenka", "Englez"]'::jsonb, 'A0', 5, 'PUBLISHED', 'Poljakinja', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '735ca9f9-7c71-5015-8883-7a600e43b3e0', 'multiple_choice', 'Як хорватською «Словаччина»?', 'Slovačka', '["Nijemac", "Sjedinjene Američke Države", "Slovačka", "Rumunjska"]'::jsonb, 'A0', 6, 'PUBLISHED', 'Slovačka', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '6dded59d-8b70-5c58-b188-c95a12d60b8a', 'type_answer', 'Напишіть хорватською: «європейка»', 'Europljanka', null, 'A0', 7, 'PUBLISHED', 'Europljanka', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '00164ea8-00c2-563f-ad90-70accc94c242', 'type_answer', 'Напишіть хорватською: «Румунія»', 'Rumunjska', null, 'A0', 8, 'PUBLISHED', 'Rumunjska', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '223c33ba-e092-555e-b13a-cb3780a5788b', 'type_answer', 'Напишіть хорватською: «Чорногорія»', 'Crna Gora', null, 'A0', 9, 'PUBLISHED', 'Crna Gora', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cf3f4dec-5231-5580-b9d0-9f15a2d10909', 'sentence_builder', 'Чехія — сусідня країна Польщі.', 'Češka je susjedna zemlja Poljske.', '["zemlja", "Češka", "Poljske.", "je", "susjedna"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c5bf4155-9538-5a3a-bab5-2ce4aa81491b', 'sentence_builder', 'Ми з Великої Британії.', 'Mi smo iz Velike Britanije.', '["Britanije.", "smo", "Mi", "iz", "Velike"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ee07c0cb-1e22-55aa-816c-21892cacde64', 'listening', 'Прослухайте і складіть фразу', 'A tko je ona djevojka?', '["tko", "ona", "je", "A", "djevojka?"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f2bcdd42-933d-5281-888f-83391c361be0', 'listening', 'Прослухайте і складіть фразу', 'Koji je glavni grad Turske?', '["grad", "glavni", "Turske?", "je", "Koji"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'caa1514b-7f00-5b50-8431-1c6c14127472', 'speaking', 'Мій сусід — італієць.', 'Moj susjed je Talijan.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '148258fd-8db6-5b04-8b86-f0b3221f3858', 'speaking', 'Яка столиця Греції?', 'Koji je glavni grad Grčke?', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '945e83b1-50f2-5387-9232-85937546f18f', 'write_message', 'Подруга Ана питає, хто вчиться у вашій групі. Напишіть їй: хто ви, хто ще в групі (німець, полька, італієць…) і звідки ця людина.', 'Bok, Ana! Ja sam Ukrajinka, a moja kolegica je Poljakinja, iz Krakova.', 'A0', 'PUBLISHED', '{"situation_ua": "Подруга Ана питає, хто вчиться у вашій групі. Напишіть їй: хто ви, хто ще в групі (німець, полька, італієць…) і звідки ця людина.", "points": [{"ua": "хто ви", "keys": [["ja sam"], ["ukrajin"]]}, {"ua": "хто ще в групі", "keys": [["nijem"], ["njemic"], ["talijan"], ["poljak"], ["sloven"], ["engle"], ["amerikan"], ["hrvat"]]}, {"ua": "звідки ця людина", "keys": [["iz="]]}], "hints": ["ja sam Ukrajinka", "ona je Poljakinja", "on je Nijemac", "iz Berlina"], "models": ["Bok, Ana! Ja sam Ukrajinka, a moja kolegica je Poljakinja, iz Krakova.", "Bok! U grupi smo ja i Thomas. Ja sam Ukrajinac, a on je Nijemac, iz Berlina."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '945e83b1-50f2-5387-9232-85937546f18f', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_geography 20270101: уроки географії в модулі A0.13 (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, 'd001a38c-2eed-5143-aa77-275c059ae865', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'У групі німець, італійка і дві польки. Учителька — хорватка із Задара. Перше заняття — у понеділок о 18:00.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Що пишуть про мою нову групу? Хто там буде й коли перше заняття?", "direction": "hr_ua", "points": [{"ua": "хто в групі", "keys": [["нім", "італі", "польк"], ["нім", "італі", "поляч"]]}, {"ua": "учителька — хорватка", "keys": [["хорват"]]}, {"ua": "перше заняття — понеділок, 18:00", "keys": [["понеділ"]]}], "hints": [], "models": ["У групі німець, італійка і дві польки. Учителька — хорватка із Задара. Перше заняття — у понеділок о 18:00."], "source_hr": "Dobro došli na tečaj!\nU grupi su Nijemac, Talijanka i dvije Poljakinje.\nUčiteljica je Hrvatica, iz Zadra.\nPrvi sat je u ponedjeljak u 18 sati."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', 'd001a38c-2eed-5143-aa77-275c059ae865', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_geography 20270101: уроки географії в модулі A0.13 (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('bc1dbb78-c614-5380-99ea-dbd6b26c4251', v_lesson, 'Хто звідки?', 'Tko je odakle?', 3061, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_geography');
  perform pg_temp.turn('276e8908-fc9c-59ca-8e35-12b1059facc3', 'bc1dbb78-c614-5380-99ea-dbd6b26c4251', 'Daša', 'Bok! Ja sam Daša, Ukrajinka. Jesi li ti Nijemac?', 'Привіт! Я Даша, українка. Ти німець?', 1);
  perform pg_temp.turn('cc1618d3-a0c3-560b-9b89-46e3633c5930', 'bc1dbb78-c614-5380-99ea-dbd6b26c4251', 'Thomas', 'Nisam. Ja sam Englez, iz Velike Britanije. Moja žena je Njemica.', 'Ні. Я англієць, із Великої Британії. Моя дружина — німкеня.', 2);
  perform pg_temp.turn('81b5b866-d986-5a1f-b3ce-8a169bbb94e6', 'bc1dbb78-c614-5380-99ea-dbd6b26c4251', 'Daša', 'A tko je ona djevojka?', 'А хто та дівчина?', 3);
  perform pg_temp.turn('ba8ed9d5-f6d1-53c7-b41c-500790cb66d2', 'bc1dbb78-c614-5380-99ea-dbd6b26c4251', 'Thomas', 'To je Giulia. Ona je Talijanka, iz Rima.', 'Це Джулія. Вона італійка, з Рима.', 4);
  perform pg_temp.turn('53f49b50-a40d-57a9-8072-be9e97fca457', 'bc1dbb78-c614-5380-99ea-dbd6b26c4251', 'Daša', 'Je li Piotr Poljak?', 'Пьотр — поляк?', 5);
  perform pg_temp.turn('dcb303ec-1ea8-5d9e-b118-8ba1f2aa0fed', 'bc1dbb78-c614-5380-99ea-dbd6b26c4251', 'Thomas', 'Da, iz Varšave. Vi ste susjedi!', 'Так, із Варшави. Ви сусіди!', 6);
  perform pg_temp.turn('1e82cb46-f56e-5cea-b15f-87b8908b803b', 'bc1dbb78-c614-5380-99ea-dbd6b26c4251', 'Daša', 'Točno! Poljska je naša susjedna zemlja. A odakle je Ann?', 'Точно! Польща — наша сусідня країна. А звідки Енн?', 7);
  perform pg_temp.turn('6d5c41be-958a-5def-bd5f-e437957b2e56', 'bc1dbb78-c614-5380-99ea-dbd6b26c4251', 'Thomas', 'Ona je Amerikanka, iz New Yorka.', 'Вона американка, з Нью-Йорка.', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('c96bd5a9-c3e0-53c6-b4da-8f7a0344f5fe', v_lesson, 'Гра «Столиці»', 'Igra „Glavni gradovi”', 3062, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_geography');
  perform pg_temp.turn('fac887e9-cf88-5ef8-861c-bbb1bd38f871', 'c96bd5a9-c3e0-53c6-b4da-8f7a0344f5fe', 'Luka', 'Darja, koji je glavni grad Austrije?', 'Дар’є, яка столиця Австрії?', 1);
  perform pg_temp.turn('e74d1ddd-965c-58c5-99bc-2c13ea560789', 'c96bd5a9-c3e0-53c6-b4da-8f7a0344f5fe', 'Darja', 'Beč. A koji je glavni grad Grčke?', 'Відень. А яка столиця Греції?', 2);
  perform pg_temp.turn('e69f4a04-2fd9-51a4-ac6c-d10249ee4565', 'c96bd5a9-c3e0-53c6-b4da-8f7a0344f5fe', 'Luka', 'Atena! Koji je glavni grad Turske?', 'Афіни! Яка столиця Туреччини?', 3);
  perform pg_temp.turn('c6119ab0-8607-5f19-9703-306559b19723', 'c96bd5a9-c3e0-53c6-b4da-8f7a0344f5fe', 'Darja', 'Istanbul?', 'Стамбул?', 4);
  perform pg_temp.turn('791abcc0-d7ca-59e1-be3c-d40f3c98b2d2', 'c96bd5a9-c3e0-53c6-b4da-8f7a0344f5fe', 'Luka', 'Nije. To je Ankara!', 'Ні. Це Анкара!', 5);
  perform pg_temp.turn('a1460888-93ff-57f3-ab55-79cb6bc85701', 'c96bd5a9-c3e0-53c6-b4da-8f7a0344f5fe', 'Darja', 'Dobro. A koje su susjedne zemlje Hrvatske?', 'Добре. А які країни сусідні з Хорватією?', 6);
  perform pg_temp.turn('54c6d0f3-1821-51ca-9754-98ebdca4d153', 'c96bd5a9-c3e0-53c6-b4da-8f7a0344f5fe', 'Luka', 'Slovenija, Mađarska, Srbija, Bosna i Hercegovina i Crna Gora.', 'Словенія, Угорщина, Сербія, Боснія і Герцеговина й Чорногорія.', 7);
  perform pg_temp.turn('270f07b0-22d0-5a35-a64b-3d2f7341c173', 'c96bd5a9-c3e0-53c6-b4da-8f7a0344f5fe', 'Darja', 'Odlično, sve znaš!', 'Чудово, ти все знаєш!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_geography 20270101: уроки географії в модулі A0.13 (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Навчання 7: Карта: море, гори, річки — 20 слів
do $$
declare
  v_lesson constant uuid := '004602db-528e-5818-bd66-11475f96bbe2';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Дешевше чи дорожче? Порівняння' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Дешевше чи дорожче? Порівняння»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '9e901671-ff6b-5466-b890-e10caf4295cd', 'A0', 'Навчання 7: Карта: море, гори, річки', 'Učenje 7: Karta: more, gore i rijeke', '["Показати на карті моря, гори й річки", "Сказати, що найдовше й найвище: najduža rijeka, najviši vrh", "Розповісти головне про Хорватію: річка, вершина, жупанії"]'::jsonb, 15, 'PUBLISHED', 7);
  v_pos := pg_temp.word(v_lesson, 'zemljopis', v_pos);
  v_pos := pg_temp.word(v_lesson, 'karta svijeta', v_pos);
  v_pos := pg_temp.word(v_lesson, 'globus', v_pos);
  v_pos := pg_temp.word(v_lesson, 'Jadransko more', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zaljev', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ušće', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pustinja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'vulkan', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pokrajina', v_pos);
  v_pos := pg_temp.word(v_lesson, 'republika', v_pos);
  v_pos := pg_temp.word(v_lesson, 'površina', v_pos);
  v_pos := pg_temp.word(v_lesson, 'broj stanovnika', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ekvator', v_pos);
  v_pos := pg_temp.word(v_lesson, 'najduža rijeka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'najviši vrh', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ocean', v_pos);
  v_pos := pg_temp.word(v_lesson, 'gora', v_pos);
  v_pos := pg_temp.word(v_lesson, 'vrh', v_pos);
  v_pos := pg_temp.word(v_lesson, 'izvor', v_pos);
  v_pos := pg_temp.word(v_lesson, 'županija', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '00243570-0e10-5655-848f-a1e82794aa3e', 'fill_in_the_blank', 'Sava je ___ rijeka u Hrvatskoj.', 'najduža', '["najduža", "najduže", "najduži", "dug"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cfaad022-3779-50ec-8b51-88c37d706e63', 'multiple_choice', 'Що означає «županija»?', 'жупанія (область)', '["Адріатичне море", "жупанія (область)", "найдовша річка", "екватор"]'::jsonb, 'A0', 2, 'PUBLISHED', 'županija', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ed54b882-18e1-565b-b818-1d1e093837cf', 'multiple_choice', 'Що означає «ušće»?', 'гирло (річки)', '["республіка", "гирло (річки)", "пустеля", "найвища вершина"]'::jsonb, 'A0', 3, 'PUBLISHED', 'ušće', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a0534393-9716-5b20-aa0d-bd4b2110154b', 'multiple_choice', 'Що означає «izvor»?', 'джерело', '["глобус", "джерело", "гора (невисока, вкрита лісом)", "гирло (річки)"]'::jsonb, 'A0', 4, 'PUBLISHED', 'izvor', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '483d6a24-1f3e-5793-ac23-de2bd587bb20', 'multiple_choice', 'Як хорватською «вулкан»?', 'vulkan', '["pokrajina", "republika", "globus", "vulkan"]'::jsonb, 'A0', 5, 'PUBLISHED', 'vulkan', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '4c4384a6-9bd3-5e24-a97e-2ff3e89c1c5c', 'multiple_choice', 'Як хорватською «гора (невисока, вкрита лісом)»?', 'gora', '["vrh", "vulkan", "gora", "površina"]'::jsonb, 'A0', 6, 'PUBLISHED', 'gora', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '443e9349-ca71-5434-8b7d-0940d2224c85', 'type_answer', 'Напишіть хорватською: «екватор»', 'ekvator', null, 'A0', 7, 'PUBLISHED', 'ekvator', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f36c7125-e821-5e48-8b6f-c372654e259a', 'type_answer', 'Напишіть хорватською: «республіка»', 'republika', null, 'A0', 8, 'PUBLISHED', 'republika', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '96d7c61e-3370-5df5-a2bf-653ae105d4e1', 'type_answer', 'Напишіть хорватською: «океан»', 'ocean', null, 'A0', 9, 'PUBLISHED', 'ocean', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '90e8940c-8722-5098-ba0f-5ead2f854db5', 'sentence_builder', 'Де на карті Адріатичне море?', 'Gdje je na karti Jadransko more?', '["karti", "je", "Gdje", "more?", "Jadransko", "na"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd1866daa-e662-5d05-97e7-14da1e65732d', 'sentence_builder', 'Яка найвища вершина в Україні?', 'Koji je najviši vrh u Ukrajini?', '["vrh", "je", "u", "najviši", "Ukrajini?", "Koji"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '11fc4373-44ed-59c3-9971-e2fff6748ca9', 'listening', 'Прослухайте і складіть фразу', 'Vidim ga na globusu.', '["globusu.", "ga", "na", "Vidim"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a2181357-de58-5dcb-8d2e-7dce23026d71', 'listening', 'Прослухайте і складіть фразу', 'Koliko županija ima Hrvatska?', '["ima", "županija", "Koliko", "Hrvatska?"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '679bc9f6-3689-5a39-abbd-ed17c6f1b34f', 'speaking', 'Це карта світу.', 'Ovo je karta svijeta.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'fa7da22c-27fe-58a0-84a9-f71a95d0fdee', 'speaking', 'Яка найдовша річка в Хорватії?', 'Koja je najduža rijeka u Hrvatskoj?', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '02d8757a-e6cc-5c58-87d1-1d208a1e51ee', 'write_message', 'Даша готує розповідь про Україну. Напишіть їй головне: яка річка найдовша чи велика, яка вершина найвища і яке там море.', 'Bok, Dašo! U Ukrajini je velika rijeka Dnjepar. Najviši vrh je Hoverla. Na jugu je Crno more.', 'A0', 'PUBLISHED', '{"situation_ua": "Даша готує розповідь про Україну. Напишіть їй головне: яка річка найдовша чи велика, яка вершина найвища і яке там море.", "points": [{"ua": "річка", "keys": [["rijek"], ["dnjep"]]}, {"ua": "вершина", "keys": [["vrh"], ["hoverl"]]}, {"ua": "море", "keys": [["more"], ["moru"], ["mora"]]}], "hints": ["velika rijeka je Dnjepar", "najviši vrh je Hoverla", "Crno more", "na jugu"], "models": ["Bok, Dašo! U Ukrajini je velika rijeka Dnjepar. Najviši vrh je Hoverla. Na jugu je Crno more."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '02d8757a-e6cc-5c58-87d1-1d208a1e51ee', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_geography 20270101: уроки географії в модулі A0.13 (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, 'e16867f6-1a21-5f53-a805-c4607dfb2d16', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Це завдання з географії. Треба знайти на карті світу три океани й написати, яка річка найдовша, а яка вершина найвища в Хорватії. Здати до п’ятниці й принести глобус.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Це домашнє завдання мого сина? Що він має зробити й на коли?", "direction": "hr_ua", "points": [{"ua": "знайти три океани на карті", "keys": [["океан"]]}, {"ua": "річка й вершина", "keys": [["річк", "вершин"], ["річк", "гор"]]}, {"ua": "п’ятниця", "keys": [["п’ятниц"], ["п''ятниц"]]}], "hints": [], "models": ["Це завдання з географії. Треба знайти на карті світу три океани й написати, яка річка найдовша, а яка вершина найвища в Хорватії. Здати до п’ятниці й принести глобус."], "source_hr": "Zadaća iz zemljopisa:\n1. Na karti svijeta nađite tri oceana.\n2. Napišite najdužu rijeku i najviši vrh u Hrvatskoj.\nRok je petak. Donesite globus!"}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', 'e16867f6-1a21-5f53-a805-c4607dfb2d16', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_geography 20270101: уроки географії в модулі A0.13 (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('553f693d-e2df-5974-bf79-13dc370bc263', v_lesson, 'Урок географії', 'Sat zemljopisa', 3071, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_geography');
  perform pg_temp.turn('f0fc22fe-9228-5021-aa53-beb38886436b', '553f693d-e2df-5974-bf79-13dc370bc263', 'Učiteljica', 'Ovo je karta svijeta. Gdje je Hrvatska?', 'Це карта світу. Де Хорватія?', 1);
  perform pg_temp.turn('7f10767e-ba99-5d44-afe3-686128b21d39', '553f693d-e2df-5974-bf79-13dc370bc263', 'Daša', 'Ovdje, u Europi. A ovo je Jadransko more.', 'Тут, у Європі. А це Адріатичне море.', 2);
  perform pg_temp.turn('6843aaab-c440-5ed5-96b8-b3506117db37', '553f693d-e2df-5974-bf79-13dc370bc263', 'Učiteljica', 'Točno! Koji je ocean između Europe i Amerike?', 'Точно! Який океан між Європою й Америкою?', 3);
  perform pg_temp.turn('2e432800-dd18-5bdc-8437-17d47f399fea', '553f693d-e2df-5974-bf79-13dc370bc263', 'Daša', 'Atlantski ocean.', 'Атлантичний океан.', 4);
  perform pg_temp.turn('e8ac7175-ad30-5a8a-b685-332c2c1ab215', '553f693d-e2df-5974-bf79-13dc370bc263', 'Učiteljica', 'Odlično. A gdje je ekvator?', 'Чудово. А де екватор?', 5);
  perform pg_temp.turn('aeff6619-3178-5c06-bbfa-ee2a7ab1155f', '553f693d-e2df-5974-bf79-13dc370bc263', 'Daša', 'Na sredini. Vidim ga na globusu.', 'Посередині. Я бачу його на глобусі.', 6);
  perform pg_temp.turn('b8a410d3-7a11-52f8-950c-5eae78d755f1', '553f693d-e2df-5974-bf79-13dc370bc263', 'Učiteljica', 'Kako se zove velika pustinja u Africi?', 'Як називається велика пустеля в Африці?', 7);
  perform pg_temp.turn('c5036f71-cf87-573d-82af-58984bd2ac7d', '553f693d-e2df-5974-bf79-13dc370bc263', 'Daša', 'Sahara. Volim zemljopis!', 'Сахара. Я люблю географію!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('9b106de1-dd49-50bb-a18b-c6de39399d5f', v_lesson, 'Найдовша й найвища', 'Najduža i najviši', 3072, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_geography');
  perform pg_temp.turn('71e121b5-4dd5-5472-9155-6f8594eaa597', '9b106de1-dd49-50bb-a18b-c6de39399d5f', 'Daša', 'Marko, koja je najduža rijeka u Hrvatskoj?', 'Марку, яка найдовша річка в Хорватії?', 1);
  perform pg_temp.turn('45677464-3d17-5da8-9f98-cc6142d5aa87', '9b106de1-dd49-50bb-a18b-c6de39399d5f', 'Marko', 'Sava. Izvor je u Sloveniji, a ušće u Srbiji.', 'Сава. Джерело — у Словенії, а гирло — у Сербії.', 2);
  perform pg_temp.turn('b52081aa-c7bc-5676-8761-67fb5f7e15a3', '9b106de1-dd49-50bb-a18b-c6de39399d5f', 'Daša', 'A najviši vrh?', 'А найвища вершина?', 3);
  perform pg_temp.turn('006a7916-282f-5f50-a4ff-dea1ad10bf3d', '9b106de1-dd49-50bb-a18b-c6de39399d5f', 'Marko', 'Dinara. Taj vrh je na granici, visok je 1831 metar.', 'Динара. Ця вершина на кордоні, її висота — 1831 метр.', 4);
  perform pg_temp.turn('2bfd35f5-b7df-5d30-9c10-9331b2126b71', '9b106de1-dd49-50bb-a18b-c6de39399d5f', 'Daša', 'Koliko županija ima Hrvatska?', 'Скільки жупаній у Хорватії?', 5);
  perform pg_temp.turn('96529065-fc09-5e3d-ad5e-d5589a266bc6', '9b106de1-dd49-50bb-a18b-c6de39399d5f', 'Marko', 'Dvadeset, i još grad Zagreb.', 'Двадцять, і ще місто Загреб.', 6);
  perform pg_temp.turn('6e17c236-dab9-5d2f-8b42-1da02f421331', '9b106de1-dd49-50bb-a18b-c6de39399d5f', 'Daša', 'A broj stanovnika?', 'А кількість населення?', 7);
  perform pg_temp.turn('9550da9a-78f5-5ac0-af0c-b79e334dcc63', '9b106de1-dd49-50bb-a18b-c6de39399d5f', 'Marko', 'Gotovo četiri milijuna.', 'Майже чотири мільйони.', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_geography 20270101: уроки географії в модулі A0.13 (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- 3. Текст для читання
insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)
values ('RD-A0-030', 'A0', 'message', 'education', 13, 'Листівка з дороги', 'Razglednica s puta',
        'Draga Darja!
Danas sam u Beču. To je glavni grad Austrije.
Sutra idem u Budimpeštu, u Mađarsku. Tamo je rijeka Dunav.
U petak sam u Rimu. Italija ima more, planine i vulkane.
Moj prijatelj Marco je Talijan, a njegova žena je Slovenka.
Vidimo se u nedjelju u Zagrebu!
Pozdrav, Maksim',
        'Дорога Дар’є!
Сьогодні я у Відні. Це столиця Австрії.
Завтра їду до Будапешта, в Угорщину. Там річка Дунай.
У п’ятницю я в Римі. В Італії є море, гори й вулкани.
Мій друг Марко — італієць, а його дружина — словенка.
Побачимося в неділю в Загребі!
Вітаю, Максим',
        '[{"form": "draga", "lemma": "drag", "ua": "дорогий; милий", "lesson": true, "pos": "прикметник", "gram": "називний відмінок, жіночий рід (звертання)"}, {"form": "darja", "lemma": "Darja", "ua": "Дар’я", "lesson": false, "pos": "ім’я (жіноче)"}, {"form": "danas", "lemma": "danas", "ua": "сьогодні", "lesson": true, "pos": "прислівник"}, {"form": "sam", "lemma": "biti", "ua": "бути; є", "lesson": true, "pos": "дієслово", "gram": "теперішній час: я"}, {"form": "u", "lemma": "u", "ua": "у; в", "lesson": false, "pos": "прийменник: де? («u Beču») або куди? («u Mađarsku»)"}, {"form": "beču", "lemma": "Beč", "ua": "Відень", "lesson": false, "pos": "назва місця", "gram": "місцевий відмінок (де?), однина"}, {"form": "to", "lemma": "to", "ua": "це, те", "lesson": false, "pos": "вказівний займенник"}, {"form": "je", "lemma": "biti", "ua": "бути; є", "lesson": true, "pos": "дієслово", "gram": "теперішній час: він / вона / воно"}, {"form": "glavni", "lemma": "glavni grad", "ua": "столиця", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «glavni grad»"}, {"form": "grad", "lemma": "glavni grad", "ua": "столиця", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «glavni grad»"}, {"form": "austrije", "lemma": "Austrija", "ua": "Австрія", "lesson": true, "pos": "назва місця", "gram": "родовий відмінок (чого?), однина"}, {"form": "sutra", "lemma": "sutra", "ua": "завтра", "lesson": true, "pos": "прислівник"}, {"form": "idem", "lemma": "ići", "ua": "іти; їхати", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: я"}, {"form": "budimpeštu", "lemma": "Budimpešta", "ua": "Будапешт", "lesson": false, "pos": "назва місця", "gram": "знахідний відмінок (куди?), однина"}, {"form": "mađarsku", "lemma": "Mađarska", "ua": "Угорщина", "lesson": true, "pos": "назва місця", "gram": "знахідний відмінок (куди?), однина"}, {"form": "tamo", "lemma": "tamo", "ua": "там; туди", "lesson": true, "pos": "прислівник"}, {"form": "rijeka", "lemma": "rijeka", "ua": "річка", "lesson": true, "pos": "іменник, жіночий рід"}, {"form": "dunav", "lemma": "Dunav", "ua": "Дунай", "lesson": true, "pos": "назва місця"}, {"form": "petak", "lemma": "petak", "ua": "п’ятниця", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "rimu", "lemma": "Rim", "ua": "Рим", "lesson": false, "pos": "назва місця", "gram": "місцевий відмінок (де?), однина"}, {"form": "italija", "lemma": "Italija", "ua": "Італія", "lesson": true, "pos": "назва місця"}, {"form": "ima", "lemma": "imati", "ua": "мати", "lesson": true, "pos": "дієслово", "gram": "теперішній час: він / вона / воно"}, {"form": "more", "lemma": "more", "ua": "море", "lesson": true, "pos": "іменник, середній рід"}, {"form": "planine", "lemma": "planina", "ua": "гора", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (що?), множина"}, {"form": "i", "lemma": "i", "ua": "і; та", "lesson": false, "pos": "сполучник"}, {"form": "vulkane", "lemma": "vulkan", "ua": "вулкан", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "знахідний відмінок (що?), множина"}, {"form": "moj", "lemma": "moj", "ua": "мій", "lesson": true, "pos": "присвійний займенник"}, {"form": "prijatelj", "lemma": "prijatelj", "ua": "друг", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "marco", "lemma": "Marco", "ua": "Марко", "lesson": false, "pos": "ім’я (чоловіче)"}, {"form": "talijan", "lemma": "Talijan", "ua": "італієць", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "a", "lemma": "a", "ua": "а; і", "lesson": false, "pos": "сполучник"}, {"form": "njegova", "lemma": "njegov", "ua": "його", "lesson": true, "pos": "присвійний займенник", "gram": "називний відмінок, жіночий рід"}, {"form": "žena", "lemma": "žena", "ua": "жінка; дружина", "lesson": true, "pos": "іменник, жіночий рід"}, {"form": "slovenka", "lemma": "Slovenka", "ua": "словенка", "lesson": true, "pos": "іменник, жіночий рід"}, {"form": "vidimo", "lemma": "vidimo se", "ua": "побачимося", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «vidimo se»"}, {"form": "se", "lemma": "vidimo se", "ua": "побачимося", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «vidimo se»"}, {"form": "nedjelju", "lemma": "nedjelja", "ua": "неділя", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (коли? — u nedjelju), однина"}, {"form": "zagrebu", "lemma": "Zagreb", "ua": "Загреб", "lesson": false, "pos": "назва місця", "gram": "місцевий відмінок (де?), однина"}, {"form": "pozdrav", "lemma": "pozdrav", "ua": "вітання", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "maksim", "lemma": "Maksim", "ua": "Максим", "lesson": false, "pos": "ім’я (чоловіче)"}]'::jsonb,
        '[{"question_ua": "Де Максим сьогодні?", "options": ["У Відні", "У Римі", "У Загребі"], "answer": "У Відні"}, {"question_ua": "Хто Марко?", "options": ["Словенець", "Італієць", "Угорець"], "answer": "Італієць"}, {"question_ua": "Коли Максим буде в Загребі?", "options": ["Завтра", "У п’ятницю", "У неділю"], "answer": "У неділю"}]'::jsonb, 50, 0.960, 30, 'PUBLISHED', 'claude_curriculum_a0_geography')
on conflict (code) do nothing;
insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
select 'reading_text', id, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_geography 20270101: уроки географії в модулі A0.13 (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.' from public.reading_texts t
 where source = 'claude_curriculum_a0_geography' and not exists (select 1 from public.content_reviews c where c.entity_id = t.id and c.notes = 'a0_geography 20270101: уроки географії в модулі A0.13 (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');

-- Самоперевірка: якщо щось не так — усе відкочується
do $$
declare v_words int; v_new int;
begin
  select count(*) into v_new from public.lexemes where source = 'claude_curriculum_a0_geography' and status = 'PUBLISHED';
  select count(*) into v_words from public.lesson_items where lesson_id in ('deac3708-02b5-56ed-bfba-20f24118497b', '004602db-528e-5818-bd66-11475f96bbe2') and item_type = 'lexeme';
  if v_new <> 35 or v_words <> 44 then raise exception 'Слів: нових %, в уроках % (очікувалось 35 і 44)', v_new, v_words; end if;
  if exists (select 1 from unnest(array['deac3708-02b5-56ed-bfba-20f24118497b', '004602db-528e-5818-bd66-11475f96bbe2']::uuid[]) l
     where (select count(*) from public.conversations c where c.lesson_id = l and c.status = 'PUBLISHED') <> 2
        or (select count(*) from public.lesson_items li where li.lesson_id = l and li.item_type = 'exercise' and li.required) <> 15
        or (select count(*) from public.lesson_items li where li.lesson_id = l and li.item_type = 'exercise' and not li.required) <> 2)
     or (select count(*) from public.lessons where unit_id = '9e901671-ff6b-5466-b890-e10caf4295cd' and status = 'PUBLISHED') <> 7 then
    raise exception 'Уроки географії: неправильний склад';
  end if;
  if (select count(*) from public.reading_texts where source = 'claude_curriculum_a0_geography') <> 1 then raise exception 'Немає тексту для читання'; end if;
  raise notice 'Готово: 20270101_2_a0_geography.sql — уроків 2, слів %, нових %, текстів 1', v_words, v_new;
end $$;

commit;

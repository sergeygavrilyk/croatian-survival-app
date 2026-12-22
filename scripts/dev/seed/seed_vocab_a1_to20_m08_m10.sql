-- Слова робочої бази (2026-12-22), яких немає в пакетах: лише для локальної / CI бази. Для 20261222_vocab_a1_to20_m08_m10.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '81f077f0-8c02-4f13-8252-fdfa5e3983c4', 'opća bolnica', 'opca bolnica', 'загальна лікарня', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Hitni prijem u općoj bolnici."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'opća bolnica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '90d5a8e7-d46a-445c-a6b5-1385fcdaf135', 'štaka', 'staka', 'милиця', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Hodanje na štakama."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'štaka');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b3e570da-5f02-4f11-9060-49ba6d526502', 'energija', 'energija', 'енергія', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Nakon odmora imam puno energije."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'energija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '26372446-75c8-443f-a0c0-df35ab06357e', 'bježati', 'bjezati', 'тікати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Djeca bježe od kiše pod krov."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bježati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '235b7176-7fb6-4153-8aff-fc7cad34a2b5', 'tuga', 'tuga', 'сум', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["U očima joj se vidjela tuga."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'tuga');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '432c1c76-e069-41c1-8922-5bef066d7174', 'sreća', 'sreca', 'щастя / удача', 'noun', 'A1', 'core', '{"loc": "sreći", "gender": "f"}'::jsonb, '["Želim vam puno sreće i zdravlja."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sreća');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f130d782-87fa-48b3-9be3-87ba57b99970', 'ljutnja', 'ljutnja', 'гнів / злість', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Njegova ljutnja brzo je prošla."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ljutnja');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f8a75881-e67f-4c9e-861b-0a2280b97205', 'suza', 'suza', 'сльоза', 'noun', 'A1', 'core', '{"loc": "suzi", "gender": "f", "plural": "suze"}'::jsonb, '["Suze radosnice."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'suza');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c5b73d10-9b0b-4322-9aa5-f7aad88b10d3', 'zahvaliti', 'zahvaliti', 'подякувати', 'verb', 'A1', 'core', '{"past": "zahvalio", "aspect": "pfv", "present": {"1p": "zahvalimo", "1s": "zahvalim", "2p": "zahvalite", "2s": "zahvališ", "3p": "zahvale", "3s": "zahvali"}}'::jsonb, '["Želim vam se zahvaliti na pomoći."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zahvaliti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f5df5559-bf15-4841-ba34-ca1fd3f5d3b8', 'pješačiti', 'pjesaciti', 'ходити пішки', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Volimo pješačiti po planinama."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pješačiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '409dc7dd-9aab-4c49-a846-8443892833b5', 'glazba', 'glazba', 'музика', 'noun', 'A1', 'core', '{"loc": "glazbi", "gender": "f"}'::jsonb, '["Slušam relajantnu glazbu.", "Glazba u kafiću."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'glazba');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b3eebe9d-6f04-42ba-9825-ad93be5da787', 'baviti se', 'baviti se', 'займатися', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Bavim se sportom.", "Čime se baviš u slobodno vrijeme?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'baviti se');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1fdef8ed-f46c-4949-8a19-f88814cb7f8d', 'medalja', 'medalja', 'медаль', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Osvojila je zlatnu medalju."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'medalja');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8ec6d2a0-e4cf-486f-ab73-4e12d5a24626', 'glazbenik', 'glazbenik', 'музикант', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["Na trgu svira ulični glazbenik."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'glazbenik');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8f0d0a3b-3764-45f3-b08f-b2501e062909', 'pjesma', 'pjesma', 'пісня / вірш', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Ova pjesma mi se jako sviđa."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pjesma');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '3440052f-7974-4f7f-b816-1721b04b8e6a', 'ideja', 'ideja', 'ідея', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Imam dobru ideju!"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ideja');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '7c4aa5d9-23db-4b5d-ac0e-05adca4486b9', 'vjerojatno', 'vjerojatno', 'вірогідно', 'adverb', 'A2', 'core', '{}'::jsonb, '["Vjerojatno ću zakasniti."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vjerojatno');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '89ebf81c-4ee6-4a5f-8269-5dc91c37aecb', 'glup', 'glup', 'дурний', 'adjective', 'A2', 'core', '{}'::jsonb, '["To je bilo glupo pitanje."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'glup');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '28c3f324-56b6-4c63-92a1-11c7715f3a09', 'ocijeniti', 'ocijeniti', 'оцінити', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Molimo vas da ocijenite našu uslugu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ocijeniti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '148fec8a-fc81-4272-8781-d0a40c611ef5', 'nebo', 'nebo', 'небо', 'noun', 'A1', 'core', '{"loc": "nebu", "gender": "n"}'::jsonb, '["Plavo nebo bez oblaka."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nebo');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1267b4fc-f2f7-4c7d-bf0a-91f306470ab6', 'padati', 'padati', 'падати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Vani pada kiša."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'padati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c9825e77-fad1-496a-9df5-4106c31d834b', 'viza', 'viza', 'віза', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Trebam li vizu za Hrvatsku?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'viza');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd897375e-4b58-4320-8f7e-0e1476048303', 'lokalan', 'lokalan', 'місцевий', 'adjective', 'A1', 'core', '{}'::jsonb, '["Ovaj sir je lokalan proizvod s otoka."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lokalan');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd2547bb2-62d0-4216-ab34-3ba33d11a00c', 'mediteranska klima', 'mediteranska klima', 'середземноморський клімат', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Blaga mediteranska klima."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mediteranska klima');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '401251c4-8ee3-43d3-8e1f-113432f12725', 'krajolik', 'krajolik', 'краєвид', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["Krajolik u Lici je prekrasan."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'krajolik');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '016a0c25-446c-4acb-8161-3a57e4823252', 'vinograd', 'vinograd', 'виноградник', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Sunčani brežuljkasti vinograd."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vinograd');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1f91bd25-8e93-476e-a3a1-f63233aae143', 'luka', 'luka', 'порт', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Trajekt stiže u luku u podne."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'luka');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2d86c50f-82b9-4faa-9e3f-a366a90a2630', 'svjetionik', 'svjetionik', 'маяк', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Visoki kameni svjetionik."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'svjetionik');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '72b6ebfb-493a-40e7-bfaf-c3554e410649', 'ribar', 'ribar', 'рибалка', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["Ribar je ujutro donio svježu ribu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ribar');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'bc24e461-6a92-48ca-ab97-0a4ad7206fa1', 'instalacija', 'instalacija', 'інсталяція', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Uspješna instalacija aplikacije."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'instalacija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '244a8e27-23cd-4fae-952c-06d5bf8ec218', 'jahta', 'jahta', 'яхта', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["U luci je velika jahta."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'jahta');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a2af4505-3d6c-46d2-aa97-994ed94d66b8', 'dubok', 'dubok', 'глибокий', 'adjective', 'A2', 'core', '{}'::jsonb, '["Ovdje je more jako duboko."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dubok');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ca88183c-58da-49c9-ae96-97d6b5f3ba29', 'plitak', 'plitak', 'мілкий', 'adjective', 'A2', 'core', '{}'::jsonb, '["Ovdje je more plitko, idealno za djecu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'plitak');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '88c251af-840d-4352-8a05-78ca8286f62c', 'cvijet', 'cvijet', 'квітка', 'noun', 'A1', 'core', '{"gender": "m", "plural": "cvjetovi"}'::jsonb, '["Kupio sam crveni cvijet."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'cvijet');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '012df61f-5925-44e8-93c7-96054a163803', 'drvo', 'drvo', 'дерево', 'noun', 'A1', 'core', '{"gender": "n", "plural": "stabla"}'::jsonb, '["Veliko drvo ispred kuće."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'drvo');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b237c457-18b5-4462-be7a-176686752b10', 'pješački most', 'pjesacki most', 'пішохідний міст', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Prelazak preko pješačkog mosta."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pješački most');

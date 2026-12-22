-- Слова робочої бази (2026-12-22), яких немає в пакетах: лише для локальної / CI бази. Для 20261222_vocab_a1_to20_m04_m07.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '805349ab-9510-4b58-8e1f-5448f919e7fc', 'praksa', 'praksa', 'практика', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Ljeti radim praksu u hotelu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'praksa');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8544423c-aa06-41f2-b356-e9ec21748cf3', 'arhitekt', 'arhitekt', 'архітектор', 'noun', 'A1', 'core', '{"loc": "arhitektu", "gender": "m", "plural": "arhitekti"}'::jsonb, '["Projekt novog stana radi arhitekt."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'arhitekt');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b80c205a-469e-4a56-b3a7-0d34f52a2717', 'cvjećarnica', 'cvjecarnica', 'квітковий магазин', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Buket ruža iz cvjećarnice."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'cvjećarnica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'cc94c202-a50d-4974-b473-55178e28e1cd', 'direktor', 'direktor', 'директор', 'noun', 'A1', 'core', '{"loc": "direktoru", "f_form": "direktorica", "gender": "m", "plural": "direktori"}'::jsonb, '["Sastanak s direktorom."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'direktor');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '633a7681-b893-46bd-a66e-31c4bd0f59b5', 'domovnica', 'domovnica', 'свідоцтво про громадянство', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Domovnica i rodni list."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'domovnica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd16c31ef-6baa-44ad-9f56-c0b5309e4e0e', 'ekonomska klasa', 'ekonomska klasa', 'економклас', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Karta za ekonomsku klasu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ekonomska klasa');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '022f1410-056b-46f2-88a2-7cd2d397b88c', 'elektronika', 'elektronika', 'електроніка', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Elektronika je na drugom katu trgovine."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'elektronika');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '7a7f6bde-fbea-46f0-baa6-e603e6cf1928', 'iskaznica', 'iskaznica', 'посвідчення', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Pokažite osobnu iskaznicu, molim."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'iskaznica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b2a88aee-7a54-4993-9346-484dbc097763', 'kanalizacija', 'kanalizacija', 'каналізація', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Gradska kanalizacija i vodovod."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kanalizacija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '79b5a420-3403-4757-aabb-59120d0e3c7f', 'kandidat', 'kandidat', 'кандидат', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["Na izborima je pet kandidata."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kandidat');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '016bc49a-b71e-4167-8089-ffaed1ee1958', 'knjižara', 'knjizara', 'книгарня', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Nova knjiga iz knjižare."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'knjižara');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a0c20dfc-da1a-4dfd-913e-90afde3518c5', 'lupati', 'lupati', 'грюкати, стукати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Netko stalno lupa vratima."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lupati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9dd845cc-f204-4325-a542-637023ebd779', 'mokar', 'mokar', 'мокрий', 'adjective', 'A2', 'core', '{}'::jsonb, '["Kosa mi je još mokra."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mokar');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '999fa797-6954-46b3-94bf-3a1f0745810a', 'monitor', 'monitor', 'монітор', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Veliki ekran monitora."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'monitor');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '11294896-d15f-4619-836f-a297bc8a3b00', 'mreža', 'mreza', 'мережа', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Nema mreže, ne mogu nazvati."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mreža');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9d007633-f4c6-4661-b94e-2646f37cf3dd', 'napisati', 'napisati', 'написати', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Moram napisati mail šefu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'napisati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '593ef5c2-969b-4f53-b421-1873afd9e4da', 'nezaposlenost', 'nezaposlenost', 'безробіття', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Nezaposlenost je ove godine manja."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nezaposlenost');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '041e04a0-04b6-4f5f-abe7-a84f5a62b601', 'noćna lampa', 'nocna lampa', 'нічна лампа', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Mala noćna lampa pokraj kreveta."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'noćna lampa');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '7e0f46dd-3361-4ddc-8d4d-ce5579733407', 'paziti', 'paziti', 'стежити; бути обережним', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Pazite na stepenice!"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'paziti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ac5c0c2d-3dd1-4d87-9e49-dda0b860a061', 'poslovni sastanak', 'poslovni sastanak', 'ділова зустріч', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Važan poslovni sastanak u uredu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poslovni sastanak');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1f956f95-0a49-47ec-be03-eaf7fd060a9f', 'pravo', 'pravo', 'право / правда', 'noun', 'A1', 'core', '{"loc": "pravu", "gender": "n", "plural": "prava"}'::jsonb, '["Imate pravo na besplatnu informaciju.", "U pravu ste."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pravo');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '40de72c0-1407-436b-a021-b792ada66c58', 'prevoditelj', 'prevoditelj', 'перекладач', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["Trebam sudskog prevoditelja."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prevoditelj');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'eec0c54a-cce6-4896-9887-13b4d44de37f', 'pristupni kod', 'pristupni kod', 'код доступу', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Unesite pristupni kod."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pristupni kod');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f9da4947-6b9c-40ec-b7ed-7608b65f069a', 'pritisnuti', 'pritisnuti', 'натиснути', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Pritisnite zeleni gumb."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pritisnuti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '3f98b3c3-8510-4c0b-b898-5c48f8806567', 'produžni kabel', 'produzni kabel', 'подовжувач', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Dugi produžni kabel."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'produžni kabel');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'bd7d97bd-998e-4480-82eb-9a2c0bdb04a0', 'program', 'program', 'програма', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Računalni program za rad."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'program');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '4416fa71-535a-4c18-a12d-744364054ffb', 'projekt', 'projekt', 'проєкт', 'noun', 'A1', 'core', '{"loc": "projektu", "gender": "m", "plural": "projekti"}'::jsonb, '["Radimo na novom projektu.", "Voditelj projekta."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'projekt');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '09229e93-c45f-4321-bb54-56d285b446e8', 'putovanje', 'putovanje', 'подорож', 'noun', 'A1', 'core', '{"loc": "putovanju", "gender": "n", "plural": "putovanja"}'::jsonb, '["Sretan put! Uživajte na putovanju.", "Planiram novo putovanje."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'putovanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e39b5d46-5f05-4659-83a8-8eb81eb5603e', 'robna kuća', 'robna kuca', 'універмаг', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Stara gradska robna kuća."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'robna kuća');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '30924c83-468c-44aa-b673-cb71810b6f5d', 'sigurnosna kopija', 'sigurnosna kopija', 'резервна копія', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Izrada sigurnosne kopije podataka."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sigurnosna kopija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd7f27bff-bf4f-49c5-8640-217217b32fa2', 'sjesti', 'sjesti', 'сісти', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Gdje mogu sjesti?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sjesti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '0d8a023a-0cb9-466f-ae15-f82f9134699a', 'trgovac', 'trgovac', 'торговець', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Trgovac mi je dao popust."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'trgovac');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a41db2ba-8547-4377-902c-61d78af9bb02', 'trošiti', 'trositi', 'витрачати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ne želim trošiti previše novca."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'trošiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '43a97a2c-a8ae-4057-81b8-5972bab975b0', 'uputiti', 'uputiti', 'спрямувати; направити', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Liječnik me uputio specijalistu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'uputiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '398a37b4-2d44-40b7-adc8-55a9916a5120', 'usluga', 'usluga', 'послуга', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Usluga u restoranu je bila spora."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'usluga');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '65d4520c-fb58-46cc-a842-6ebc6d7e3b5b', 'volan', 'volan', 'кермо', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Sjedni za volan, ti voziš."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'volan');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9c3807ea-48e3-4344-a936-49e9b1e2fcc5', 'vozilo', 'vozilo', 'транспортний засіб', 'noun', 'A2', 'core', '{"gender": "n"}'::jsonb, '["Vozilo je parkirano na krivom mjestu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vozilo');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6489430d-18ab-4f93-913a-4591d62aee70', 'zaposlen', 'zaposlen', 'зайнятий (на роботі) / працевлаштований', 'adjective', 'A1', 'core', '{"f": "zaposlena", "n": "zaposleno", "plural": "zaposleni"}'::jsonb, '["Trenutno nisam zaposlen.", "Jako sam zaposlen ovih dana."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zaposlen');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd4359160-e515-4b9f-9ab9-3c17d70887f0', 'zaposlenik', 'zaposlenik', 'працівник / співробітник', 'noun', 'A1', 'core', '{"f_form": "zaposlenica", "gender": "m", "plural": "zaposlenici"}'::jsonb, '["Tvrtka ima pedeset zaposlenika."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zaposlenik');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '5c9f5398-87ea-4bbe-9e02-f8ddc7b79aca', 'zaštita', 'zastita', 'захист', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Ne zaboravi zaštitu od sunca."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zaštita');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '460ec805-3734-4f47-995f-df9d8cb1c1a4', 'znanje', 'znanje', 'знання', 'noun', 'A2', 'core', '{"gender": "n"}'::jsonb, '["Tvoje znanje hrvatskog je odlično."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'znanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '18c70100-0d3b-4dda-9cf1-5ff43fa8e022', 'čistoća', 'cistoca', 'чистота', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["U hotelu je čistoća na prvom mjestu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'čistoća');

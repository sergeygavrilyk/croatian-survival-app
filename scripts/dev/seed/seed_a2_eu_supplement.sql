-- Слова робочої бази (2026-12-27): лише для локальної / CI бази, де їх немає. Для 20261231_a2_eu_module.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9ad550d7-086d-40a0-b41f-378115566381', 'demokracija', 'demokracija', 'демократія', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Sloboda govora važna je za demokraciju."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'demokracija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8b60ada5-820d-4f6b-b57e-91a051855a39', 'financirati', 'financirati', 'фінансувати', 'verb', 'B1', 'core', '{"aspect": "biasp"}'::jsonb, '["Projekt financira Europska unija."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'financirati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e5facda5-d962-4696-b60e-35496de9d50f', 'gospodarstvo', 'gospodarstvo', 'економіка', 'noun', 'B1', 'core', '{"gender": "n"}'::jsonb, '["Turizam je važan za hrvatsko gospodarstvo."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'gospodarstvo');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '97ea31de-cebc-4cc9-ac4a-f28ec90102eb', 'građanin', 'gradanin', 'громадянин', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Svaki građanin ima pravo glasa."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'građanin');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f51b61e1-51a1-4361-ae20-aad903727c18', 'kopno', 'kopno', 'материк; суша', 'noun', 'A2', 'core', '{"gender": "n"}'::jsonb, '["Trajekt vozi s otoka na kopno."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kopno');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2a40176c-76a3-4b51-baa5-1bbb559cd98a', 'korist', 'korist', 'користь', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kakva je korist od toga?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'korist');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'bdbf1ee3-d49a-44e6-a63a-c7e278c16a92', 'ministar', 'ministar', 'міністр', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Ministar zdravstva je posjetio bolnicu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ministar');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c11a33ff-7a83-4a83-a38b-26ae748e703a', 'mir', 'mir', 'спокій; мир', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Ostavi me na miru."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mir');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '864e4c62-4092-4355-a141-608b941c814e', 'nastati', 'nastati', 'виникнути', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Problem je nastao zbog kvara."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nastati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2fe0fb1e-f3f0-49d1-bcce-702459613896', 'neprijatelj', 'neprijatelj', 'ворог', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Nemaš ovdje neprijatelja."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'neprijatelj');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c8603da7-b4a0-409f-88ec-15858d80920e', 'podržati', 'podrzati', 'підтримати', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Uvijek ću te podržati."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'podržati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '0673dd34-5f37-4ada-9a62-796ac60da56f', 'poljoprivreda', 'poljoprivreda', 'сільське господарство', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Slavonija je poznata po poljoprivredi."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poljoprivreda');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '576e0190-9ae3-4d82-9b99-1def0d47f9d9', 'pravda', 'pravda', 'справедливість', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Tražimo pravdu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pravda');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c2e82327-b138-4226-8dcc-790c0359ddd7', 'predsjednik', 'predsjednik', 'президент', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Predsjednik je održao govor."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'predsjednik');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '539a586b-51a9-4ed8-97ec-35b0d4260a29', 'predstavljati', 'predstavljati', 'представляти', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ovaj projekt predstavlja velik izazov."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'predstavljati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'cfbcbeb1-7db3-439c-9b1b-4c86c76d6270', 'pregovarati', 'pregovarati', 'вести переговори', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Sindikat pregovara s upravom."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pregovarati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '897dd3f6-f18b-4cd1-a8f9-eed0da195d88', 'pregovori', 'pregovori', 'переговори', 'noun', 'B1', 'core', '{"gender": "m_pl"}'::jsonb, '["Pregovori traju već tjedan dana."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pregovori');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '185cf858-3fa2-4310-9dd6-46f8307fc88a', 'priznavanje', 'priznavanje', 'визнання', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Priznavanje diplome traje nekoliko mjeseci."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'priznavanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9451bb70-dfc1-4a7b-98c1-b1eef23b18e3', 'proces', 'proces', 'процес', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["Proces dobivanja vize je dug."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'proces');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '0f76b414-5ad8-421d-9fa3-04f8e5df5039', 'rat', 'rat', 'війна', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Rat je završio prije više od trideset godina."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'rat');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'dca1c85b-ce1f-47b3-98cd-4fc9d7e92b08', 'razmjena', 'razmjena', 'обмін', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Bio sam na razmjeni studenata u Zagrebu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'razmjena');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8a2d3544-5c6a-49db-a478-3d2123a3d0d8', 'raznolikost', 'raznolikost', 'різнобарвність', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Hrvatska je poznata po raznolikosti krajolika."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'raznolikost');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '560ff20c-81d7-4afa-a0d2-6960a36464e2', 'razvoj', 'razvoj', 'розвиток', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Razvoj djeteta je brz."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'razvoj');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '30f3351f-3e3e-4de5-b4ad-6132965979ef', 'referendum', 'referendum', 'референдум', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Održan je referendum o ulasku u Europsku uniju."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'referendum');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e5c78094-2b3a-4192-8ec9-cc4902065cca', 'reforma', 'reforma', 'реформа', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Vlada najavljuje reformu zdravstva."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'reforma');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '254b35e2-d75b-4686-b945-4afb71807e2a', 'savez', 'savez', 'союз', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Hrvatska je članica saveza NATO."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'savez');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8ac4b8f7-8ad5-4050-831d-a289ed27f743', 'sklad', 'sklad', 'гармонія', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Boje su u skladu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sklad');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2789eb75-08f0-4733-b02c-1b43953392c7', 'skladatelj', 'skladatelj', 'композитор', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Skladatelj je napisao novu operu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'skladatelj');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '377e7881-b3a2-4fa3-9585-eb4d250fd2b7', 'sloboda', 'sloboda', 'свобода', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Sloboda je najvažnija."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sloboda');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '4cd47297-b724-42a6-8476-7473c42feaa9', 'sporazum', 'sporazum', 'угода, договір', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Potpisali su sporazum."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sporazum');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd035e48c-839a-4374-b46a-bb90a40c3e56', 'spriječiti', 'sprijeciti', 'запобігти', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Kako spriječiti prehladu?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'spriječiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c445e47d-7c3f-4a1c-be2f-e8466679665b', 'stvoriti', 'stvoriti', 'створити', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Želimo stvoriti bolju budućnost."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'stvoriti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '21cf3008-7a35-4b5a-989f-1f31e5fcd336', 'suradnja', 'suradnja', 'співпраця', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Hvala na suradnji."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'suradnja');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6c5ea192-3c21-4ba2-8124-aab64279155b', 'tržište', 'trziste', 'ринок', 'noun', 'B1', 'core', '{"gender": "n"}'::jsonb, '["Tržište nekretnina raste."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'tržište');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8919c3fb-7dee-4850-b5b4-da0b403850fe', 'ulaganje', 'ulaganje', 'інвестиція, вкладення', 'noun', 'B1', 'core', '{"gender": "n"}'::jsonb, '["Ulaganje u obrazovanje se isplati."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ulaganje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1b3f5abd-ccf5-46d7-a116-7ea577b40745', 'valuta', 'valuta', 'валюта', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Koja je valuta u Hrvatskoj?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'valuta');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '10945005-9361-4b9f-8d86-1004ac5fe4b4', 'vlada', 'vlada', 'уряд', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Vlada je donijela nove mjere."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vlada');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '88fa0af7-709d-4a2e-9a1a-e4b910ba1489', 'vrijednost', 'vrijednost', 'вартість', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Vrijednost stana je porasla."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vrijednost');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '02061b4e-3749-4850-9ee5-78580f7f9657', 'zvijezda', 'zvijezda', 'зірка', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Na nebu vidimo mnogo zvijezda."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zvijezda');

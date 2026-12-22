-- Слова робочої бази (2026-12-22), яких немає в пакетах: лише для локальної / CI бази. Для 20261222_vocab_a1_to20_m11_m13.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e96178a3-97e7-49d7-b186-5d894fcb524c', 'arhitektura', 'arhitektura', 'архітектура', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Volim staru arhitekturu Splita."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'arhitektura');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '0a5ca2fc-2bb9-4033-8d9c-b8eae93efa88', 'misa', 'misa', 'меса (церковна служба)', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Na Badnjak idemo na misu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'misa');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '24c538ad-e7df-49b5-8dd2-e814b22ea1ce', 'lekcija', 'lekcija', 'урок', 'noun', 'A1', 'core', '{"loc": "lekciji", "gender": "f", "plural": "lekcije"}'::jsonb, '["Danas učimo novu lekciju.", "Pročitajte lekciju broj pet."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lekcija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'db3ed686-bc7d-4356-b9ae-c338c2549315', 'rečenica', 'recenica', 'речення', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Prevedite ovu rečenicu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'rečenica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1b49dcde-b093-418a-80ab-d280b139e2ff', 'prijevod', 'prijevod', 'переклад', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Trebam službeni prijevod dokumenta."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prijevod');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '08acb7a2-9c93-494a-b9e4-cbe5db81365a', 'napamet', 'napamet', 'напам''ять', 'adverb', 'A1', 'core', '{}'::jsonb, '["Naučila sam pjesmu napamet."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'napamet');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '43ab699e-9cc3-4b0d-864c-e553c44d7521', 'poštar', 'postar', 'поштар', 'noun', 'A1', 'core', '{"loc": "poštaru", "gender": "m", "plural": "poštari"}'::jsonb, '["Poštar je donio pismo."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poštar');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e88d41e6-752f-4b2b-934d-9cec88508d91', 'bankovni račun', 'bankovni racun', 'банківський рахунок', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Otvaranje bankovnog računa."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bankovni račun');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '3680172f-d45d-463f-b41a-758e63616fb9', 'državljanin', 'drzavljanin', 'громадянин', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["On je hrvatski državljanin."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'državljanin');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '87ffe13d-3b34-4928-949e-0c8e80b3ddc1', 'kreativan', 'kreativan', 'креативний', 'adjective', 'A2', 'core', '{}'::jsonb, '["Moja kći je jako kreativna."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kreativan');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd5ce5dc9-9d45-4414-8640-16f0b665bd7f', 'roditi se', 'roditi se', 'народитися', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Rodila sam se u Kijevu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'roditi se');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6705b22e-d71e-4a9d-9f44-9d40d8564c51', 'prijateljstvo', 'prijateljstvo', 'дружба', 'noun', 'A2', 'core', '{"gender": "n"}'::jsonb, '["Naše prijateljstvo traje dvadeset godina."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prijateljstvo');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1aca0232-bc59-4c40-90dc-ce654a4bf49e', 'kultura', 'kultura', 'культура', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Zanima me hrvatska kultura."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kultura');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '3e1de760-e2e5-43c5-b1d0-4618f4ac6dab', 'želja', 'zelja', 'бажання', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Moja najveća želja je putovati."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'želja');

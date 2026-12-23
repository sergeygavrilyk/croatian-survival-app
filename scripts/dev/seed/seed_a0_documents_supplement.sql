-- Слова робочої бази (2026-12-23): лише для локальної / CI бази, де їх немає. Для 20261227_a0_documents_module.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '5c50049b-490e-461d-b48d-37b8ceb1d740', 'vjenčani list', 'vjencani list', 'свідоцтво про шлюб', 'phrase', 'B1', 'core', '{}'::jsonb, '["Za prijavu trebate vjenčani list."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vjenčani list');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '08024c32-4fe2-4c50-a507-2b8472f0753b', 'sve je u redu', 'sve je u redu', 'все добре', 'phrase', 'A0', 'formulaic', '{}'::jsonb, '["Ne brini, sve je u redu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sve je u redu');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6c031ad1-f43f-4c7a-92e3-d642feeec801', 'sud', 'sud', 'суд', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Slučaj ide na sud."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sud');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '38b4ce93-a33d-4183-bc7a-3138c3366b24', 'sudac', 'sudac', 'суддя', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Sudac je dosudio penal."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sudac');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'cf11d501-9fbc-41eb-bcdf-2d43890d4c0d', 'odvjetnik', 'odvjetnik', 'адвокат', 'noun', 'B1', 'core', '{"gender": "m"}'::jsonb, '["Trebam dobrog odvjetnika."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'odvjetnik');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6c35f1c5-1794-4534-80b7-5f6087d5e805', 'presuda', 'presuda', 'вирок', 'noun', 'B1', 'core', '{"gender": "f"}'::jsonb, '["Presuda će biti izrečena sutra."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'presuda');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6a5798cf-83bd-409e-8390-058085c9fc3a', 'odluka', 'odluka', 'рішення', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["To je bila teška odluka."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'odluka');

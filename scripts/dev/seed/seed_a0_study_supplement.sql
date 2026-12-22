-- Слова робочої бази (2026-12-22): лише для локальної / CI бази, де їх немає. Для 20261225_a0_study_module.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '96bcac44-7323-4141-a0b3-4f4a68986ac5', 'povezati', 'povezati', 'зв''язати', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Povezat ću vas s kolegom."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'povezati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8196aff7-cd45-4d00-9afb-44120c402b7e', 'naglas', 'naglas', 'вголос', 'adverb', 'A2', 'core', '{}'::jsonb, '["Pročitaj tekst naglas."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'naglas');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '5caa5eff-378f-470f-815e-5243ec061b9a', 'tekst', 'tekst', 'текст', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Pročitajte tekst i odgovorite na pitanja."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'tekst');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd92c9bbc-4f03-48c9-9579-58bffaa2aa13', 'primjer', 'primjer', 'приклад', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["Možete li dati primjer?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'primjer');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '08dc91a6-ad04-47a9-8313-fdeb5435b26c', 'značenje', 'znacenje', 'значення', 'noun', 'B1', 'core', '{"gender": "n"}'::jsonb, '["Koje je značenje ove riječi?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'značenje');

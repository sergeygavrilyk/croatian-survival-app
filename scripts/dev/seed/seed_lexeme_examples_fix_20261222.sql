-- Слова робочої бази (2026-12-22), яких немає в пакетах: лише для локальної / CI бази. Для 20261222_lexeme_examples_fix.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a7d50c64-bbfb-4152-8902-3ae2fef3db79', 'kroz', 'kroz', 'через', 'preposition', 'A2', 'function_word', '{}'::jsonb, '["Riječ „kroz“ često se koristi u rečenicama."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kroz');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '64a66eb4-c34f-43c7-bcbf-30b1c2072b7c', 'osim', 'osim', 'крім', 'preposition', 'A2', 'function_word', '{}'::jsonb, '["Riječ „osim“ često se koristi u rečenicama."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'osim');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6daf692c-114f-48b2-86ca-4d0f6e62ba55', 'riječni most', 'rijecni most', 'річковий міст', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Stari kamen rijeke most."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'riječni most');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '4d76c142-a21f-4ca5-b02c-ef64126e30fd', 'zakon', 'zakon', 'закон', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Prema hrvatskom zakonu..."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zakon');

-- Слова робочої бази (2026-12-22), яких немає в пакетах: лише для локальної / CI бази. Для 20261222_vocab_a1_to20_m01_m03.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '09f167a1-29f4-40e0-9abd-67c8c3989641', 'bar', 'bar', 'бар; кафе', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["Čekam te u baru."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bar');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '31f0bf84-b26c-4b11-8559-2fae1601d385', 'dnevni raspored', 'dnevni raspored', 'денний розклад', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Moj osobni dnevni raspored."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dnevni raspored');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'fdb59c48-71f7-43e2-999e-784194d5f763', 'gostionica', 'gostionica', 'корчма', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Tradicionalna domaća gostionica."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'gostionica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1783b3e5-8d48-4209-a78e-9d4a73e896c2', 'kavana', 'kavana', 'кав''ярня', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Tradicionalna bečka kavana."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kavana');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a8bf579b-85da-4887-994e-d44aabd04ce8', 'kuharica', 'kuharica', 'кухарка / книга рецептів', 'noun', 'A1', 'core', '{"loc": "kuharici", "gender": "f", "plural": "kuharice"}'::jsonb, '["Stara kuharica s bakinim receptima."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kuharica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '75545d94-c111-44be-9744-d5c07ffc4cb8', 'kupnja', 'kupnja', 'покупка', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Kupnja traje samo nekoliko minuta."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kupnja');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6d157601-6bac-4a6e-a9f7-f002cbe6dddf', 'neobičan', 'neobican', 'незвичайний', 'adjective', 'A2', 'core', '{}'::jsonb, '["Imaš neobično ime."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'neobičan');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2b05ee7b-1144-4391-9bc2-0a339245ceac', 'odmoriti se', 'odmoriti se', 'відпочити', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Trebam se malo odmoriti."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'odmoriti se');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f2002868-33da-4d0c-99ca-4fa5b4129a0c', 'pizzerija', 'pizzerija', 'піцерія', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Večera u talijanskoj pizzeriji."]'::jsonb, 'standard', 'general', array['italianism']::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pizzerija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '76b64c45-21b7-4c3f-a2db-bd33ce93ca96', 'plaćanje', 'placanje', 'оплата / платіж', 'noun', 'A1', 'core', '{"loc": "plaćanju", "gender": "n", "plural": "plaćanja"}'::jsonb, '["Internetsko plaćanje je sigurno.", "Potvrda o plaćanju."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'plaćanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '74b18851-dcd8-4b74-9e6b-8274d0827654', 'praktičan', 'praktican', 'практичний', 'adjective', 'A2', 'core', '{"degree": "positive"}'::jsonb, '["Ovo je vrlo praktično rješenje."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'praktičan');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '662d4647-b6fc-46f3-a8fb-2d646bf7a6ab', 'prespavati', 'prespavati', 'переночувати', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Možemo li prespavati kod vas?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prespavati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '67c3c799-995a-4569-8dbf-4c75438892a6', 'restoran brze hrane', 'restoran brze hrane', 'ресторан швидкого харчування', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Ručak u restoranu brze hrane."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'restoran brze hrane');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'af24f625-fb20-4a40-9871-1eb87c97c449', 'roba', 'roba', 'товар', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Roba stiže u ponedjeljak."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'roba');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '180785c5-4a91-4615-9486-e6178c69d2e1', 'svejedno', 'svejedno', 'однаково / все одно', 'adverb', 'A0', 'formulaic', '{}'::jsonb, '["Meni je svejedno, odaberi ti."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'svejedno');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e0631dad-6b5e-4f15-9c91-2512702b0cd0', 'toaletni papir', 'toaletni papir', 'туалетний папір', 'phrase', 'A0', 'core', '{}'::jsonb, '["U kupaonici nema toaletnog papira."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'toaletni papir');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'de4b9cd3-18e9-468e-95c4-337fba028939', 'u principu', 'u principu', 'в принципі', 'phrase', 'A0', 'core', '{}'::jsonb, '["U principu se slažem s tobom."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'u principu');

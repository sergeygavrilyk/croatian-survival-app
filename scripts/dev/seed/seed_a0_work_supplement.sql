-- Слова робочої бази (2026-12-22): лише для локальної / CI бази, де їх немає. Для 20261224_a0_work_module.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '02febcea-d800-4df6-88b1-2ed4f1e8fc20', 'kanta', 'kanta', 'відро', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Baci to u kantu za smeće."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kanta');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'df03dc70-9d7a-42f8-9d33-e07022858bb9', 'brisati', 'brisati', 'видаляти', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Nemoj brisati te fotografije!"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'brisati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f939e742-38a6-4be2-bd01-b193063d60fa', 'blagajnik', 'blagajnik', 'касир', 'noun', 'A2', 'core', '{"gender": "m"}'::jsonb, '["Blagajnik mi je vratio krivi kusur."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'blagajnik');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '891ebb15-e196-4212-ac8d-67400a245205', 'radionica', 'radionica', 'майстерня; воркшоп', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Auto je danas u radionici."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'radionica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'aef40269-79b7-4a77-a574-f7a3cb88341d', 'mušterija', 'musterija', 'клієнт, покупець', 'noun', 'A2', 'core', '{"gender": "f"}'::jsonb, '["Konobar je donio račun mušteriji."]'::jsonb, 'colloquial', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mušterija');
-- mušterija — розмовне; стандартний відповідник — kupac (як у робочій базі)
update public.lexemes set standard_lexeme_id = (select id from public.lexemes where lower(lemma) = 'kupac' order by created_at limit 1)
 where lower(lemma) = 'mušterija' and standard_lexeme_id is null;
insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
select 'lexeme', x.id, 1, to_jsonb(x) - 'standard_lexeme_id', 'lexeme_standard_links 2026-11-13: mušterija → kupac (імітація запису робочої бази)'
  from public.lexemes x where lower(x.lemma) = 'mušterija'
   and not exists (select 1 from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = x.id);

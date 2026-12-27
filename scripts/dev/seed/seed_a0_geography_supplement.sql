-- Слова робочої бази (2026-12-27), яких немає в пакетах: лише для локальної / CI бази. Для 20270101_2_a0_geography.sql
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select t.lemma, t.normalized, t.ua, 'noun', t.cefr, 'core', t.forms, t.examples, 'standard', 'general', '{}'::text[], 'PUBLISHED'
  from (values ('ocean', 'ocean', 'океан', 'A2', '{"gender": "m"}'::jsonb, '["Nikad nisam vidjela ocean."]'::jsonb),
               ('gora', 'gora', 'гора', 'A2', '{"gender": "f"}'::jsonb, '["Vikendom idemo u gore."]'::jsonb),
               ('županija', 'zupanija', 'жупанія (область)', 'B1', '{"gender": "f"}'::jsonb, '["Zadar je središte Zadarske županije."]'::jsonb))
    as t(lemma, normalized, ua, cefr, forms, examples)
 where not exists (select 1 from public.lexemes x where lower(x.lemma) = t.lemma);

-- Дві фрази робочої бази, які виправляє supabase/data_fixes/20261228_phrases_punctuation.sql (стан до пакета).
insert into public.phrases (id, text_hr, normalized, ukrainian_translation, cefr, situation, status, source, register, regionality, usage_tags)
values ('534b2636-5876-45f3-a57a-bfcd5c1ceb67', 'imate li ovo u drugoj veličini', 'imate li ovo u drugoj veličini', 'чи є це в іншому розмірі', 'A0', 'shopping', 'PUBLISHED', 'migrated_from_lexemes', 'standard', 'general', '{}'),
       ('b97f3f9d-f08c-4e0d-94f3-ad114e0ce0df', 'laku noć i sanjajte lijepo', 'laku noć i sanjajte lijepo', 'надобраніч і солодких снів', 'A1', 'basics', 'PUBLISHED', 'migrated_from_lexemes', 'standard', 'general', '{}')
on conflict do nothing;

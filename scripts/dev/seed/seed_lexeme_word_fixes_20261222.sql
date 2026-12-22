-- Слова робочої бази (2026-12-22), яких немає в пакетах: лише для локальної / CI бази. Для 20261222_lexeme_word_fixes.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select v.id::uuid, v.lemma, v.norm, v.tr, v.pos, v.cefr, v.vt, v.forms::jsonb, v.ex::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
  from (values
    ('e8f562a7-5f52-4bbf-bc45-58a9c3012964', 'pijesok', 'pijesok', 'пісок', 'noun', 'A1', 'core', '{"loc": "pijesku", "gender": "m"}', '["Topli pijesok na pješčanoj plaži."]'),
    ('d9e52036-ae3f-4721-9a73-691974436556', 'pijesak', 'pijesak', 'пісок', 'noun', 'A1', 'core', '{"gender": "m"}', '["Djeca se igraju u pijesku."]'),
    ('4a79772c-7f6c-4f5b-b0d6-7267d4b791fb', 'naprimjer', 'naprimjer', 'наприклад', 'adverb', 'A1', 'core', '{}', '["Volim voće, naprimjer jabuke i kruške."]'),
    ('fde7a403-26fd-44bd-88af-5678bebc122a', 'na primjer', 'na primjer', 'наприклад', 'phrase', 'A1', 'chunk', '{}', '["Volim stare filmove, na primjer komedije."]'),
    ('e6da6d51-4ccf-4bff-9200-d9060b3e4211', 'povrtnjar', 'povrtnjar', 'город', 'noun', 'A1', 'core', '{"gender": "m"}', '["Domaći povrtnjar s rajčicama."]'),
    ('af9c5603-ce19-4513-a2e1-336e9977f93a', 'invalidskim kolicima', 'invalidskim kolicima', 'інвалідна коляска', 'phrase', 'A1', 'chunk', '{}', '["Kretanje u invalidskim kolicima."]'),
    ('669dbf0c-92d8-49e3-a3f7-886a5e11d090', 'stalak za kišobrani', 'stalak za kisobrani', 'підставка для парасоль', 'phrase', 'A1', 'chunk', '{}', '["Stalak za kišobrane u hodniku."]'),
    ('2b9f9b90-a95e-4d5f-86af-bf09ee5d4bef', 'suhozid', 'suhozid', 'сухостій', 'noun', 'A1', 'core', '{"gender": "m"}', '["Tradicionalni dalmatinski suhozid."]'),
    ('899f6bd1-4a39-4f2a-bad4-81262379e862', 'ribarska mreža', 'ribarska mreza', 'рибальська мережа', 'phrase', 'A1', 'chunk', '{}', '["Stara ribarska mreža."]'),
    ('0c787ad3-97ed-412a-a9c7-f872c14353eb', 'koliko', 'koliko', 'скільки', 'adverb', 'A0', 'function_word', '{}', '["Koliko to košta?", "Koliko je sati?"]'),
    ('4f0968e0-63b9-4350-903b-58f9085d6d70', 'sat', 'sat', 'годинник / година', 'noun', 'A0', 'core', '{"loc": "satu", "gender": "m", "plural": "sati"}', '["Koliko je sati?", "Moj ručni sat."]')
  ) as v(id, lemma, norm, tr, pos, cefr, vt, forms, ex)
 where not exists (select 1 from public.lexemes l where lower(l.lemma) = lower(v.lemma));
-- як у робочій базі: koliko має приклад «Koliko je sati?», як і sat
update public.lexemes set examples = '["Koliko to košta?", "Koliko je sati?"]'::jsonb where lemma = 'koliko' and not examples ? 'Koliko je sati?';

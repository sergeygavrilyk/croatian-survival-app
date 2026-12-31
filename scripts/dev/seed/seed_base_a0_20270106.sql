-- Слова робочої бази (2026-12-31), яких немає в пакетах: лише для локальної / CI бази. Для 20270106_2_base_a0.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select v.id::uuid, v.lemma, v.norm, v.tr, v.pos, v.cefr, v.vt, v.forms::jsonb, v.ex::jsonb, v.reg, 'general', '{}'::text[], 'PUBLISHED'
  from (values
    ('0c7402b5-c9ec-4b7d-aaf4-32a6d3c49f43', 'a', 'a', 'а', 'conjunction', 'A1', 'function_word', '{}', '["Ja radim, a ti se odmaraš."]', 'standard'),
    ('89668485-0d22-4179-a248-7796fbc37c1e', 'dio', 'dio', 'частина', 'noun', 'A2', 'core', '{"gender": "n"}', '["Ovo je najljepši dio grada."]', 'standard'),
    ('cf9e570b-0218-4032-8ffd-96b572cde135', 'i', 'i', 'і / та', 'conjunction', 'A1', 'function_word', '{}', '["Kava i kolač, molim."]', 'standard'),
    ('e1d3d88d-44b2-4fa5-a9b9-c4cd366079a8', 'izvoli', 'izvoli', 'прошу (тобі)', 'phrase', 'A0', 'formulaic', '{}', '["Izvoli, ovo je za tebe."]', 'informal'),
    ('aef5bd37-86aa-494b-8667-ab58f3731820', 'kazati', 'kazati', 'сказати', 'verb', 'A1', 'core', '{"aspect": "biasp"}', '["Što ti je kazao liječnik?"]', 'standard'),
    ('c06bcb94-dc62-48c0-bb70-356409df78bc', 'li', 'li', 'чи (питальна частка)', 'particle', 'A1', 'function_word', '{}', '["Govorite li hrvatski?"]', 'standard'),
    ('b6d442ce-8fbe-4697-8bf1-f17b9d62891e', 'moguć', 'moguc', 'можливий', 'adjective', 'A1', 'core', '{}', '["Je li moguć popust?"]', 'standard'),
    ('8796db36-7e6d-473a-9df5-f807d5103ded', 'moliti', 'moliti', 'просити', 'verb', 'A1', 'core', '{"aspect": "ipfv"}', '["Moram vas moliti za pomoć."]', 'standard'),
    ('89b6be3a-dfb2-46e4-85ff-5c0d491336ec', 'na', 'na', 'на', 'preposition', 'A1', 'function_word', '{}', '["Knjiga je na stolu."]', 'standard'),
    ('d3b3055a-d200-45ec-a24d-b8c119bd0c08', 'nemati', 'nemati', 'не мати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}', '["Teško je nemati posao."]', 'standard'),
    ('cc9b6a8d-e517-464a-96a5-3fb7b33a625b', 'o', 'o', 'про', 'preposition', 'A1', 'function_word', '{}', '["Razgovaramo o poslu."]', 'standard'),
    ('af072fd8-5385-40a6-9b89-e9ffc1e81e23', 'pa', 'pa', 'а, і, отже', 'conjunction', 'A1', 'core', '{}', '["Bio sam umoran, pa sam ostao kod kuće."]', 'standard'),
    ('f514dcae-5a35-46f4-bd5d-0f8805c96d88', 'po', 'po', 'по', 'preposition', 'A1', 'function_word', '{}', '["Idem po kruh u pekaru."]', 'standard'),
    ('b3001478-2778-4f4c-8a53-ba25549b8df4', 'potreban', 'potreban', 'потрібний', 'adjective', 'B1', 'core', '{"degree": "positive"}', '["Je li potreban dokument s fotografijom?"]', 'standard'),
    ('e7422ac9-1f61-4b94-9806-16f1b187c814', 'preko', 'preko', 'через', 'preposition', 'A2', 'core', '{}', '["Idemo preko mosta."]', 'standard'),
    ('37250e91-6fe5-40eb-a5f5-c9e66f00ceb9', 'se', 'se', 'ся / себе', 'pronoun', 'A1', 'core', '{}', '["Kako se zoveš?"]', 'standard'),
    ('1e77cc67-f1d8-4421-b087-96cd1f3af421', 'u', 'u', 'в / у', 'preposition', 'A1', 'function_word', '{}', '["Živim u Zagrebu."]', 'standard'),
    ('9ff00866-a53c-4fcb-9a9d-e9bde2960a73', 'zatvoren', 'zatvoren', 'зачинений / закритий', 'adjective', 'A0', 'core', '{"f": "zatvorena", "n": "zatvoreno"}', '["Restoran je zatvoren nedjeljom."]', 'standard'),
    ('82ec94f1-ddae-4342-a5cf-3c28d08f21c1', 'zbog', 'zbog', 'через (з причини)', 'preposition', 'A2', 'core', '{}', '["Zakasnila sam zbog prometa."]', 'standard'),
    ('c8f28bd5-f087-49af-b45b-2dd0281a655c', 'zrak', 'zrak', 'повітря', 'noun', 'A2', 'core', '{"gender": "m"}', '["Zrak je danas jako čist."]', 'standard')
  ) as v(id, lemma, norm, tr, pos, cefr, vt, forms, ex, reg)
 where not exists (select 1 from public.lexemes l where lower(l.lemma) = lower(v.lemma));

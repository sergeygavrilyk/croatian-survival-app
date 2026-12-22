-- Дієслова робочої бази (2026-12-22): лише для локальної / CI бази, де їх може не бути. Для 20261223_core_verbs_a0_a1.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c5d62b0f-2d71-4852-b883-04e01032b13f', 'birati', 'birati', 'обирати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Teško mi je birati između ova dva stana."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'birati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8b020dbd-8319-4b90-8346-f4aeb9b2f2be', 'davati', 'davati', 'давати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ova banka daje dobre kredite."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'davati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'fb404e0e-7d86-4336-9525-376be8b1b1d8', 'dobiti', 'dobiti', 'отримати / здобути', 'verb', 'A1', 'core', '{"past": "dobio", "aspect": "pfv", "present": {"1p": "dobijemo", "1s": "dobijem", "2p": "dobijete", "2s": "dobiješ", "3p": "dobiju", "3s": "dobije"}}'::jsonb, '["Dobio sam vašu poruku.", "Gdje mogu dobiti informaciju?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dobiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ad13a64c-a8a4-4877-9bf4-be772a23853f', 'dobivati', 'dobivati', 'отримувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Svaki dan dobivam puno mailova."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dobivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'bb435ef2-67a8-4d37-b978-cff9c4d0415a', 'dogoditi se', 'dogoditi se', 'статися', 'verb', 'A2', 'core', '{"past": "dogodilo se", "aspect": "pfv"}'::jsonb, '["Što se dogodilo?", "Jučer mi se dogodila čudna stvar."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dogoditi se');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '7c6ccbe6-c2ba-447e-898b-b6624c925356', 'donositi', 'donositi', 'приносити', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Poštar donosi pisma ujutro."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'donositi');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9c253a25-1a12-4f56-a3bd-99c1b218cc88', 'držati', 'drzati', 'тримати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Drži se za ogradu, stepenice su klizave."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'držati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '07076625-d765-4c25-841e-34e95974daad', 'graditi', 'graditi', 'будувати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Grad gradi novi most."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'graditi');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'dce6e8a7-816b-442c-80d1-fbbba01681c1', 'hodati', 'hodati', 'ходити', 'verb', 'A1', 'core', '{"past": "hodao", "aspect": "ipfv", "present": {"1p": "hodamo", "1s": "hodam", "2p": "hodate", "2s": "hodaš", "3p": "hodaju", "3s": "hoda"}}'::jsonb, '["Volim hodati pješice do posla."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'hodati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '670d2d4f-34e7-46e4-a34c-ebac0878c053', 'istražiti', 'istraziti', 'дослідити; оглянути', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Želimo istražiti otok biciklom."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'istražiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '94a55b8d-43de-415c-85a3-ee197e3a67e0', 'izabrati', 'izabrati', 'обрати', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Ne znam koju haljinu izabrati."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'izabrati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b0a31f50-56f4-4cde-b762-d9a48f9d8183', 'iznajmljivati', 'iznajmljivati', 'здавати/орендувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ljeti iznajmljujemo sobe turistima."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'iznajmljivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'fedb22bc-cebd-493f-8f89-f253a15d612a', 'kontrolirati', 'kontrolirati', 'контролювати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Moram kontrolirati šećer u krvi."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kontrolirati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b6afec43-887f-4d1b-8cfd-54093e01b94e', 'koristiti', 'koristiti', 'використовувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Smijem li koristiti vaš telefon?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'koristiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c502decd-3825-4de0-a0b0-97a49d70de38', 'kupovati', 'kupovati', 'купувати (процес)', 'verb', 'A1', 'core', '{"past": "kupovao", "aspect": "ipfv", "present": {"1p": "kupujemo", "1s": "kupujem", "2p": "kupujete", "2s": "kupuješ", "3p": "kupuju", "3s": "kupuje"}}'::jsonb, '["Volim kupovati preko interneta.", "Gdje kupujete voće?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kupovati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '13b5d25c-00b4-4222-b3eb-ba6853d3ba09', 'letjeti', 'letjeti', 'летіти', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ne volim letjeti avionom."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'letjeti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'bb967c75-f127-40b4-99dc-2002113e98f1', 'morati', 'morati', 'мусити / бути зобов''язаним', 'verb', 'A1', 'core', '{"aspect": "ipfv", "present": {"1p": "moramo", "1s": "moram", "2p": "morate", "2s": "moraš", "3p": "moraju", "3s": "mora"}}'::jsonb, '["Moram ići.", "Morate platiti."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'morati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd8369cb9-185f-447b-8e45-ebad8142ef60', 'moći', 'moci', 'могти', 'verb', 'A1', 'core', '{"past": "mogao", "aspect": "ipfv", "present": {"1p": "možemo", "1s": "mogu", "2p": "možete", "2s": "možeš", "3p": "mogu", "3s": "može"}}'::jsonb, '["Mogu li platiti?", "Ne mogu danas."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'moći');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '83c0cd52-6adc-43b3-a72a-461b05fd9489', 'napraviti', 'napraviti', 'зробити', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Što ćemo napraviti za večeru?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'napraviti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '5d90a70e-fc9f-4b3d-9981-1a5ab4bb9431', 'oprati', 'oprati', 'помити', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Moram oprati kosu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'oprati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '30a10029-f299-4836-b687-50c4beb5e53f', 'osjetiti', 'osjetiti', 'відчути', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Osjetila sam miris mora."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'osjetiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b53ff49d-871a-47fc-99d7-f46ad0368006', 'otvarati', 'otvarati', 'відкривати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Trgovina se otvara u osam."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'otvarati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f051c3ad-4785-4371-be56-199d0dd1c8de', 'očekivati', 'ocekivati', 'очікувати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Očekujem paket danas."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'očekivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '120c76b3-eccc-49b3-8d8e-8e873d4bf718', 'pamtiti', 'pamtiti', 'пам''ятати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ne pamtim dobro imena."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pamtiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '7c2e048a-be95-4612-90d5-b62882962949', 'pokazivati', 'pokazivati', 'показувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Navigacija pokazuje krivi put."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pokazivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b71af656-284d-4c1b-9ca4-0cf39c3667d7', 'pokušati', 'pokusati', 'спробувати', 'verb', 'A1', 'core', '{"past": "pokušao", "aspect": "pfv", "present": {"1p": "pokušamo", "1s": "pokušam", "2p": "pokušate", "2s": "pokušaš", "3p": "pokušaju", "3s": "pokuša"}}'::jsonb, '["Moram to ponovo pokušati.", "Pokušat ću sutra."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pokušati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd2992306-c316-4d32-82b6-aebfc0e282be', 'popiti', 'popiti', 'випити', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Idemo popiti kavu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'popiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd6d6abd8-5cd8-4eba-81c4-24e34a511030', 'posjećivati', 'posjecivati', 'відвідувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ljeti često posjećujem baku na otoku."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'posjećivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '210d4ed8-6a93-4071-943d-7a2c3771a3fe', 'pripremiti', 'pripremiti', 'підготувати / приготувати', 'verb', 'A1', 'core', '{"past": "pripremio", "aspect": "pfv", "present": {"1p": "pripremimo", "1s": "pripremim", "2p": "pripremite", "2s": "pripremiš", "3p": "pripreme", "3s": "pripremi"}}'::jsonb, '["Moram pripremiti prezentaciju.", "Pripremam večeru."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pripremiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '79c1ce37-377d-415e-9a8d-08ebeb8fac17', 'pričati', 'pricati', 'розповідати; розмовляти', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Baka voli pričati o mladosti."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pričati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '970a1735-c575-4d5c-bf16-dcd02b3a50d4', 'puniti', 'puniti', 'заряджати; наповнювати', 'verb', 'A1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Mobitel punim preko noći."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'puniti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '281e774b-0887-4b9d-8ec6-7cf3a296aff2', 'radovati se', 'radovati se', 'радіти', 'verb', 'A1', 'core', '{"past": "radovao se", "aspect": "ipfv", "present": {"1p": "radujemo se", "1s": "radujem se", "2p": "radujete se", "2s": "raduješ se", "3p": "raduju se", "3s": "raduje se"}}'::jsonb, '["Radujem se našem susretu.", "Djeca se raduju moru."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'radovati se');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '51e77656-3936-4eea-a98d-223e3e5b5fac', 'rasti', 'rasti', 'рости', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Cijene stalno rastu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'rasti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9d9dd0cf-9ad3-42a3-8f9f-ccfb0507bbd9', 'riješiti', 'rijesiti', 'вирішити', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Moramo riješiti ovaj problem."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'riješiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c26056f1-6b71-429e-a68e-19d3d26f3cd4', 'shvatiti', 'shvatiti', 'зрозуміти, осягнути', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Nisam shvatila pitanje."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'shvatiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e99aa117-3777-4da0-8207-75c6526a6059', 'skakati', 'skakati', 'стрибати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Djeca vole skakati u more."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'skakati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b994a3b6-cb26-4e29-958a-2cd8063fc47a', 'sresti', 'sresti', 'зустріти (когось випадково)', 'verb', 'A1', 'core', '{"past": "sreo", "aspect": "pfv", "present": {"1p": "sretnemo", "1s": "sretnem", "2p": "sretnete", "2s": "sretneš", "3p": "sretnu", "3s": "sretne"}}'::jsonb, '["Sreo sam prijatelja u gradu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sresti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9dfb496b-9955-446d-8d35-92580d5f9e5f', 'uživati', 'uzivati', 'насолоджуватися', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Uživamo u odmoru."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'uživati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'cfde11c3-12b1-4bba-981e-069b33047cd5', 'voditi', 'voditi', 'вести', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ova cesta vodi do mora."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'voditi');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '71cf24d0-f16a-44a0-8c72-5dcd4010dd8d', 'zabaviti se', 'zabaviti se', 'розважитися / повеселитися', 'verb', 'A1', 'core', '{"past": "zabavio se", "aspect": "pfv", "present": {"1p": "zabavimo se", "1s": "zabavim se", "2p": "zabavite se", "2s": "zabaviš se", "3p": "zabave se", "3s": "zabavi se"}}'::jsonb, '["Lijepo se zabavite!", "Dobro smo se zabavili vikendom."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zabaviti se');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '02000b08-6e1f-4db7-9689-a3114d945ca7', 'zaraditi', 'zaraditi', 'заробити', 'verb', 'A1', 'core', '{"aspect": "pfv"}'::jsonb, '["Ljeti mogu zaraditi više novca."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zaraditi');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2fb9682d-90ea-4278-a579-36569d10dcab', 'zarađivati', 'zaradivati', 'заробляти', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Koliko zarađuješ mjesečno?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zarađivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2e83a70d-92da-4113-9b4a-4d80eabdb75f', 'zatvarati', 'zatvarati', 'закривати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Trgovina se zatvara u osam."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zatvarati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '3e5a2c2e-bc91-4163-b8c6-83eb540b7416', 'značiti', 'znaciti', 'означати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Što znači ova riječ?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'značiti');

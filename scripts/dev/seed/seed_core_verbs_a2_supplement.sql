-- Дієслова робочої бази (2026-12-22): лише для локальної / CI бази, де їх може не бути. Для 20261223_core_verbs_a2.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ce62bcdc-b791-457b-b145-e9892f200574', 'dogovarati', 'dogovarati', 'домовлятися', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Još dogovaramo termin sastanka."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dogovarati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f6cba675-9c11-4a35-984d-ca2d92788b9f', 'dokazati', 'dokazati', 'довести', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Možete li dokazati da ste platili?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dokazati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '85e8ad0b-718f-4c98-aa8d-3addef1eadb5', 'dopuštati', 'dopustati', 'дозволяти', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Roditelji mu ne dopuštaju izlaziti noću."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dopuštati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2f3d2b71-d7f1-4253-99e2-a7bca91f31c3', 'dovršiti', 'dovrsiti', 'завершити', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Moram dovršiti izvještaj do petka."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dovršiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c1842b71-57d8-4b96-9b0d-cc49c8f8c3ef', 'htjeti', 'htjeti', 'хотіти', 'verb', 'A1', 'core', '{"past": "htio", "aspect": "ipfv", "present": {"1s": "hoću", "2s": "hoćeš", "3s": "hoće"}, "negative": "neću"}'::jsonb, '["Hoćeš li kavu?", "Hoću ići kući."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'htjeti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '66538460-c92c-4486-b62a-3752530d3b71', 'isplatiti', 'isplatiti', 'виплатити', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Plaću će nam isplatiti petnaestog."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'isplatiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a725f05d-6cd4-4a80-86d8-ea6b6a2ff841', 'isporučiti', 'isporuciti', 'доставити', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Robu ćemo isporučiti u roku od tri dana."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'isporučiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c63c750d-ce16-4b2d-831e-1ca2d9040834', 'ispunjavati', 'ispunjavati', 'заповнювати; виконувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ispunjavam obrazac za vizu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ispunjavati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b3e88b67-5174-49d2-a65e-25e41aa95072', 'izbjeći', 'izbjeci', 'уникнути', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Krenuli smo rano da izbjegnemo gužvu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'izbjeći');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6273f4d1-ca20-41a3-8f17-6f191779f5fc', 'izračunati', 'izracunati', 'порахувати', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Možete li izračunati ukupnu cijenu?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'izračunati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '010958a5-2188-4c80-a4b0-ed08a5b38b92', 'kontaktirati', 'kontaktirati', 'зв''язатися', 'verb', 'A2', 'core', '{"aspect": "biasp"}'::jsonb, '["Za više informacija kontaktirajte recepciju."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kontaktirati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a79d2846-565a-4f09-afff-611b358b36b3', 'kršiti', 'krsiti', 'порушувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ne smijete kršiti pravila."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kršiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '183d0a62-973e-40e8-82e0-53b0c638a631', 'lagati', 'lagati', 'брехати', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Nemoj mi lagati."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lagati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '273b94ee-e15a-48f4-a0d4-d7b7664b68ac', 'liječiti', 'lijeciti', 'лікувати', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ovaj liječnik liječi alergije."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'liječiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'b2390ff4-e9b0-47e4-af15-f86306cfe765', 'maknuti', 'maknuti', 'прибрати; відсунути', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Makni auto s ceste."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'maknuti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ba10cd2d-b94f-46a4-9e8e-3882380b1928', 'naplaćivati', 'naplacivati', 'стягувати оплату', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Parkiranje se naplaćuje."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'naplaćivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e6cc3fcd-90ea-4c81-9b50-bdc93f6938d4', 'obavještavati', 'obavjestavati', 'повідомляти', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Redovito vas obavještavamo o novostima."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'obavještavati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1daa8734-b458-4955-b5e7-cba5f9cbb7b3', 'odbijati', 'odbijati', 'відмовляти; відхиляти', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Dijete odbija jesti povrće."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'odbijati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9224cfe1-b7f8-40fb-91f6-eec119259ad1', 'održavati', 'odrzavati', 'проводити; підтримувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Tko održava zgradu?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'održavati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '7ad49741-dd70-4929-8f7a-aafeec9b7269', 'opisivati', 'opisivati', 'описувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Knjiga opisuje život na otoku."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'opisivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '4821e233-3a88-4a79-b30f-c1b41aee3fd0', 'opraštati', 'oprastati', 'пробачати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Teško mi je opraštati laži."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'opraštati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd44c5b13-14d1-4e37-919f-e112151996c7', 'ostajati', 'ostajati', 'залишатися', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ne ostajem dugo, samo pet minuta."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ostajati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c10d4fb3-6134-40b1-accd-c17cdee19228', 'ovisiti', 'ovisiti', 'залежати', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Sve ovisi o vremenu."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ovisiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2759f4ed-becd-43b6-bd97-ca26bf705a7c', 'postizati', 'postizati', 'досягати', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Učenici postižu dobre rezultate."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'postizati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '37b1b997-0bc6-4a31-b2b6-20c613906931', 'posuđivati', 'posudivati', 'позичати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ne volim posuđivati novac."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'posuđivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '88a99fa3-8590-495b-ab63-6ecf160a3880', 'predomisliti se', 'predomisliti se', 'передумати', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Predomislila sam se, ostajem."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'predomisliti se');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'cb775ab8-ee0e-4a0c-807f-9419c2905332', 'prelaziti', 'prelaziti', 'переходити', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Djeca prelaze cestu na zebri."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prelaziti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'de10d6b2-be6c-4eec-bd71-424d6c7b758b', 'preporučivati', 'preporucivati', 'рекомендувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Liječnik mi preporučuje odmor."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'preporučivati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8bc490a4-2fc3-474c-9a6f-eaba87879482', 'pretpostaviti', 'pretpostaviti', 'припустити', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Pretpostavimo da vlak kasni sat vremena."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pretpostaviti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ee96abb3-5963-49be-8204-5fd73fae1325', 'primijetiti', 'primijetiti', 'помітити', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Nisam primijetio da si se ošišala."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'primijetiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8547ea68-aa3c-4319-aec1-3841f2fd6f92', 'proizvoditi', 'proizvoditi', 'виробляти', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ova tvornica proizvodi namještaj."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'proizvoditi');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'bb8edbff-5989-4ff1-9b48-dda8d101017d', 'razlikovati se', 'razlikovati se', 'відрізнятися', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Dijalekti se jako razlikuju."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'razlikovati se');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2e7e6b05-f311-4e74-bbef-1284141756ed', 'razmišljati', 'razmisljati', 'міркувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Razmišljam o selidbi u Split."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'razmišljati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '033f8ac5-70d9-4da3-b1a9-a25c9a04efdd', 'saznati', 'saznati', 'довідатися', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Kako mogu saznati rezultate?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'saznati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f8fd6617-8188-4e70-a7fa-a79a06c9840c', 'smanjiti', 'smanjiti', 'зменшити', 'verb', 'A2', 'core', '{"aspect": "pfv"}'::jsonb, '["Smanjite brzinu!"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'smanjiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd0e5bf1d-9375-4991-9fb9-b8234ccaaa25', 'spašavati', 'spasavati', 'рятувати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Spasioci spašavaju turiste s otoka."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'spašavati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd23c3f61-15f7-468e-84b1-40bbb46fd2b3', 'tvrditi', 'tvrditi', 'стверджувати', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Tvrdi da nije ništa vidio."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'tvrditi');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '659baef2-6c11-47d8-9ade-edd947414c3b', 'ulagati', 'ulagati', 'інвестувати; вкладати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Ulažemo u obrazovanje djece."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ulagati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'aa637583-0e4b-4cd4-9442-b5a177079b3c', 'upravljati', 'upravljati', 'керувати', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Tko upravlja ovom tvrtkom?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'upravljati');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd638368b-859a-4040-a76f-e8b549f0e53e', 'zabraniti', 'zabraniti', 'заборонити', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Zabranili su vožnju kroz centar."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zabraniti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6a1b3124-3e5c-4091-8f78-13a536d2ad14', 'zamisliti', 'zamisliti', 'уявити', 'verb', 'B1', 'core', '{"aspect": "pfv"}'::jsonb, '["Zamisli da živiš na otoku."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zamisliti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '4993ae64-77a7-4ff8-ab0a-4a43f24f36cc', 'štetiti', 'stetiti', 'шкодити', 'verb', 'B1', 'core', '{"aspect": "ipfv"}'::jsonb, '["Previše sunca šteti koži."]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'štetiti');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '517294bc-4429-4e87-bd51-ab4624744c08', 'šutjeti', 'sutjeti', 'мовчати', 'verb', 'A2', 'core', '{"aspect": "ipfv"}'::jsonb, '["Zašto šutiš?"]'::jsonb, 'standard', 'general', array[]::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'šutjeti');

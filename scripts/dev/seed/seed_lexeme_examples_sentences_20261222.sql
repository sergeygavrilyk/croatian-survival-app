-- Слова робочої бази (2026-12-22), яких немає в пакетах: лише для локальної / CI бази. Для 20261222_lexeme_examples_sentences.sql

insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '11dcc2ff-a6dc-45a8-a989-7f9be169c85b', 'advokat', 'advokat', 'адвокат / юрист', 'noun', 'A1', 'core', '{"loc": "advokatu", "gender": "m", "plural": "advokati"}'::jsonb, '["Pravni savjet kod advokata."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'advokat');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '86428f92-7d52-49e7-a7ff-a8b6e788bc74', 'asfaltirana cesta', 'asfaltirana cesta', 'асфальтована дорога', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Nova asfaltirana cesta prema selu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'asfaltirana cesta');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '029b0d3e-1c8c-4613-848b-3e3f6f8b0398', 'autosjedalica', 'autosjedalica', 'автокрісло дитяче', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Sigurna autosjedalica za dijete."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'autosjedalica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '51c78afd-4b69-4006-805f-e315a7e526f7', 'baza', 'baza', 'база', 'noun', 'A1', 'core', '{"loc": "bazi", "gender": "f", "plural": "baze"}'::jsonb, '["Baza podataka na poslu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'baza');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'bd308811-5044-4c50-9554-d4ac320928af', 'bez', 'bez', 'без', 'preposition', 'A0', 'function_word', '{}'::jsonb, '["Kava bez šećera.", "Bez problema."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bez');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '4fd34601-3f22-4ed5-8d23-4d1b2f44a43c', 'biljne kapi', 'biljne kapi', 'рослинні краплі', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Kapi za nos i uši."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'biljne kapi');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e31365bc-bcac-4a26-9d6a-495278867bb2', 'bistro', 'bistro', 'бістро', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Brzi ručak u malom bistroju."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'bistro');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ac950ae7-a71c-488f-985a-58177f906fee', 'blagajna u trgovini', 'blagajna u trgovini', 'каса в магазині', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Plaćanje na blagajni u trgovini."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'blagajna u trgovini');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a0250c9b-fef4-4bb3-a43a-c775b6e6098f', 'borova šumica', 'borova sumica', 'сосновий гай', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Hlad ispod borove šumice."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'borova šumica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '70a792e2-24ca-4740-a4f1-5983dd3103bc', 'carinska kontrola', 'carinska kontrola', 'митний контроль', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Carinska kontrola na granici."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'carinska kontrola');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '541e2672-60a4-40f8-ae67-8c8d7d511702', 'cestovni promet', 'cestovni promet', 'дорожній рух', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Sigurnost u cestovnom prometu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'cestovni promet');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '39ca16ff-2bd9-4435-9fe0-73332c24bb1d', 'cvjetni vrt', 'cvjetni vrt', 'квітковий сад', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Uredan cvjetni vrt ispred kuće."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'cvjetni vrt');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '3cc58f9c-f961-4914-aa7c-a163ef63c3ff', 'daska za glačanje', 'daska za glacanje', 'прасувальна дошка', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Sklopiva daska za glačanje."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'daska za glačanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1db35c13-ea6c-46bd-ab24-8c3c14339cdb', 'dizalica', 'dizalica', 'кран', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Auto dizalica."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'dizalica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '60afeef4-351e-4667-8be9-031efba6981a', 'do', 'do', 'до', 'preposition', 'A1', 'function_word', '{}'::jsonb, '["Do viđenja!"]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'do');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '812d2ade-3d8b-4619-822f-a2594390db84', 'drveni čamac', 'drveni camac', 'дерев''яний човен', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Mali drveni čamac u luci."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'drveni čamac');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd2356e07-5604-4b2f-b307-a7c4e9137cc6', 'duboko disanje', 'duboko disanje', 'глибоке дихання', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Vježbe opuštanja i dubokog disanja."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'duboko disanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a626c590-1698-4903-94b5-52e41e9fe4dc', 'električna energija', 'elektricna energija', 'електроенергія', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Proširenje mreže električne energije."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'električna energija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1fce4f1c-6289-4c31-8925-f70b2ff3002f', 'fizioterapija', 'fizioterapija', 'фізіотерапія', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Odlazak na fizioterapiju."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'fizioterapija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e34c919d-7c65-4ed9-93ed-89f115f20bd5', 'glačalo za rublje', 'glacalo za rublje', 'праска для білизни', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Vruće glačalo za rublje."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'glačalo za rublje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'e3a97611-3286-48a0-b983-7318f70b1093', 'glavni', 'glavni', 'головний / центральний', 'adjective', 'A1', 'core', '{"f": "glavna", "n": "glavno", "plural": "glavni"}'::jsonb, '["Glavni kolodvor u Zagrebu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'glavni');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '98c7037b-daff-473d-a8e7-eb2abd73b011', 'gotovinski novac', 'gotovinski novac', 'готівкові гроші', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Isplata gotovinskog novca."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'gotovinski novac');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8bb371cd-4900-4505-b3c0-5e70bdf889d9', 'igračka za dijete', 'igracka za dijete', 'дитяча іграшка', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Plišana igračka za dijete."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'igračka za dijete');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '684c65ac-c7f6-41e2-8c43-8f113e38c343', 'informativni pult', 'informativni pult', 'інформаційна стійка', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Upit na informativnom pultu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'informativni pult');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'afa03341-55f4-4827-a325-b389027b8c21', 'izlazak sunca', 'izlazak sunca', 'схід сонця', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Rani izlazak sunca."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'izlazak sunca');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '499d0226-782c-4421-a013-975550d6a0b6', 'javni gradski prijevoz', 'javni gradski prijevoz', 'міський громадський транспорт', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Karta za javni gradski prijevoz."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'javni gradski prijevoz');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8fe78b6f-1d71-4d28-a70c-52c1962ed0c0', 'jutarnja higijena', 'jutarnja higijena', 'ранковий туалет', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Jutarnja higijena i kava."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'jutarnja higijena');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a09b3477-9b96-4262-a1bd-312888c0c3ed', 'kabel za napajanje', 'kabel za napajanje', 'кабель живлення', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Spojiti kabel za napajanje."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kabel za napajanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '79d8b13b-eee2-49cb-9ec8-096f794bb131', 'kada za kupanje', 'kada za kupanje', 'ванна', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Topla kupka u kadi."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kada za kupanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'faca132c-dcd2-4e91-a76b-32df6f7d6c09', 'kolica za kupovinu', 'kolica za kupovinu', 'візок для покупок', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Uzeti kolica za kupovinu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kolica za kupovinu');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'aa2aae61-2f3d-4fb6-866d-01930b33b1df', 'košarica za kupovinu', 'kosarica za kupovinu', 'кошик для покупок', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Nositi košaricu za kupovinu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'košarica za kupovinu');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f29e157d-7ecb-42ee-8ce7-3c2df190dba8', 'križanje', 'krizanje', 'перехрестя', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Opasno križanje u gradu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'križanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '4fd5df10-050d-4f21-a4e2-f4179a6e15b4', 'krov', 'krov', 'дах', 'noun', 'A1', 'core', '{"loc": "krovu", "gender": "m", "plural": "krovovi"}'::jsonb, '["Crveni krovovi kuća u Dalmaciji."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'krov');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ca672f63-4ce0-406e-9c5d-6fac228b3849', 'kutija za cipele', 'kutija za cipele', 'коробка для взуття', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Kartonska kutija za cipele."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kutija za cipele');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a731ed5e-3511-4a9c-a9dc-25b472151507', 'kvačica za rublje', 'kvacica za rublje', 'прищіпка для білизни', 'phrase', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Plastične kvačice za rublje."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'kvačica za rublje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f5090aa8-e19d-4319-833c-e2f46e650fcf', 'lučki terminal', 'lucki terminal', 'портовий термінал', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Dolazak na lučki terminal."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'lučki terminal');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ee9cedac-1bdf-4cc2-8314-f48b6e7e932d', 'mast za kožu', 'mast za kozu', 'мазь для шкіри', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Ljekovita mast za kožu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mast za kožu');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'bfa268a5-48cf-46e6-b38d-7f28854c480c', 'mediteranski miris', 'mediteranski miris', 'середземноморський аромат', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Mediteranski miris bora i kadulje."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mediteranski miris');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'bc8f2031-35d5-47a4-ad4e-99a1669a2940', 'miran san', 'miran san', 'спокійний сон', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Osam sati mirnog sna."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'miran san');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ed594ea6-8ffc-4ed0-a449-3ede9f3ea526', 'mirna uvala', 'mirna uvala', 'тиха бухта', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Sidrenje u mirnoj uvali."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mirna uvala');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8a10bf6a-87fe-4bf0-b948-fe0122f9cebd', 'mirovina', 'mirovina', 'пенсія', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Odlazak u mirovinu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mirovina');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a7a6b1f3-cd68-4c3d-b192-036f10c3da5e', 'mirovinski fond', 'mirovinski fond', 'пенсійний фонд', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Prijava u mirovinski fond."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'mirovinski fond');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd5d38c78-8b51-41a9-a070-504de765cd72', 'nadvožnjak', 'nadvoznjak', 'естакада', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Vožnja preko nadvožnjaka."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'nadvožnjak');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '57fbb762-eb87-4a4b-bc2d-18ea32e4d75c', 'napojnica za uslugu', 'napojnica za uslugu', 'чайові', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Ostaviti napojnicu za uslugu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'napojnica za uslugu');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '635fccb8-f9f3-4ad2-b29b-256a1652b80e', 'obilazni pravac', 'obilazni pravac', 'об''їзний шлях', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Vožnja obilaznim pravcem."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'obilazni pravac');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a26676fa-bab5-483d-bc3c-76cfc6b6b885', 'od', 'od', 'від', 'preposition', 'A1', 'function_word', '{}'::jsonb, '["Od ponedjeljka do petka."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'od');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '60287482-82dd-476e-b845-2178c00d1db9', 'ogledalo u kupaonici', 'ogledalo u kupaonici', 'дзеркало у ванній', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Veliko ogledalo u kupaonici."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ogledalo u kupaonici');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f62fefa9-6859-4cee-9314-c1f452c88e73', 'otvoreno more', 'otvoreno more', 'відкрите море', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Plovidba po otvorenom moru."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'otvoreno more');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2725b3c6-bd46-4deb-b406-c046970d4233', 'otvoreno od do', 'otvoreno od do', 'відчинено з до', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Radno vrijeme otvoreno od 8 do 20."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'otvoreno od do');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '1c074ec4-d270-4adb-9feb-af025b941b4b', 'papirnati ručnik', 'papirnati rucnik', 'паперовий рушник', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Rola papirnatog ručnika."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'papirnati ručnik');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'fc79a4f3-ba0c-4aea-bd4d-0d13452ea8d4', 'plima i oseka', 'plima i oseka', 'приплив та відплив', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Utjecaj plime i oseke na obalu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'plima i oseka');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'be0e14be-58e8-49cc-b2cd-b1950e5547a1', 'podrum vina', 'podrum vina', 'винний підвал', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Degustacija u podrumu vina."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'podrum vina');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '4b91e2fe-3cbf-4511-b7d3-21d3220c0deb', 'podvožnjak', 'podvoznjak', 'тунель під дорогою', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Prolaz kroz podvožnjak."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'podvožnjak');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'cb0700a3-9bbc-4cb6-afa5-042b7670378b', 'pomorski promet', 'pomorski promet', 'морський транспорт', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Razvoj pomorskog prometa."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'pomorski promet');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ffd8c817-f2b7-4f1e-8c6c-52feab27c8c8', 'popust na artikle', 'popust na artikle', 'знижка на товари', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Poseban popust na artikle."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'popust na artikle');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '851ed20c-9c87-4435-9bc8-ccfed684533a', 'porezna uprava', 'porezna uprava', 'податкова інспекція', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Dokumenti za poreznu upravu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'porezna uprava');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '52bbb41f-d3b6-40ea-9536-6f8872431a0d', 'poruka na mobitelu', 'poruka na mobitelu', 'повідомлення в телефоні', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Nova poruka na mobitelu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poruka na mobitelu');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '31384eca-f17f-4ea9-a3ef-7f7c5bceefb1', 'poslovna klasa', 'poslovna klasa', 'бізнес-клас', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Karta za poslovnu klasu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'poslovna klasa');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '0ad2d25a-0f3f-44ca-a43f-31c3a6004be7', 'preusmjeravanje', 'preusmjeravanje', 'перенаправлення', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Preusmjeravanje prometa zbog radova."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'preusmjeravanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'a338fcb6-3bf0-42b4-b80a-5a9d1b96d59d', 'prilog jelu', 'prilog jelu', 'гарнір до страви', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Krumpir kao prilog jelu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'prilog jelu');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '090c8045-7c40-4b81-8594-fff1eaf2502d', 'putnička agencija', 'putnicka agencija', 'туристична агенція', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Rezervacija izleta u putničkoj agenciji."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'putnička agencija');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'f5ba65d2-a582-4de4-94fa-e595bedb0b76', 'radna površina', 'radna povrsina', 'робочий стіл', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Ikone na radnoj površini."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'radna površina');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '08125e9f-84d4-41e1-8235-26aae9118f1b', 'remen', 'remen', 'ремінь / пасок', 'noun', 'A1', 'core', '{"loc": "remenu", "gender": "m", "plural": "remeni"}'::jsonb, '["Kožni remen za hlače."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'remen');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '7af8ae27-2fed-4b77-bfa0-fcf05ebbe15c', 'rezervacija stola', 'rezervacija stola', 'бронювання столика', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Potvrda rezervacije stola."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'rezervacija stola');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '899f6bd1-4a39-4f2a-bad4-81262379e862', 'ribarska mreža', 'ribarska mreza', 'рибальська мережа', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Stara ribarska mreža."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ribarska mreža');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '75839db9-bf9f-4931-b32e-fba935615d58', 's', 's', 'з / із', 'preposition', 'A1', 'function_word', '{}'::jsonb, '["Kava s mlijekom."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 's');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '824478f9-7a56-404a-ad40-e58ee9400fe5', 'sa', 'sa', 'з / із (перед s/š/z/ž)', 'preposition', 'A1', 'function_word', '{}'::jsonb, '["Sa zadovoljstvom!"]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sa');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8f772ab6-dd7f-4d1f-bfe1-569db0922b8e', 'samoposluživanje', 'samoposluzivanje', 'самообслуговування', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Trgovina sa samoposluživanjem."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'samoposluživanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '0076ded7-75fc-42cd-9f26-880159df3f57', 'sapun za ruke', 'sapun za ruke', 'мило для рук', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Tekući sapun za ruke."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sapun za ruke');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9588a65c-2356-418c-af81-782c9f4280d0', 'sezonska salata', 'sezonska salata', 'сезонний салат', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Svježa sezonska salata."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sezonska salata');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '293c1391-f11c-42cd-98cd-6269f629f5d2', 'slavina za vodu', 'slavina za vodu', 'змішувач для води', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Nova slavina za vodu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'slavina za vodu');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8fdf520a-1801-4c24-9720-cbe91659939b', 'službeni put', 'sluzbeni put', 'службове відрядження', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Odlazak na službeni put."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'službeni put');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6c1f83e3-48c2-4697-9b8d-84a5545b4424', 'smjeh', 'smjeh', 'сміх', 'noun', 'A1', 'core', '{"loc": "smjehu", "gender": "m"}'::jsonb, '["Dobar smjeh produžuje život."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'smjeh');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ece7ecc1-bb27-4994-ac9a-19354fb486a5', 'spiza', 'spiza', 'продукти / їжа', 'noun', 'A0', 'core', '{"acc": "spizu", "gender": "f"}'::jsonb, '["Idem u dućan po spizu.", "Dobra spiza."]'::jsonb, 'colloquial', 'Dalmatia', '{italianism}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'spiza');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '669dbf0c-92d8-49e3-a3f7-886a5e11d090', 'stalak za kišobrani', 'stalak za kisobrani', 'підставка для парасоль', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Stalak za kišobrane u hodniku."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'stalak za kišobrani');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9e3e56c7-47f5-4bdf-b7d8-05ed52136387', 'stanovanje', 'stanovanje', 'проживання / житло', 'noun', 'A1', 'core', '{"gender": "n"}'::jsonb, '["Uvjeti stanovanja u gradu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'stanovanje');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '12f22a87-cd63-4748-897b-0e737c9385d8', 'sterilna gaza', 'sterilna gaza', 'стерильна марля', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Sterilna gaza i zavoj."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'sterilna gaza');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '6dd96cf7-3c95-49f9-b40d-9f9e6c9633da', 'stjenovita obala', 'stjenovita obala', 'скелястий берег', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Divlja stjenovita obala."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'stjenovita obala');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'db7317fb-bea0-44e2-9088-233a4d4e2d85', 'stolac', 'stolac', 'крісло / стілець', 'noun', 'A1', 'core', '{"loc": "stolcu", "gender": "m", "plural": "stolci"}'::jsonb, '["Udoban stolac u dnevnoj sobi."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'stolac');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2b9f9b90-a95e-4d5f-86af-bf09ee5d4bef', 'suhozid', 'suhozid', 'сухостій', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Tradicionalni dalmatinski suhozid."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'suhozid');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'ef60ccd0-57de-42f8-aaee-315bd45a3248', 'suvenirnica', 'suvenirnica', 'сувенірна крамниця', 'noun', 'A1', 'core', '{"gender": "f"}'::jsonb, '["Kupnja suvenira u suvenirnici."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'suvenirnica');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c6c24c4b-3844-47b7-bbbe-9cd7c0461ae4', 'tastatura', 'tastatura', 'клавіатура', 'noun', 'A1', 'core', '{"loc": "tastaturi", "gender": "f"}'::jsonb, '["Nova tipkovnica / tastatura."]'::jsonb, 'colloquial', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'tastatura');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2280c854-4396-4938-869d-2be7a1383de5', 'telefonski poziv', 'telefonski poziv', 'телефонний дзвінок', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Propušteni telefonski poziv."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'telefonski poziv');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '102d75e2-cf52-4db7-b7e5-8293274e57f1', 'trenutak', 'trenutak', 'мить / момент', 'noun', 'A1', 'core', '{"gen": "trenutka", "loc": "trenutku", "gender": "m", "plural": "trenutci"}'::jsonb, '["Samo trenutak, molim.", "Lijepi trenuci."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'trenutak');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '90e54f81-a0a4-443f-8f49-ffe541775639', 'ulaz besplatan', 'ulaz besplatan', 'вхід вільний', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Za djecu ulaz besplatan."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'ulaz besplatan');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '851f095b-f1bd-4a09-a9fb-356e80436b6b', 'usisavač prašine', 'usisavac prasine', 'пилосос', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Čistiti stan usisavačem prašine."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'usisavač prašine');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '5bd46f59-b836-4e41-8e44-b9f13f836f9c', 'utičnica za struju', 'uticnica za struju', 'електрична розетка', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Sigurna utičnica za struju."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'utičnica za struju');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'c7828eb1-5d09-4a94-af0a-f79942a78af6', 'vježbe oporavka', 'vjezbe oporavka', 'вправи для відновлення', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Redovite vježbe oporavka."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'vježbe oporavka');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '2af4d0b0-3c74-4265-a89d-51ec7eedd81c', 'voćnjak', 'vocnjak', 'сад', 'noun', 'A1', 'core', '{"gender": "m"}'::jsonb, '["Zreli voćnjak s jabukama."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'voćnjak');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'd443978d-3b47-42f4-a152-ca5bcb7c6594', 'za', 'za', 'для / за', 'preposition', 'A1', 'function_word', '{}'::jsonb, '["Hvala za pomoć."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'za');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select 'da82408b-3dad-4bef-88fa-e716ae9e7c5d', 'željeznički promet', 'zeljeznicki promet', 'залізничний рух', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Modernizacija željezničkog prometa."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'željeznički promet');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '8c851211-886f-4fc0-afe4-e9eb08edcf4c', 'zračni promet', 'zracni promet', 'повітряний рух', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Gustoća u zračnom prometu."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zračni promet');
insert into public.lexemes (id, lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status)
select '9f6f21a9-1462-467a-b29d-dfe2fc67c9eb', 'zvjezdano nebo', 'zvjezdano nebo', 'зоряне небо', 'phrase', 'A1', 'chunk', '{}'::jsonb, '["Jasno zvjezdano nebo noću."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'zvjezdano nebo');
update public.lexemes x set standard_lexeme_id = s.id from public.lexemes s where x.lemma = 'tastatura' and s.lemma = 'tipkovnica' and x.standard_lexeme_id is null;
-- у робочій базі відповідник tastatura поставив пакет 20261113_lexeme_standard_links.sql — тут той самий слід
insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
select 'lexeme', x.id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = x.id), 0) + 1, to_jsonb(x), 'lexeme_standard_links 2026-11-13: сид'
  from public.lexemes x where x.lemma = 'tastatura'
   and not exists (select 1 from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = x.id and v.change_reason like 'lexeme_standard_links 2026-11-13%');
-- у робочій базі лема з малої літери
update public.lexemes set lemma = 'porezna uprava' where lemma = 'Porezna uprava';

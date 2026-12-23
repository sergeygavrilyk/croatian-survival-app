-- =====================================================================
-- Модуль A0.14 «Dokumenti: prvi koraci» (документи: перші кроки) — поза рівнем (modules.track = 'extra')
-- Згенеровано: python3 -B scripts/gen_a0_documents_module.py (не редагуйте вручну).
--   * 8 уроків «Документи 1…8», 89 нових слів, 18 фраз, 3 тексти.
--   * 4 тексти про курси хорватської (RD-A1-038, RD-A1-039, RD-A2-016, RD-A2-023) — ситуація «Навчання».
--   * Модулі рівня, їхні уроки й перевірки не змінюються; нічого не видаляється. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261227_a0_documents_module.sql — …».
-- =====================================================================

begin;

-- Допоміжні функції (тимчасові: зникають після запуску)
create or replace function pg_temp.word(p_lesson uuid, p_lemma text, p_pos int) returns int language plpgsql as $f$
declare v_id uuid;
begin
  select id into v_id from public.lexemes where lower(lemma) = lower(p_lemma) and status = 'PUBLISHED' order by created_at limit 1;
  if v_id is null then raise exception 'Немає опублікованого слова «%»', p_lemma; end if;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'lexeme', v_id, p_pos + 1, 'vocabulary');
  return p_pos + 1;
end $f$;

create or replace function pg_temp.ex(p_lesson uuid, p_pos int, p_id uuid, p_type text, p_question text, p_answer text, p_options jsonb,
                                      p_level text, p_order int, p_status text, p_lemma text, p_skill text) returns int language plpgsql as $f$
declare v_id uuid;
begin
  if p_lemma is not null then
    select id into v_id from public.lexemes where lower(lemma) = lower(p_lemma) and status = 'PUBLISHED' order by created_at limit 1;
  end if;
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, lexeme_id)
  values (p_id, p_type, p_question, p_answer, p_options, p_level, p_order, p_status, v_id) on conflict (id) do nothing;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (p_lesson, 'exercise', p_id, p_pos + 1, p_skill);
  return p_pos + 1;
end $f$;

create or replace function pg_temp.turn(p_id uuid, p_conv uuid, p_speaker text, p_hr text, p_ua text, p_order int) returns void language sql as $f$
  insert into public.conversation_turns (id, conversation_id, speaker_name, hr_text, ua_translation, order_index)
  values (p_id, p_conv, p_speaker, p_hr, p_ua, p_order) on conflict (id) do nothing;
$f$;

create or replace function pg_temp.ex_task(p_lesson uuid, p_pos int, p_id uuid, p_type text, p_question text, p_answer text,
                                          p_level text, p_status text, p_task jsonb, p_required boolean, p_skill text) returns int language plpgsql as $f$
begin
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, task)
  values (p_id, p_type, p_question, p_answer, null, p_level, 0, p_status, p_task) on conflict (id) do nothing;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, required, target_skill)
  values (p_lesson, 'exercise', p_id, p_pos + 1, p_required, p_skill);
  return p_pos + 1;
end $f$;

-- 1. Модуль A0.14 — поза рівнем
do $$
begin
  if exists (select 1 from public.modules where id = '3d6418e5-9b12-5a03-9e37-8dd91e0fba6e') then return; end if;  -- уже створено
  insert into public.modules (id, level_code, title_ua, title_hr, description, order_index, status, track)
  values ('3d6418e5-9b12-5a03-9e37-8dd91e0fba6e', 'A0', 'Модуль A0.14 — Dokumenti: prvi koraci (документи: перші кроки)', 'Modul A0.14 — Dokumenti: prvi koraci', 'Свої дані, запис і черга в MUP, документи дітей, страхування, Червоний Хрест, лист із суду. Це мовні уроки, а не юридична порада: переліки документів, строки й суми — на сайтах MUP, HZZO і gov.hr.', 14, 'PUBLISHED', 'extra');
  insert into public.units (id, module_id, title_ua, title_hr, objectives, order_index, status)
  values ('5489bae9-16d5-5c01-b19c-2016baa6f5a1', '3d6418e5-9b12-5a03-9e37-8dd91e0fba6e', 'Документи: перші кроки', 'Dokumenti: prvi koraci', '["Назвати свої документи й продиктувати дані", "Записатися на прийом і подати заяву", "Попросити про допомогу, житло, адвоката чи перекладача"]'::jsonb, 1, 'PUBLISHED');
end $$;

-- 2. Нові слова (89)
insert into public.lexemes (lemma, normalized, language, part_of_speech, cefr, ukrainian_translation, vocabulary_type, forms, examples,
                            register, regionality, usage_tags, status, source)
select t.lemma, t.normalized, 'hr', t.part_of_speech, 'A0', t.ukrainian_translation, t.vocabulary_type, t.forms, t.examples,
       t.register, t.regionality, t.usage_tags, 'PUBLISHED', 'claude_curriculum_a0_documents'
  from jsonb_to_recordset('[{"lemma": "državljanka", "normalized": "drzavljanka", "ukrainian_translation": "громадянка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Ja sam ukrajinska državljanka."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "biometrijska putovnica", "normalized": "biometrijska putovnica", "ukrainian_translation": "біометричний паспорт", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Imate li biometrijsku putovnicu?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nevažeći", "normalized": "nevazeci", "ukrainian_translation": "недійсний", "part_of_speech": "adjective", "vocabulary_type": "core", "forms": {}, "examples": ["Ova vozačka dozvola je nevažeća."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kod sebe", "normalized": "kod sebe", "ukrainian_translation": "при собі", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nemam putovnicu kod sebe."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "sa sobom", "normalized": "sa sobom", "ukrainian_translation": "із собою", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Uvijek nosim dokumente sa sobom."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nemam OIB", "normalized": "nemam oib", "ukrainian_translation": "у мене немає OIB", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Tek sam došla i još nemam OIB."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "svi dokumenti", "normalized": "svi dokumenti", "ukrainian_translation": "усі документи", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m_pl"}, "examples": ["Svi dokumenti su na stolu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pokažite", "normalized": "pokazite", "ukrainian_translation": "покажіть", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Pokažite mi iskaznicu, molim vas."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "veliko slovo", "normalized": "veliko slovo", "ukrainian_translation": "велика літера", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Prezime počinje velikim slovom."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "malo slovo", "normalized": "malo slovo", "ukrainian_translation": "мала літера", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Ovdje treba biti malo slovo."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "slovo po slovo", "normalized": "slovo po slovo", "ukrainian_translation": "літера за літерою", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Recite mi prezime slovo po slovo."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "crtica", "normalized": "crtica", "ukrainian_translation": "дефіс", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Moje prezime se piše s crticom."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "čitko", "normalized": "citko", "ukrainian_translation": "розбірливо", "part_of_speech": "adverb", "vocabulary_type": "core", "forms": {}, "examples": ["Molim vas, pišite čitko."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "krivo", "normalized": "krivo", "ukrainian_translation": "неправильно", "part_of_speech": "adverb", "vocabulary_type": "core", "forms": {}, "examples": ["Moje ime je krivo napisano."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "puno ime", "normalized": "puno ime", "ukrainian_translation": "повне ім’я", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Moje puno ime je Oleksandra."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ime oca", "normalized": "ime oca", "ukrainian_translation": "ім’я батька", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["U ovu rubriku upišite ime oca."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ime majke", "normalized": "ime majke", "ukrainian_translation": "ім’я матері", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Ime majke piše u rodnom listu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "djevojačko prezime", "normalized": "djevojacko prezime", "ukrainian_translation": "дівоче прізвище", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Moje djevojačko prezime je Melnyk."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "broj putovnice", "normalized": "broj putovnice", "ukrainian_translation": "номер паспорта", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Broj putovnice je na prvoj stranici."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kao u putovnici", "normalized": "kao u putovnici", "ukrainian_translation": "як у паспорті", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Napišite ime kao u putovnici."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "tako je", "normalized": "tako je", "ukrainian_translation": "саме так", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Tako je, sve je točno."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "imam termin", "normalized": "imam termin", "ukrainian_translation": "у мене запис", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["U petak u devet imam termin."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nemam termin", "normalized": "nemam termin", "ukrainian_translation": "у мене немає запису", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nemam termin, ali mogu pričekati."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "prvi slobodan termin", "normalized": "prvi slobodan termin", "ukrainian_translation": "найближчий вільний час", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Kada je prvi slobodan termin?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "uzeti broj", "normalized": "uzeti broj", "ukrainian_translation": "узяти номерок", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Prvo treba uzeti broj."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ja sam na redu", "normalized": "ja sam na redu", "ukrainian_translation": "моя черга", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Oprostite, sada sam ja na redu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "vi ste na redu", "normalized": "vi ste na redu", "ukrainian_translation": "ваша черга", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Izvolite, vi ste na redu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "tko je zadnji", "normalized": "tko je zadnji", "ukrainian_translation": "хто останній", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Dobar dan, tko je zadnji?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "rad sa strankama", "normalized": "rad sa strankama", "ukrainian_translation": "прийом відвідувачів", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Rad sa strankama počinje u osam."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "broj sobe", "normalized": "broj sobe", "ukrainian_translation": "номер кабінету", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Broj sobe piše na vratima."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "vrijeme čekanja", "normalized": "vrijeme cekanja", "ukrainian_translation": "час очікування", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Vrijeme čekanja je pola sata."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "samo trenutak", "normalized": "samo trenutak", "ukrainian_translation": "хвилинку", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Samo trenutak, odmah dolazim."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "info pult", "normalized": "info pult", "ukrainian_translation": "довідкова стійка", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Info pult je kod ulaza."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "dječja putovnica", "normalized": "djecja putovnica", "ukrainian_translation": "дитячий паспорт", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Dječja putovnica je u mojoj torbi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "dvoje djece", "normalized": "dvoje djece", "ukrainian_translation": "двоє дітей", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Imam dvoje djece, sina i kćer."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "oba roditelja", "normalized": "oba roditelja", "ukrainian_translation": "обоє батьків", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Oba roditelja moraju potpisati zahtjev."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "u ime djeteta", "normalized": "u ime djeteta", "ukrainian_translation": "від імені дитини", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Potpisujem zahtjev u ime djeteta."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "samohrana majka", "normalized": "samohrana majka", "ukrainian_translation": "мати, яка сама виховує дитину", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Moja susjeda je samohrana majka."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "skrbnik", "normalized": "skrbnik", "ukrainian_translation": "опікун", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Skrbnik potpisuje dokumente za dijete."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "prevoditeljica", "normalized": "prevoditeljica", "ukrainian_translation": "перекладачка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Prevoditeljica govori ukrajinski i hrvatski."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "u pratnji majke", "normalized": "u pratnji majke", "ukrainian_translation": "у супроводі матері", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Dijete putuje u pratnji majke."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "prevedeno na hrvatski", "normalized": "prevedeno na hrvatski", "ukrainian_translation": "перекладено хорватською", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Je li sve prevedeno na hrvatski?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "trebam prijevod", "normalized": "trebam prijevod", "ukrainian_translation": "мені потрібен переклад", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Trebam prijevod rodnog lista."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "što još trebam", "normalized": "sto jos trebam", "ukrainian_translation": "що ще мені потрібно", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Imam putovnicu. Što još trebam?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nedostaje dokument", "normalized": "nedostaje dokument", "ukrainian_translation": "бракує документа", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Žao mi je, nedostaje dokument."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "donesite", "normalized": "donesite", "ukrainian_translation": "принесіть", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Donesite i kopiju putovnice."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "potpišite ovdje", "normalized": "potpisite ovdje", "ukrainian_translation": "підпишіть тут", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Potpišite ovdje, molim vas."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "primjerak", "normalized": "primjerak", "ukrainian_translation": "примірник", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Jedan primjerak ugovora je za vas."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "fotokopirnica", "normalized": "fotokopirnica", "ukrainian_translation": "копіцентр", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Fotokopirnica je preko puta škole."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "gdje se plaća", "normalized": "gdje se placa", "ukrainian_translation": "де платити", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Oprostite, gdje se plaća?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "platiti karticom", "normalized": "platiti karticom", "ukrainian_translation": "заплатити карткою", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Pristojbu mogu platiti karticom."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kada će biti gotovo", "normalized": "kada ce biti gotovo", "ukrainian_translation": "коли буде готово", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Znate li kada će biti gotovo?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nazvat ćemo vas", "normalized": "nazvat cemo vas", "ukrainian_translation": "ми вам зателефонуємо", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nazvat ćemo vas sljedeći tjedan."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "doći po iskaznicu", "normalized": "doci po iskaznicu", "ukrainian_translation": "прийти по картку", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Sutra moram doći po iskaznicu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "imam osiguranje", "normalized": "imam osiguranje", "ukrainian_translation": "у мене є страхування", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Radim i imam osiguranje."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nemam osiguranje", "normalized": "nemam osiguranje", "ukrainian_translation": "у мене немає страхування", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Još nemam osiguranje, trebam pomoć."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nemam liječnika", "normalized": "nemam lijecnika", "ukrainian_translation": "у мене немає лікаря", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Živim ovdje mjesec dana i nemam liječnika."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "upisati se kod liječnika", "normalized": "upisati se kod lijecnika", "ukrainian_translation": "записатися до лікаря (на облік)", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Želim se upisati kod liječnika u svom kvartu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "promijeniti liječnika", "normalized": "promijeniti lijecnika", "ukrainian_translation": "змінити лікаря", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Mogu li promijeniti liječnika?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "primati nove pacijente", "normalized": "primati nove pacijente", "ukrainian_translation": "приймати нових пацієнтів", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Naša ambulanta može primati nove pacijente."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pacijentica", "normalized": "pacijentica", "ukrainian_translation": "пацієнтка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Nova pacijentica čeka u hodniku."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "zubarica", "normalized": "zubarica", "ukrainian_translation": "стоматологиня", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Moja zubarica ne radi petkom."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "broj iskaznice", "normalized": "broj iskaznice", "ukrainian_translation": "номер картки", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Recite mi broj iskaznice, molim vas."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "platiti pregled", "normalized": "platiti pregled", "ukrainian_translation": "заплатити за огляд", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Danas moram platiti pregled."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "europska kartica zdravstvenog osiguranja", "normalized": "europska kartica zdravstvenog osiguranja", "ukrainian_translation": "європейська картка медичного страхування", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Na put nosim i europsku karticu zdravstvenog osiguranja."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "Crveni križ", "normalized": "crveni kriz", "ukrainian_translation": "Червоний Хрест", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Crveni križ pomaže obiteljima."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "izbjeglica", "normalized": "izbjeglica", "ukrainian_translation": "біженець; біженка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Moj susjed je izbjeglica iz Ukrajine."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pomoć za izbjeglice", "normalized": "pomoc za izbjeglice", "ukrainian_translation": "допомога для біженців", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Gdje je pomoć za izbjeglice?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "prihvatni centar", "normalized": "prihvatni centar", "ukrainian_translation": "центр прийому", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Prihvatni centar je otvoren i noću."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "paket hrane", "normalized": "paket hrane", "ukrainian_translation": "продуктовий набір", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Svaka obitelj dobiva paket hrane."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "topla odjeća", "normalized": "topla odjeca", "ukrainian_translation": "теплий одяг", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Za zimu trebamo toplu odjeću."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "dječja odjeća", "normalized": "djecja odjeca", "ukrainian_translation": "дитячий одяг", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Dječja odjeća je na ovom stolu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "trebam smještaj", "normalized": "trebam smjestaj", "ukrainian_translation": "мені потрібне житло", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Trebam smještaj za dvije osobe."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "socijalna pomoć", "normalized": "socijalna pomoc", "ukrainian_translation": "соціальна допомога", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Tko može dobiti socijalnu pomoć?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "socijalna radnica", "normalized": "socijalna radnica", "ukrainian_translation": "соціальна працівниця", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Socijalna radnica je vrlo ljubazna."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "psihologinja", "normalized": "psihologinja", "ukrainian_translation": "психологиня", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Psihologinja govori ukrajinski."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "mogu li dobiti", "normalized": "mogu li dobiti", "ukrainian_translation": "чи можу я отримати", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Mogu li dobiti još jedan ručnik?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "sutkinja", "normalized": "sutkinja", "ukrainian_translation": "суддя (жінка)", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Sutkinja polako čita odluku."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "odvjetnica", "normalized": "odvjetnica", "ukrainian_translation": "адвокатка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Moja odvjetnica govori engleski."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "općinski sud", "normalized": "opcinski sud", "ukrainian_translation": "муніципальний суд", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Općinski sud je u centru grada."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "poziv na sud", "normalized": "poziv na sud", "ukrainian_translation": "повістка до суду", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Poziv na sud je stigao poštom."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ročište", "normalized": "rociste", "ukrainian_translation": "судове засідання", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "n"}, "examples": ["Ročište počinje u deset sati."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "sudnica", "normalized": "sudnica", "ukrainian_translation": "зала суду", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Sudnica je na kraju hodnika."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "besplatna pravna pomoć", "normalized": "besplatna pravna pomoc", "ukrainian_translation": "безоплатна правова допомога", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Ova udruga nudi besplatnu pravnu pomoć."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pravni savjet", "normalized": "pravni savjet", "ukrainian_translation": "юридична консультація", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Trebam pravni savjet o ugovoru."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "trebam odvjetnika", "normalized": "trebam odvjetnika", "ukrainian_translation": "мені потрібен адвокат", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Imam ročište i trebam odvjetnika."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "trebam tumača", "normalized": "trebam tumaca", "ukrainian_translation": "мені потрібен перекладач", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Slabo govorim hrvatski i trebam tumača."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "imam pravo na tumača", "normalized": "imam pravo na tumaca", "ukrainian_translation": "я маю право на перекладача", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Oprostite, imam pravo na tumača."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ne razumijem pismo", "normalized": "ne razumijem pismo", "ukrainian_translation": "я не розумію листа", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Ne razumijem pismo, možete li mi pomoći?"], "register": "standard", "regionality": "general", "usage_tags": []}]'::jsonb)
    as t(lemma text, normalized text, ukrainian_translation text, part_of_speech text, vocabulary_type text, forms jsonb, examples jsonb,
         register text, regionality text, usage_tags text[])
 where not exists (select 1 from public.lexemes x where lower(x.lemma) = lower(t.lemma))
on conflict do nothing;

-- 2а. Слова словника: точніший переклад чи приклад (7); рівень A0 — словам, які вперше вчать у цьому модулі (7)
do $$
declare r record; v public.lexemes%rowtype; v_examples jsonb; v_cefr text;
begin
  for r in select x.id, f.ua, f.ex, lower(x.lemma) in ('vjenčani list', 'sve je u redu', 'sud', 'sudac', 'odvjetnik', 'presuda', 'odluka') as first_here
             from public.lexemes x left join jsonb_to_recordset('[{"lemma": "iskaznica", "ua": "посвідчення; картка", "ex": "Moja nova iskaznica je gotova."}, {"lemma": "razmak", "ua": "дистанція, відстань (між авто); пробіл", "ex": null}, {"lemma": "sve je u redu", "ua": "усе гаразд", "ex": null}, {"lemma": "hzzo", "ua": "Хорватський фонд медичного страхування", "ex": null}, {"lemma": "udruga", "ua": "громадська організація; асоціація, спілка", "ex": "Udruga pomaže obiteljima iz Ukrajine."}, {"lemma": "presuda", "ua": "вирок; рішення суду", "ex": "Presuda je stigla poštom."}, {"lemma": "sudac", "ua": "суддя", "ex": "Sudac je već u sudnici."}]'::jsonb) as f(lemma text, ua text, ex text) on f.lemma = lower(x.lemma)
            where x.status = 'PUBLISHED' and (f.lemma is not null or lower(x.lemma) in ('vjenčani list', 'sve je u redu', 'sud', 'sudac', 'odvjetnik', 'presuda', 'odluka')) loop
    select * into v from public.lexemes where id = r.id;
    v_examples := case when r.ex is null or v.examples ? r.ex then v.examples else v.examples || to_jsonb(r.ex) end;
    v_cefr := case when r.first_here then 'A0' else v.cefr end;
    if coalesce(r.ua, v.ukrainian_translation) = v.ukrainian_translation and v_examples = v.examples and v_cefr is not distinct from v.cefr then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', v.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = v.id), 0) + 1,
            to_jsonb(v), 'a0_documents: переклад, приклад чи рівень слова для модуля A0.14 — стара версія');
    update public.lexemes set ukrainian_translation = coalesce(r.ua, ukrainian_translation), examples = v_examples, cefr = v_cefr,
           version = version + 1 where id = v.id;
  end loop;
end $$;

-- 3. Уроки
-- Документи 1: Мої документи — 22 слів
do $$
declare
  v_lesson constant uuid := 'dfd2b83a-ff0c-5e07-80d6-6d7565704191';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Особові займенники та дієслово BITI' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Особові займенники та дієслово BITI»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '5489bae9-16d5-5c01-b19c-2016baa6f5a1', 'A0', 'Документи 1: Мої документи', 'Dokumenti 1: Moji dokumenti', '["Назвати й показати свої документи", "Сказати, яке у вас громадянство і який статус", "Сказати, якого документа немає"]'::jsonb, 15, 'PUBLISHED', 1);
  v_pos := pg_temp.word(v_lesson, 'državljanka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'biometrijska putovnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nevažeći', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kod sebe', v_pos);
  v_pos := pg_temp.word(v_lesson, 'sa sobom', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nemam OIB', v_pos);
  v_pos := pg_temp.word(v_lesson, 'svi dokumenti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pokažite', v_pos);
  v_pos := pg_temp.word(v_lesson, 'iskaznica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zdravstvena iskaznica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'iskaznica stranca', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ukrajinska putovnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'status privremene zaštite', v_pos);
  v_pos := pg_temp.word(v_lesson, 'državljanin', v_pos);
  v_pos := pg_temp.word(v_lesson, 'važeći', v_pos);
  v_pos := pg_temp.word(v_lesson, 'konzulat', v_pos);
  v_pos := pg_temp.word(v_lesson, 'mapa', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dokument', v_pos);
  v_pos := pg_temp.word(v_lesson, 'putovnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'osobna iskaznica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'OIB', v_pos);
  v_pos := pg_temp.word(v_lesson, 'vozačka dozvola', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '525d5185-5990-5fc8-9c7f-d0d44b3d0f48', 'fill_in_the_blank', 'Vi ___ ukrajinska državljanka.', 'ste', '["ste", "smo", "je", "sam"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'facfc735-9f1b-5913-9bde-37e7f2cbf3ad', 'multiple_choice', 'Що означає «nevažeći»?', 'недійсний', '["документ", "недійсний", "при собі", "папка"]'::jsonb, 'A0', 2, 'PUBLISHED', 'nevažeći', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ce34cf8d-0d15-5137-a350-3f1afbc36a20', 'multiple_choice', 'Що означає «važeći»?', 'чинний; дійсний', '["Ідентифікаційний номер (OIB)", "чинний; дійсний", "при собі", "громадянин"]'::jsonb, 'A0', 3, 'PUBLISHED', 'važeći', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '61c49471-354b-5665-9f88-0b5a3da2d9bc', 'multiple_choice', 'Що означає «vozačka dozvola»?', 'водійське посвідчення', '["водійське посвідчення", "громадянка", "біометричний паспорт", "консульство"]'::jsonb, 'A0', 4, 'PUBLISHED', 'vozačka dozvola', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '5b62c71c-df95-5981-863c-2def0cf4cd71', 'multiple_choice', 'Як хорватською «громадянин»?', 'državljanin', '["ukrajinska putovnica", "OIB", "državljanin", "dokument"]'::jsonb, 'A0', 5, 'PUBLISHED', 'državljanin', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f1787c54-3cfa-52d5-8922-f9596adc01e4', 'multiple_choice', 'Як хорватською «покажіть»?', 'pokažite', '["konzulat", "pokažite", "dokument", "zdravstvena iskaznica"]'::jsonb, 'A0', 6, 'PUBLISHED', 'pokažite', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c8399912-8220-5a0e-8bc1-49cfa4452f1b', 'type_answer', 'Напишіть хорватською: «папка»', 'mapa', null, 'A0', 7, 'PUBLISHED', 'mapa', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '47bc394f-980b-5086-ab99-7187f3223f84', 'type_answer', 'Напишіть хорватською: «громадянка»', 'državljanka', null, 'A0', 8, 'PUBLISHED', 'državljanka', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e15b84f8-e015-5791-a5c9-c4d95ef5dc61', 'type_answer', 'Напишіть хорватською: «консульство»', 'konzulat', null, 'A0', 9, 'PUBLISHED', 'konzulat', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'aab56239-2307-5ff9-8a77-6af01c888ffe', 'sentence_builder', 'Мій паспорт дійсний.', 'Moja putovnica je važeća.', '["važeća.", "je", "putovnica", "Moja"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '2332fd45-d222-54aa-8ecf-d2538e000662', 'sentence_builder', 'Усі документи в папці.', 'Svi dokumenti su u mapi.', '["u", "dokumenti", "Svi", "mapi.", "su"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd56c6d53-a779-5ef1-bf71-c5f9dfe89b92', 'listening', 'Прослухайте і складіть фразу', 'Ja sam ukrajinska državljanka.', '["državljanka.", "ukrajinska", "Ja", "sam"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '7e5e0c0c-d8c5-55c0-bab4-36b551b9d615', 'listening', 'Прослухайте і складіть фразу', 'A ovo je iskaznica stranca.', '["stranca.", "je", "iskaznica", "ovo", "A"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '6aedb5c2-c639-56c2-b6a2-8cafe22bc462', 'speaking', 'Це мій паспорт.', 'Ovo je moja putovnica.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '26dd57b2-2ace-5838-849c-4674bf8feacf', 'speaking', 'Усі документи при мені.', 'Svi dokumenti su kod mene.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '4bc2f76b-e8c4-55a6-b378-f2283461f87b', 'write_message', 'Завтра ви йдете в установу. Напишіть туди коротке повідомлення: яке у вас громадянство, який статус і які документи у вас є.', 'Dobar dan! Ja sam Daša, ukrajinska državljanka. Imam privremenu zaštitu. Imam putovnicu i iskaznicu stranca.', 'A0', 'PUBLISHED', '{"situation_ua": "Завтра ви йдете в установу. Напишіть туди коротке повідомлення: яке у вас громадянство, який статус і які документи у вас є.", "points": [{"ua": "громадянство", "keys": [["državljan"], ["iz ukrajin"]]}, {"ua": "статус", "keys": [["zaštit"]]}, {"ua": "які документи є", "keys": [["putovnic"], ["iskaznic"], ["dozvol"]]}], "hints": ["ukrajinska državljanka", "privremena zaštita", "imam putovnicu", "nemam OIB"], "models": ["Dobar dan! Ja sam Daša, ukrajinska državljanka. Imam privremenu zaštitu. Imam putovnicu i iskaznicu stranca.", "Dobar dan! Ja sam Oleh, ukrajinski državljanin. Imam status privremene zaštite i važeću putovnicu. Nemam OIB."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '4bc2f76b-e8c4-55a6-b378-f2283461f87b', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '6d192dac-9155-5d1a-a958-c34c0759d241', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Візьми паспорт або посвідчення особи і ще посвідку іноземця. Усі документи мають бути дійсні, тож прострочений паспорт не підійде.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Мені прислали цей список. Що взяти із собою? І чи підійде мій прострочений паспорт?", "direction": "hr_ua", "points": [{"ua": "паспорт або посвідчення особи", "keys": [["паспорт", "посвідчен"]]}, {"ua": "посвідка іноземця", "keys": [["посвідк"]]}, {"ua": "лише дійсні документи", "keys": [["дійсн"], ["чинн"]]}], "hints": [], "models": ["Візьми паспорт або посвідчення особи і ще посвідку іноземця. Усі документи мають бути дійсні, тож прострочений паспорт не підійде."], "source_hr": "Sa sobom trebate imati:\n1. putovnicu ili osobnu iskaznicu\n2. iskaznicu stranca\nSvi dokumenti moraju biti važeći."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '6d192dac-9155-5d1a-a958-c34c0759d241', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('a1696d49-cc34-59ff-9292-9d40e6a9d68e', v_lesson, 'На вході до установи', 'Na ulazu', 4011, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('39f24b18-5357-5bae-b9a2-3ace673bb5e0', 'a1696d49-cc34-59ff-9292-9d40e6a9d68e', 'Zaštitar', 'Dobar dan! Pokažite dokument, molim vas.', 'Добрий день! Покажіть документ, будь ласка.', 1);
  perform pg_temp.turn('c12ae8c5-7447-5425-bd6d-314516b2959a', 'a1696d49-cc34-59ff-9292-9d40e6a9d68e', 'Daša', 'Izvolite, ovo je moja putovnica.', 'Прошу, це мій паспорт.', 2);
  perform pg_temp.turn('21147d33-4df5-550e-b7f0-90b524ad40a5', 'a1696d49-cc34-59ff-9292-9d40e6a9d68e', 'Zaštitar', 'Hvala. Jeste li hrvatska državljanka?', 'Дякую. Ви громадянка Хорватії?', 3);
  perform pg_temp.turn('3e3d9bb3-4ba4-5ba1-bb4c-b094e332bdf9', 'a1696d49-cc34-59ff-9292-9d40e6a9d68e', 'Daša', 'Ne. Ja sam ukrajinska državljanka.', 'Ні. Я громадянка України.', 4);
  perform pg_temp.turn('44b4fbdb-3eef-512b-8167-6c7fb0823d52', 'a1696d49-cc34-59ff-9292-9d40e6a9d68e', 'Zaštitar', 'Imate li i iskaznicu stranca?', 'А посвідка іноземця у вас є?', 5);
  perform pg_temp.turn('6bf2fde4-4496-5e61-ade5-65802a713a58', 'a1696d49-cc34-59ff-9292-9d40e6a9d68e', 'Daša', 'Da, svi dokumenti su kod mene.', 'Так, усі документи при мені.', 6);
  perform pg_temp.turn('3396d305-e7ab-5292-a3cc-0a8d96f6fcc5', 'a1696d49-cc34-59ff-9292-9d40e6a9d68e', 'Zaštitar', 'Odlično, sve je u redu. Dobro došli!', 'Чудово, усе гаразд. Ласкаво просимо!', 7);
  perform pg_temp.turn('a8749842-bf96-52a2-91e4-3537a9f9a320', 'a1696d49-cc34-59ff-9292-9d40e6a9d68e', 'Daša', 'Hvala lijepa!', 'Щиро дякую!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('42e11737-bb81-5101-aada-2f015a98d824', v_lesson, 'Що взяти з собою?', 'Što nosiš sa sobom?', 4012, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('1a4810c8-8d82-5b30-94d4-e9c9760df68d', '42e11737-bb81-5101-aada-2f015a98d824', 'Ivana', 'Dašo, imaš li sve dokumente?', 'Дашо, у тебе всі документи?', 1);
  perform pg_temp.turn('8b8e676b-2dea-5b71-9c1e-089f5ba9de0b', '42e11737-bb81-5101-aada-2f015a98d824', 'Daša', 'Da, dokumenti su u mapi. Ovo je moja putovnica.', 'Так, документи в папці. Ось мій паспорт.', 2);
  perform pg_temp.turn('92a60773-4eb8-565b-9a03-c243a54eaa8e', '42e11737-bb81-5101-aada-2f015a98d824', 'Ivana', 'Je li važeća?', 'Він дійсний?', 3);
  perform pg_temp.turn('0066979d-1338-509f-9da4-e7e9be50a6bd', '42e11737-bb81-5101-aada-2f015a98d824', 'Daša', 'Da. A ovo je iskaznica stranca.', 'Так. А це посвідка іноземця.', 4);
  perform pg_temp.turn('bd5b3625-89f6-58ac-840f-b5d53112e599', '42e11737-bb81-5101-aada-2f015a98d824', 'Ivana', 'Super! A vozačka dozvola?', 'Супер! А водійське посвідчення?', 5);
  perform pg_temp.turn('dc739c12-a2e7-59a0-9aa5-c05139a3fbe6', '42e11737-bb81-5101-aada-2f015a98d824', 'Daša', 'Nažalost, nevažeća je.', 'На жаль, воно недійсне.', 6);
  perform pg_temp.turn('50c589e7-97aa-571a-8f24-746dc91ced1c', '42e11737-bb81-5101-aada-2f015a98d824', 'Ivana', 'Nema problema. Imaš li OIB?', 'Не проблема. OIB у тебе є?', 7);
  perform pg_temp.turn('bbee8a07-836c-5a1e-bcd8-2abf53181fe7', '42e11737-bb81-5101-aada-2f015a98d824', 'Daša', 'Nemam OIB. Hvala na pomoći, Ivana!', 'OIB у мене немає. Дякую за допомогу, Івано!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Документи 2: Диктую свої дані — 22 слів
do $$
declare
  v_lesson constant uuid := 'dc2ff03c-7c7d-570d-b1f7-7f4e889568f8';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Числа 0–100' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Числа 0–100»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '5489bae9-16d5-5c01-b19c-2016baa6f5a1', 'A0', 'Документи 2: Диктую свої дані', 'Dokumenti 2: Moji podaci, slovo po slovo', '["Продиктувати прізвище по літерах", "Назвати номер паспорта й телефону", "Помітити помилку у своїх даних"]'::jsonb, 15, 'PUBLISHED', 2);
  v_pos := pg_temp.word(v_lesson, 'veliko slovo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'malo slovo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'slovo po slovo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'crtica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'čitko', v_pos);
  v_pos := pg_temp.word(v_lesson, 'krivo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'puno ime', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ime oca', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ime majke', v_pos);
  v_pos := pg_temp.word(v_lesson, 'djevojačko prezime', v_pos);
  v_pos := pg_temp.word(v_lesson, 'broj putovnice', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kao u putovnici', v_pos);
  v_pos := pg_temp.word(v_lesson, 'tako je', v_pos);
  v_pos := pg_temp.word(v_lesson, 'slovkati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'latinica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'broj mobitela', v_pos);
  v_pos := pg_temp.word(v_lesson, 'adresa e-pošte', v_pos);
  v_pos := pg_temp.word(v_lesson, 'razmak', v_pos);
  v_pos := pg_temp.word(v_lesson, 'promijeniti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'točka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'osobni podaci', v_pos);
  v_pos := pg_temp.word(v_lesson, 'tiskanim slovima', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '60eaf44a-bff3-57b5-9fcf-29cf1c8e4a15', 'fill_in_the_blank', 'Prezime Koval ima ___ slova.', 'pet', '["osam", "tri", "četiri", "pet"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '42332480-12fe-520d-bd32-a190b52d6906', 'multiple_choice', 'Що означає «kao u putovnici»?', 'як у паспорті', '["неправильно", "особисті дані", "як у паспорті", "дефіс"]'::jsonb, 'A0', 2, 'PUBLISHED', 'kao u putovnici', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'dbd89ca1-8a6e-50dd-a683-991c70e83f62', 'multiple_choice', 'Що означає «slovo po slovo»?', 'літера за літерою', '["ім’я батька", "розбірливо", "літера за літерою", "дефіс"]'::jsonb, 'A0', 3, 'PUBLISHED', 'slovo po slovo', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '6a65c21c-0973-56fb-a46a-6d11c91014e1', 'multiple_choice', 'Що означає «krivo»?', 'неправильно', '["велика літера", "неправильно", "повне ім’я", "номер паспорта"]'::jsonb, 'A0', 4, 'PUBLISHED', 'krivo', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '8ee4ca46-eb72-504c-8b6c-3c1bd4f4b18e', 'multiple_choice', 'Як хорватською «розбірливо»?', 'čitko', '["čitko", "ime oca", "djevojačko prezime", "broj mobitela"]'::jsonb, 'A0', 5, 'PUBLISHED', 'čitko', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '1f77cf1c-8f20-5494-b11d-9db82be5d7a8', 'multiple_choice', 'Як хорватською «друкованими літерами»?', 'tiskanim slovima', '["broj mobitela", "veliko slovo", "tiskanim slovima", "slovkati"]'::jsonb, 'A0', 6, 'PUBLISHED', 'tiskanim slovima', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cf3f19dd-82bb-5f53-87f2-febcf69e3494', 'type_answer', 'Напишіть хорватською: «латиниця»', 'latinica', null, 'A0', 7, 'PUBLISHED', 'latinica', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '5e236e90-19da-5123-9542-967c883dfa95', 'type_answer', 'Напишіть хорватською: «дефіс»', 'crtica', null, 'A0', 8, 'PUBLISHED', 'crtica', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '76dda66a-5145-5049-9b23-678dcff49990', 'type_answer', 'Напишіть хорватською: «крапка»', 'točka', null, 'A0', 9, 'PUBLISHED', 'točka', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd8f2979d-0c65-5f27-9be0-bac0ff268305', 'sentence_builder', 'Це мій номер паспорта.', 'Ovo je moj broj putovnice.', '["je", "putovnice.", "moj", "Ovo", "broj"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '54db2bbc-f5f8-5483-9dd7-b60139efdde2', 'sentence_builder', 'Напишіть прізвище друкованими літерами.', 'Napišite prezime tiskanim slovima.', '["tiskanim", "slovima.", "Napišite", "prezime"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b48e2464-1608-55b5-861a-e06d24de570b', 'listening', 'Прослухайте і складіть фразу', 'Možete li slovkati prezime?', '["slovkati", "prezime?", "li", "Možete"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'aeaa7263-0c3f-54f8-9b0e-15d9a0ba63de', 'listening', 'Прослухайте і складіть фразу', 'Zadnje slovo je L, a ne R.', '["je", "ne", "L,", "a", "R.", "Zadnje", "slovo"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '32c1b3bf-d829-5bed-9431-0ba678556eaf', 'speaking', 'Моє прізвище написано неправильно.', 'Moje prezime je krivo napisano.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f6b74d5e-380c-596f-a496-29b3dcf961e9', 'speaking', 'Так, саме так.', 'Da, tako je.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '04a10814-b56c-5a56-86c0-36fdbf2b65ac', 'write_message', 'У вашій картці помилка в прізвищі. Напишіть в установу: як правильно пишеться прізвище, номер паспорта й номер телефону.', 'Dobar dan! Moje prezime je krivo napisano. Piše se Koval. Broj putovnice je FA123456, a broj mobitela 091 234 567. Hvala!', 'A0', 'PUBLISHED', '{"situation_ua": "У вашій картці помилка в прізвищі. Напишіть в установу: як правильно пишеться прізвище, номер паспорта й номер телефону.", "points": [{"ua": "прізвище", "keys": [["prezime"]]}, {"ua": "номер паспорта", "keys": [["putovnic"]]}, {"ua": "номер телефону", "keys": [["mobitel"], ["telefon"]]}], "hints": ["moje prezime je", "krivo", "broj putovnice", "broj mobitela"], "models": ["Dobar dan! Moje prezime je krivo napisano. Piše se Koval. Broj putovnice je FA123456, a broj mobitela 091 234 567. Hvala!", "Dobar dan! Moje prezime je Melnyk, slovo po slovo: M, E, L, N, Y, K. Broj putovnice: FA123456. Broj mobitela: 091 234 567."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '04a10814-b56c-5a56-86c0-36fdbf2b65ac', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '2a10fd59-3633-5198-bff2-cca6bb151004', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Пиши розбірливо, друкованими літерами. Ім’я та прізвище — як у паспорті, а імена батька й матері — латиницею.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Мені дали цю анкету. Як її правильно заповнити?", "direction": "hr_ua", "points": [{"ua": "друкованими літерами", "keys": [["друкован"]]}, {"ua": "ім’я та прізвище — як у паспорті", "keys": [["паспорт"]]}, {"ua": "імена батьків — латиницею", "keys": [["латин"]]}], "hints": [], "models": ["Пиши розбірливо, друкованими літерами. Ім’я та прізвище — як у паспорті, а імена батька й матері — латиницею."], "source_hr": "OSOBNI PODACI\nPišite čitko, tiskanim slovima.\nIme i prezime: kao u putovnici\nIme oca i ime majke: latinicom"}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '2a10fd59-3633-5198-bff2-cca6bb151004', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('c4a98773-53ee-5fc7-95e6-48ef59ba13db', v_lesson, 'Прізвище по літерах', 'Prezime, slovo po slovo', 4021, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('edb7ae18-8690-590d-a0c5-405dcfb5b5c3', 'c4a98773-53ee-5fc7-95e6-48ef59ba13db', 'Službenica', 'Dobar dan! Kako se zovete?', 'Добрий день! Як вас звати?', 1);
  perform pg_temp.turn('719a710e-b9d6-590f-b20f-333f14ee7723', 'c4a98773-53ee-5fc7-95e6-48ef59ba13db', 'Daša', 'Zovem se Daša Koval.', 'Мене звати Даша Коваль.', 2);
  perform pg_temp.turn('78bde819-2664-5c88-9613-5485d905edc6', 'c4a98773-53ee-5fc7-95e6-48ef59ba13db', 'Službenica', 'Je li to vaše puno ime, kao u putovnici?', 'Це ваше повне ім’я, як у паспорті?', 3);
  perform pg_temp.turn('49c56521-fe6b-5608-ba02-03a64f7b5667', 'c4a98773-53ee-5fc7-95e6-48ef59ba13db', 'Daša', 'Ne. U putovnici piše Daria.', 'Ні. У паспорті написано «Daria».', 4);
  perform pg_temp.turn('93bbc1c0-eb54-5d9b-afe7-a7ca966c4b6c', 'c4a98773-53ee-5fc7-95e6-48ef59ba13db', 'Službenica', 'Hvala. Možete li slovkati prezime?', 'Дякую. Можете продиктувати прізвище по літерах?', 5);
  perform pg_temp.turn('24920020-5b37-511f-93fd-a508bff5d858', 'c4a98773-53ee-5fc7-95e6-48ef59ba13db', 'Daša', 'Naravno: K, O, V, A, L.', 'Звичайно: K, O, V, A, L.', 6);
  perform pg_temp.turn('92c0fae6-9eb3-597e-be2a-17b01742d12d', 'c4a98773-53ee-5fc7-95e6-48ef59ba13db', 'Službenica', 'A broj putovnice?', 'А номер паспорта?', 7);
  perform pg_temp.turn('1c0af65d-eea8-551a-ab01-4557ea68d0cc', 'c4a98773-53ee-5fc7-95e6-48ef59ba13db', 'Daša', 'Izvolite: F, A, jedan, dva, tri, četiri, pet, šest.', 'Прошу: F, A, один, два, три, чотири, п’ять, шість.', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('c1659a4c-dd24-5c65-a0da-bc874ea751d1', v_lesson, 'Одна літера не та', 'Jedno slovo je krivo', 4022, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('e4568803-0c0e-5073-8c2e-0fba54418e70', 'c1659a4c-dd24-5c65-a0da-bc874ea751d1', 'Daša', 'Oprostite, moje prezime je krivo napisano.', 'Вибачте, моє прізвище написано неправильно.', 1);
  perform pg_temp.turn('0b385b4f-7627-5b0e-b65e-e3a42c6c2715', 'c1659a4c-dd24-5c65-a0da-bc874ea751d1', 'Službenik', 'Žao mi je. Kako se piše?', 'Мені шкода. Як воно пишеться?', 2);
  perform pg_temp.turn('41c00b28-8545-5f81-97f0-12959e4ab44c', 'c1659a4c-dd24-5c65-a0da-bc874ea751d1', 'Daša', 'Koval. Zadnje slovo je L, a ne R.', 'Коваль. Остання літера — L, а не R.', 3);
  perform pg_temp.turn('ec81c4bf-9b25-58b3-bd6e-fe68a15d77f6', 'c1659a4c-dd24-5c65-a0da-bc874ea751d1', 'Službenik', 'K, O, V, A, L. Je li sada dobro?', 'K, O, V, A, L. Тепер добре?', 4);
  perform pg_temp.turn('5e48c96e-a49a-5673-b8b6-026ff00a2b7b', 'c1659a4c-dd24-5c65-a0da-bc874ea751d1', 'Daša', 'Da, tako je.', 'Так, саме так.', 5);
  perform pg_temp.turn('293b474c-b634-5b48-9eed-ae51fe176bcc', 'c1659a4c-dd24-5c65-a0da-bc874ea751d1', 'Službenik', 'A je li broj mobitela točan?', 'А номер мобільного правильний?', 6);
  perform pg_temp.turn('a06e08f2-934a-5b5f-b1a2-131f8b3bbed1', 'c1659a4c-dd24-5c65-a0da-bc874ea751d1', 'Daša', 'Da, broj je točan. Hvala!', 'Так, номер правильний. Дякую!', 7);
  perform pg_temp.turn('58ce8453-0ab6-5a18-8651-17278370b75b', 'c1659a4c-dd24-5c65-a0da-bc874ea751d1', 'Službenik', 'Nema na čemu. Ugodan dan!', 'Нема за що. Гарного дня!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Документи 3: Запис і черга в MUP — 22 слів
do $$
declare
  v_lesson constant uuid := 'a3fb1c3e-169e-55ce-b28d-c2bf1b67fd5d';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Час: дні, години, місяці' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Час: дні, години, місяці»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '5489bae9-16d5-5c01-b19c-2016baa6f5a1', 'A0', 'Документи 3: Запис і черга в MUP', 'Dokumenti 3: Termin u MUP-u', '["Записатися на прийом", "Знайти потрібне віконце чи кабінет", "Зрозуміти, чия черга"]'::jsonb, 15, 'PUBLISHED', 3);
  v_pos := pg_temp.word(v_lesson, 'imam termin', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nemam termin', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prvi slobodan termin', v_pos);
  v_pos := pg_temp.word(v_lesson, 'uzeti broj', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ja sam na redu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'vi ste na redu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'tko je zadnji', v_pos);
  v_pos := pg_temp.word(v_lesson, 'rad sa strankama', v_pos);
  v_pos := pg_temp.word(v_lesson, 'broj sobe', v_pos);
  v_pos := pg_temp.word(v_lesson, 'vrijeme čekanja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'samo trenutak', v_pos);
  v_pos := pg_temp.word(v_lesson, 'info pult', v_pos);
  v_pos := pg_temp.word(v_lesson, 'odjel za strance', v_pos);
  v_pos := pg_temp.word(v_lesson, 'naručiti termin online', v_pos);
  v_pos := pg_temp.word(v_lesson, 'otkazati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pričekati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'automat', v_pos);
  v_pos := pg_temp.word(v_lesson, 'broj u redu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'MUP', v_pos);
  v_pos := pg_temp.word(v_lesson, 'šalter', v_pos);
  v_pos := pg_temp.word(v_lesson, 'čekati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'policijska postaja', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f5b4cfe2-d51c-5030-a53d-26266f49d8cf', 'fill_in_the_blank', 'Imam termin u ___ u deset sati.', 'petak', '["petka", "petak", "petku", "petkom"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '8e1d960e-103a-5b96-ba2d-c6379295ad04', 'multiple_choice', 'Що означає «šalter»?', 'віконце (в установі)', '["довідкова стійка", "відділ у справах іноземців", "віконце (в установі)", "прийом відвідувачів"]'::jsonb, 'A0', 2, 'PUBLISHED', 'šalter', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b0b28c63-1500-5a28-9679-3a69149a8dc2', 'multiple_choice', 'Що означає «broj sobe»?', 'номер кабінету', '["номер кабінету", "моя черга", "автомат (паркомат, автомат з продажу)", "у мене запис"]'::jsonb, 'A0', 3, 'PUBLISHED', 'broj sobe', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd2d0269d-1b13-526f-bbeb-9f341ef1ac2f', 'multiple_choice', 'Що означає «naručiti termin online»?', 'записатися онлайн', '["записатися онлайн", "ваша черга", "довідкова стійка", "МВС / Міністерство внутрішніх справ"]'::jsonb, 'A0', 4, 'PUBLISHED', 'naručiti termin online', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '7cbbba25-68b6-58fa-9a1b-49b5ece41a3b', 'multiple_choice', 'Як хорватською «хвилинку»?', 'samo trenutak', '["info pult", "samo trenutak", "rad sa strankama", "policijska postaja"]'::jsonb, 'A0', 5, 'PUBLISHED', 'samo trenutak', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'dda32827-ea66-5634-ae99-3c9e7db03a28', 'multiple_choice', 'Як хорватською «чекати»?', 'čekati', '["čekati", "rad sa strankama", "otkazati", "prvi slobodan termin"]'::jsonb, 'A0', 6, 'PUBLISHED', 'čekati', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e89249a4-ddcf-531f-8fe5-11ac026cf57b', 'type_answer', 'Напишіть хорватською: «довідкова стійка»', 'info pult', null, 'A0', 7, 'PUBLISHED', 'info pult', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '16396f07-7cf0-5823-9f34-320328bb03bd', 'type_answer', 'Напишіть хорватською: «узяти номерок»', 'uzeti broj', null, 'A0', 8, 'PUBLISHED', 'uzeti broj', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a27210cb-c37c-5f12-9044-d36035907638', 'type_answer', 'Напишіть хорватською: «почекати»', 'pričekati', null, 'A0', 9, 'PUBLISHED', 'pričekati', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '1c069757-9b97-5a0c-b39b-b6f94fdb1852', 'sentence_builder', 'У мене запис у п’ятницю.', 'Imam termin u petak.', '["petak.", "u", "Imam", "termin"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '66271c69-f2bf-559d-9b52-01de40d99330', 'sentence_builder', 'Хто останній у черзі?', 'Tko je zadnji u redu?', '["Tko", "zadnji", "redu?", "je", "u"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f010c435-d097-5c81-bb69-a893b2c5d590', 'listening', 'Прослухайте і складіть фразу', 'Koji je broj sobe?', '["Koji", "sobe?", "je", "broj"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '5b993108-b14a-5000-808a-6926d10c73a2', 'listening', 'Прослухайте і складіть фразу', 'Gdje mogu uzeti broj?', '["Gdje", "uzeti", "broj?", "mogu"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '137122a4-3da7-5eb9-87db-b91aeb197a55', 'speaking', 'Мені потрібен запис, будь ласка.', 'Trebam termin, molim vas.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '4fffb6db-2978-5290-bc7d-24c6c26fd92a', 'speaking', 'У мене запис на десяту.', 'Imam termin u deset sati.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '408a0615-7ae6-5c88-82c0-80f73bea7ed4', 'write_message', 'Ви не можете прийти в MUP у день запису. Напишіть у відділ: коли у вас запис, що ви не можете прийти і який день вам підходить.', 'Dobar dan! Imam termin u srijedu u devet sati, ali ne mogu doći. Imate li slobodan termin u petak?', 'A0', 'PUBLISHED', '{"situation_ua": "Ви не можете прийти в MUP у день запису. Напишіть у відділ: коли у вас запис, що ви не можете прийти і який день вам підходить.", "points": [{"ua": "ваш запис", "keys": [["termin"]]}, {"ua": "ви не можете прийти", "keys": [["ne mogu"], ["otkaz"], ["otkaž"]]}, {"ua": "інший день", "keys": [["mogu doći"], ["slobodan"], ["slobodn"], ["može li"], ["novi termin"], ["drugi termin"]]}], "hints": ["imam termin", "ne mogu doći", "otkazati", "slobodan termin"], "models": ["Dobar dan! Imam termin u srijedu u devet sati, ali ne mogu doći. Imate li slobodan termin u petak?", "Dobar dan! Moram otkazati termin u utorak. Mogu doći u četvrtak ujutro. Hvala!"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '408a0615-7ae6-5c88-82c0-80f73bea7ed4', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '08ebdcfb-d79c-5d11-bfce-d1e4b003a739', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Вони приймають у вівторок і четвер, з 8 до 13. Номерок у черзі треба взяти в автоматі.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Мені треба у відділ у справах іноземців. Коли вони приймають і як стати в чергу?", "direction": "hr_ua", "points": [{"ua": "вівторок і четвер", "keys": [["вівтор", "четвер"]]}, {"ua": "з 8 до 13", "keys": [["8", "13"], ["восьм", "перш"], ["восьм", "тринадцят"]]}, {"ua": "номерок — в автоматі", "keys": [["номер", "автомат"]]}], "hints": [], "models": ["Вони приймають у вівторок і четвер, з 8 до 13. Номерок у черзі треба взяти в автоматі."], "source_hr": "ODJEL ZA STRANCE\nRad sa strankama:\nutorak i četvrtak, 8 – 13 sati\nBroj u redu uzmite na automatu."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '08ebdcfb-d79c-5d11-bfce-d1e4b003a739', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('b018df69-3b7c-58ad-8f89-ca752b2f2242', v_lesson, 'Телефоную, щоб записатися', 'Trebam termin', 4031, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('c1d69cc1-a720-5a68-bbfc-61715d5e0428', 'b018df69-3b7c-58ad-8f89-ca752b2f2242', 'Službenica', 'Odjel za strance, dobar dan!', 'Відділ у справах іноземців, добрий день!', 1);
  perform pg_temp.turn('99929b59-3435-5f3f-a25f-0c56f61d47b9', 'b018df69-3b7c-58ad-8f89-ca752b2f2242', 'Daša', 'Dobar dan! Trebam termin, molim vas.', 'Добрий день! Мені потрібен запис, будь ласка.', 2);
  perform pg_temp.turn('1ac2d0d6-2da4-55ec-b2cc-e862aa41de9c', 'b018df69-3b7c-58ad-8f89-ca752b2f2242', 'Službenica', 'Samo trenutak. Prvi slobodan termin je u srijedu u devet.', 'Хвилинку. Найближчий вільний час — у середу о дев’ятій.', 3);
  perform pg_temp.turn('44fafeb4-04ef-574c-a9d2-0904160ad093', 'b018df69-3b7c-58ad-8f89-ca752b2f2242', 'Daša', 'Nažalost, u srijedu radim.', 'На жаль, у середу я працюю.', 4);
  perform pg_temp.turn('c8e1379f-0cb4-5100-8c3d-047c124fc003', 'b018df69-3b7c-58ad-8f89-ca752b2f2242', 'Službenica', 'Može li u četvrtak u jedanaest?', 'А в четвер об одинадцятій можна?', 5);
  perform pg_temp.turn('721cf646-562f-5cb4-a3b6-d6e1f7ef140e', 'b018df69-3b7c-58ad-8f89-ca752b2f2242', 'Daša', 'Može! Koji je broj sobe?', 'Можна! Який номер кабінету?', 6);
  perform pg_temp.turn('f0b3dd24-805b-5300-9cfc-7a466ab0811b', 'b018df69-3b7c-58ad-8f89-ca752b2f2242', 'Službenica', 'Soba broj pet. Vidimo se u četvrtak!', 'Кабінет номер п’ять. До зустрічі в четвер!', 7);
  perform pg_temp.turn('8bfb1b6e-7112-540b-aa1c-1bbe03a16d51', 'b018df69-3b7c-58ad-8f89-ca752b2f2242', 'Daša', 'Hvala lijepa! Doviđenja!', 'Щиро дякую! До побачення!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('4c478b1d-be05-5069-9053-4aff3437e981', v_lesson, 'Хто останній?', 'Tko je zadnji?', 4032, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('f0e08d20-a9f2-56ef-8651-c9efc9c6276f', '4c478b1d-be05-5069-9053-4aff3437e981', 'Daša', 'Dobar dan! Tko je zadnji u redu?', 'Добрий день! Хто останній у черзі?', 1);
  perform pg_temp.turn('fb5e1ef9-ee28-5c1c-872c-ac8fcd0ae130', '4c478b1d-be05-5069-9053-4aff3437e981', 'Marko', 'Ja sam zadnji. Imate li broj?', 'Я останній. У вас є номерок?', 2);
  perform pg_temp.turn('dc704b7c-85c0-52a2-803f-1041300e7b2d', '4c478b1d-be05-5069-9053-4aff3437e981', 'Daša', 'Nemam. Gdje mogu uzeti broj?', 'Немає. Де можна взяти номерок?', 3);
  perform pg_temp.turn('6d09c7fd-2e9a-5161-a18e-712dcb5dd17f', '4c478b1d-be05-5069-9053-4aff3437e981', 'Marko', 'Na automatu, kod ulaza. Imate li termin?', 'В автоматі, біля входу. А запис у вас є?', 4);
  perform pg_temp.turn('d9b4fa21-0f31-556b-810f-1cf51599ab36', '4c478b1d-be05-5069-9053-4aff3437e981', 'Daša', 'Da, imam termin u deset sati.', 'Так, у мене запис на десяту.', 5);
  perform pg_temp.turn('038d933d-7f6f-5866-b65c-4cce49f52a61', '4c478b1d-be05-5069-9053-4aff3437e981', 'Marko', 'Onda ne trebate broj.', 'Тоді вам номерок не потрібен.', 6);
  perform pg_temp.turn('58b7b578-c57f-5810-9445-0cbc059a87f8', '4c478b1d-be05-5069-9053-4aff3437e981', 'Službenica', 'Daša Koval? Vi ste na redu, šalter tri.', 'Даша Коваль? Ваша черга, віконце три.', 7);
  perform pg_temp.turn('288d2637-441b-5ec1-bb80-4ce4e405c570', '4c478b1d-be05-5069-9053-4aff3437e981', 'Daša', 'Hvala, ja sam na redu. Doviđenja!', 'Дякую, моя черга. До побачення!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Документи 4: Документи дітей і сім’ї — 21 слів
do $$
declare
  v_lesson constant uuid := 'db89d93a-891b-5f50-9d8c-0365baa4c602';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Рід, множина і «мій / моя / моє»' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Рід, множина і «мій / моя / моє»»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '5489bae9-16d5-5c01-b19c-2016baa6f5a1', 'A0', 'Документи 4: Документи дітей і сім’ї', 'Dokumenti 4: Dokumenti za djecu i obitelj', '["Подати документи за дитину", "Сказати, хто з батьків прийшов", "Замовити переклад документа"]'::jsonb, 15, 'PUBLISHED', 4);
  v_pos := pg_temp.word(v_lesson, 'dječja putovnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dvoje djece', v_pos);
  v_pos := pg_temp.word(v_lesson, 'oba roditelja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'u ime djeteta', v_pos);
  v_pos := pg_temp.word(v_lesson, 'samohrana majka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'skrbnik', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prevoditeljica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'u pratnji majke', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prevedeno na hrvatski', v_pos);
  v_pos := pg_temp.word(v_lesson, 'trebam prijevod', v_pos);
  v_pos := pg_temp.word(v_lesson, 'rodni list', v_pos);
  v_pos := pg_temp.word(v_lesson, 'vjenčani list', v_pos);
  v_pos := pg_temp.word(v_lesson, 'članovi obitelji', v_pos);
  v_pos := pg_temp.word(v_lesson, 'maloljetno dijete', v_pos);
  v_pos := pg_temp.word(v_lesson, 'suglasnost roditelja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prijevod', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ovjereni prijevod', v_pos);
  v_pos := pg_temp.word(v_lesson, 'sudski tumač', v_pos);
  v_pos := pg_temp.word(v_lesson, 'original', v_pos);
  v_pos := pg_temp.word(v_lesson, 'potvrda', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kopija', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '41b4fef7-6353-5403-bc93-dd4bdc71f26a', 'fill_in_the_blank', 'Ovo je ___ rodni list.', 'moj', '["moj", "moje", "moji", "moja"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '11cbd6fc-0563-5dd6-89cb-e71dcf0949d5', 'multiple_choice', 'Що означає «suglasnost roditelja»?', 'згода батьків', '["згода батьків", "переклад", "копія", "у супроводі матері"]'::jsonb, 'A0', 2, 'PUBLISHED', 'suglasnost roditelja', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '565b9f28-d3df-5a1f-90da-bc8b0428fcdd', 'multiple_choice', 'Що означає «ovjereni prijevod»?', 'засвідчений переклад', '["опікун", "мати, яка сама виховує дитину", "свідоцтво про народження", "засвідчений переклад"]'::jsonb, 'A0', 3, 'PUBLISHED', 'ovjereni prijevod', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '8e3900fc-ede1-5467-ad5b-aed611c9be0b', 'multiple_choice', 'Що означає «vjenčani list»?', 'свідоцтво про шлюб', '["довідка / підтвердження", "перекладачка", "свідоцтво про шлюб", "дитячий паспорт"]'::jsonb, 'A0', 4, 'PUBLISHED', 'vjenčani list', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3fb7e46a-fae8-55ef-bdb9-711ccc687493', 'multiple_choice', 'Як хорватською «перекладачка»?', 'prevoditeljica', '["trebam prijevod", "prevoditeljica", "kopija", "prevedeno na hrvatski"]'::jsonb, 'A0', 5, 'PUBLISHED', 'prevoditeljica', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ae55b3a1-94b3-566f-b786-375437e90a23', 'multiple_choice', 'Як хорватською «члени родини»?', 'članovi obitelji', '["dvoje djece", "samohrana majka", "skrbnik", "članovi obitelji"]'::jsonb, 'A0', 6, 'PUBLISHED', 'članovi obitelji', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '8d70448e-9c2c-5ac9-8a7a-fbc4460290d8', 'type_answer', 'Напишіть хорватською: «опікун»', 'skrbnik', null, 'A0', 7, 'PUBLISHED', 'skrbnik', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ed074a5b-3eda-56e3-be7b-4dbc20e4eedc', 'type_answer', 'Напишіть хорватською: «оригінал»', 'original', null, 'A0', 8, 'PUBLISHED', 'original', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cccad624-3ee2-5fb2-9cc7-fa455a4c87d0', 'type_answer', 'Напишіть хорватською: «копія»', 'kopija', null, 'A0', 9, 'PUBLISHED', 'kopija', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '76f9d019-f6e2-5d28-badd-816a1efb5188', 'sentence_builder', 'У мене двоє дітей.', 'Imam dvoje djece.', '["djece.", "Imam", "dvoje"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ea2f84dd-d1cf-5d08-9ef2-066b0d3ae01d', 'sentence_builder', 'Це мої документи.', 'Ovo su moji dokumenti.', '["dokumenti.", "su", "Ovo", "moji"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '6f3e7686-69c8-5305-9520-8b2e51ebef1c', 'listening', 'Прослухайте і складіть фразу', 'Imate li rodne listove?', '["li", "Imate", "rodne", "listove?"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'bde8c7c5-3a1d-5604-87a1-3169159f461d', 'listening', 'Прослухайте і складіть фразу', 'Da, trebam ovjereni prijevod.', '["ovjereni", "prijevod.", "trebam", "Da,"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '43b034df-a775-5756-bb60-0f99a4ffa301', 'speaking', 'Мені потрібен переклад свідоцтва про народження.', 'Trebam prijevod rodnog lista.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '981318fe-bb4f-5064-971e-1609b75cbbc2', 'speaking', 'Усе перекладено хорватською.', 'Sve je prevedeno na hrvatski.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '1596d369-e163-5750-bc32-d69273ac2913', 'write_message', 'Вам потрібен переклад документа дитини. Напишіть перекладачці: який це документ, якою мовою перекласти і на коли.', 'Dobar dan! Trebam prijevod na hrvatski. To je rodni list, jedna stranica. Trebam ga do petka. Hvala!', 'A0', 'PUBLISHED', '{"situation_ua": "Вам потрібен переклад документа дитини. Напишіть перекладачці: який це документ, якою мовою перекласти і на коли.", "points": [{"ua": "який документ", "keys": [["rodn"], ["vjenčan"], ["putovnic"], ["potvrd"], ["suglasnost"]]}, {"ua": "якою мовою", "keys": [["hrvatsk"]]}, {"ua": "на коли", "keys": [["do ponedjeljka"], ["do utorka"], ["do srijede"], ["do četvrtka"], ["do petka"], ["do subote"], ["do sutra"], ["do kraja"], ["sutra"], ["tjedan"], ["kada"], ["u petak"], ["u ponedjeljak"]]}], "hints": ["trebam prijevod", "rodni list", "na hrvatski", "do petka"], "models": ["Dobar dan! Trebam prijevod na hrvatski. To je rodni list, jedna stranica. Trebam ga do petka. Hvala!", "Dobar dan! Imam dva rodna lista. Trebam ovjereni prijevod na hrvatski do ponedjeljka. Je li to moguće?"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '1596d369-e163-5750-bc32-d69273ac2913', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '6e20657a-776e-56a4-88fd-76a55453748f', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Потрібні свідоцтво про народження (оригінал і копія) і згода батьків. Сина треба взяти із собою: дитина приходить з мамою або татом.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Ми робимо паспорт синові. Які документи потрібні і чи треба йому йти з нами?", "direction": "hr_ua", "points": [{"ua": "свідоцтво про народження", "keys": [["свідоцтв"]]}, {"ua": "згода батьків", "keys": [["згод"]]}, {"ua": "дитина приходить з мамою чи татом", "keys": [["з мам"], ["із мам"], ["з матір"], ["з тат"], ["із тат"], ["з батьк"], ["супровод"], ["з вами"], ["із собою"], ["разом"]]}], "hints": [], "models": ["Потрібні свідоцтво про народження (оригінал і копія) і згода батьків. Сина треба взяти із собою: дитина приходить з мамою або татом."], "source_hr": "DJEČJA PUTOVNICA\nTrebate:\n– rodni list (original i kopiju)\n– suglasnost roditelja\nDijete dolazi u pratnji majke ili oca."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '6e20657a-776e-56a4-88fd-76a55453748f', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('2661a40a-eae3-5980-970c-3160a7cd7d29', v_lesson, 'Документи на двох дітей', 'Dokumenti za dvoje djece', 4041, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('7da590ee-06f6-5517-8791-f93374ece8dc', '2661a40a-eae3-5980-970c-3160a7cd7d29', 'Službenica', 'Dobar dan, izvolite!', 'Добрий день, слухаю вас!', 1);
  perform pg_temp.turn('16f6f041-694c-5e74-85dc-67806a1cba2f', '2661a40a-eae3-5980-970c-3160a7cd7d29', 'Darja', 'Dobar dan! Imam dokumente za dvoje djece.', 'Добрий день! У мене документи на двох дітей.', 2);
  perform pg_temp.turn('7adc562e-02a2-54ea-be7c-18dbca289f6e', '2661a40a-eae3-5980-970c-3160a7cd7d29', 'Službenica', 'Koliko godina imaju djeca?', 'Скільки років дітям?', 3);
  perform pg_temp.turn('f804e748-f05f-5273-a0c7-ff684b4a6b00', '2661a40a-eae3-5980-970c-3160a7cd7d29', 'Darja', 'Moj sin ima sedam godina, a moja kći pet.', 'Моєму синові сім років, а доньці п’ять.', 4);
  perform pg_temp.turn('c15dc3b0-1479-5fd3-8f77-f39659db446f', '2661a40a-eae3-5980-970c-3160a7cd7d29', 'Službenica', 'Imate li rodne listove?', 'У вас є свідоцтва про народження?', 5);
  perform pg_temp.turn('1b946a0a-9b05-50e8-aee2-fc852123caf8', '2661a40a-eae3-5980-970c-3160a7cd7d29', 'Darja', 'Imam. Ovo je original, a ovo je kopija.', 'Є. Це оригінал, а це копія.', 6);
  perform pg_temp.turn('07cd0058-f1f8-54ab-a8e4-16493050397a', '2661a40a-eae3-5980-970c-3160a7cd7d29', 'Službenica', 'Jesu li danas ovdje oba roditelja?', 'Сьогодні тут обоє батьків?', 7);
  perform pg_temp.turn('df758ac5-e332-574d-bb01-e8804ba42512', '2661a40a-eae3-5980-970c-3160a7cd7d29', 'Darja', 'Ne, muž radi. Ali imam suglasnost.', 'Ні, чоловік працює. Але в мене є згода.', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('ccee7fa3-98e4-5429-a8bf-cbcc7659a1db', v_lesson, 'Переклад свідоцтва про народження', 'Prijevod rodnog lista', 4042, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('ee3502b9-7607-560f-bdfb-d9c7b13d63b2', 'ccee7fa3-98e4-5429-a8bf-cbcc7659a1db', 'Prevoditeljica', 'Dobar dan! Što trebate?', 'Добрий день! Що вам потрібно?', 1);
  perform pg_temp.turn('573e1542-813a-5db0-aed4-516501cd7ff9', 'ccee7fa3-98e4-5429-a8bf-cbcc7659a1db', 'Darja', 'Dobar dan! Trebam prijevod rodnog lista.', 'Добрий день! Мені потрібен переклад свідоцтва про народження.', 2);
  perform pg_temp.turn('82d86221-b3f0-5bf3-8282-9cf635052f50', 'ccee7fa3-98e4-5429-a8bf-cbcc7659a1db', 'Prevoditeljica', 'Na hrvatski?', 'Хорватською?', 3);
  perform pg_temp.turn('2ed2e4f5-b0b0-53b0-b7e3-db6b92b48f6e', 'ccee7fa3-98e4-5429-a8bf-cbcc7659a1db', 'Darja', 'Da, trebam ovjereni prijevod.', 'Так, мені потрібен засвідчений переклад.', 4);
  perform pg_temp.turn('905386d7-e216-5494-ad6f-2510ea1bf086', 'ccee7fa3-98e4-5429-a8bf-cbcc7659a1db', 'Prevoditeljica', 'Nema problema. Imate li original?', 'Без проблем. Оригінал у вас є?', 5);
  perform pg_temp.turn('9ab9cb8a-c584-5d5d-b8c3-fdf79346bae0', 'ccee7fa3-98e4-5429-a8bf-cbcc7659a1db', 'Darja', 'Imam, izvolite. Kada mogu doći po prijevod?', 'Є, прошу. Коли можна прийти по переклад?', 6);
  perform pg_temp.turn('73cbeee0-0abb-5ace-84a9-48136df2bd4d', 'ccee7fa3-98e4-5429-a8bf-cbcc7659a1db', 'Prevoditeljica', 'U petak poslijepodne.', 'У п’ятницю після обіду.', 7);
  perform pg_temp.turn('719594c7-8c90-5ea9-8336-d201d996fdeb', 'ccee7fa3-98e4-5429-a8bf-cbcc7659a1db', 'Darja', 'Odlično, hvala! Vidimo se u petak!', 'Чудово, дякую! Побачимося в п’ятницю!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Документи 5: Чого ще бракує? — 22 слів
do $$
declare
  v_lesson constant uuid := '9fadd52b-c2f0-579d-967c-b2581bc927f0';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Питальні слова' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Питальні слова»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '5489bae9-16d5-5c01-b19c-2016baa6f5a1', 'A0', 'Документи 5: Чого ще бракує?', 'Dokumenti 5: Što još trebam?', '["Подати заяву й зрозуміти, чого бракує (точний перелік — на сайті MUP)", "Запитати, де платити", "Запитати, коли прийти по картку"]'::jsonb, 15, 'PUBLISHED', 5);
  v_pos := pg_temp.word(v_lesson, 'što još trebam', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nedostaje dokument', v_pos);
  v_pos := pg_temp.word(v_lesson, 'donesite', v_pos);
  v_pos := pg_temp.word(v_lesson, 'potpišite ovdje', v_pos);
  v_pos := pg_temp.word(v_lesson, 'primjerak', v_pos);
  v_pos := pg_temp.word(v_lesson, 'fotokopirnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'gdje se plaća', v_pos);
  v_pos := pg_temp.word(v_lesson, 'platiti karticom', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kada će biti gotovo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nazvat ćemo vas', v_pos);
  v_pos := pg_temp.word(v_lesson, 'doći po iskaznicu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ugovor o najmu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'potvrda o prebivalištu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'biometrijska fotografija', v_pos);
  v_pos := pg_temp.word(v_lesson, 'otisak prsta', v_pos);
  v_pos := pg_temp.word(v_lesson, 'poslati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kopirati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'sve je u redu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zahtjev', v_pos);
  v_pos := pg_temp.word(v_lesson, 'predati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'potpis', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pristojba', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd135d157-2d14-5056-9fb3-4a4869a30d26', 'fill_in_the_blank', '— ___ mogu doći po iskaznicu? — Sutra u devet.', 'Kada', '["Tko", "Gdje", "Zašto", "Kada"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a1f23ead-958a-58cd-bf2a-fce3c375a6bb', 'multiple_choice', 'Що означає «nazvat ćemo vas»?', 'ми вам зателефонуємо', '["довідка про місце проживання", "здати, передати", "принесіть", "ми вам зателефонуємо"]'::jsonb, 'A0', 2, 'PUBLISHED', 'nazvat ćemo vas', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ea1383d0-8ad6-556a-b7f5-6d7288fbf69c', 'multiple_choice', 'Що означає «pristojba»?', 'мито / збір', '["відбиток пальця", "довідка про місце проживання", "коли буде готово", "мито / збір"]'::jsonb, 'A0', 3, 'PUBLISHED', 'pristojba', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'afbc4e51-7d87-583e-a782-e5073966dd8d', 'multiple_choice', 'Що означає «predati»?', 'здати, передати', '["біометричне фото", "здати, передати", "ми вам зателефонуємо", "договір оренди"]'::jsonb, 'A0', 4, 'PUBLISHED', 'predati', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '025ac8df-ed37-5bbd-903f-99ffcd60575c', 'multiple_choice', 'Як хорватською «підпис»?', 'potpis', '["potpišite ovdje", "donesite", "potpis", "kada će biti gotovo"]'::jsonb, 'A0', 5, 'PUBLISHED', 'potpis', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '06c5b014-d43a-5a82-acd2-3beff9138898', 'multiple_choice', 'Як хорватською «договір оренди»?', 'ugovor o najmu', '["predati", "primjerak", "gdje se plaća", "ugovor o najmu"]'::jsonb, 'A0', 6, 'PUBLISHED', 'ugovor o najmu', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '6e72ce04-2d6f-549a-af68-d77934871310', 'type_answer', 'Напишіть хорватською: «принесіть»', 'donesite', null, 'A0', 7, 'PUBLISHED', 'donesite', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '1733de71-0c73-59c0-8277-960317734118', 'type_answer', 'Напишіть хорватською: «примірник»', 'primjerak', null, 'A0', 8, 'PUBLISHED', 'primjerak', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '2cdccf0e-378b-544a-a4f9-67a3a3baf975', 'type_answer', 'Напишіть хорватською: «надіслати / відправити»', 'poslati', null, 'A0', 9, 'PUBLISHED', 'poslati', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '5c5dbc0e-161f-5b08-a7a2-214be31a7116', 'sentence_builder', 'Що ще мені потрібно?', 'Što još trebam?', '["Što", "trebam?", "još"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3d9e0dcc-fb0e-5c4b-829f-22624e8dfcc6', 'sentence_builder', 'Чи можна заплатити карткою?', 'Mogu li platiti karticom?', '["li", "platiti", "Mogu", "karticom?"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '12fd3bc2-180e-5a40-9803-d5ca221ff1f6', 'listening', 'Прослухайте і складіть фразу', 'Nedostaje jedan dokument.', '["jedan", "dokument.", "Nedostaje"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b3d3b565-f39d-55f9-9627-6499c50ca6f3', 'listening', 'Прослухайте і складіть фразу', 'Gdje se plaća pristojba?', '["pristojba?", "se", "Gdje", "plaća"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '02a713ce-93d8-51ef-b781-6c1fa7954a0f', 'speaking', 'Я хочу подати заяву.', 'Želim predati zahtjev.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '57d7fd13-5dd2-5abe-9392-dee3190bdbed', 'speaking', 'Коли буде готово?', 'Kada će biti gotovo?', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, 'df61a4eb-a583-5923-a7a5-40209a17d802', 'write_message', 'Ваша заява вже в MUP. Напишіть туди: чия це заява, спитайте, чи треба ще якісь документи і коли буде готово.', 'Dobar dan! Ja sam Daša Koval. Moj zahtjev je u MUP-u. Je li sve u redu? Kada će biti gotovo? Hvala!', 'A0', 'PUBLISHED', '{"situation_ua": "Ваша заява вже в MUP. Напишіть туди: чия це заява, спитайте, чи треба ще якісь документи і коли буде готово.", "points": [{"ua": "чия це заява", "keys": [["zahtjev"]]}, {"ua": "чи треба ще документи", "keys": [["još"], ["nedostaj"], ["u redu"]]}, {"ua": "коли буде готово", "keys": [["kada"]]}], "hints": ["moj zahtjev", "što još trebam", "je li sve u redu", "kada će biti gotovo"], "models": ["Dobar dan! Ja sam Daša Koval. Moj zahtjev je u MUP-u. Je li sve u redu? Kada će biti gotovo? Hvala!", "Dobar dan! Pišem o svom zahtjevu. Što još trebam? Kada mogu doći po iskaznicu? Oleh Melnyk"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', 'df61a4eb-a583-5923-a7a5-40209a17d802', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, 'df3f23b5-87a8-51ed-8ddf-43c46c6735fa', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'У заяві бракує біометричного фото. Принеси його до п’ятниці, 14 травня, у віконце 3.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Мені прийшло це повідомлення. Щось не так із моєю заявою? Що робити?", "direction": "hr_ua", "points": [{"ua": "бракує фотографії", "keys": [["фот"]]}, {"ua": "до п’ятниці, 14 травня", "keys": [["п’ятниц"], ["14", "трав"]]}, {"ua": "віконце 3", "keys": [["віконц"], ["вікн"]]}], "hints": [], "models": ["У заяві бракує біометричного фото. Принеси його до п’ятниці, 14 травня, у віконце 3."], "source_hr": "Poštovani,\nu vašem zahtjevu nedostaje biometrijska fotografija.\nDonesite je do petka, 14. svibnja, na šalter 3.\nMUP"}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', 'df3f23b5-87a8-51ed-8ddf-43c46c6735fa', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('0f576541-48bd-507c-bf49-a7e66924e1d1', v_lesson, 'Бракує одного документа', 'Nedostaje jedan dokument', 4051, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('87865873-614e-5b71-a714-d392d8300e5c', '0f576541-48bd-507c-bf49-a7e66924e1d1', 'Daša', 'Dobar dan! Želim predati zahtjev.', 'Добрий день! Я хочу подати заяву.', 1);
  perform pg_temp.turn('46593c3a-f5d5-5780-8f62-928e4e9382db', '0f576541-48bd-507c-bf49-a7e66924e1d1', 'Službenik', 'Dobar dan! Samo trenutak. Nedostaje jedan dokument.', 'Добрий день! Хвилинку. Бракує одного документа.', 2);
  perform pg_temp.turn('e3d2a5d0-7e3c-52f2-be88-5f9961faaa2a', '0f576541-48bd-507c-bf49-a7e66924e1d1', 'Daša', 'Što još trebam?', 'Що ще мені потрібно?', 3);
  perform pg_temp.turn('79a24aa3-ec2a-56fc-b544-f8cdd67cb4eb', '0f576541-48bd-507c-bf49-a7e66924e1d1', 'Službenik', 'Trebate ugovor o najmu. Donesite original i kopiju.', 'Потрібен договір оренди. Принесіть оригінал і копію.', 4);
  perform pg_temp.turn('5eb8c243-02d5-54e4-be79-6675ebf7061b', '0f576541-48bd-507c-bf49-a7e66924e1d1', 'Daša', 'Ugovor je kod mene. Gdje ga mogu kopirati?', 'Договір при мені. Де його можна скопіювати?', 5);
  perform pg_temp.turn('4104e78a-942a-512b-abee-d0c1f7fee5d3', '0f576541-48bd-507c-bf49-a7e66924e1d1', 'Službenik', 'Fotokopirnica je u prizemlju.', 'Копіцентр — на нижньому поверсі.', 6);
  perform pg_temp.turn('bf4847c7-d024-5116-9d12-ae3de22c1cde', '0f576541-48bd-507c-bf49-a7e66924e1d1', 'Daša', 'Hvala! Mogu li doći danas?', 'Дякую! Можна прийти сьогодні?', 7);
  perform pg_temp.turn('57e05539-97b6-59b5-abef-39c4d62f78f2', '0f576541-48bd-507c-bf49-a7e66924e1d1', 'Službenik', 'Naravno, radimo do tri.', 'Звичайно, ми працюємо до третьої.', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('5187c5a2-f380-5cc1-b031-8a64101b2a82', v_lesson, 'Картка готова', 'Iskaznica je gotova', 4052, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('4f321383-5374-5e23-b892-46e6ebda57f1', '5187c5a2-f380-5cc1-b031-8a64101b2a82', 'Službenica', 'Dobar dan, ovdje MUP. Je li to Daša Koval?', 'Добрий день, це MUP. Це Даша Коваль?', 1);
  perform pg_temp.turn('a0807ba4-6f9b-572c-8496-d59906a18450', '5187c5a2-f380-5cc1-b031-8a64101b2a82', 'Daša', 'Da, to sam ja.', 'Так, це я.', 2);
  perform pg_temp.turn('0f71ede7-be16-58f2-82ff-5eb6e95d7619', '5187c5a2-f380-5cc1-b031-8a64101b2a82', 'Službenica', 'Vaša iskaznica je gotova.', 'Ваша картка готова.', 3);
  perform pg_temp.turn('9212cec7-d063-56a9-ae20-77894acc38ba', '5187c5a2-f380-5cc1-b031-8a64101b2a82', 'Daša', 'Super! Kada mogu doći po iskaznicu?', 'Супер! Коли можна прийти по картку?', 4);
  perform pg_temp.turn('cff3e6ee-1724-5b5d-b461-86ef3ccc3b00', '5187c5a2-f380-5cc1-b031-8a64101b2a82', 'Službenica', 'Sutra, od osam do dvanaest.', 'Завтра, з восьмої до дванадцятої.', 5);
  perform pg_temp.turn('5246de82-7904-598a-8e56-006444fb01fa', '5187c5a2-f380-5cc1-b031-8a64101b2a82', 'Daša', 'U redu. Gdje se plaća pristojba?', 'Гаразд. Де заплатити збір?', 6);
  perform pg_temp.turn('751fff47-4e31-5f3b-a121-3837b853f0cb', '5187c5a2-f380-5cc1-b031-8a64101b2a82', 'Službenica', 'Na šalteru dva. Možete platiti karticom.', 'У віконці два. Можна заплатити карткою.', 7);
  perform pg_temp.turn('33acddf2-cffb-5d06-b574-caabadfe9b58', '5187c5a2-f380-5cc1-b031-8a64101b2a82', 'Daša', 'Odlično, hvala! Vidimo se sutra!', 'Чудово, дякую! Побачимося завтра!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Документи 6: Страхування і лікар — 22 слів
do $$
declare
  v_lesson constant uuid := '9361e53e-c36b-5d6d-94e2-2cd7d325080a';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Дієслово «imati» (мати)' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Дієслово «imati» (мати)»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '5489bae9-16d5-5c01-b19c-2016baa6f5a1', 'A0', 'Документи 6: Страхування і лікар', 'Dokumenti 6: HZZO i moj liječnik', '["Сказати, чи маєте страхування", "Записатися до сімейного лікаря", "Запитати, чи треба платити (точні умови — на сайті HZZO)"]'::jsonb, 15, 'PUBLISHED', 6);
  v_pos := pg_temp.word(v_lesson, 'imam osiguranje', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nemam osiguranje', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nemam liječnika', v_pos);
  v_pos := pg_temp.word(v_lesson, 'upisati se kod liječnika', v_pos);
  v_pos := pg_temp.word(v_lesson, 'promijeniti liječnika', v_pos);
  v_pos := pg_temp.word(v_lesson, 'primati nove pacijente', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pacijentica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zubarica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'broj iskaznice', v_pos);
  v_pos := pg_temp.word(v_lesson, 'platiti pregled', v_pos);
  v_pos := pg_temp.word(v_lesson, 'europska kartica zdravstvenog osiguranja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'HZZO', v_pos);
  v_pos := pg_temp.word(v_lesson, 'izabrani liječnik', v_pos);
  v_pos := pg_temp.word(v_lesson, 'liječnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pacijent', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pedijatar', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zubar', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dopunsko osiguranje', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ispostava', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zdravstveno osiguranje', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dom zdravlja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'uputnica', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e6edae7e-7342-5577-99a8-c34e011c7c8b', 'fill_in_the_blank', 'Mi ___ zdravstveno osiguranje.', 'imamo', '["imam", "imaju", "imamo", "imate"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3db20e22-f06f-5262-90f4-546f6be3c589', 'multiple_choice', 'Що означає «broj iskaznice»?', 'номер картки', '["Хорватський фонд медичного страхування", "номер картки", "пацієнтка", "направлення"]'::jsonb, 'A0', 2, 'PUBLISHED', 'broj iskaznice', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f47be0da-e83d-5d21-93d7-13f8d815a64d', 'multiple_choice', 'Що означає «izabrani liječnik»?', 'обраний (сімейний) лікар', '["заплатити за огляд", "педіатр", "обраний (сімейний) лікар", "поліклініка"]'::jsonb, 'A0', 3, 'PUBLISHED', 'izabrani liječnik', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'dc88be20-2235-5a95-a12c-916fbce00a88', 'multiple_choice', 'Що означає «zdravstveno osiguranje»?', 'медичне страхування', '["у мене немає лікаря", "стоматологиня", "пацієнтка", "медичне страхування"]'::jsonb, 'A0', 4, 'PUBLISHED', 'zdravstveno osiguranje', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '13077e41-736d-52db-a8cc-6b1619954f27', 'multiple_choice', 'Як хорватською «приймати нових пацієнтів»?', 'primati nove pacijente', '["upisati se kod liječnika", "primati nove pacijente", "pedijatar", "liječnica"]'::jsonb, 'A0', 5, 'PUBLISHED', 'primati nove pacijente', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e233190a-ad4e-599b-b3e3-b82a602f92a3', 'multiple_choice', 'Як хорватською «стоматологиня»?', 'zubarica', '["nemam osiguranje", "uputnica", "zubarica", "broj iskaznice"]'::jsonb, 'A0', 6, 'PUBLISHED', 'zubarica', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '2ad48234-3c9b-54d5-8cda-402901d79682', 'type_answer', 'Напишіть хорватською: «педіатр»', 'pedijatar', null, 'A0', 7, 'PUBLISHED', 'pedijatar', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '6fb39a00-f246-555a-bf92-7773787367ae', 'type_answer', 'Напишіть хорватською: «пацієнтка»', 'pacijentica', null, 'A0', 8, 'PUBLISHED', 'pacijentica', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd667be6a-c977-5940-bca8-afaa3841ed7b', 'type_answer', 'Напишіть хорватською: «поліклініка»', 'dom zdravlja', null, 'A0', 9, 'PUBLISHED', 'dom zdravlja', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '4c4c528f-27c6-52e3-9ccf-fbbe8a2d61b3', 'sentence_builder', 'У мене немає сімейного лікаря.', 'Nemam izabranog liječnika.', '["liječnika.", "Nemam", "izabranog"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '0e4db541-6f69-56bb-a74c-3d5b5f379093', 'sentence_builder', 'Чи треба платити за огляд?', 'Moram li platiti pregled?', '["li", "platiti", "pregled?", "Moram"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '180588bf-3dbe-5422-916d-ced3f68810cc', 'listening', 'Прослухайте і складіть фразу', 'Imate li zdravstveno osiguranje?', '["osiguranje?", "li", "zdravstveno", "Imate"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f3f35a73-f87a-58da-9a19-2eb5a9dbcd13', 'listening', 'Прослухайте і складіть фразу', 'Primate li nove pacijente?', '["pacijente?", "Primate", "nove", "li"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '0c179968-2929-59d6-9b1b-c65682576bd5', 'speaking', 'У мене є медичне страхування.', 'Imam zdravstveno osiguranje.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '7f5a381c-cee7-5b22-9f05-470c7cc67b09', 'speaking', 'Я хочу змінити лікаря.', 'Želim promijeniti liječnika.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, 'e2aa5545-99f4-5392-8bd4-e3d91bd9723f', 'write_message', 'Ви шукаєте сімейного лікаря. Напишіть в амбулаторію: хто ви, чи маєте страхування; спитайте, чи приймають нових пацієнтів.', 'Dobar dan! Zovem se Daša Koval. Imam zdravstveno osiguranje, ali nemam liječnika. Primate li nove pacijente?', 'A0', 'PUBLISHED', '{"situation_ua": "Ви шукаєте сімейного лікаря. Напишіть в амбулаторію: хто ви, чи маєте страхування; спитайте, чи приймають нових пацієнтів.", "points": [{"ua": "хто ви", "keys": [["zovem"], ["ja sam"], ["moje ime"]]}, {"ua": "страхування", "keys": [["osiguranj"], ["iskaznic"]]}, {"ua": "чи приймають нових пацієнтів", "keys": [["pacijent"], ["primate"], ["upisati"]]}], "hints": ["zovem se", "imam osiguranje", "nemam liječnika", "primate li nove pacijente"], "models": ["Dobar dan! Zovem se Daša Koval. Imam zdravstveno osiguranje, ali nemam liječnika. Primate li nove pacijente?", "Dobar dan! Ja sam Oleh. Imam zdravstvenu iskaznicu. Mogu li se upisati kod liječnika u vašoj ambulanti?"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', 'e2aa5545-99f4-5392-8bd4-e3d91bd9723f', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '7db4eb90-4333-5e9b-afd6-3378d2430695', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Так, лікарка Ана Хорват приймає нових пацієнтів. Записатися можна у вівторок і четвер, з 8 до 12. Візьми картку медичного страхування.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Я шукаю лікаря. Тут можна записатися? Коли прийти і що взяти?", "direction": "hr_ua", "points": [{"ua": "лікарка приймає нових пацієнтів", "keys": [["нов", "пацієнт"], ["можна", "запис"]]}, {"ua": "вівторок і четвер", "keys": [["вівтор", "четвер"]]}, {"ua": "картка медичного страхування", "keys": [["картк"]]}], "hints": [], "models": ["Так, лікарка Ана Хорват приймає нових пацієнтів. Записатися можна у вівторок і четвер, з 8 до 12. Візьми картку медичного страхування."], "source_hr": "DOM ZDRAVLJA\nLiječnica Ana Horvat prima nove pacijente.\nUpis: utorak i četvrtak, 8 – 12 sati\nTrebate zdravstvenu iskaznicu."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '7db4eb90-4333-5e9b-afd6-3378d2430695', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('272dbb09-d9ba-5efc-a836-5e11c4ce665e', v_lesson, 'У відділенні HZZO', 'U HZZO-u', 4061, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('45127f4c-a997-54c3-bc45-0c72fa3feaa1', '272dbb09-d9ba-5efc-a836-5e11c4ce665e', 'Službenica', 'Dobar dan, izvolite!', 'Добрий день, слухаю вас!', 1);
  perform pg_temp.turn('9ef62ca8-741d-5393-8c35-44f92c015eb3', '272dbb09-d9ba-5efc-a836-5e11c4ce665e', 'Daša', 'Dobar dan! Živim u Zagrebu, ali nemam liječnika.', 'Добрий день! Я живу в Загребі, але в мене немає лікаря.', 2);
  perform pg_temp.turn('002723b8-3c72-5b63-92f5-451fac41732c', '272dbb09-d9ba-5efc-a836-5e11c4ce665e', 'Službenica', 'Imate li zdravstveno osiguranje?', 'У вас є медичне страхування?', 3);
  perform pg_temp.turn('8e09bbee-2999-53ac-a25e-a68b12ddd406', '272dbb09-d9ba-5efc-a836-5e11c4ce665e', 'Daša', 'Da, imam osiguranje. Ovo je moja iskaznica.', 'Так, страхування є. Ось моя картка.', 4);
  perform pg_temp.turn('aae8835b-46c7-5daf-a858-69d1fb1652d8', '272dbb09-d9ba-5efc-a836-5e11c4ce665e', 'Službenica', 'Hvala. Možete se upisati kod liječnika u domu zdravlja.', 'Дякую. Ви можете записатися до лікаря в поліклініці.', 5);
  perform pg_temp.turn('0794e6dd-94d5-5d14-850a-f2ff3728a370', '272dbb09-d9ba-5efc-a836-5e11c4ce665e', 'Daša', 'Mogu li kasnije promijeniti liječnika?', 'А можна потім змінити лікаря?', 6);
  perform pg_temp.turn('acb424d5-bf92-5f2c-8a4c-d08259f17154', '272dbb09-d9ba-5efc-a836-5e11c4ce665e', 'Službenica', 'Naravno, možete.', 'Звичайно, можна.', 7);
  perform pg_temp.turn('d81c584f-8437-548b-baec-89753a9c2d8b', '272dbb09-d9ba-5efc-a836-5e11c4ce665e', 'Daša', 'Odlično, hvala na pomoći!', 'Чудово, дякую за допомогу!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('3d3fe219-f9a1-5b34-8197-3ffe3c46071e', v_lesson, 'Телефоную в амбулаторію', 'Primate li nove pacijente?', 4062, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('3add3d06-ae3a-5774-b33b-5882d95ae7fc', '3d3fe219-f9a1-5b34-8197-3ffe3c46071e', 'Sestra', 'Ambulanta, dobar dan!', 'Амбулаторія, добрий день!', 1);
  perform pg_temp.turn('c16c9d2e-757b-537f-86b5-4f85b83d2a42', '3d3fe219-f9a1-5b34-8197-3ffe3c46071e', 'Daša', 'Dobar dan! Primate li nove pacijente?', 'Добрий день! Ви приймаєте нових пацієнтів?', 2);
  perform pg_temp.turn('e51064a8-81d9-5572-a4b5-a5067443428a', '3d3fe219-f9a1-5b34-8197-3ffe3c46071e', 'Sestra', 'Da, primamo. Imate li iskaznicu?', 'Так, приймаємо. Картка у вас є?', 3);
  perform pg_temp.turn('391c4c06-9b7c-5501-878d-941629917582', '3d3fe219-f9a1-5b34-8197-3ffe3c46071e', 'Daša', 'Imam. Moram li platiti pregled?', 'Є. Чи треба платити за огляд?', 4);
  perform pg_temp.turn('b476ec6d-5235-52f1-bde0-cd0d393c74f7', '3d3fe219-f9a1-5b34-8197-3ffe3c46071e', 'Sestra', 'Možda malo. Imate li dopunsko osiguranje?', 'Можливо, трохи. У вас є додаткове страхування?', 5);
  perform pg_temp.turn('55a47e3d-da3f-5310-8ffb-72318dc7108a', '3d3fe219-f9a1-5b34-8197-3ffe3c46071e', 'Daša', 'Nemam. Kada mogu doći?', 'Немає. Коли можна прийти?', 6);
  perform pg_temp.turn('4c798d0c-7de6-5f9e-b267-3b0834623e51', '3d3fe219-f9a1-5b34-8197-3ffe3c46071e', 'Sestra', 'Sutra u osam. Liječnica radi ujutro.', 'Завтра о восьмій. Лікарка працює зранку.', 7);
  perform pg_temp.turn('03bbdc44-2df1-5971-a72c-f81c35cc8d7b', '3d3fe219-f9a1-5b34-8197-3ffe3c46071e', 'Daša', 'Hvala lijepa! Vidimo se sutra!', 'Щиро дякую! Побачимося завтра!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Документи 7: Червоний Хрест і допомога біженцям — 22 слів
do $$
declare
  v_lesson constant uuid := 'a6f6685d-3bf1-5ed2-a990-2d9471a595d1';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Питальні слова' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Питальні слова»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '5489bae9-16d5-5c01-b19c-2016baa6f5a1', 'A0', 'Документи 7: Червоний Хрест і допомога біженцям', 'Dokumenti 7: Crveni križ i pomoć', '["Попросити про речі чи житло", "Запитати, де й коли видають допомогу", "Сказати, на скільки людей потрібна допомога (хто має право — на gov.hr)"]'::jsonb, 15, 'PUBLISHED', 7);
  v_pos := pg_temp.word(v_lesson, 'Crveni križ', v_pos);
  v_pos := pg_temp.word(v_lesson, 'izbjeglica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pomoć za izbjeglice', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prihvatni centar', v_pos);
  v_pos := pg_temp.word(v_lesson, 'paket hrane', v_pos);
  v_pos := pg_temp.word(v_lesson, 'topla odjeća', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dječja odjeća', v_pos);
  v_pos := pg_temp.word(v_lesson, 'trebam smještaj', v_pos);
  v_pos := pg_temp.word(v_lesson, 'socijalna pomoć', v_pos);
  v_pos := pg_temp.word(v_lesson, 'socijalna radnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'psihologinja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'mogu li dobiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'raseljena osoba', v_pos);
  v_pos := pg_temp.word(v_lesson, 'humanitarna pomoć', v_pos);
  v_pos := pg_temp.word(v_lesson, 'volonter', v_pos);
  v_pos := pg_temp.word(v_lesson, 'volonterka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'higijenske potrepštine', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pelena', v_pos);
  v_pos := pg_temp.word(v_lesson, 'udruga', v_pos);
  v_pos := pg_temp.word(v_lesson, 'besplatan', v_pos);
  v_pos := pg_temp.word(v_lesson, 'smještaj', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ručnik', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '87ef4dc9-c256-510f-adff-b613f75116af', 'fill_in_the_blank', '— ___ mogu dobiti paket hrane? — U Crvenom križu.', 'Gdje', '["Tko", "Kada", "Zašto", "Gdje"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '42639418-af7e-55a8-a8c7-3676db3c62e2', 'multiple_choice', 'Що означає «smještaj»?', 'житло / розміщення', '["соціальна працівниця", "центр прийому", "дитячий одяг", "житло / розміщення"]'::jsonb, 'A0', 2, 'PUBLISHED', 'smještaj', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '54bcf555-a22e-5e1b-a7a6-53d7095ee8f7', 'multiple_choice', 'Що означає «paket hrane»?', 'продуктовий набір', '["гуманітарна допомога", "продуктовий набір", "центр прийому", "соціальна працівниця"]'::jsonb, 'A0', 3, 'PUBLISHED', 'paket hrane', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c39054c5-cc0e-5dd3-9e83-8a581bafb655', 'multiple_choice', 'Що означає «mogu li dobiti»?', 'чи можу я отримати', '["громадська організація; асоціація, спілка", "волонтер", "чи можу я отримати", "мені потрібне житло"]'::jsonb, 'A0', 4, 'PUBLISHED', 'mogu li dobiti', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '93e158ee-9d9e-5b1e-9c9b-b126dcdf3e3c', 'multiple_choice', 'Як хорватською «волонтер»?', 'volonter', '["dječja odjeća", "volonter", "socijalna pomoć", "psihologinja"]'::jsonb, 'A0', 5, 'PUBLISHED', 'volonter', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '57e8e215-c478-5d52-ba28-23f04ec8a394', 'multiple_choice', 'Як хорватською «волонтерка»?', 'volonterka', '["Crveni križ", "mogu li dobiti", "izbjeglica", "volonterka"]'::jsonb, 'A0', 6, 'PUBLISHED', 'volonterka', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b161cf18-7c6a-5241-b308-7f6c5e37d910', 'type_answer', 'Напишіть хорватською: «рушник»', 'ručnik', null, 'A0', 7, 'PUBLISHED', 'ručnik', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e2a61875-4b63-5802-a5cc-3ad6accc8735', 'type_answer', 'Напишіть хорватською: «підгузок»', 'pelena', null, 'A0', 8, 'PUBLISHED', 'pelena', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '94fc5ab4-b0a4-53d0-80b7-633894fd33a5', 'type_answer', 'Напишіть хорватською: «біженець; біженка»', 'izbjeglica', null, 'A0', 9, 'PUBLISHED', 'izbjeglica', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b186cecc-ede9-5be8-a01c-0f4d0415e97a', 'sentence_builder', 'Чи можу я отримати продуктовий набір?', 'Mogu li dobiti paket hrane?', '["hrane?", "paket", "dobiti", "Mogu", "li"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ca37bf38-53a1-5599-a728-e49801408a06', 'sentence_builder', 'Житло безкоштовне.', 'Smještaj je besplatan.', '["je", "besplatan.", "Smještaj"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '35e48df9-6f2c-5246-a489-bd190419b62a', 'listening', 'Прослухайте і складіть фразу', 'Trebam toplu odjeću za dijete.', '["odjeću", "za", "dijete.", "Trebam", "toplu"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '43ecbbd7-e17d-5975-b5b0-c993ea4b405f', 'listening', 'Прослухайте і складіть фразу', 'Od kada trebate smještaj?', '["smještaj?", "Od", "trebate", "kada"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '98ed0ab4-dbb7-5e60-813f-425b7f456126', 'speaking', 'Де Червоний Хрест?', 'Gdje je Crveni križ?', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'bf7b727a-9630-58d2-beea-76a20ac61b28', 'speaking', 'Мені потрібне житло на три особи.', 'Trebam smještaj za tri osobe.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '6382a87d-d5ab-52dd-a195-3e919cd500fe', 'write_message', 'Напишіть у Червоний Хрест: що вам потрібно, для кого, і спитайте, коли можна прийти.', 'Dobar dan! Trebam toplu odjeću za dijete. Moj sin ima dvije godine. Kada mogu doći?', 'A0', 'PUBLISHED', '{"situation_ua": "Напишіть у Червоний Хрест: що вам потрібно, для кого, і спитайте, коли можна прийти.", "points": [{"ua": "що потрібно", "keys": [["odjeć"], ["hran"], ["pelen"], ["smještaj"], ["ručnik"], ["potrepštin"]]}, {"ua": "для кого", "keys": [["dijete"], ["djec"], ["sin"], ["kći"], ["kćer"], ["mam"], ["obitelj"], ["osob"], ["za mene"]]}, {"ua": "коли прийти", "keys": [["kada"], ["mogu doći"], ["u koliko sati"]]}], "hints": ["topla odjeća", "za dijete", "mogu li dobiti", "kada mogu doći"], "models": ["Dobar dan! Trebam toplu odjeću za dijete. Moj sin ima dvije godine. Kada mogu doći?", "Dobar dan! Trebamo paket hrane i higijenske potrepštine za tri osobe. Kada možemo doći? Hvala!"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '6382a87d-d5ab-52dd-a195-3e919cd500fe', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '39c27bac-cbff-5c53-9d2c-2733ee44e24b', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Там допомагають біженцям: є психологиня, яка говорить українською. Розмова безкоштовна, у середу з 16 до 19.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Мені порадили цю організацію. Хто там допомагає, скільки це коштує і коли можна прийти?", "direction": "hr_ua", "points": [{"ua": "психологиня говорить українською", "keys": [["психолог", "україн"]]}, {"ua": "безкоштовно", "keys": [["безкоштовн"], ["безоплатн"]]}, {"ua": "середа, 16–19", "keys": [["серед", "16"], ["серед", "четверт"]]}], "hints": [], "models": ["Там допомагають біженцям: є психологиня, яка говорить українською. Розмова безкоштовна, у середу з 16 до 19."], "source_hr": "Udruga „Dobar dan“\nPomoć za izbjeglice\nPsihologinja govori ukrajinski.\nRazgovor je besplatan.\nSrijeda, 16 – 19 sati"}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '39c27bac-cbff-5c53-9d2c-2733ee44e24b', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('1736cf1c-4bb6-5c2c-8e39-8578268e430f', v_lesson, 'Одяг і речі для дитини', 'U Crvenom križu', 4071, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('031e8cb4-2ce4-52b6-9d5f-f59dbdb111ee', '1736cf1c-4bb6-5c2c-8e39-8578268e430f', 'Volonterka', 'Dobar dan! Izvolite, što trebate?', 'Добрий день! Прошу, що вам потрібно?', 1);
  perform pg_temp.turn('d00a9a8f-2c61-5b67-baa2-2659d500cf2c', '1736cf1c-4bb6-5c2c-8e39-8578268e430f', 'Daša', 'Dobar dan! Trebam toplu odjeću za dijete.', 'Добрий день! Мені потрібен теплий одяг для дитини.', 2);
  perform pg_temp.turn('75f56cb2-6d3d-5846-85fa-83e623b55d93', '1736cf1c-4bb6-5c2c-8e39-8578268e430f', 'Volonterka', 'Koliko godina ima dijete?', 'Скільки років дитині?', 3);
  perform pg_temp.turn('cd68909f-e3f9-5f59-b5a9-0c582aee7c90', '1736cf1c-4bb6-5c2c-8e39-8578268e430f', 'Daša', 'Dvije godine. Mogu li dobiti i pelene?', 'Два роки. А підгузки можна отримати?', 4);
  perform pg_temp.turn('a2b34678-7664-5dc4-bf1b-ac810c96a511', '1736cf1c-4bb6-5c2c-8e39-8578268e430f', 'Volonterka', 'Naravno, izvolite. Sve je besplatno.', 'Звичайно, прошу. Усе безкоштовно.', 5);
  perform pg_temp.turn('ad91cda3-18ad-506c-9a9a-487170286075', '1736cf1c-4bb6-5c2c-8e39-8578268e430f', 'Daša', 'Hvala! A kada mogu dobiti paket hrane?', 'Дякую! А коли можна отримати продуктовий набір?', 6);
  perform pg_temp.turn('3e7d5f9a-98ff-5621-8871-f007288a0763', '1736cf1c-4bb6-5c2c-8e39-8578268e430f', 'Volonterka', 'U petak, od devet do dvanaest.', 'У п’ятницю, з дев’ятої до дванадцятої.', 7);
  perform pg_temp.turn('71c2a631-e7fb-5edf-8c25-023b68b59dea', '1736cf1c-4bb6-5c2c-8e39-8578268e430f', 'Daša', 'Puno hvala! Vidimo se u petak!', 'Дуже дякую! Побачимося в п’ятницю!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('32cdb642-8317-5337-b599-6181d2c514c3', v_lesson, 'Потрібне житло', 'Trebam smještaj', 4072, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('fd8db79b-b9af-5005-870f-e143b454dfa0', '32cdb642-8317-5337-b599-6181d2c514c3', 'Marija', 'Dobar dan! Ja sam Marija, socijalna radnica.', 'Добрий день! Я Марія, соціальна працівниця.', 1);
  perform pg_temp.turn('a4f9f0af-938d-57c4-9056-d6eb8628d8b0', '32cdb642-8317-5337-b599-6181d2c514c3', 'Daša', 'Drago mi je. Ja sam Daša. Trebam smještaj.', 'Дуже приємно. Я Даша. Мені потрібне житло.', 2);
  perform pg_temp.turn('88a06fdd-1439-579f-8a8a-9bff8282ca08', '32cdb642-8317-5337-b599-6181d2c514c3', 'Marija', 'Koliko vas je?', 'Скільки вас?', 3);
  perform pg_temp.turn('4147e9ee-edf1-5038-980f-01b2737b756f', '32cdb642-8317-5337-b599-6181d2c514c3', 'Daša', 'Tri osobe: ja, mama i sin.', 'Троє: я, мама й син.', 4);
  perform pg_temp.turn('a54343a4-71ba-51ca-9902-36b913c2e16e', '32cdb642-8317-5337-b599-6181d2c514c3', 'Marija', 'Od kada trebate smještaj?', 'З якого дня вам потрібне житло?', 5);
  perform pg_temp.turn('01654530-ceca-5017-bafb-052aaaaad403', '32cdb642-8317-5337-b599-6181d2c514c3', 'Daša', 'Od ponedjeljka. Je li smještaj besplatan?', 'З понеділка. Житло безкоштовне?', 6);
  perform pg_temp.turn('fac5030b-1d3d-528c-98aa-71e6e8af48e5', '32cdb642-8317-5337-b599-6181d2c514c3', 'Marija', 'Da, prihvatni centar je besplatan.', 'Так, центр прийому безкоштовний.', 7);
  perform pg_temp.turn('c4dbc684-dfb2-58cd-8aaf-9a2b13d33355', '32cdb642-8317-5337-b599-6181d2c514c3', 'Daša', 'Odlično! Hvala na pomoći, Marija!', 'Чудово! Дякую за допомогу, Маріє!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Документи 8: Лист із суду — 22 слів
do $$
declare
  v_lesson constant uuid := 'f5044e25-d6b2-5666-b2bc-8ebeeff9d08c';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Час: дні, години, місяці' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Час: дні, години, місяці»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '5489bae9-16d5-5c01-b19c-2016baa6f5a1', 'A0', 'Документи 8: Лист із суду', 'Dokumenti 8: Pismo sa suda', '["Зрозуміти, що лист — із суду", "Дізнатися день засідання і залу", "Попросити адвоката й перекладача (це мовний урок, а не юридична порада)"]'::jsonb, 15, 'PUBLISHED', 8);
  v_pos := pg_temp.word(v_lesson, 'sutkinja', v_pos);
  v_pos := pg_temp.word(v_lesson, 'odvjetnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'općinski sud', v_pos);
  v_pos := pg_temp.word(v_lesson, 'poziv na sud', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ročište', v_pos);
  v_pos := pg_temp.word(v_lesson, 'sudnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'besplatna pravna pomoć', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pravni savjet', v_pos);
  v_pos := pg_temp.word(v_lesson, 'trebam odvjetnika', v_pos);
  v_pos := pg_temp.word(v_lesson, 'trebam tumača', v_pos);
  v_pos := pg_temp.word(v_lesson, 'imam pravo na tumača', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ne razumijem pismo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'sud', v_pos);
  v_pos := pg_temp.word(v_lesson, 'sudac', v_pos);
  v_pos := pg_temp.word(v_lesson, 'odvjetnik', v_pos);
  v_pos := pg_temp.word(v_lesson, 'presuda', v_pos);
  v_pos := pg_temp.word(v_lesson, 'žalba', v_pos);
  v_pos := pg_temp.word(v_lesson, 'odluka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'službeno pismo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'preporučeno pismo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'svjedok', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zapisnik', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '514fcdaa-123f-5f0d-b2c6-87864b32fd98', 'fill_in_the_blank', 'Ročište je u ___ u devet sati.', 'srijedu', '["srijedom", "srijede", "srijeda", "srijedu"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd37f1b06-4629-5a9f-89af-675892e9ba4f', 'multiple_choice', 'Що означає «poziv na sud»?', 'повістка до суду', '["адвокат", "повістка до суду", "юридична консультація", "офіційний лист"]'::jsonb, 'A0', 2, 'PUBLISHED', 'poziv na sud', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '702d5409-7858-59e7-b418-8750ca9d5b27', 'multiple_choice', 'Що означає «odvjetnik»?', 'адвокат', '["адвокат", "протокол", "свідок", "офіційний лист"]'::jsonb, 'A0', 3, 'PUBLISHED', 'odvjetnik', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '27f59703-396a-5971-a69f-f140978bf120', 'multiple_choice', 'Що означає «svjedok»?', 'свідок', '["офіційний лист", "свідок", "мені потрібен адвокат", "судове засідання"]'::jsonb, 'A0', 4, 'PUBLISHED', 'svjedok', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a5084236-b15a-5558-aa2b-8b76baf2dd82', 'multiple_choice', 'Як хорватською «адвокатка»?', 'odvjetnica', '["službeno pismo", "odvjetnica", "općinski sud", "pravni savjet"]'::jsonb, 'A0', 5, 'PUBLISHED', 'odvjetnica', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3c2e2b32-5563-5328-9122-5d9595ddf1ce', 'multiple_choice', 'Як хорватською «я маю право на перекладача»?', 'imam pravo na tumača', '["imam pravo na tumača", "sudnica", "pravni savjet", "sutkinja"]'::jsonb, 'A0', 6, 'PUBLISHED', 'imam pravo na tumača', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '10f39b7a-1768-5aa7-87ac-1f1000db8444', 'type_answer', 'Напишіть хорватською: «судове засідання»', 'ročište', null, 'A0', 7, 'PUBLISHED', 'ročište', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ee55e560-ed77-519a-b18f-a4b18fe34835', 'type_answer', 'Напишіть хорватською: «юридична консультація»', 'pravni savjet', null, 'A0', 8, 'PUBLISHED', 'pravni savjet', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c7d93562-a8fe-5339-9031-0d1a7dd11897', 'type_answer', 'Напишіть хорватською: «протокол»', 'zapisnik', null, 'A0', 9, 'PUBLISHED', 'zapisnik', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'eda86d64-193f-5946-9df1-f58b2c20eb5f', 'sentence_builder', 'Мені потрібні адвокат і перекладач.', 'Trebam odvjetnika i tumača.', '["Trebam", "odvjetnika", "tumača.", "i"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3edcc9e7-1b8b-59e5-923a-f07450c7ca74', 'sentence_builder', 'Засідання — у вівторок.', 'Ročište je u utorak.', '["u", "je", "Ročište", "utorak."]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd9850ece-8b29-572d-9325-869a2465a074', 'listening', 'Прослухайте і складіть фразу', 'To je poziv na sud.', '["na", "To", "sud.", "poziv", "je"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '984e937f-078d-5d0d-b6c6-1eaa01de73c4', 'listening', 'Прослухайте і складіть фразу', 'Trebam pravni savjet.', '["savjet.", "Trebam", "pravni"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f81d5bc9-b2a4-5a3e-aea3-885fa00a1524', 'speaking', 'Я не розумію листа.', 'Ne razumijem pismo.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b7a4dcaa-aad6-571b-a897-c78ba02f4938', 'speaking', 'Я маю право на перекладача.', 'Imam pravo na tumača.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '5a59be3c-0eb7-57e6-9a24-b1a96ab7d3fd', 'write_message', 'Ви отримали листа із суду. Напишіть у центр безоплатної правової допомоги: що ви отримали, коли засідання і хто вам потрібен.', 'Dobar dan! Imam pismo sa suda. Ročište je u utorak u deset sati. Trebam odvjetnika i tumača. Hvala!', 'A0', 'PUBLISHED', '{"situation_ua": "Ви отримали листа із суду. Напишіть у центр безоплатної правової допомоги: що ви отримали, коли засідання і хто вам потрібен.", "points": [{"ua": "що ви отримали", "keys": [["pismo"], ["poziv"]]}, {"ua": "коли засідання", "keys": [["ponedjelj"], ["utor"], ["srijed"], ["četvrt"], ["pet"], ["sutra"], ["siječ"], ["veljač"], ["ožuj"], ["trav"], ["svib"], ["lip"], ["srp"], ["kolovoz"], ["ruj"], ["listopad"], ["studen"], ["prosin"]]}, {"ua": "хто вам потрібен", "keys": [["odvjetni"], ["tumač"], ["savjet"]]}], "hints": ["pismo sa suda", "ročište je", "trebam odvjetnika", "trebam tumača"], "models": ["Dobar dan! Imam pismo sa suda. Ročište je u utorak u deset sati. Trebam odvjetnika i tumača. Hvala!", "Dobar dan! Ovo je poziv na sud. Ročište je 12. travnja. Ne razumijem pismo i trebam pravni savjet."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '5a59be3c-0eb7-57e6-9a24-b1a96ab7d3fd', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '9a0c8451-6469-5981-b21b-b4e0979b467e', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Це повістка на судове засідання: вівторок, 8 червня, о 9:30, зала 12. Візьми посвідчення особи.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Мені прийшов цей лист, і я нічого не розумію. Що це, коли і куди йти, що взяти?", "direction": "hr_ua", "points": [{"ua": "повістка на судове засідання", "keys": [["суд"]]}, {"ua": "вівторок, 8 червня, 9:30", "keys": [["8", "черв"], ["вівтор"]]}, {"ua": "зала 12", "keys": [["12"]]}, {"ua": "посвідчення особи", "keys": [["посвідчен"]]}], "hints": [], "models": ["Це повістка на судове засідання: вівторок, 8 червня, о 9:30, зала 12. Візьми посвідчення особи."], "source_hr": "OPĆINSKI SUD\nPoziv na ročište\nUtorak, 8. lipnja, 9.30 sati\nSudnica 12\nPonesite osobnu iskaznicu."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '9a0c8451-6469-5981-b21b-b4e0979b467e', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('f375486f-0af3-586f-871d-7f67bc5c17e8', v_lesson, 'На вході до суду', 'Na ulazu u sud', 4081, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('6d799c91-1b42-5de9-bbb8-96f5692e9669', 'f375486f-0af3-586f-871d-7f67bc5c17e8', 'Zaštitar', 'Dobar dan, izvolite!', 'Добрий день, слухаю вас!', 1);
  perform pg_temp.turn('61683965-bf7b-5120-afc7-b88e9d70eb0c', 'f375486f-0af3-586f-871d-7f67bc5c17e8', 'Daša', 'Dobar dan! Imam pismo sa suda, ali ga ne razumijem.', 'Добрий день! У мене лист із суду, але я його не розумію.', 2);
  perform pg_temp.turn('e868a52f-5769-5eb9-aac9-6b57c40153c4', 'f375486f-0af3-586f-871d-7f67bc5c17e8', 'Zaštitar', 'To je poziv na sud. Ročište je danas u deset.', 'Це повістка до суду. Засідання сьогодні о десятій.', 3);
  perform pg_temp.turn('86d77bee-6389-5aa9-ae6b-c0542fcd6a3a', 'f375486f-0af3-586f-871d-7f67bc5c17e8', 'Daša', 'A gdje je sudnica?', 'А де зала суду?', 4);
  perform pg_temp.turn('53b708db-35c4-5ec1-8d21-f408e8e67858', 'f375486f-0af3-586f-871d-7f67bc5c17e8', 'Zaštitar', 'Sudnica broj dva, lijevo od ulaza.', 'Зала номер два, ліворуч від входу.', 5);
  perform pg_temp.turn('f339b0a6-0444-5d1e-b810-5baf0cac45cf', 'f375486f-0af3-586f-871d-7f67bc5c17e8', 'Daša', 'Trebam li čekati?', 'Мені треба чекати?', 6);
  perform pg_temp.turn('07c84163-337d-50c2-8c6d-0b91ddb1a609', 'f375486f-0af3-586f-871d-7f67bc5c17e8', 'Zaštitar', 'Da, pričekajte ispred sudnice.', 'Так, почекайте перед залою.', 7);
  perform pg_temp.turn('3635ab68-741e-5fce-9629-7d2e77d595bd', 'f375486f-0af3-586f-871d-7f67bc5c17e8', 'Daša', 'U redu. Hvala na pomoći!', 'Гаразд. Дякую за допомогу!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('67e1aac0-ddde-5fbd-a43b-9d27e3f59672', v_lesson, 'Безоплатна правова допомога', 'Besplatna pravna pomoć', 4082, 'A0', 'administration', 'PUBLISHED', 'claude_curriculum_a0_documents');
  perform pg_temp.turn('dd03c04b-5c85-5692-847f-a9c5ad0d0d9f', '67e1aac0-ddde-5fbd-a43b-9d27e3f59672', 'Odvjetnica', 'Dobar dan! Ja sam odvjetnica Ivana Babić.', 'Добрий день! Я адвокатка Івана Бабич.', 1);
  perform pg_temp.turn('c97bff9f-f8f8-5a5a-903b-2db078796af6', '67e1aac0-ddde-5fbd-a43b-9d27e3f59672', 'Daša', 'Dobar dan! Trebam pravni savjet.', 'Добрий день! Мені потрібна юридична консультація.', 2);
  perform pg_temp.turn('67eec5f4-5eb3-5013-b55a-ddc9a68e7fa4', '67e1aac0-ddde-5fbd-a43b-9d27e3f59672', 'Odvjetnica', 'Naravno. Kada je ročište?', 'Звичайно. Коли засідання?', 3);
  perform pg_temp.turn('bb6fb9ea-c70e-5cfe-89b1-c3cf9dfa2130', '67e1aac0-ddde-5fbd-a43b-9d27e3f59672', 'Daša', 'U utorak u devet sati. Ovo je pismo sa suda.', 'У вівторок о дев’ятій. Ось лист із суду.', 4);
  perform pg_temp.turn('f6b5bab7-fadf-5ac4-873a-6c61bdfc047e', '67e1aac0-ddde-5fbd-a43b-9d27e3f59672', 'Odvjetnica', 'Hvala. Govorite li hrvatski?', 'Дякую. Ви говорите хорватською?', 5);
  perform pg_temp.turn('1e856ae9-7f32-5c6a-862b-f6a6a79c5e75', '67e1aac0-ddde-5fbd-a43b-9d27e3f59672', 'Daša', 'Malo. Trebam odvjetnika i tumača.', 'Трохи. Мені потрібні адвокат і перекладач.', 6);
  perform pg_temp.turn('602197ec-e6e4-5222-8f72-f1cce87e7588', '67e1aac0-ddde-5fbd-a43b-9d27e3f59672', 'Odvjetnica', 'Nema problema. Imate pravo na tumača.', 'Без проблем. Ви маєте право на перекладача.', 7);
  perform pg_temp.turn('d27f1f31-e287-58d4-8cc2-82b4d2cedd62', '67e1aac0-ddde-5fbd-a43b-9d27e3f59672', 'Daša', 'Odlično, hvala lijepa!', 'Чудово, щиро дякую!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- 4. Фрази для «Ситуацій» → «Документи» (18)
insert into public.phrases (id, text_hr, normalized, ukrainian_translation, cefr, situation, phrase_type, examples, status, source,
                            register, regionality, usage_tags, published_at)
select x.id, x.text_hr, x.normalized, x.ua, 'A0', 'administration', x.phrase_type, '[]'::jsonb, 'PUBLISHED', 'claude_curriculum_a0_documents', 'standard', 'general', '{}', now()
  from jsonb_to_recordset('[{"id": "f03203ab-4e26-5f9d-8494-be8353b870b4", "text_hr": "Imam privremenu zaštitu.", "normalized": "imam privremenu zastitu.", "ua": "У мене тимчасовий захист.", "phrase_type": "phrase"}, {"id": "c7989515-59a3-52e4-87d3-fac3aaafc232", "text_hr": "Ovo je moja putovnica.", "normalized": "ovo je moja putovnica.", "ua": "Це мій паспорт.", "phrase_type": "phrase"}, {"id": "da7cd92d-f5fb-5c88-b66f-479cd23313a9", "text_hr": "Nemam OIB. Gdje ga mogu dobiti?", "normalized": "nemam oib. gdje ga mogu dobiti?", "ua": "У мене немає OIB. Де я можу його отримати?", "phrase_type": "question"}, {"id": "73bfbf4b-54e9-5efe-a18b-0d5d762447f4", "text_hr": "Moje prezime se piše ovako.", "normalized": "moje prezime se pise ovako.", "ua": "Моє прізвище пишеться так.", "phrase_type": "phrase"}, {"id": "1387cca1-4e91-5173-b8fd-f30e1c5737f9", "text_hr": "Ovdje je pogreška.", "normalized": "ovdje je pogreska.", "ua": "Тут помилка.", "phrase_type": "phrase"}, {"id": "56891d12-1e2d-5393-85e6-c4f345ca1386", "text_hr": "Imam termin u devet.", "normalized": "imam termin u devet.", "ua": "У мене запис на дев’яту.", "phrase_type": "phrase"}, {"id": "492444a5-fd57-5c4d-8356-24298c48dcd6", "text_hr": "Gdje je odjel za strance?", "normalized": "gdje je odjel za strance?", "ua": "Де відділ у справах іноземців?", "phrase_type": "question"}, {"id": "39e65039-81f5-5c29-b1e1-220bac31613a", "text_hr": "Tko je zadnji u redu?", "normalized": "tko je zadnji u redu?", "ua": "Хто останній у черзі?", "phrase_type": "question"}, {"id": "925c118b-4191-5dab-a213-353d335a59ff", "text_hr": "Trebam prijevod na hrvatski.", "normalized": "trebam prijevod na hrvatski.", "ua": "Мені потрібен переклад хорватською.", "phrase_type": "phrase"}, {"id": "d6863857-7e1c-503d-9dde-d38dd9583267", "text_hr": "Što još trebam donijeti?", "normalized": "sto jos trebam donijeti?", "ua": "Що ще мені принести?", "phrase_type": "question"}, {"id": "58615cb1-e3a4-5572-8f4c-9a0e5ebda2cb", "text_hr": "Gdje mogu platiti?", "normalized": "gdje mogu platiti?", "ua": "Де я можу заплатити?", "phrase_type": "question"}, {"id": "77be2dc9-b272-565c-b1aa-95a1711d82bd", "text_hr": "Kada mogu doći po iskaznicu?", "normalized": "kada mogu doci po iskaznicu?", "ua": "Коли можна прийти по картку?", "phrase_type": "question"}, {"id": "e00cb23e-a4ba-5cf0-b189-324e8c8cb9fc", "text_hr": "Primate li nove pacijente?", "normalized": "primate li nove pacijente?", "ua": "Ви приймаєте нових пацієнтів?", "phrase_type": "question"}, {"id": "68571262-2c55-5b06-8c81-5630ca2c0ae2", "text_hr": "Moram li platiti pregled?", "normalized": "moram li platiti pregled?", "ua": "Чи треба платити за огляд?", "phrase_type": "question"}, {"id": "60112f3f-68a2-50b4-9a1b-5de437a55bdf", "text_hr": "Gdje je Crveni križ?", "normalized": "gdje je crveni kriz?", "ua": "Де Червоний Хрест?", "phrase_type": "question"}, {"id": "6a986030-3889-5ceb-99bc-045e5e3cc1d5", "text_hr": "Trebam smještaj za troje ljudi.", "normalized": "trebam smjestaj za troje ljudi.", "ua": "Мені потрібне житло на трьох.", "phrase_type": "phrase"}, {"id": "f7818d25-4000-5dd7-b251-28daef8bba38", "text_hr": "Ovo je pismo sa suda.", "normalized": "ovo je pismo sa suda.", "ua": "Це лист із суду.", "phrase_type": "phrase"}, {"id": "740c9113-7667-56f9-b27b-8c43c60c0824", "text_hr": "Trebam odvjetnika i tumača.", "normalized": "trebam odvjetnika i tumaca.", "ua": "Мені потрібні адвокат і перекладач.", "phrase_type": "phrase"}]'::jsonb) as x(id uuid, text_hr text, normalized text, ua text, phrase_type text)
on conflict do nothing;

-- 5. Тексти для читання (3)
insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)
values ('RD-A0-027', 'A0', 'sign', 'administration', 14, 'Табличка біля входу', 'Natpis na ulazu',
        'POLICIJSKA POSTAJA
Odjel za strance
Rad sa strankama:
ponedjeljak i srijeda, 8 – 13 sati
utorak i četvrtak, 13 – 18 sati
Broj u redu uzmite na automatu.
Imate termin? Ne trebate broj.',
        'ПОЛІЦЕЙСЬКИЙ ВІДДІЛОК
Відділ у справах іноземців
Прийом відвідувачів:
понеділок і середа, 8:00–13:00
вівторок і четвер, 13:00–18:00
Номерок у черзі візьміть в автоматі.
Маєте запис? Номерок не потрібен.',
        '[{"form": "policijska", "lemma": "policijska postaja", "ua": "поліцейський відділок", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «policijska postaja»"}, {"form": "postaja", "lemma": "policijska postaja", "ua": "поліцейський відділок", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «policijska postaja»"}, {"form": "odjel", "lemma": "odjel za strance", "ua": "відділ у справах іноземців", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «odjel za strance»"}, {"form": "za", "lemma": "odjel za strance", "ua": "відділ у справах іноземців", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «odjel za strance»"}, {"form": "strance", "lemma": "odjel za strance", "ua": "відділ у справах іноземців", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «odjel za strance»"}, {"form": "rad", "lemma": "rad sa strankama", "ua": "прийом відвідувачів", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «rad sa strankama»"}, {"form": "sa", "lemma": "rad sa strankama", "ua": "прийом відвідувачів", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «rad sa strankama»"}, {"form": "strankama", "lemma": "rad sa strankama", "ua": "прийом відвідувачів", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «rad sa strankama»"}, {"form": "ponedjeljak", "lemma": "ponedjeljak", "ua": "понеділок", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "i", "lemma": "i", "ua": "і; та", "lesson": false, "pos": "сполучник"}, {"form": "srijeda", "lemma": "srijeda", "ua": "середа", "lesson": true, "pos": "іменник, жіночий рід"}, {"form": "sati", "lemma": "sat", "ua": "година", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "родовий відмінок, множина (після числа)"}, {"form": "utorak", "lemma": "utorak", "ua": "вівторок", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "četvrtak", "lemma": "četvrtak", "ua": "четвер", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "broj", "lemma": "broj", "ua": "номер / число", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "«broj u redu» — номер у черзі"}, {"form": "u", "lemma": "u", "ua": "у; в", "lesson": false, "pos": "прийменник", "gram": "«u redu» — тут: у черзі"}, {"form": "redu", "lemma": "red", "ua": "черга; ряд", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "місцевий відмінок (де?), однина"}, {"form": "uzmite", "lemma": "uzeti", "ua": "взяти", "lesson": true, "pos": "дієслово, доконаний вид (що зробити?)", "gram": "наказовий спосіб: ви (візьміть!)"}, {"form": "na", "lemma": "na", "ua": "на; в", "lesson": false, "pos": "прийменник + місцевий відмінок — де?"}, {"form": "automatu", "lemma": "automat", "ua": "автомат", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "місцевий відмінок (де?), однина"}, {"form": "imate", "lemma": "imati", "ua": "мати", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: ви"}, {"form": "termin", "lemma": "termin", "ua": "запис на певний час", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "ne", "lemma": "ne", "ua": "не; ні", "lesson": true, "pos": "частка"}, {"form": "trebate", "lemma": "trebati", "ua": "потребувати; мати потребу", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: ви"}]'::jsonb,
        '[{"question_ua": "Коли приймають у вівторок?", "options": ["З 8 до 13", "З 13 до 18", "У вівторок не приймають"], "answer": "З 13 до 18"}, {"question_ua": "Де взяти номерок?", "options": ["У віконці", "На довідковій стійці", "В автоматі"], "answer": "В автоматі"}, {"question_ua": "Кому номерок не потрібен?", "options": ["Тим, хто має запис", "Тим, хто прийшов у середу", "Іноземцям"], "answer": "Тим, хто має запис"}]'::jsonb, 27, 1.000, 27, 'PUBLISHED', 'claude_curriculum_a0_documents')
on conflict (code) do nothing;
insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)
values ('RD-A0-028', 'A0', 'message', 'administration', 14, 'Повідомлення про запис', 'Poruka o terminu',
        'Poštovani,
imate termin u srijedu, 12. svibnja, u 9 sati.
Broj sobe: 4
Donesite putovnicu, biometrijsku fotografiju i ugovor o najmu.
Ne možete doći? Termin možete otkazati online.
MUP',
        'Шановні,
ваш запис — у середу, 12 травня, о 9:00.
Номер кабінету: 4
Принесіть паспорт, біометричне фото й договір оренди.
Не можете прийти? Запис можна скасувати онлайн.
MUP',
        '[{"form": "poštovani", "lemma": "poštovani", "ua": "шановний; шановні", "lesson": true, "pos": "звертання"}, {"form": "imate", "lemma": "imati", "ua": "мати", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: ви"}, {"form": "termin", "lemma": "termin", "ua": "запис на певний час", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "u", "lemma": "u", "ua": "у; в; о", "lesson": false, "pos": "прийменник", "gram": "«u srijedu» — коли?"}, {"form": "srijedu", "lemma": "srijeda", "ua": "середа", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), однина"}, {"form": "svibnja", "lemma": "svibanj", "ua": "травень", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "родовий відмінок (кого? чого?), однина"}, {"form": "sati", "lemma": "sat", "ua": "година", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "родовий відмінок, множина (після числа)"}, {"form": "broj", "lemma": "broj sobe", "ua": "номер кабінету", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «broj sobe»"}, {"form": "sobe", "lemma": "broj sobe", "ua": "номер кабінету", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «broj sobe»"}, {"form": "donesite", "lemma": "donesite", "ua": "принесіть", "lesson": true, "pos": "сталий вираз"}, {"form": "putovnicu", "lemma": "putovnica", "ua": "закордонний паспорт", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), однина"}, {"form": "biometrijsku", "lemma": "biometrijska fotografija", "ua": "біометричне фото", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «biometrijska fotografija»"}, {"form": "fotografiju", "lemma": "biometrijska fotografija", "ua": "біометричне фото", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «biometrijska fotografija»"}, {"form": "i", "lemma": "i", "ua": "і; та", "lesson": false, "pos": "сполучник"}, {"form": "ugovor", "lemma": "ugovor o najmu", "ua": "договір оренди", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «ugovor o najmu»"}, {"form": "o", "lemma": "ugovor o najmu", "ua": "договір оренди", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «ugovor o najmu»"}, {"form": "najmu", "lemma": "ugovor o najmu", "ua": "договір оренди", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «ugovor o najmu»"}, {"form": "ne", "lemma": "ne", "ua": "не; ні", "lesson": true, "pos": "частка"}, {"form": "možete", "lemma": "moći", "ua": "могти", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: ви"}, {"form": "doći", "lemma": "doći", "ua": "прийти", "lesson": true, "pos": "дієслово, доконаний вид (що зробити?)"}, {"form": "otkazati", "lemma": "otkazati", "ua": "скасувати", "lesson": true, "pos": "дієслово, доконаний вид (що зробити?)"}, {"form": "online", "lemma": "online", "ua": "онлайн", "lesson": true, "pos": "прислівник"}, {"form": "mup", "lemma": "MUP", "ua": "МВС / Міністерство внутрішніх справ", "lesson": true, "pos": "іменник, чоловічий рід; скорочення"}]'::jsonb,
        '[{"question_ua": "Коли запис?", "options": ["У понеділок о 9:00", "У середу о 9:00", "У середу о 12:00"], "answer": "У середу о 9:00"}, {"question_ua": "Що взяти, крім паспорта й фото?", "options": ["Договір оренди", "Свідоцтво про народження", "Водійське посвідчення"], "answer": "Договір оренди"}, {"question_ua": "Що робити, якщо не можете прийти?", "options": ["Прийти наступного дня", "Зателефонувати в кабінет 4", "Скасувати запис онлайн"], "answer": "Скасувати запис онлайн"}]'::jsonb, 26, 0.923, 28, 'PUBLISHED', 'claude_curriculum_a0_documents')
on conflict (code) do nothing;
insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)
values ('RD-A0-029', 'A0', 'notice', 'administration', 14, 'Оголошення Червоного Хреста', 'Obavijest Crvenog križa',
        'CRVENI KRIŽ
Pomoć za izbjeglice
Paket hrane: utorak, 9 – 12 sati
Topla i dječja odjeća: četvrtak, 14 – 17 sati
Higijenske potrepštine i pelene: svaki dan
Sve je besplatno. Donesite iskaznicu.
Naša volonterka govori ukrajinski.',
        'ЧЕРВОНИЙ ХРЕСТ
Допомога для біженців
Продуктовий набір: вівторок, 9:00–12:00
Теплий і дитячий одяг: четвер, 14:00–17:00
Засоби гігієни й підгузки: щодня
Усе безкоштовно. Принесіть посвідчення.
Наша волонтерка говорить українською.',
        '[{"form": "crveni", "lemma": "Crveni križ", "ua": "Червоний Хрест", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «Crveni križ»"}, {"form": "križ", "lemma": "Crveni križ", "ua": "Червоний Хрест", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «Crveni križ»"}, {"form": "pomoć", "lemma": "pomoć za izbjeglice", "ua": "допомога для біженців", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «pomoć za izbjeglice»"}, {"form": "za", "lemma": "pomoć za izbjeglice", "ua": "допомога для біженців", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «pomoć za izbjeglice»"}, {"form": "izbjeglice", "lemma": "pomoć za izbjeglice", "ua": "допомога для біженців", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «pomoć za izbjeglice»"}, {"form": "paket", "lemma": "paket hrane", "ua": "продуктовий набір", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «paket hrane»"}, {"form": "hrane", "lemma": "paket hrane", "ua": "продуктовий набір", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «paket hrane»"}, {"form": "utorak", "lemma": "utorak", "ua": "вівторок", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "sati", "lemma": "sat", "ua": "година", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "родовий відмінок, множина (після числа)"}, {"form": "topla", "lemma": "topla odjeća", "ua": "теплий одяг", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «topla odjeća»"}, {"form": "i", "lemma": "i", "ua": "і; та", "lesson": false, "pos": "сполучник"}, {"form": "dječja", "lemma": "dječja odjeća", "ua": "дитячий одяг", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «dječja odjeća»"}, {"form": "odjeća", "lemma": "odjeća", "ua": "одяг", "lesson": true, "pos": "іменник, жіночий рід"}, {"form": "četvrtak", "lemma": "četvrtak", "ua": "четвер", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "higijenske", "lemma": "higijenske potrepštine", "ua": "засоби гігієни", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «higijenske potrepštine»"}, {"form": "potrepštine", "lemma": "higijenske potrepštine", "ua": "засоби гігієни", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «higijenske potrepštine»"}, {"form": "pelene", "lemma": "pelena", "ua": "підгузок", "lesson": true, "pos": "іменник, жіночий рід", "gram": "називний відмінок, множина"}, {"form": "svaki", "lemma": "svaki dan", "ua": "щодня", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «svaki dan»"}, {"form": "dan", "lemma": "svaki dan", "ua": "щодня", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «svaki dan»"}, {"form": "sve", "lemma": "sve", "ua": "все; усе", "lesson": true, "pos": "займенник"}, {"form": "je", "lemma": "biti", "ua": "бути; є", "lesson": true, "pos": "дієслово", "gram": "теперішній час: він / вона / воно"}, {"form": "besplatno", "lemma": "besplatno", "ua": "безкоштовно", "lesson": true, "pos": "прислівник"}, {"form": "donesite", "lemma": "donesite", "ua": "принесіть", "lesson": true, "pos": "сталий вираз"}, {"form": "iskaznicu", "lemma": "iskaznica", "ua": "посвідчення; картка", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), однина"}, {"form": "naša", "lemma": "naš", "ua": "наш", "lesson": true, "pos": "займенник", "gram": "жіночий рід, однина"}, {"form": "volonterka", "lemma": "volonterka", "ua": "волонтерка", "lesson": true, "pos": "іменник, жіночий рід"}, {"form": "govori", "lemma": "govoriti", "ua": "говорити", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: він / вона / воно"}, {"form": "ukrajinski", "lemma": "ukrajinski", "ua": "українська (мова); український", "lesson": true, "pos": "прикметник", "gram": "«govoriti ukrajinski» — говорити українською"}]'::jsonb,
        '[{"question_ua": "Коли видають продуктові набори?", "options": ["У вівторок", "У четвер", "Щодня"], "answer": "У вівторок"}, {"question_ua": "Що можна взяти щодня?", "options": ["Теплий одяг", "Засоби гігієни й підгузки", "Продуктовий набір"], "answer": "Засоби гігієни й підгузки"}, {"question_ua": "Що треба принести?", "options": ["Гроші", "Договір оренди", "Посвідчення"], "answer": "Посвідчення"}]'::jsonb, 30, 1.000, 29, 'PUBLISHED', 'claude_curriculum_a0_documents')
on conflict (code) do nothing;

-- 6. Тексти про курси хорватської (4): ситуація «Навчання» (стара версія — у content_versions)
do $$
declare v public.reading_texts%rowtype;
begin
  for v in select * from public.reading_texts where code in ('RD-A1-038', 'RD-A1-039', 'RD-A2-016', 'RD-A2-023') and status = 'PUBLISHED'
            and situation is distinct from 'education' order by code loop
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('reading_text', v.id, coalesce((select max(version) from public.content_versions where entity_type = 'reading_text' and entity_id = v.id), 0) + 1,
            to_jsonb(v), 'a0_documents: ситуація тексту → education — стара версія');
    update public.reading_texts set situation = 'education', version = version + 1 where id = v.id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('reading_text', v.id, v.status, v.status, 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents: текст про курс хорватської — ситуація «Навчання» замість ' || coalesce(v.situation, 'порожньої'));
  end loop;
end $$;

-- Журнал перевірки фраз і текстів
insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
select t.kind, t.id, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.'
  from (select 'phrase' as kind, id from public.phrases where source = 'claude_curriculum_a0_documents'
        union all select 'reading_text', id from public.reading_texts where source = 'claude_curriculum_a0_documents') t
 where not exists (select 1 from public.content_reviews c where c.entity_id = t.id and c.notes = 'a0_documents 20261227: модуль A0.14 «Dokumenti: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');

-- Самоперевірка: якщо щось не так — усе відкочується
do $$
declare v_words int; v_new int; v_bad int;
begin
  select count(*) into v_new from public.lexemes where source = 'claude_curriculum_a0_documents' and status = 'PUBLISHED';
  select count(*) into v_words from public.lesson_items li join public.lessons l on l.id = li.lesson_id
   where l.unit_id = '5489bae9-16d5-5c01-b19c-2016baa6f5a1' and li.item_type = 'lexeme';
  if v_new <> 89 or v_words <> 175 then raise exception 'Слів: нових %, в уроках % (очікувалось 89 і 175)', v_new, v_words; end if;
  select count(*) into v_bad from public.lessons l where l.unit_id = '5489bae9-16d5-5c01-b19c-2016baa6f5a1'
     and ((select count(*) from public.conversations c where c.lesson_id = l.id and c.status = 'PUBLISHED') <> 2
          or (select count(*) from public.lesson_items li where li.lesson_id = l.id and li.item_type = 'exercise' and li.required) <> 15
          or (select count(*) from public.lesson_items li where li.lesson_id = l.id and li.item_type = 'exercise' and not li.required) <> 2);
  if v_bad > 0 or (select count(*) from public.lessons where unit_id = '5489bae9-16d5-5c01-b19c-2016baa6f5a1' and status = 'PUBLISHED') <> 8 then
    raise exception 'Уроки модуля A0.14: неправильний склад (%)', v_bad;
  end if;
  if (select track from public.modules where id = '3d6418e5-9b12-5a03-9e37-8dd91e0fba6e') <> 'extra' then raise exception 'Модуль A0.14 має бути поза рівнем'; end if;
  if (select count(*) from public.phrases where source = 'claude_curriculum_a0_documents') <> 18
     or (select count(*) from public.reading_texts where source = 'claude_curriculum_a0_documents') <> 3 then
    raise exception 'Фрази чи тексти: не та кількість (такі вже є з іншим кодом?)';
  end if;
  if (select count(*) from public.reading_texts where situation = 'education' and code in ('RD-A1-038', 'RD-A1-039', 'RD-A2-016', 'RD-A2-023')) <> 4 then
    raise exception 'Тексти про курси: ситуація «Навчання» не в усіх';
  end if;
  raise notice 'Готово: 20261227_a0_documents_module.sql — уроків 8, слів %, нових %, фраз 18, текстів 3', v_words, v_new;
end $$;

commit;

-- =====================================================================
-- Модуль A0.13 «Učenje: prvi koraci» (навчання: перші кроки) — поза рівнем (modules.track = 'extra')
-- Згенеровано: python3 -B scripts/gen_a0_study_module.py (не редагуйте вручну).
--   * 5 уроків «Навчання 1…5», 77 нових слів, 12 фраз, 2 тексти.
--   * Модулі рівня, їхні уроки й перевірки не змінюються; нічого не видаляється. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261225_a0_study_module.sql — …».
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

-- 1. Модуль A0.13 — поза рівнем
do $$
begin
  if exists (select 1 from public.modules where id = '6d51f419-b66b-5ee7-afd6-55d04a596f97') then return; end if;  -- уже створено
  insert into public.modules (id, level_code, title_ua, title_hr, description, order_index, status, track)
  values ('6d51f419-b66b-5ee7-afd6-55d04a596f97', 'A0', 'Модуль A0.13 — Učenje: prvi koraci (навчання: перші кроки)', 'Modul A0.13 — Učenje: prvi koraci', 'Люди й речі в класі, вказівки викладача, запис на курс, дитина в школі, запитання про слова.', 13, 'PUBLISHED', 'extra');
  insert into public.units (id, module_id, title_ua, title_hr, objectives, order_index, status)
  values ('9e901671-ff6b-5466-b890-e10caf4295cd', '6d51f419-b66b-5ee7-afd6-55d04a596f97', 'Навчання: перші кроки', 'Učenje: prvi koraci', '["Познайомитися в групі й розуміти викладача", "Записатися на курс", "Поговорити про школу дитини й запитати про слово"]'::jsonb, 1, 'PUBLISHED');
end $$;

-- 2. Нові слова (77)
insert into public.lexemes (lemma, normalized, language, part_of_speech, cefr, ukrainian_translation, vocabulary_type, forms, examples,
                            register, regionality, usage_tags, status, source)
select t.lemma, t.normalized, 'hr', t.part_of_speech, 'A0', t.ukrainian_translation, t.vocabulary_type, t.forms, t.examples,
       t.register, t.regionality, t.usage_tags, 'PUBLISHED', 'claude_curriculum_a0_study'
  from jsonb_to_recordset('[{"lemma": "studentica", "normalized": "studentica", "ukrainian_translation": "студентка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Moja susjeda je studentica."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nastavnica", "normalized": "nastavnica", "ukrainian_translation": "учителька; викладачка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Nastavnica govori polako i jasno."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "školska ploča", "normalized": "skolska ploca", "ukrainian_translation": "шкільна дошка", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Nova riječ je na školskoj ploči."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "projektor", "normalized": "projektor", "ukrainian_translation": "проєктор", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Projektor u učionici danas ne radi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "abeceda", "normalized": "abeceda", "ukrainian_translation": "абетка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Hrvatska abeceda ima trideset slova."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "španjolski", "normalized": "spanjolski", "ukrainian_translation": "іспанська (мова); іспанський", "part_of_speech": "adjective", "vocabulary_type": "core", "forms": {}, "examples": ["Moja kolegica dobro govori španjolski."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "francuski", "normalized": "francuski", "ukrainian_translation": "французька (мова); французький", "part_of_speech": "adjective", "vocabulary_type": "core", "forms": {}, "examples": ["Učim francuski u školi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "češki", "normalized": "ceski", "ukrainian_translation": "чеська (мова); чеський", "part_of_speech": "adjective", "vocabulary_type": "core", "forms": {}, "examples": ["Razumijem češki, ali ga ne govorim."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "učenje", "normalized": "ucenje", "ukrainian_translation": "навчання; вивчення", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "n"}, "examples": ["Učenje hrvatskog mi ide dobro."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "tečaj hrvatskog", "normalized": "tecaj hrvatskog", "ukrainian_translation": "курс хорватської", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Tečaj hrvatskog počinje u rujnu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "škola stranih jezika", "normalized": "skola stranih jezika", "ukrainian_translation": "школа іноземних мов", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Naša škola stranih jezika je u centru."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "idem na tečaj", "normalized": "idem na tecaj", "ukrainian_translation": "я ходжу на курси", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Radim do pet, a navečer idem na tečaj."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "govorim malo hrvatski", "normalized": "govorim malo hrvatski", "ukrainian_translation": "я трохи говорю хорватською", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Govorim malo hrvatski, ali puno razumijem."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "poslušajte", "normalized": "poslusajte", "ukrainian_translation": "послухайте", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Poslušajte i odgovorite na pitanja."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pročitajte", "normalized": "procitajte", "ukrainian_translation": "прочитайте", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Pročitajte prvu rečenicu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "napišite", "normalized": "napisite", "ukrainian_translation": "напишіть", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Napišite svoje ime i prezime."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "odgovorite", "normalized": "odgovorite", "ukrainian_translation": "дайте відповідь", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Odgovorite na treće pitanje."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ponovite za mnom", "normalized": "ponovite za mnom", "ukrainian_translation": "повторюйте за мною", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Ponovite za mnom ove riječi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "otvorite knjigu", "normalized": "otvorite knjigu", "ukrainian_translation": "розгорніть книжку", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Otvorite knjigu na stranici deset."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "sjednite", "normalized": "sjednite", "ukrainian_translation": "сідайте", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Sjednite kod prozora, tamo ima mjesta."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "zaokružiti", "normalized": "zaokruziti", "ukrainian_translation": "обвести (відповідь)", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "zaokruživati"}, "examples": ["Treba zaokružiti samo jedan odgovor."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "podcrtati", "normalized": "podcrtati", "ukrainian_translation": "підкреслити", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "podcrtavati"}, "examples": ["Možete podcrtati sve nove riječi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "prekrižiti", "normalized": "prekriziti", "ukrainian_translation": "закреслити", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv"}, "examples": ["Moram prekrižiti krivi odgovor."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "prepisati", "normalized": "prepisati", "ukrainian_translation": "переписати", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "prepisivati"}, "examples": ["Možeš li prepisati riječi s ploče?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "podići ruku", "normalized": "podici ruku", "ukrainian_translation": "підняти руку", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Tko zna odgovor, može podići ruku."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "u paru", "normalized": "u paru", "ukrainian_translation": "у парі", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Ovu vježbu radimo u paru."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "svi zajedno", "normalized": "svi zajedno", "ukrainian_translation": "усі разом", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Sada čitamo svi zajedno."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "još jednom", "normalized": "jos jednom", "ukrainian_translation": "ще раз", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Pročitaj to još jednom, molim te."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "točan odgovor", "normalized": "tocan odgovor", "ukrainian_translation": "правильна відповідь", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Točan odgovor je na zadnjoj stranici."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "bravo", "normalized": "bravo", "ukrainian_translation": "молодець; браво", "part_of_speech": "interjection", "vocabulary_type": "core", "forms": {}, "examples": ["Bravo, sve je točno!"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "prijavnica", "normalized": "prijavnica", "ukrainian_translation": "заявка (бланк)", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Prijavnica je na stolu, trebam još kemijsku."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "od nule", "normalized": "od nule", "ukrainian_translation": "з нуля", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Učim hrvatski od nule."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "test", "normalized": "test", "ukrainian_translation": "тест", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["U petak imamo test iz hrvatskog."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "večernja grupa", "normalized": "vecernja grupa", "ukrainian_translation": "вечірня група", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Večernja grupa počinje u sedam."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "popunjen", "normalized": "popunjen", "ukrainian_translation": "заповнений (місць немає)", "part_of_speech": "adjective", "vocabulary_type": "core", "forms": {}, "examples": ["Jutarnji tečaj je već popunjen."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "jednom tjedno", "normalized": "jednom tjedno", "ukrainian_translation": "раз на тиждень", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Jednom tjedno imamo sat online."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "dvaput tjedno", "normalized": "dvaput tjedno", "ukrainian_translation": "двічі на тиждень", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Dvaput tjedno učim s prijateljicom."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "subotom", "normalized": "subotom", "ukrainian_translation": "щосуботи", "part_of_speech": "adverb", "vocabulary_type": "core", "forms": {}, "examples": ["Subotom nemamo nastavu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "uživo", "normalized": "uzivo", "ukrainian_translation": "наживо", "part_of_speech": "adverb", "vocabulary_type": "core", "forms": {}, "examples": ["Tečaj je uživo, a ne online."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "dvorana", "normalized": "dvorana", "ukrainian_translation": "зала", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Test pišemo u velikoj dvorani."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "sat hrvatskog", "normalized": "sat hrvatskog", "ukrainian_translation": "урок хорватської", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "m"}, "examples": ["Sat hrvatskog traje četrdeset pet minuta."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kasniti na sat", "normalized": "kasniti na sat", "ukrainian_translation": "запізнюватися на урок", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Ne volim kasniti na sat."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "izostati", "normalized": "izostati", "ukrainian_translation": "пропустити (заняття)", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "izostajati"}, "examples": ["Možete izostati najviše tri puta."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ljetna škola", "normalized": "ljetna skola", "ukrainian_translation": "літня школа", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Ljetna škola hrvatskog je u srpnju."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "potvrda o upisu", "normalized": "potvrda o upisu", "ukrainian_translation": "довідка про зарахування", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Za boravišnu dozvolu trebam potvrdu o upisu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ići u školu", "normalized": "ici u skolu", "ukrainian_translation": "ходити до школи", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Moj sin voli ići u školu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "krenuti u školu", "normalized": "krenuti u skolu", "ukrainian_translation": "піти до школи (вперше)", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Naša kći će na jesen krenuti u školu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "prvašić", "normalized": "prvasic", "ukrainian_translation": "першокласник", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Prvašić uči prva slova."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "školarac", "normalized": "skolarac", "ukrainian_translation": "школяр", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Moj mlađi brat je već školarac."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "teta u vrtiću", "normalized": "teta u vrticu", "ukrainian_translation": "вихователька (у садку)", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Teta u vrtiću se zove Ivana."], "register": "informal", "regionality": "general", "usage_tags": []}, {"lemma": "čitanka", "normalized": "citanka", "ukrainian_translation": "читанка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Čitanka je u školskoj torbi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "napisati zadaću", "normalized": "napisati zadacu", "ukrainian_translation": "зробити домашнє завдання", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Moraš napisati zadaću prije večere."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "likovni", "normalized": "likovni", "ukrainian_translation": "малювання (урок)", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Za likovni trebamo bojice."], "register": "informal", "regionality": "general", "usage_tags": []}, {"lemma": "glazbeni", "normalized": "glazbeni", "ukrainian_translation": "музика (урок)", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Danas imamo glazbeni i matematiku."], "register": "informal", "regionality": "general", "usage_tags": []}, {"lemma": "školsko zvono", "normalized": "skolsko zvono", "ukrainian_translation": "шкільний дзвінок", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Školsko zvono zvoni u osam."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "školsko dvorište", "normalized": "skolsko dvoriste", "ukrainian_translation": "шкільне подвір’я", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Djeca se igraju u školskom dvorištu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "doći po dijete", "normalized": "doci po dijete", "ukrainian_translation": "забрати дитину", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Možeš li danas doći po dijete?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "učiti čitati", "normalized": "uciti citati", "ukrainian_translation": "вчитися читати", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Ana će u školi učiti čitati."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "bojiti", "normalized": "bojiti", "ukrainian_translation": "розмальовувати; фарбувати", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "ipfv", "pair": "obojiti"}, "examples": ["Djeca vole bojiti slike."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pjesmica", "normalized": "pjesmica", "ukrainian_translation": "пісенька; віршик", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Za sutra učimo kratku pjesmicu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "glagol", "normalized": "glagol", "ukrainian_translation": "дієслово", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["U ovoj rečenici nema glagola."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "imenica", "normalized": "imenica", "ukrainian_translation": "іменник", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Ova imenica je ženskog roda."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "jednina", "normalized": "jednina", "ukrainian_translation": "однина", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Jednina je pas, a množina je psi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "množina", "normalized": "mnozina", "ukrainian_translation": "множина", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Koja je množina riječi grad?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "točka", "normalized": "tocka", "ukrainian_translation": "крапка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Na kraju rečenice je točka."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "zarez", "normalized": "zarez", "ukrainian_translation": "кома", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Ispred riječi ali pišemo zarez."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "imam pitanje", "normalized": "imam pitanje", "ukrainian_translation": "у мене є запитання", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Oprostite, imam pitanje o zadaći."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kako se izgovara", "normalized": "kako se izgovara", "ukrainian_translation": "як це вимовляється", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Kako se izgovara slovo đ?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kako se čita", "normalized": "kako se cita", "ukrainian_translation": "як це читається", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Ne znam kako se čita ova riječ."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "je li ovo točno", "normalized": "je li ovo tocno", "ukrainian_translation": "чи це правильно", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Je li ovo točno ili trebam ispraviti?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nije mi jasno", "normalized": "nije mi jasno", "ukrainian_translation": "мені не зрозуміло", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nije mi jasno što trebam napisati."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "jasno mi je", "normalized": "jasno mi je", "ukrainian_translation": "мені зрозуміло", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Jasno mi je, nemam više pitanja."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ispravite me", "normalized": "ispravite me", "ukrainian_translation": "виправте мене", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Ispravite me ako pogriješim."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ponavljati", "normalized": "ponavljati", "ukrainian_translation": "повторювати", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "ipfv", "pair": "ponoviti"}, "examples": ["Svaki dan treba ponavljati nove riječi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "prevesti", "normalized": "prevesti", "ukrainian_translation": "перекласти", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "prevoditi"}, "examples": ["Možeš li prevesti ovu rečenicu?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "lako", "normalized": "lako", "ukrainian_translation": "легко", "part_of_speech": "adverb", "vocabulary_type": "core", "forms": {}, "examples": ["Ovu riječ je lako zapamtiti."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "isto", "normalized": "isto", "ukrainian_translation": "те саме; так само", "part_of_speech": "adverb", "vocabulary_type": "core", "forms": {}, "examples": ["Ove dvije riječi znače isto."], "register": "standard", "regionality": "general", "usage_tags": []}]'::jsonb)
    as t(lemma text, normalized text, ukrainian_translation text, part_of_speech text, vocabulary_type text, forms jsonb, examples jsonb,
         register text, regionality text, usage_tags text[])
 where not exists (select 1 from public.lexemes x where lower(x.lemma) = lower(t.lemma))
on conflict do nothing;

-- 2а. Слова словника: точніший переклад чи приклад (2); рівень A0 — словам, які вперше вчать у цьому модулі (7)
do $$
declare r record; v public.lexemes%rowtype; v_examples jsonb; v_cefr text;
begin
  for r in select x.id, f.ua, f.ex, f.old, lower(x.lemma) in ('student', 'povezati', 'naglas', 'praznici', 'tekst', 'primjer', 'značenje') as first_here
             from public.lexemes x left join jsonb_to_recordset('[{"lemma": "povezati", "ua": "зв’язати; з’єднати (лініями)", "ex": "Treba povezati riječ i sliku."}, {"lemma": "kemijska", "old": "Imate li plavu kemijsko olovku?", "ex": "Imate li plavu kemijsku?"}]'::jsonb) as f(lemma text, ua text, ex text, old text) on f.lemma = lower(x.lemma)
            where x.status = 'PUBLISHED' and (f.lemma is not null or lower(x.lemma) in ('student', 'povezati', 'naglas', 'praznici', 'tekst', 'primjer', 'značenje')) loop
    select * into v from public.lexemes where id = r.id;
    v_examples := v.examples - coalesce(r.old, '');  -- приклад з одруківкою
    v_examples := case when r.ex is null or v_examples ? r.ex then v_examples else v_examples || to_jsonb(r.ex) end;
    v_cefr := case when r.first_here then 'A0' else v.cefr end;
    if coalesce(r.ua, v.ukrainian_translation) = v.ukrainian_translation and v_examples = v.examples and v_cefr is not distinct from v.cefr then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', v.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = v.id), 0) + 1,
            to_jsonb(v), 'a0_study: переклад, приклад чи рівень слова для модуля A0.13 — стара версія');
    update public.lexemes set ukrainian_translation = coalesce(r.ua, ukrainian_translation), examples = v_examples, cefr = v_cefr,
           version = version + 1 where id = v.id;
  end loop;
end $$;

-- 3. Уроки
-- Навчання 1: На курсі: хто й що в класі — 20 слів
do $$
declare
  v_lesson constant uuid := '0aac83f1-3176-55bd-8ec4-cc3a3263f97e';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Де? Прийменники місця' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Де? Прийменники місця»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '9e901671-ff6b-5466-b890-e10caf4295cd', 'A0', 'Навчання 1: На курсі: хто й що в класі', 'Učenje 1: Na tečaju: ljudi i stvari u učionici', '["Познайомитися в групі", "Сказати, які мови ви знаєте", "Назвати речі в класі"]'::jsonb, 15, 'PUBLISHED', 1);
  v_pos := pg_temp.word(v_lesson, 'studentica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nastavnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'školska ploča', v_pos);
  v_pos := pg_temp.word(v_lesson, 'projektor', v_pos);
  v_pos := pg_temp.word(v_lesson, 'abeceda', v_pos);
  v_pos := pg_temp.word(v_lesson, 'španjolski', v_pos);
  v_pos := pg_temp.word(v_lesson, 'francuski', v_pos);
  v_pos := pg_temp.word(v_lesson, 'češki', v_pos);
  v_pos := pg_temp.word(v_lesson, 'učenje', v_pos);
  v_pos := pg_temp.word(v_lesson, 'tečaj hrvatskog', v_pos);
  v_pos := pg_temp.word(v_lesson, 'škola stranih jezika', v_pos);
  v_pos := pg_temp.word(v_lesson, 'idem na tečaj', v_pos);
  v_pos := pg_temp.word(v_lesson, 'govorim malo hrvatski', v_pos);
  v_pos := pg_temp.word(v_lesson, 'student', v_pos);
  v_pos := pg_temp.word(v_lesson, 'učenik', v_pos);
  v_pos := pg_temp.word(v_lesson, 'učionica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'školska klupa', v_pos);
  v_pos := pg_temp.word(v_lesson, 'knjiga', v_pos);
  v_pos := pg_temp.word(v_lesson, 'bilježnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kemijska', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '8aa8243f-b26e-5db5-84e6-b156dc4f8760', 'fill_in_the_blank', 'Nastavnica je u ___.', 'učionici', '["učionicu", "učionicom", "učionica", "učionici"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '433fd118-8df7-5f61-b19e-3add22fa060f', 'multiple_choice', 'Що означає «nastavnica»?', 'учителька; викладачка', '["школа іноземних мов", "шкільна дошка", "чеська (мова); чеський", "учителька; викладачка"]'::jsonb, 'A0', 2, 'PUBLISHED', 'nastavnica', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '000f0bd1-dd73-571b-8cec-d30036326b4d', 'multiple_choice', 'Що означає «idem na tečaj»?', 'я ходжу на курси', '["я ходжу на курси", "школа іноземних мов", "я трохи говорю хорватською", "курс хорватської"]'::jsonb, 'A0', 3, 'PUBLISHED', 'idem na tečaj', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c5ec4ce4-6eac-51b7-81b8-43795982134d', 'multiple_choice', 'Що означає «škola stranih jezika»?', 'школа іноземних мов', '["школа іноземних мов", "я трохи говорю хорватською", "студентка", "клас, аудиторія"]'::jsonb, 'A0', 4, 'PUBLISHED', 'škola stranih jezika', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '4ded510e-f146-55e3-9f1a-987cafe0ccaf', 'multiple_choice', 'Як хорватською «іспанська (мова); іспанський»?', 'španjolski', '["knjiga", "tečaj hrvatskog", "španjolski", "nastavnica"]'::jsonb, 'A0', 5, 'PUBLISHED', 'španjolski', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '747016db-ab2d-535a-a697-77cc52f6745a', 'multiple_choice', 'Як хорватською «чеська (мова); чеський»?', 'češki', '["idem na tečaj", "španjolski", "češki", "abeceda"]'::jsonb, 'A0', 6, 'PUBLISHED', 'češki', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '1ab1b7e9-149e-57c2-aac8-bc37910572de', 'type_answer', 'Напишіть хорватською: «студент»', 'student', null, 'A0', 7, 'PUBLISHED', 'student', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ce1997de-1e40-5c12-8f45-946a47747975', 'type_answer', 'Напишіть хорватською: «абетка»', 'abeceda', null, 'A0', 8, 'PUBLISHED', 'abeceda', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd3f528d9-9768-5de2-a4c8-69c1b0eaccef', 'type_answer', 'Напишіть хорватською: «проєктор»', 'projektor', null, 'A0', 9, 'PUBLISHED', 'projektor', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '7c227c6a-3145-55ce-a704-254963fff2cc', 'sentence_builder', 'Я ходжу на курси хорватської.', 'Idem na tečaj hrvatskog.', '["hrvatskog.", "tečaj", "Idem", "na"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '772f4d9e-30c2-5ef6-9cf6-b7f86d8abd0e', 'sentence_builder', 'Моя книжка на парті.', 'Moja knjiga je na klupi.', '["Moja", "je", "knjiga", "klupi.", "na"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '0824baf0-f9c9-5aba-86da-4ded6d31a272', 'listening', 'Прослухайте і складіть фразу', 'Govorim španjolski i francuski.', '["i", "francuski.", "španjolski", "Govorim"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '2abb1bc1-deab-5989-a385-fcb41373c372', 'listening', 'Прослухайте і складіть фразу', 'Na klupi su bilježnica i knjiga.', '["i", "bilježnica", "Na", "klupi", "su", "knjiga."]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a909bbf6-6cc7-5628-be30-237ca572dcca', 'speaking', 'Я трохи говорю хорватською.', 'Govorim malo hrvatski.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '88c3903f-d080-5dd0-a029-4ebe109a4f57', 'speaking', 'Де моя ручка?', 'Gdje je moja kemijska?', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '5b14bd2f-0a2f-5f87-84ab-9f29a0e122d3', 'write_message', 'Ваше перше заняття на курсі хорватської. Напишіть у чат групи: як вас звати, звідки ви і якими мовами говорите.', 'Bok! Ja sam Daša, iz Ukrajine. Govorim ukrajinski i malo hrvatski.', 'A0', 'PUBLISHED', '{"situation_ua": "Ваше перше заняття на курсі хорватської. Напишіть у чат групи: як вас звати, звідки ви і якими мовами говорите.", "points": [{"ua": "як вас звати", "keys": [["zovem"], ["ja sam"]]}, {"ua": "звідки ви", "keys": [["iz="]]}, {"ua": "якими мовами говорите", "keys": [["govorim"], ["znam"]]}], "hints": ["zovem se", "ja sam iz Ukrajine", "govorim ukrajinski", "govorim malo hrvatski"], "models": ["Bok! Ja sam Daša, iz Ukrajine. Govorim ukrajinski i malo hrvatski.", "Dobar dan! Zovem se Oleh. Ja sam iz Ukrajine. Govorim ukrajinski, engleski i malo hrvatski."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '5b14bd2f-0a2f-5f87-84ab-9f29a0e122d3', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '104346c7-937b-56b2-bd08-0d80e3d14d80', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Так, це про курс хорватської. Викладачка — Ана Хорват, клас 7. Треба взяти зошит і ручку.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Це оголошення про ваш курс? Хто викладає, у якому класі і що взяти?", "direction": "hr_ua", "points": [{"ua": "викладачка — Ана Хорват", "keys": [["ана", "хорват"]]}, {"ua": "клас 7", "keys": [["7"], ["сьом"], ["сім"]]}, {"ua": "зошит і ручка", "keys": [["зошит", "ручк"]]}], "hints": [], "models": ["Так, це про курс хорватської. Викладачка — Ана Хорват, клас 7. Треба взяти зошит і ручку."], "source_hr": "TEČAJ HRVATSKOG\nNastavnica: Ana Horvat\nUčionica: 7\nTrebate bilježnicu i kemijsku."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '104346c7-937b-56b2-bd08-0d80e3d14d80', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('6a8d8afc-4b9a-5a86-b77f-0aba0f7d7105', v_lesson, 'Хто на курсі?', 'Tko je na tečaju?', 3011, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('0a0f1e41-6e50-5516-8a48-40a28dd892eb', '6a8d8afc-4b9a-5a86-b77f-0aba0f7d7105', 'Elena', 'Bok! Je li ovo tečaj hrvatskog?', 'Привіт! Це курс хорватської?', 1);
  perform pg_temp.turn('d2c5b90c-b92d-52f2-9237-cac7bcdf908e', '6a8d8afc-4b9a-5a86-b77f-0aba0f7d7105', 'Daša', 'Bok! Da, ovo je tečaj hrvatskog. Ja sam Daša.', 'Привіт! Так, це курс хорватської. Я Даша.', 2);
  perform pg_temp.turn('74fa7c38-a0a1-51b8-9796-6598485923e2', '6a8d8afc-4b9a-5a86-b77f-0aba0f7d7105', 'Elena', 'Drago mi je, ja sam Elena. Odakle si, Dašo?', 'Дуже приємно, я Елена. Звідки ти, Дашо?', 3);
  perform pg_temp.turn('2d75ab85-8c34-5d41-a512-94e6cd7bbce9', '6a8d8afc-4b9a-5a86-b77f-0aba0f7d7105', 'Daša', 'Iz Ukrajine. Govorim malo hrvatski. A ti?', 'З України. Я трохи говорю хорватською. А ти?', 4);
  perform pg_temp.turn('4353dcef-eda5-59a6-a150-71a2e32484e8', '6a8d8afc-4b9a-5a86-b77f-0aba0f7d7105', 'Elena', 'Iz Španjolske. Govorim španjolski i francuski.', 'З Іспанії. Я говорю іспанською та французькою.', 5);
  perform pg_temp.turn('a9100ce4-d80d-516e-9ea9-7774155f1300', '6a8d8afc-4b9a-5a86-b77f-0aba0f7d7105', 'Daša', 'Super! A tko je nastavnica?', 'Супер! А хто викладачка?', 6);
  perform pg_temp.turn('e38becd9-ddab-560f-9c86-ea32a6677adb', '6a8d8afc-4b9a-5a86-b77f-0aba0f7d7105', 'Elena', 'Gospođa Horvat. Ona govori i češki!', 'Пані Хорват. Вона говорить ще й чеською!', 7);
  perform pg_temp.turn('77fe3834-1d6c-5167-9f68-e517a46e97e0', '6a8d8afc-4b9a-5a86-b77f-0aba0f7d7105', 'Daša', 'Odlično! Učimo zajedno!', 'Чудово! Вчимося разом!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('ff280a02-5174-5526-8732-9f34da98a1e9', v_lesson, 'Де моя ручка?', 'Gdje je moja kemijska?', 3012, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('a0a0eea7-d840-5c92-b76f-737eb9ada4d8', 'ff280a02-5174-5526-8732-9f34da98a1e9', 'Daša', 'Elena, gdje je moja kemijska?', 'Елено, де моя ручка?', 1);
  perform pg_temp.turn('cac3283c-b980-5499-8f87-3fbc64479b65', 'ff280a02-5174-5526-8732-9f34da98a1e9', 'Elena', 'Je li na klupi?', 'Вона на парті?', 2);
  perform pg_temp.turn('3b3d8312-4990-554b-bdba-868268d78d41', 'ff280a02-5174-5526-8732-9f34da98a1e9', 'Daša', 'Nije. Na klupi su bilježnica i knjiga.', 'Ні. На парті зошит і книжка.', 3);
  perform pg_temp.turn('f8b39008-87a6-591e-bbf2-e297da58b797', 'ff280a02-5174-5526-8732-9f34da98a1e9', 'Elena', 'A što je to u knjizi?', 'А що це в книжці?', 4);
  perform pg_temp.turn('fc7b3f66-98d1-522c-a480-8ba6155685cf', 'ff280a02-5174-5526-8732-9f34da98a1e9', 'Daša', 'To je moja kemijska! Hvala!', 'Це моя ручка! Дякую!', 5);
  perform pg_temp.turn('1ebdfb73-91eb-584e-b03e-b783c7b60c1c', 'ff280a02-5174-5526-8732-9f34da98a1e9', 'Elena', 'Nema na čemu. A gdje je nastavnica?', 'Нема за що. А де викладачка?', 6);
  perform pg_temp.turn('5221aca4-43a2-5b34-b51a-a9e8664d3db4', 'ff280a02-5174-5526-8732-9f34da98a1e9', 'Daša', 'Ona je kod ploče.', 'Вона біля дошки.', 7);
  perform pg_temp.turn('3afd6e86-f16f-5995-9168-0214c583b437', 'ff280a02-5174-5526-8732-9f34da98a1e9', 'Elena', 'U redu. Idemo učiti!', 'Гаразд. Ходімо вчитися!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Навчання 2: Що каже викладачка — 22 слів
do $$
declare
  v_lesson constant uuid := 'd218f916-1846-5dfd-b390-c9c17adba52b';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Ввічливість: ti і Vi' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Ввічливість: ti і Vi»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '9e901671-ff6b-5466-b890-e10caf4295cd', 'A0', 'Навчання 2: Що каже викладачка', 'Učenje 2: Što kaže nastavnica', '["Зрозуміти прості вказівки на занятті", "Перепитати, яка сторінка чи вправа", "Перевірити відповідь"]'::jsonb, 15, 'PUBLISHED', 2);
  v_pos := pg_temp.word(v_lesson, 'poslušajte', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pročitajte', v_pos);
  v_pos := pg_temp.word(v_lesson, 'napišite', v_pos);
  v_pos := pg_temp.word(v_lesson, 'odgovorite', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ponovite za mnom', v_pos);
  v_pos := pg_temp.word(v_lesson, 'otvorite knjigu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'sjednite', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zaokružiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'podcrtati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prekrižiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prepisati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'podići ruku', v_pos);
  v_pos := pg_temp.word(v_lesson, 'u paru', v_pos);
  v_pos := pg_temp.word(v_lesson, 'svi zajedno', v_pos);
  v_pos := pg_temp.word(v_lesson, 'još jednom', v_pos);
  v_pos := pg_temp.word(v_lesson, 'točan odgovor', v_pos);
  v_pos := pg_temp.word(v_lesson, 'bravo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'čitati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'slušati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'vježba', v_pos);
  v_pos := pg_temp.word(v_lesson, 'povezati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'naglas', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e129ec92-f9a9-5853-9197-40c26bfdb0f0', 'fill_in_the_blank', 'Gospođo Horvat, ___ to još jednom, molim vas.', 'ponovite', '["ponovi", "ponoviti", "ponavljaš", "ponovite"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '2773beff-ea69-5f30-9744-6c4364e3f153', 'multiple_choice', 'Що означає «točan odgovor»?', 'правильна відповідь', '["сідайте", "послухайте", "правильна відповідь", "напишіть"]'::jsonb, 'A0', 2, 'PUBLISHED', 'točan odgovor', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '65852d99-7d9c-5003-a8d1-0d1d78ea2c5d', 'multiple_choice', 'Що означає «svi zajedno»?', 'усі разом', '["прочитайте", "усі разом", "обвести (відповідь)", "ще раз"]'::jsonb, 'A0', 3, 'PUBLISHED', 'svi zajedno', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a918d07b-afa9-5345-9310-7e19220ac5f9', 'multiple_choice', 'Що означає «ponovite za mnom»?', 'повторюйте за мною', '["підкреслити", "розгорніть книжку", "повторюйте за мною", "закреслити"]'::jsonb, 'A0', 4, 'PUBLISHED', 'ponovite za mnom', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '4da47cf6-12c2-58ad-b4aa-bfeb938ea8ef', 'multiple_choice', 'Як хорватською «підкреслити»?', 'podcrtati', '["prekrižiti", "povezati", "slušati", "podcrtati"]'::jsonb, 'A0', 5, 'PUBLISHED', 'podcrtati', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3718da96-dfeb-51f3-975d-88fb121b1878', 'multiple_choice', 'Як хорватською «слухати»?', 'slušati', '["podcrtati", "u paru", "napišite", "slušati"]'::jsonb, 'A0', 6, 'PUBLISHED', 'slušati', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd479b486-bd19-5b64-82b3-030d119a0155', 'type_answer', 'Напишіть хорватською: «послухайте»', 'poslušajte', null, 'A0', 7, 'PUBLISHED', 'poslušajte', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '259a478b-6273-50bb-9b61-22d2e0b21ca3', 'type_answer', 'Напишіть хорватською: «у парі»', 'u paru', null, 'A0', 8, 'PUBLISHED', 'u paru', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e1173c16-ae1f-52ee-ba1d-38fa2bcf61f4', 'type_answer', 'Напишіть хорватською: «напишіть»', 'napišite', null, 'A0', 9, 'PUBLISHED', 'napišite', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f3f7361f-b280-55db-95c8-4fa52d2f575b', 'sentence_builder', 'Ми працюємо в парі.', 'Mi radimo u paru.', '["u", "Mi", "paru.", "radimo"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '788a051a-42be-5221-94f7-93a34d1bba74', 'sentence_builder', 'Дайте відповідь на запитання.', 'Odgovorite na pitanje.', '["na", "Odgovorite", "pitanje."]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e673ae02-516d-5e5e-a977-32f24c9eb97b', 'listening', 'Прослухайте і складіть фразу', 'Pročitajte pitanja i odgovorite.', '["odgovorite.", "Pročitajte", "pitanja", "i"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'fafa3e5f-3672-5818-9def-52051eaa437f', 'listening', 'Прослухайте і складіть фразу', 'Zaokružite broj dva.', '["dva.", "Zaokružite", "broj"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '107e102b-963d-51ec-9be7-accb6b20d5ae', 'speaking', 'Яка сторінка?', 'Koja je stranica?', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '309d0ee7-aa00-5aed-a4b1-1c9f20e7caf5', 'speaking', 'Яка відповідь правильна?', 'Koji je točan odgovor?', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '3c8df344-384f-50bf-9e49-16b5f5800255', 'write_message', 'Вашої одногрупниці Елени не було на занятті. Напишіть їй, що задали: яка сторінка, яка вправа і що треба зробити.', 'Bok, Elena! Stranica dvanaest, vježba tri. Pročitaj pitanja i napiši odgovore.', 'A0', 'PUBLISHED', '{"situation_ua": "Вашої одногрупниці Елени не було на занятті. Напишіть їй, що задали: яка сторінка, яка вправа і що треба зробити.", "points": [{"ua": "сторінка", "keys": [["stranic"]]}, {"ua": "вправа", "keys": [["vježb"]]}, {"ua": "що зробити", "keys": [["pročita"], ["napiš"], ["napisat"], ["prepi"], ["odgovor"], ["treba"]]}], "hints": ["stranica dvanaest", "vježba tri", "pročitaj", "napiši odgovore"], "models": ["Bok, Elena! Stranica dvanaest, vježba tri. Pročitaj pitanja i napiši odgovore.", "Elena, zadaća je na stranici dvadeset, vježba pet. Treba prepisati nove riječi."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '3c8df344-384f-50bf-9e49-16b5f5800255', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '23cbed2b-0a28-5fa2-923d-c93819bc380a', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Спершу прочитай речення вголос, потім підкресли нові слова й напиши відповіді в зошит.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "У моїй книжці така сама вправа, але я не розумію завдання. Що треба зробити?", "direction": "hr_ua", "points": [{"ua": "прочитати вголос", "keys": [["прочита", "вголос"], ["прочита", "уголос"]]}, {"ua": "підкреслити нові слова", "keys": [["підкресл", "слов"], ["підкресл", "слів"]]}, {"ua": "написати відповіді в зошит", "keys": [["відповід", "зошит"]]}], "hints": [], "models": ["Спершу прочитай речення вголос, потім підкресли нові слова й напиши відповіді в зошит."], "source_hr": "Vježba 3\n1. Pročitajte rečenice naglas.\n2. Podcrtajte nove riječi.\n3. Napišite odgovore u bilježnicu."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '23cbed2b-0a28-5fa2-923d-c93819bc380a', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('12e92e23-844d-5099-ae64-7b5e1fb77de3', v_lesson, 'Сторінка дванадцять, вправа три', 'Stranica dvanaest, vježba tri', 3021, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('0cef1328-3d9b-5db3-8a1c-e4bfe1bb9cc4', '12e92e23-844d-5099-ae64-7b5e1fb77de3', 'Nastavnica', 'Dobar dan! Sjednite, molim vas.', 'Добрий день! Сідайте, будь ласка.', 1);
  perform pg_temp.turn('691a7d19-7b34-504e-b768-45f1301eec21', '12e92e23-844d-5099-ae64-7b5e1fb77de3', 'Daša', 'Dobar dan! Koja je stranica?', 'Добрий день! Яка сторінка?', 2);
  perform pg_temp.turn('764d0cfb-0f76-54fa-9138-de8695e418c5', '12e92e23-844d-5099-ae64-7b5e1fb77de3', 'Nastavnica', 'Stranica dvanaest, vježba tri. Otvorite knjigu!', 'Сторінка дванадцять, вправа три. Розгорніть книжку!', 3);
  perform pg_temp.turn('c3e5dd4c-a5af-55c3-b772-eab90f4cb9c9', '12e92e23-844d-5099-ae64-7b5e1fb77de3', 'Daša', 'Radimo li u paru?', 'Ми працюємо в парі?', 4);
  perform pg_temp.turn('d188f1dc-b14d-5a0b-9145-2b74c1e2dd74', '12e92e23-844d-5099-ae64-7b5e1fb77de3', 'Nastavnica', 'Da, u paru. Pročitajte pitanja i odgovorite.', 'Так, у парі. Прочитайте запитання й дайте відповідь.', 5);
  perform pg_temp.turn('6510521b-a731-541c-af0c-1e62c8376f58', '12e92e23-844d-5099-ae64-7b5e1fb77de3', 'Daša', 'Možete li ponoviti, molim vas?', 'Можете повторити, будь ласка?', 6);
  perform pg_temp.turn('041b5a44-7147-55c0-81da-ec1aceb0b489', '12e92e23-844d-5099-ae64-7b5e1fb77de3', 'Nastavnica', 'Naravno. Prvo pročitajte, onda odgovorite.', 'Звичайно. Спершу прочитайте, потім дайте відповідь.', 7);
  perform pg_temp.turn('f5e906c0-9e79-58bb-aebe-359d915abe9e', '12e92e23-844d-5099-ae64-7b5e1fb77de3', 'Daša', 'Sada je jasno. Hvala!', 'Тепер зрозуміло. Дякую!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('945b198a-1451-5843-a328-d2f49853112b', v_lesson, 'Яка відповідь правильна?', 'Koji je točan odgovor?', 3022, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('bceaa730-ae71-5724-b152-92bb8988d0a6', '945b198a-1451-5843-a328-d2f49853112b', 'Nastavnica', 'Elena, koji je točan odgovor?', 'Елено, яка відповідь правильна?', 1);
  perform pg_temp.turn('d22b937b-b527-5f60-953d-96b5d705f27f', '945b198a-1451-5843-a328-d2f49853112b', 'Elena', 'Odgovor broj dva.', 'Відповідь номер два.', 2);
  perform pg_temp.turn('00d16322-3e1a-5591-8b76-0edc234eb083', '945b198a-1451-5843-a328-d2f49853112b', 'Nastavnica', 'Bravo! Zaokružite broj dva.', 'Молодець! Обведіть номер два.', 3);
  perform pg_temp.turn('61e02a22-8d03-535b-aa82-83243de7cff5', '945b198a-1451-5843-a328-d2f49853112b', 'Daša', 'Oprostite, nisam čula. Možete li još jednom?', 'Вибачте, я не почула. Можна ще раз?', 4);
  perform pg_temp.turn('b73e0eea-d5b7-53b1-849b-5599c6de71db', '945b198a-1451-5843-a328-d2f49853112b', 'Nastavnica', 'Naravno: broj dva. A sada ponovite za mnom!', 'Звичайно: номер два. А тепер повторюйте за мною!', 5);
  perform pg_temp.turn('e93cddda-08ed-5a73-8711-97e6526a05ea', '945b198a-1451-5843-a328-d2f49853112b', 'Daša', 'Svi zajedno?', 'Усі разом?', 6);
  perform pg_temp.turn('37275721-2a99-5df1-a5a7-5683ee867b72', '945b198a-1451-5843-a328-d2f49853112b', 'Nastavnica', 'Da, svi zajedno i naglas!', 'Так, усі разом і вголос!', 7);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Навчання 3: Записуюся на курс — 21 слів
do $$
declare
  v_lesson constant uuid := '813c2c03-f326-53cd-aba2-598fc777f20c';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Час: дні, години, місяці' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Час: дні, години, місяці»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '9e901671-ff6b-5466-b890-e10caf4295cd', 'A0', 'Навчання 3: Записуюся на курс', 'Učenje 3: Upisujem tečaj', '["Запитати про дні, рівень і вільні місця", "Сказати свій рівень", "Заповнити заявку"]'::jsonb, 15, 'PUBLISHED', 3);
  v_pos := pg_temp.word(v_lesson, 'prijavnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'od nule', v_pos);
  v_pos := pg_temp.word(v_lesson, 'test', v_pos);
  v_pos := pg_temp.word(v_lesson, 'večernja grupa', v_pos);
  v_pos := pg_temp.word(v_lesson, 'popunjen', v_pos);
  v_pos := pg_temp.word(v_lesson, 'jednom tjedno', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dvaput tjedno', v_pos);
  v_pos := pg_temp.word(v_lesson, 'subotom', v_pos);
  v_pos := pg_temp.word(v_lesson, 'uživo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dvorana', v_pos);
  v_pos := pg_temp.word(v_lesson, 'sat hrvatskog', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kasniti na sat', v_pos);
  v_pos := pg_temp.word(v_lesson, 'izostati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ljetna škola', v_pos);
  v_pos := pg_temp.word(v_lesson, 'potvrda o upisu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'upis', v_pos);
  v_pos := pg_temp.word(v_lesson, 'razina', v_pos);
  v_pos := pg_temp.word(v_lesson, 'grupa', v_pos);
  v_pos := pg_temp.word(v_lesson, 'trajati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'online', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prvi put', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, 'bb389fa0-f5a4-5063-8681-7d1ceb98770b', 'fill_in_the_blank', 'Sat hrvatskog je ___ u deset.', 'subotom', '["subotu", "subotom", "subote", "subota"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '916772d8-ae7c-5a9e-9632-e4871fdb3fe6', 'multiple_choice', 'Що означає «jednom tjedno»?', 'раз на тиждень', '["щосуботи", "раз на тиждень", "літня школа", "вечірня група"]'::jsonb, 'A0', 2, 'PUBLISHED', 'jednom tjedno', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'edabfaf1-59b1-5d2a-820a-743343656768', 'multiple_choice', 'Що означає «grupa»?', 'група', '["група", "зарахування", "онлайн", "щосуботи"]'::jsonb, 'A0', 3, 'PUBLISHED', 'grupa', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c6689127-2178-5336-93dc-b78e572c902c', 'multiple_choice', 'Що означає «izostati»?', 'пропустити (заняття)', '["зала", "онлайн", "двічі на тиждень", "пропустити (заняття)"]'::jsonb, 'A0', 4, 'PUBLISHED', 'izostati', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cbec24f5-a055-55ca-86a5-b357bc5148c4', 'multiple_choice', 'Як хорватською «тест»?', 'test', '["potvrda o upisu", "od nule", "test", "uživo"]'::jsonb, 'A0', 5, 'PUBLISHED', 'test', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e9e496f6-898b-556d-98ca-b695e774bc86', 'multiple_choice', 'Як хорватською «уперше»?', 'prvi put', '["sat hrvatskog", "razina", "prvi put", "izostati"]'::jsonb, 'A0', 6, 'PUBLISHED', 'prvi put', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '883dd979-8e1a-5c21-a686-37ae6f568a74', 'type_answer', 'Напишіть хорватською: «щосуботи»', 'subotom', null, 'A0', 7, 'PUBLISHED', 'subotom', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '6350861b-bba7-5b44-92ba-c3d93b11303b', 'type_answer', 'Напишіть хорватською: «тривати»', 'trajati', null, 'A0', 8, 'PUBLISHED', 'trajati', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ce9d9a33-9cb4-5bce-8a25-246875bbc8a2', 'type_answer', 'Напишіть хорватською: «онлайн»', 'online', null, 'A0', 9, 'PUBLISHED', 'online', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '1c58f1b5-26ac-5f2d-8657-c3edb882e84f', 'sentence_builder', 'Скільки триває курс?', 'Koliko traje tečaj?', '["Koliko", "tečaj?", "traje"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f77f6225-1945-59f7-ba35-bc172e58c5c6', 'sentence_builder', 'Група — двічі на тиждень.', 'Grupa je dvaput tjedno.', '["tjedno.", "je", "Grupa", "dvaput"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '7e363258-f271-5864-8daf-6e8fd0e74e52', 'listening', 'Прослухайте і складіть фразу', 'Imamo još dva slobodna mjesta.', '["slobodna", "Imamo", "dva", "još", "mjesta."]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cc5499d5-6a2e-51b4-8c59-99c631f0361c', 'listening', 'Прослухайте і складіть фразу', 'Je li tečaj uživo ili online?', '["Je", "li", "tečaj", "online?", "ili", "uživo"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '7c2e2337-45ac-5499-a46c-6aa9f79f0b0c', 'speaking', 'Я вчуся з нуля.', 'Učim od nule.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '90305ed3-4623-579f-a6c8-a0f35de8c93b', 'speaking', 'У вас є вечірня група?', 'Imate li večernju grupu?', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, 'ff58b1c2-710c-5539-838d-c6bedee44a67', 'write_message', 'Ви хочете на курс хорватської. Напишіть у школу мов: який у вас рівень і коли вам зручно; спитайте, чи є вільні місця.', 'Dobar dan! Trebam tečaj hrvatskog. Učim od nule. Mogu utorkom i četvrtkom navečer. Imate li slobodna mjesta?', 'A0', 'PUBLISHED', '{"situation_ua": "Ви хочете на курс хорватської. Напишіть у школу мов: який у вас рівень і коли вам зручно; спитайте, чи є вільні місця.", "points": [{"ua": "ваш рівень", "keys": [["razin"], ["od nule"], ["malo"], ["a1"], ["a0"]]}, {"ua": "коли вам зручно", "keys": [["ponedjelj"], ["utor"], ["srijed"], ["četvrt"], ["petak"], ["petkom"], ["subot"], ["nedjelj"], ["navečer"], ["večern"], ["ujutro"], ["prijepodne"], ["poslijepodne"], ["vikend"]]}, {"ua": "вільні місця", "keys": [["slobodn", "mjest"]]}], "hints": ["učim od nule", "mogu navečer", "subotom", "imate li slobodna mjesta"], "models": ["Dobar dan! Trebam tečaj hrvatskog. Učim od nule. Mogu utorkom i četvrtkom navečer. Imate li slobodna mjesta?", "Dobar dan! Govorim malo hrvatski, moja razina je A1. Imate li slobodna mjesta subotom? Hvala!"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', 'ff58b1c2-710c-5539-838d-c6bedee44a67', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '08441b4d-6030-575d-b697-2eb38ff01b07', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Літня школа — з 5 до 30 липня, з понеділка по п’ятницю, з 9 до 12. Записатися треба до 15 червня.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Я теж хочу в літню школу. Коли вона, о котрій заняття і до якого числа треба записатися?", "direction": "hr_ua", "points": [{"ua": "з 5 до 30 липня", "keys": [["5", "30", "лип"]]}, {"ua": "з 9 до 12", "keys": [["9", "12"], ["дев’ят", "дванадцят"]]}, {"ua": "запис до 15 червня", "keys": [["15", "черв"]]}], "hints": [], "models": ["Літня школа — з 5 до 30 липня, з понеділка по п’ятницю, з 9 до 12. Записатися треба до 15 червня."], "source_hr": "LJETNA ŠKOLA HRVATSKOG\n5. – 30. srpnja\nponedjeljak – petak, 9 – 12 sati\nUpis do 15. lipnja"}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '08441b4d-6030-575d-b697-2eb38ff01b07', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('6c157741-799e-5c69-9997-baf259752017', v_lesson, 'Дзвінок у школу мов', 'Poziv školi stranih jezika', 3031, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('d6849421-2fda-53e3-950e-c2e8534f712e', '6c157741-799e-5c69-9997-baf259752017', 'Tajnica', 'Škola stranih jezika, dobar dan!', 'Школа іноземних мов, добрий день!', 1);
  perform pg_temp.turn('b2d9785c-2101-5134-9e11-f1629870b7a1', '6c157741-799e-5c69-9997-baf259752017', 'Daša', 'Dobar dan! Imate li večernju grupu?', 'Добрий день! У вас є вечірня група?', 2);
  perform pg_temp.turn('e85649a5-1796-5781-9d39-d522c12683a8', '6c157741-799e-5c69-9997-baf259752017', 'Tajnica', 'Imamo. Koja je vaša razina?', 'Є. Який у вас рівень?', 3);
  perform pg_temp.turn('0559d5cb-b79f-5ee8-9470-54c7051e0f80', '6c157741-799e-5c69-9997-baf259752017', 'Daša', 'Učim od nule.', 'Я вчуся з нуля.', 4);
  perform pg_temp.turn('6dd42a34-23b1-5414-8264-9f9673c42560', '6c157741-799e-5c69-9997-baf259752017', 'Tajnica', 'U redu. Grupa je utorkom i četvrtkom u sedam navečer.', 'Гаразд. Група — щовівторка й щочетверга о сьомій вечора.', 5);
  perform pg_temp.turn('1eec6668-8591-5b0c-bb0a-46f82b5980f7', '6c157741-799e-5c69-9997-baf259752017', 'Daša', 'Dvaput tjedno, super! Koliko traje tečaj?', 'Двічі на тиждень, супер! Скільки триває курс?', 6);
  perform pg_temp.turn('f1f749b0-7408-5c4e-962e-89ddc551f98b', '6c157741-799e-5c69-9997-baf259752017', 'Tajnica', 'Tri mjeseca. Imamo još dva slobodna mjesta.', 'Три місяці. У нас є ще два вільні місця.', 7);
  perform pg_temp.turn('e90c0bf9-ad88-512c-a2d4-c489c4f6842c', '6c157741-799e-5c69-9997-baf259752017', 'Daša', 'Odlično! Kada je upis?', 'Чудово! Коли запис?', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('fe9b23ae-92e0-50a3-9b12-d6fe5433e088', v_lesson, 'Заявка на курс', 'Prijavnica za tečaj', 3032, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('41e059f4-039f-5042-8c52-1bb9299c7b82', 'fe9b23ae-92e0-50a3-9b12-d6fe5433e088', 'Tajnica', 'Dobar dan, izvolite!', 'Добрий день, слухаю вас!', 1);
  perform pg_temp.turn('90645407-ec7d-532a-bcf5-e48f88de6585', 'fe9b23ae-92e0-50a3-9b12-d6fe5433e088', 'Daša', 'Dobar dan! Trebam tečaj hrvatskog.', 'Добрий день! Мені потрібен курс хорватської.', 2);
  perform pg_temp.turn('12e613a8-4f41-56dd-a072-5f9a91219118', 'fe9b23ae-92e0-50a3-9b12-d6fe5433e088', 'Tajnica', 'Ovo je prijavnica: ime, prezime i datum rođenja.', 'Ось заявка: ім’я, прізвище й дата народження.', 3);
  perform pg_temp.turn('20d6fa17-f0dd-5ff5-be0f-06cdcf97fb3b', 'fe9b23ae-92e0-50a3-9b12-d6fe5433e088', 'Daša', 'Dobro. Je li test danas?', 'Добре. Тест сьогодні?', 4);
  perform pg_temp.turn('ecc5a58f-90c3-5f68-9e67-75646f37913f', 'fe9b23ae-92e0-50a3-9b12-d6fe5433e088', 'Tajnica', 'Nije, test je u petak u deset sati.', 'Ні, тест у п’ятницю о десятій.', 5);
  perform pg_temp.turn('55b41d63-2163-5929-82d1-ad23bb53fb36', 'fe9b23ae-92e0-50a3-9b12-d6fe5433e088', 'Daša', 'Je li tečaj uživo ili online?', 'Курс наживо чи онлайн?', 6);
  perform pg_temp.turn('d237c4e8-7f2c-515a-ad55-db3ebe8bd1ad', 'fe9b23ae-92e0-50a3-9b12-d6fe5433e088', 'Tajnica', 'Uživo, u dvorani broj tri.', 'Наживо, у залі номер три.', 7);
  perform pg_temp.turn('863eb523-2c79-5e67-82b0-1c264086edde', 'fe9b23ae-92e0-50a3-9b12-d6fe5433e088', 'Daša', 'Hvala! Trebam i potvrdu o upisu.', 'Дякую! Мені ще потрібна довідка про зарахування.', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Навчання 4: Дитина йде до школи — 21 слів
do $$
declare
  v_lesson constant uuid := '2e9a12bf-8fb4-5f64-827b-693d129b0f68';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Рід, множина і «мій / моя / моє»' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Рід, множина і «мій / моя / моє»»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '9e901671-ff6b-5466-b890-e10caf4295cd', 'A0', 'Навчання 4: Дитина йде до школи', 'Učenje 4: Dijete ide u školu', '["Поговорити з учителькою", "Запитати дитину про домашнє завдання", "Домовитися, коли забрати дитину"]'::jsonb, 15, 'PUBLISHED', 4);
  v_pos := pg_temp.word(v_lesson, 'ići u školu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'krenuti u školu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prvašić', v_pos);
  v_pos := pg_temp.word(v_lesson, 'školarac', v_pos);
  v_pos := pg_temp.word(v_lesson, 'teta u vrtiću', v_pos);
  v_pos := pg_temp.word(v_lesson, 'čitanka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'napisati zadaću', v_pos);
  v_pos := pg_temp.word(v_lesson, 'likovni', v_pos);
  v_pos := pg_temp.word(v_lesson, 'glazbeni', v_pos);
  v_pos := pg_temp.word(v_lesson, 'školsko zvono', v_pos);
  v_pos := pg_temp.word(v_lesson, 'školsko dvorište', v_pos);
  v_pos := pg_temp.word(v_lesson, 'doći po dijete', v_pos);
  v_pos := pg_temp.word(v_lesson, 'učiti čitati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'bojiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pjesmica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'školska torba', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pernica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zadaća', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ocjena', v_pos);
  v_pos := pg_temp.word(v_lesson, 'crtati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'praznici', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c0d85468-4ecc-5c52-a791-fc4801f567f3', 'fill_in_the_blank', 'Ovo je ___ školska torba.', 'moja', '["moj", "moja", "moje", "moji"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '8974e875-8ce8-59eb-97af-be48f4d054d1', 'multiple_choice', 'Що означає «ići u školu»?', 'ходити до школи', '["пісенька; віршик", "малювання (урок)", "домашнє завдання", "ходити до школи"]'::jsonb, 'A0', 2, 'PUBLISHED', 'ići u školu', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '8aeedf7a-2256-5a8a-8148-895d67ccfe8e', 'multiple_choice', 'Що означає «čitanka»?', 'читанка', '["ходити до школи", "читанка", "шкільний рюкзак, портфель", "шкільне подвір’я"]'::jsonb, 'A0', 3, 'PUBLISHED', 'čitanka', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '4bba826a-1594-500a-9ab1-74654692e561', 'multiple_choice', 'Що означає «školarac»?', 'школяр', '["школяр", "шкільний рюкзак, портфель", "шкільне подвір’я", "читанка"]'::jsonb, 'A0', 4, 'PUBLISHED', 'školarac', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '2138aa95-0215-51d9-a211-fcb13d8cebd1', 'multiple_choice', 'Як хорватською «канікули; свята»?', 'praznici', '["crtati", "bojiti", "školsko dvorište", "praznici"]'::jsonb, 'A0', 5, 'PUBLISHED', 'praznici', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '9deb1bbf-fabe-5b24-8d46-e8fb5880ce78', 'multiple_choice', 'Як хорватською «першокласник»?', 'prvašić', '["crtati", "školsko dvorište", "bojiti", "prvašić"]'::jsonb, 'A0', 6, 'PUBLISHED', 'prvašić', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '2b366239-62de-5c7a-94eb-7f299f01d630', 'type_answer', 'Напишіть хорватською: «малювати»', 'crtati', null, 'A0', 7, 'PUBLISHED', 'crtati', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '58ba0cf5-bd55-5365-90aa-04b011bf528e', 'type_answer', 'Напишіть хорватською: «розмальовувати; фарбувати»', 'bojiti', null, 'A0', 8, 'PUBLISHED', 'bojiti', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '516f2b19-c58a-505d-8235-6e7c91e218e3', 'type_answer', 'Напишіть хорватською: «пісенька; віршик»', 'pjesmica', null, 'A0', 9, 'PUBLISHED', 'pjesmica', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'bd8cc306-a28f-560e-ba24-ffe07ddbf03f', 'sentence_builder', 'Моя дочка ходить до школи.', 'Moja kći ide u školu.', '["kći", "školu.", "Moja", "u", "ide"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '63c75f4b-fdcf-51de-af4f-204835cf6997', 'sentence_builder', 'Ми вчимося читати й писати.', 'Učimo čitati i pisati.', '["i", "čitati", "Učimo", "pisati."]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '12201c66-4df1-556c-a4f6-6b8defbb0276', 'listening', 'Прослухайте і складіть фразу', 'Danas učimo prvo slovo.', '["Danas", "učimo", "slovo.", "prvo"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd2262660-d113-5cfe-bdaf-b09eec6e2cf4', 'listening', 'Прослухайте і складіть фразу', 'Možda je u školi.', '["školi.", "u", "je", "Možda"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'eb54b896-a46c-5944-a70e-741433a7f457', 'speaking', 'Що тобі задали?', 'Što imaš za zadaću?', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '01d578fa-aca2-537e-a8ca-1a71deeb4acd', 'speaking', 'Де твій пенал?', 'Gdje je tvoja pernica?', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, 'c537c5a9-8398-56ad-975f-349994866261', 'write_message', 'Сьогодні ви хочете забрати дитину зі школи раніше. Напишіть учительці: хто ваша дитина, о котрій ви прийдете й чому.', 'Dobar dan! Ja sam Darja, Maksimova mama. Danas dolazim po dijete u jedanaest sati. Imamo termin. Hvala!', 'A0', 'PUBLISHED', '{"situation_ua": "Сьогодні ви хочете забрати дитину зі школи раніше. Напишіть учительці: хто ваша дитина, о котрій ви прийдете й чому.", "points": [{"ua": "хто ваша дитина", "keys": [["sin"], ["kći"], ["kćer"], ["mama"], ["majka"], ["tata"], ["otac"], ["dijete"]]}, {"ua": "о котрій", "keys": [["sat"], ["podne"], ["deset"], ["jedanaest"], ["dvanaest"], ["jedan="], ["dva="], ["10"], ["11"], ["12"], ["13"]]}, {"ua": "чому", "keys": [["termin"], ["bolest"], ["bolesn"], ["boli"], ["nije dobro"], ["jer"], ["zato"], ["idemo"], ["moramo"], ["liječnik"]]}], "hints": ["moj sin", "dolazim po dijete", "u jedanaest sati", "imamo termin"], "models": ["Dobar dan! Ja sam Darja, Maksimova mama. Danas dolazim po dijete u jedanaest sati. Imamo termin. Hvala!", "Dobro jutro! Moja kći Ana danas nije dobro. Dolazim po dijete u deset sati."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', 'c537c5a9-8398-56ad-975f-349994866261', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, 'b1d68128-4a9a-5a52-97f0-113c89ef5ba3', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Так, це пише вчителька Ана. Канікули починаються в п’ятницю, а знову до школи — 11 січня. Ще вона вітає з Новим роком.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Це вчителька написала батькам? З якого дня канікули і коли знову до школи?", "direction": "hr_ua", "points": [{"ua": "канікули з п’ятниці", "keys": [["канікул", "п’ятниц"]]}, {"ua": "до школи — 11 січня", "keys": [["11", "січ"], ["одинадцят", "січ"]]}], "hints": [], "models": ["Так, це пише вчителька Ана. Канікули починаються в п’ятницю, а знову до школи — 11 січня. Ще вона вітає з Новим роком."], "source_hr": "Dragi roditelji!\nPraznici počinju u petak.\nPrvi dan škole je 11. siječnja.\nSretna Nova godina!\nUčiteljica Ana"}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', 'b1d68128-4a9a-5a52-97f0-113c89ef5ba3', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('f3b44298-b354-5f67-a029-b235c71aea7f', v_lesson, 'Новий першокласник', 'Novi prvašić', 3041, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('9ddb9632-f7dc-5cd2-8cac-804cf86a9283', 'f3b44298-b354-5f67-a029-b235c71aea7f', 'Učiteljica', 'Dobro jutro! Tko je naš novi prvašić?', 'Доброго ранку! Хто наш новий першокласник?', 1);
  perform pg_temp.turn('e0958243-8c77-50f9-9091-288bbf327e2a', 'f3b44298-b354-5f67-a029-b235c71aea7f', 'Darja', 'Ovo je moj sin Maksim.', 'Це мій син Максим.', 2);
  perform pg_temp.turn('43f30dd8-0c02-50e5-8e0a-8ba1d357ca25', 'f3b44298-b354-5f67-a029-b235c71aea7f', 'Učiteljica', 'Drago mi je, Maksime! Imaš li školsku torbu?', 'Дуже приємно, Максиме! У тебе є рюкзак?', 3);
  perform pg_temp.turn('a169a3c6-7f08-5a9d-93ed-8aa7ac0f6f14', 'f3b44298-b354-5f67-a029-b235c71aea7f', 'Maksim', 'Imam. I novu pernicu!', 'Є. І новий пенал!', 4);
  perform pg_temp.turn('b5b5d12c-2cb5-5101-a5cd-fa16c6173d82', 'f3b44298-b354-5f67-a029-b235c71aea7f', 'Učiteljica', 'Super! Danas učimo prvo slovo.', 'Супер! Сьогодні вчимо першу літеру.', 5);
  perform pg_temp.turn('998b41e2-ad7b-5af0-9e01-7578d17225ab', 'f3b44298-b354-5f67-a029-b235c71aea7f', 'Darja', 'U koliko sati mogu doći po dijete?', 'О котрій я можу забрати дитину?', 6);
  perform pg_temp.turn('bac8dc2d-faa4-5f54-b048-103043d5ffc4', 'f3b44298-b354-5f67-a029-b235c71aea7f', 'Učiteljica', 'U podne, u školskom dvorištu.', 'Опівдні, на шкільному подвір’ї.', 7);
  perform pg_temp.turn('12d96db1-5302-5905-93f5-93fe5f1844c7', 'f3b44298-b354-5f67-a029-b235c71aea7f', 'Darja', 'Hvala! Vidimo se, Maksime!', 'Дякую! Побачимося, Максиме!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('906ffa1e-fa22-506b-bf66-b9464f4cd135', v_lesson, 'Що тобі задали?', 'Što imaš za zadaću?', 3042, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('b0203639-15f3-5d3e-8ac8-1634b975b083', '906ffa1e-fa22-506b-bf66-b9464f4cd135', 'Darja', 'Maksime, što imaš za zadaću?', 'Максиме, що тобі задали?', 1);
  perform pg_temp.turn('1db0e83b-69e7-5d86-a7b7-234f62bb1021', '906ffa1e-fa22-506b-bf66-b9464f4cd135', 'Maksim', 'Čitanka, stranica pet. Učim čitati!', 'Читанка, сторінка п’ять. Я вчуся читати!', 2);
  perform pg_temp.turn('6d3b8149-974d-5913-bfd4-69629b9aacad', '906ffa1e-fa22-506b-bf66-b9464f4cd135', 'Darja', 'Odlično! A što je ovo?', 'Чудово! А це що?', 3);
  perform pg_temp.turn('dcbf4126-0971-5f8e-9da4-da6033d7e8e0', '906ffa1e-fa22-506b-bf66-b9464f4cd135', 'Maksim', 'To je za likovni. Crtamo svoju obitelj.', 'Це на малювання. Ми малюємо свою сім’ю.', 4);
  perform pg_temp.turn('ea9279cc-91ce-5f18-a031-3e7d5fac2126', '906ffa1e-fa22-506b-bf66-b9464f4cd135', 'Darja', 'Super! Gdje je tvoja pernica?', 'Супер! Де твій пенал?', 5);
  perform pg_temp.turn('f7adb82e-56f1-5af9-91a3-ac6a0c9f6e3c', '906ffa1e-fa22-506b-bf66-b9464f4cd135', 'Maksim', 'Ne znam. Možda je u školi.', 'Не знаю. Може, у школі.', 6);
  perform pg_temp.turn('06334967-9971-5bed-8571-c2eaab4bd2f5', '906ffa1e-fa22-506b-bf66-b9464f4cd135', 'Darja', 'Nije. Ovdje je, u školskoj torbi.', 'Ні. Він тут, у рюкзаку.', 7);
  perform pg_temp.turn('bef38fc3-a634-5fd9-b551-081c07a175d9', '906ffa1e-fa22-506b-bf66-b9464f4cd135', 'Maksim', 'Hvala, mama! Sada mogu bojiti.', 'Дякую, мамо! Тепер можу розмальовувати.', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Навчання 5: Питаю і вчуся сам — 22 слів
do $$
declare
  v_lesson constant uuid := 'af09d9ee-66b2-5b3b-af51-95176da0031f';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Питальні слова' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Питальні слова»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '9e901671-ff6b-5466-b890-e10caf4295cd', 'A0', 'Навчання 5: Питаю і вчуся сам', 'Učenje 5: Pitam i učim sam', '["Запитати, що означає слово і як воно вимовляється", "Попросити приклад чи виправлення", "Сказати, що вам зрозуміло, а що ні"]'::jsonb, 15, 'PUBLISHED', 5);
  v_pos := pg_temp.word(v_lesson, 'glagol', v_pos);
  v_pos := pg_temp.word(v_lesson, 'imenica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'jednina', v_pos);
  v_pos := pg_temp.word(v_lesson, 'množina', v_pos);
  v_pos := pg_temp.word(v_lesson, 'točka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zarez', v_pos);
  v_pos := pg_temp.word(v_lesson, 'imam pitanje', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kako se izgovara', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kako se čita', v_pos);
  v_pos := pg_temp.word(v_lesson, 'je li ovo točno', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nije mi jasno', v_pos);
  v_pos := pg_temp.word(v_lesson, 'jasno mi je', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ispravite me', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ponavljati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prevesti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'lako', v_pos);
  v_pos := pg_temp.word(v_lesson, 'isto', v_pos);
  v_pos := pg_temp.word(v_lesson, 'rečenica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'rječnik', v_pos);
  v_pos := pg_temp.word(v_lesson, 'tekst', v_pos);
  v_pos := pg_temp.word(v_lesson, 'primjer', v_pos);
  v_pos := pg_temp.word(v_lesson, 'značenje', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a78657cd-89b3-5929-a668-947e51258970', 'fill_in_the_blank', '___ se izgovara ova riječ?', 'Kako', '["Kamo", "Koliko", "Kako", "Tko"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b0e78eb7-3570-532b-b252-e96a91f2d9de', 'multiple_choice', 'Що означає «primjer»?', 'приклад', '["приклад", "у мене є запитання", "текст", "повторювати"]'::jsonb, 'A0', 2, 'PUBLISHED', 'primjer', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '16761858-87e3-53e7-ba6a-1193b834fdc8', 'multiple_choice', 'Що означає «jasno mi je»?', 'мені зрозуміло', '["значення", "як це вимовляється", "як це читається", "мені зрозуміло"]'::jsonb, 'A0', 3, 'PUBLISHED', 'jasno mi je', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cbc3ec47-bbc8-5d19-9de3-c0e370e87550', 'multiple_choice', 'Що означає «imam pitanje»?', 'у мене є запитання', '["у мене є запитання", "перекласти", "як це читається", "приклад"]'::jsonb, 'A0', 4, 'PUBLISHED', 'imam pitanje', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd6ae07d7-98ce-56aa-8968-b4dd72378de4', 'multiple_choice', 'Як хорватською «дієслово»?', 'glagol', '["značenje", "nije mi jasno", "kako se izgovara", "glagol"]'::jsonb, 'A0', 5, 'PUBLISHED', 'glagol', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c3b64733-54c7-5249-acee-3877f5e43bc6', 'multiple_choice', 'Як хорватською «перекласти»?', 'prevesti', '["zarez", "prevesti", "primjer", "značenje"]'::jsonb, 'A0', 6, 'PUBLISHED', 'prevesti', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '547d9a5f-3ac7-5903-b239-6fe70bdb80c2', 'type_answer', 'Напишіть хорватською: «словник»', 'rječnik', null, 'A0', 7, 'PUBLISHED', 'rječnik', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '39bbaade-3c70-55f3-9e67-726c3a19411f', 'type_answer', 'Напишіть хорватською: «значення»', 'značenje', null, 'A0', 8, 'PUBLISHED', 'značenje', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c13249b1-fc52-5023-b5ca-3a959e1ed1d2', 'type_answer', 'Напишіть хорватською: «однина»', 'jednina', null, 'A0', 9, 'PUBLISHED', 'jednina', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '1e0f4dba-932b-55f9-9070-2bd9178e7e98', 'sentence_builder', 'Що означає це слово?', 'Što znači ova riječ?', '["ova", "znači", "riječ?", "Što"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '32c0a464-4dd9-5d6f-8f29-dcb1a432b39a', 'sentence_builder', 'Виправте мене, будь ласка.', 'Ispravite me, molim vas.', '["me,", "Ispravite", "molim", "vas."]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ecda81dc-f6c6-50a9-ae0a-85919e87bd20', 'listening', 'Прослухайте і складіть фразу', 'Možete li dati primjer?', '["dati", "primjer?", "Možete", "li"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '34884593-80c0-5b02-b701-61babe2e938f', 'listening', 'Прослухайте і складіть фразу', 'Točka je na kraju rečenice.', '["je", "Točka", "rečenice.", "kraju", "na"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '83d83fcc-773e-5282-92c9-c967667bef6b', 'speaking', 'Як вимовляється це слово?', 'Kako se izgovara ova riječ?', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a540a01b-430c-5b58-a661-ee276ba06bb7', 'speaking', 'Тепер мені зрозуміло.', 'Sada mi je jasno.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '59cfb2f6-d3a6-5751-92d7-cc049bbdd9ed', 'write_message', 'Ви робите домашнє завдання, але щось незрозуміло. Напишіть викладачці: що саме (слово, вправа чи речення), і попросіть приклад або пояснення.', 'Dobar dan! Nije mi jasna vježba tri. Možete li dati primjer? Hvala!', 'A0', 'PUBLISHED', '{"situation_ua": "Ви робите домашнє завдання, але щось незрозуміло. Напишіть викладачці: що саме (слово, вправа чи речення), і попросіть приклад або пояснення.", "points": [{"ua": "вам не зрозуміло", "keys": [["nije mi jasn"], ["ne razumijem"], ["ne znam"]]}, {"ua": "що саме", "keys": [["riječ"], ["vježb"], ["rečenic"], ["zadać"], ["zadat"], ["tekst"], ["pitanj"]]}, {"ua": "попросіть пояснити", "keys": [["možete li"], ["napišite"], ["objasni"], ["primjer"]]}], "hints": ["imam pitanje", "ne razumijem", "ova rečenica", "možete li dati primjer"], "models": ["Dobar dan! Nije mi jasna vježba tri. Možete li dati primjer? Hvala!", "Dobra večer! Ne razumijem zadnju rečenicu. Što znači riječ zarez? Napišite mi primjer, molim vas."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '59cfb2f6-d3a6-5751-92d7-cc049bbdd9ed', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '3a631d56-9133-575a-9afa-022db79414d3', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Викладачка хвалить Дашу, але просить виправити дві речі: у кінці речення немає крапки і потрібна множина — «дві кішки». Решта правильна.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Це викладачка перевірила Дашине завдання? Які там помилки?", "direction": "hr_ua", "points": [{"ua": "немає крапки", "keys": [["крапк"]]}, {"ua": "потрібна множина", "keys": [["множин"]]}, {"ua": "решта правильна", "keys": [["решт"], ["інше"], ["усе", "правильн"], ["все", "правильн"]]}], "hints": [], "models": ["Викладачка хвалить Дашу, але просить виправити дві речі: у кінці речення немає крапки і потрібна множина — «дві кішки». Решта правильна."], "source_hr": "Bravo, Dašo!\nIspravite dvije stvari:\n1. Na kraju rečenice nema točke.\n2. Treba množina: dvije mačke.\nSve drugo je točno."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '3a631d56-9133-575a-9afa-022db79414d3', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('d552ef99-e90b-5868-89aa-5874fb80a4a1', v_lesson, 'Складне слово', 'Teška riječ', 3051, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('745885f9-8eae-59be-9b36-e2c18c72a427', 'd552ef99-e90b-5868-89aa-5874fb80a4a1', 'Daša', 'Oprostite, imam pitanje. Kako se izgovara ova riječ?', 'Вибачте, у мене є запитання. Як вимовляється це слово?', 1);
  perform pg_temp.turn('d219879b-3cf9-5ab7-b6c6-f805ddb53a38', 'd552ef99-e90b-5868-89aa-5874fb80a4a1', 'Nastavnica', 'Ljubav. Ponovite, molim vas.', '«Ljubav». Повторіть, будь ласка.', 2);
  perform pg_temp.turn('d411d0c0-9c6e-54fa-ba8f-e24a17706554', 'd552ef99-e90b-5868-89aa-5874fb80a4a1', 'Daša', 'Ljubav. Je li ovo točno?', '«Ljubav». Це правильно?', 3);
  perform pg_temp.turn('e6d64cbf-3798-52ef-a4bb-5ad4ff5310e9', 'd552ef99-e90b-5868-89aa-5874fb80a4a1', 'Nastavnica', 'Točno! Znate li značenje?', 'Правильно! Ви знаєте значення?', 4);
  perform pg_temp.turn('fd6879f5-fd39-5abd-b8b6-499d30f29986', 'd552ef99-e90b-5868-89aa-5874fb80a4a1', 'Daša', 'Ne znam. Možete li dati primjer?', 'Не знаю. Можете навести приклад?', 5);
  perform pg_temp.turn('4e10f7c4-d5db-5ae8-90cd-1a5f3f00827e', 'd552ef99-e90b-5868-89aa-5874fb80a4a1', 'Nastavnica', 'Naravno: „Moja obitelj je moja ljubav.”', 'Звичайно: «Моя сім’я — моя любов».', 6);
  perform pg_temp.turn('e9e85e2e-2320-5feb-9372-844e890a94c0', 'd552ef99-e90b-5868-89aa-5874fb80a4a1', 'Daša', 'Sada mi je jasno. Hvala!', 'Тепер мені зрозуміло. Дякую!', 7);
  perform pg_temp.turn('7e219711-d5cb-5f65-add7-62415938dc11', 'd552ef99-e90b-5868-89aa-5874fb80a4a1', 'Nastavnica', 'Nema na čemu. Vidimo se u srijedu!', 'Нема за що. Побачимося в середу!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('fad634b2-558f-53b0-a7d3-b1c7ac0cb656', v_lesson, 'Однина чи множина?', 'Jednina ili množina?', 3052, 'A0', 'education', 'PUBLISHED', 'claude_curriculum_a0_study');
  perform pg_temp.turn('c924669e-cd25-53c5-8653-7451bc72a6a2', 'fad634b2-558f-53b0-a7d3-b1c7ac0cb656', 'Elena', 'Dašo, je li „knjige” jednina ili množina?', 'Дашо, «knjige» — це однина чи множина?', 1);
  perform pg_temp.turn('05e7beaf-f195-5fd0-9523-2180ba6ff8c2', 'fad634b2-558f-53b0-a7d3-b1c7ac0cb656', 'Daša', 'Množina. Jednina je „knjiga”.', 'Множина. Однина — «knjiga».', 2);
  perform pg_temp.turn('9f40c791-6612-546c-bb80-39ed50b10c2a', 'fad634b2-558f-53b0-a7d3-b1c7ac0cb656', 'Elena', 'Jasno mi je. A „čitati”? Je li to imenica?', 'Зрозуміло. А «čitati»? Це іменник?', 3);
  perform pg_temp.turn('ad9ca25d-8a93-54b7-9f58-80c16f921045', 'fad634b2-558f-53b0-a7d3-b1c7ac0cb656', 'Daša', 'Nije, to je glagol. To je lako!', 'Ні, це дієслово. Це легко!', 4);
  perform pg_temp.turn('c5f03996-1f25-5f10-9444-633f2fec84d0', 'fad634b2-558f-53b0-a7d3-b1c7ac0cb656', 'Elena', 'A što je zarez? Je li to isto što i točka?', 'А що таке «zarez»? Це те саме, що й крапка?', 5);
  perform pg_temp.turn('33e1ef27-5085-592f-87b0-e46eafd50df7', 'fad634b2-558f-53b0-a7d3-b1c7ac0cb656', 'Daša', 'Nije isto. Točka je na kraju rečenice.', 'Не те саме. Крапка — у кінці речення.', 6);
  perform pg_temp.turn('eb3e566a-25f0-5da2-a431-e1384b164a5d', 'fad634b2-558f-53b0-a7d3-b1c7ac0cb656', 'Elena', 'Super! Imaš li rječnik?', 'Супер! У тебе є словник?', 7);
  perform pg_temp.turn('5ac7fca2-5bd5-596d-a02d-6b5eec0bd72b', 'fad634b2-558f-53b0-a7d3-b1c7ac0cb656', 'Daša', 'Imam, na mobitelu.', 'Є, у телефоні.', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- 4. Фрази для «Ситуацій» → «Навчання» (12)
insert into public.phrases (id, text_hr, normalized, ukrainian_translation, cefr, situation, phrase_type, examples, status, source,
                            register, regionality, usage_tags, published_at)
select x.id, x.text_hr, x.normalized, x.ua, 'A0', 'education', x.phrase_type, '[]'::jsonb, 'PUBLISHED', 'claude_curriculum_a0_study', 'standard', 'general', '{}', now()
  from jsonb_to_recordset('[{"id": "141cd81e-e13c-5b67-83ce-c283aa550417", "text_hr": "Imate li tečaj za početnike?", "normalized": "imate li tecaj za pocetnike?", "ua": "У вас є курс для початківців?", "phrase_type": "question"}, {"id": "71a49cdb-2346-5f21-8727-2df8910a01b8", "text_hr": "Imate li slobodnih mjesta?", "normalized": "imate li slobodnih mjesta?", "ua": "У вас є вільні місця?", "phrase_type": "question"}, {"id": "6a9de27f-f4bd-5f3f-b5b4-4f9e528858e7", "text_hr": "Koliko traje tečaj?", "normalized": "koliko traje tecaj?", "ua": "Скільки триває курс?", "phrase_type": "question"}, {"id": "f7073928-f7dc-5ef7-864e-b380407080ce", "text_hr": "Počinjem od nule.", "normalized": "pocinjem od nule.", "ua": "Я починаю з нуля.", "phrase_type": "phrase"}, {"id": "d337eee9-db02-58d2-9eed-6ebeb734a03f", "text_hr": "Na kojoj smo stranici?", "normalized": "na kojoj smo stranici?", "ua": "На якій ми сторінці?", "phrase_type": "question"}, {"id": "8c78c001-45a9-56cd-aef1-ab9280ad4eb2", "text_hr": "Što znači ova riječ?", "normalized": "sto znaci ova rijec?", "ua": "Що означає це слово?", "phrase_type": "question"}, {"id": "86dcfaf7-04c3-5877-9337-282d25b1ac0d", "text_hr": "Kako se to izgovara?", "normalized": "kako se to izgovara?", "ua": "Як це вимовляється?", "phrase_type": "question"}, {"id": "d1b43afe-59c2-589d-96cc-8838640f4914", "text_hr": "Ispravite me, molim vas.", "normalized": "ispravite me, molim vas.", "ua": "Виправте мене, будь ласка.", "phrase_type": "phrase"}, {"id": "e14caeb7-07b6-56c9-aacb-99aac1d0abba", "text_hr": "Možete li to napisati na ploču?", "normalized": "mozete li to napisati na plocu?", "ua": "Можете написати це на дошці?", "phrase_type": "question"}, {"id": "6559b459-e7ee-56a5-97f0-3151ca03fc15", "text_hr": "Oprostite što kasnim.", "normalized": "oprostite sto kasnim.", "ua": "Вибачте за запізнення.", "phrase_type": "phrase"}, {"id": "9dc7fa5d-613b-5796-a0f9-83246e443b68", "text_hr": "Što imamo za zadaću?", "normalized": "sto imamo za zadacu?", "ua": "Що нам задали додому?", "phrase_type": "question"}, {"id": "4a583dd9-86af-50e9-9e22-9af94cb5bef4", "text_hr": "Dolazim po dijete u tri.", "normalized": "dolazim po dijete u tri.", "ua": "Я прийду по дитину о третій.", "phrase_type": "phrase"}]'::jsonb) as x(id uuid, text_hr text, normalized text, ua text, phrase_type text)
on conflict do nothing;

-- 5. Тексти для читання (2)
insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)
values ('RD-A0-025', 'A0', 'ad', 'education', 13, 'Оголошення школи мов', 'Oglas škole stranih jezika',
        'ŠKOLA STRANIH JEZIKA
Tečaj hrvatskog za početnike
Večernja grupa: utorkom i četvrtkom, 18 – 20 sati
Jutarnja grupa: subotom, 10 – 13 sati
Tečaj traje tri mjeseca.
Upis do 15. rujna. Imamo još pet slobodnih mjesta!',
        'ШКОЛА ІНОЗЕМНИХ МОВ
Курс хорватської для початківців
Вечірня група: щовівторка й щочетверга, 18:00–20:00
Ранкова група: щосуботи, 10:00–13:00
Курс триває три місяці.
Запис до 15 вересня. Маємо ще п’ять вільних місць!',
        '[{"form": "škola", "lemma": "škola stranih jezika", "ua": "школа іноземних мов", "lesson": true, "pos": "сталий вираз", "gram": "частина назви «škola stranih jezika»"}, {"form": "stranih", "lemma": "škola stranih jezika", "ua": "школа іноземних мов", "lesson": true, "pos": "сталий вираз", "gram": "частина назви «škola stranih jezika»"}, {"form": "jezika", "lemma": "jezik", "ua": "мова", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "родовий відмінок (кого? чого?), множина"}, {"form": "tečaj", "lemma": "tečaj", "ua": "курс", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "hrvatskog", "lemma": "hrvatski", "ua": "хорватська (мова); хорватський", "lesson": true, "pos": "прикметник", "gram": "родовий відмінок: курс (чого?) хорватської"}, {"form": "za", "lemma": "za", "ua": "для", "lesson": false, "pos": "прийменник + знахідний відмінок"}, {"form": "početnike", "lemma": "početnik", "ua": "початківець", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "знахідний відмінок (кого? що?), множина"}, {"form": "večernja", "lemma": "večernja grupa", "ua": "вечірня група", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «večernja grupa»"}, {"form": "grupa", "lemma": "grupa", "ua": "група", "lesson": true, "pos": "іменник, жіночий рід"}, {"form": "utorkom", "lemma": "utorak", "ua": "вівторок", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "орудний відмінок — «щовівторка»"}, {"form": "i", "lemma": "i", "ua": "і; та", "lesson": false, "pos": "сполучник"}, {"form": "četvrtkom", "lemma": "četvrtak", "ua": "четвер", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "орудний відмінок — «щочетверга»"}, {"form": "sati", "lemma": "sat", "ua": "година", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "родовий відмінок, множина (після числа)"}, {"form": "jutarnja", "lemma": "jutarnji", "ua": "ранковий", "lesson": false, "pos": "прикметник", "gram": "жіночий рід, однина"}, {"form": "subotom", "lemma": "subotom", "ua": "щосуботи", "lesson": true, "pos": "прислівник"}, {"form": "traje", "lemma": "trajati", "ua": "тривати", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: він / вона / воно"}, {"form": "tri", "lemma": "tri", "ua": "три", "lesson": true, "pos": "числівник"}, {"form": "mjeseca", "lemma": "mjesec", "ua": "місяць", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "форма після 2, 3, 4"}, {"form": "upis", "lemma": "upis", "ua": "запис; зарахування", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "do", "lemma": "do", "ua": "до", "lesson": false, "pos": "прийменник + родовий відмінок"}, {"form": "rujna", "lemma": "rujan", "ua": "вересень", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "родовий відмінок (кого? чого?), однина"}, {"form": "imamo", "lemma": "imati", "ua": "мати", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: ми"}, {"form": "još", "lemma": "još", "ua": "ще", "lesson": true, "pos": "прислівник"}, {"form": "pet", "lemma": "pet", "ua": "п’ять", "lesson": true, "pos": "числівник"}, {"form": "slobodnih", "lemma": "slobodan", "ua": "вільний", "lesson": true, "pos": "прикметник", "gram": "родовий відмінок, множина (після числа)"}, {"form": "mjesta", "lemma": "mjesto", "ua": "місце", "lesson": true, "pos": "іменник, середній рід", "gram": "родовий відмінок, множина (після числа)"}]'::jsonb,
        '[{"question_ua": "Коли заняття вечірньої групи?", "options": ["У вівторок і четвер", "У суботу", "Щодня"], "answer": "У вівторок і четвер"}, {"question_ua": "Скільки триває курс?", "options": ["Три місяці", "П’ять місяців", "Рік"], "answer": "Три місяці"}, {"question_ua": "До якого числа запис?", "options": ["До 15 вересня", "До 10 вересня", "До 18 вересня"], "answer": "До 15 вересня"}]'::jsonb, 29, 0.931, 25, 'PUBLISHED', 'claude_curriculum_a0_study')
on conflict (code) do nothing;
insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)
values ('RD-A0-026', 'A0', 'message', 'education', 13, 'Повідомлення батькам: що взяти завтра', 'Poruka roditeljima: što trebamo sutra',
        'Dragi roditelji!
Sutra imamo likovni i glazbeni.
Djeca trebaju pernicu, bojice i bilježnicu.
Za zadaću učimo pjesmicu na stranici šest.
Dođite po djecu u podne, u školsko dvorište.
Hvala! Učiteljica Ana',
        'Дорогі батьки!
Завтра в нас малювання й музика.
Дітям потрібні пенал, кольорові олівці й зошит.
Додому вчимо віршик на сторінці шість.
Приходьте по дітей опівдні, на шкільне подвір’я.
Дякую! Учителька Ана',
        '[{"form": "dragi", "lemma": "drag", "ua": "дорогий; милий", "lesson": true, "pos": "прикметник", "gram": "називний відмінок, множина (звертання)"}, {"form": "roditelji", "lemma": "roditelji", "ua": "батьки", "lesson": true, "pos": "іменник, множина"}, {"form": "sutra", "lemma": "sutra", "ua": "завтра", "lesson": true, "pos": "прислівник"}, {"form": "imamo", "lemma": "imati", "ua": "мати", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: ми"}, {"form": "likovni", "lemma": "likovni", "ua": "малювання (урок)", "lesson": true, "pos": "іменник, чоловічий рід; розмовна назва уроку"}, {"form": "i", "lemma": "i", "ua": "і; та", "lesson": false, "pos": "сполучник"}, {"form": "glazbeni", "lemma": "glazbeni", "ua": "музика (урок)", "lesson": true, "pos": "іменник, чоловічий рід; розмовна назва уроку"}, {"form": "djeca", "lemma": "djeca", "ua": "діти", "lesson": true, "pos": "іменник, збірний"}, {"form": "trebaju", "lemma": "trebati", "ua": "потребувати; мати потребу", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: вони"}, {"form": "pernicu", "lemma": "pernica", "ua": "пенал", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), однина"}, {"form": "bojice", "lemma": "bojica", "ua": "кольоровий олівець", "lesson": false, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), множина"}, {"form": "bilježnicu", "lemma": "bilježnica", "ua": "зошит", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), однина"}, {"form": "za", "lemma": "za", "ua": "для; на", "lesson": false, "pos": "прийменник + знахідний відмінок", "gram": "«za zadaću» — додому, як домашнє завдання"}, {"form": "zadaću", "lemma": "zadaća", "ua": "домашнє завдання", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), однина"}, {"form": "učimo", "lemma": "učiti", "ua": "вчити; вчитися", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: ми"}, {"form": "pjesmicu", "lemma": "pjesmica", "ua": "пісенька; віршик", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), однина"}, {"form": "na", "lemma": "na", "ua": "на", "lesson": false, "pos": "прийменник + місцевий відмінок — де?"}, {"form": "stranici", "lemma": "stranica", "ua": "сторінка", "lesson": true, "pos": "іменник, жіночий рід", "gram": "місцевий відмінок (де?), однина"}, {"form": "šest", "lemma": "šest", "ua": "шість", "lesson": true, "pos": "числівник"}, {"form": "dođite", "lemma": "doći", "ua": "прийти", "lesson": true, "pos": "дієслово, доконаний вид (що зробити?)", "gram": "наказовий спосіб: ви (прийдіть!)"}, {"form": "po", "lemma": "po", "ua": "по", "lesson": false, "pos": "прийменник + знахідний відмінок", "gram": "«doći po djecu» — прийти по дітей"}, {"form": "djecu", "lemma": "djeca", "ua": "діти", "lesson": true, "pos": "іменник, збірний", "gram": "знахідний відмінок (кого? що?)"}, {"form": "u", "lemma": "u", "ua": "у; в; о", "lesson": false, "pos": "прийменник", "gram": "«u podne» — коли?; «u dvorište» — куди?"}, {"form": "podne", "lemma": "podne", "ua": "полудень", "lesson": true, "pos": "іменник, середній рід"}, {"form": "školsko", "lemma": "školsko dvorište", "ua": "шкільне подвір’я", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «školsko dvorište»"}, {"form": "dvorište", "lemma": "školsko dvorište", "ua": "шкільне подвір’я", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «školsko dvorište»"}, {"form": "hvala", "lemma": "hvala", "ua": "дякую", "lesson": true, "pos": "сталий вираз"}, {"form": "učiteljica", "lemma": "učiteljica", "ua": "учителька", "lesson": true, "pos": "іменник, жіночий рід"}, {"form": "ana", "lemma": "Ana", "ua": "Ана", "lesson": false, "pos": "ім’я"}]'::jsonb,
        '[{"question_ua": "Які уроки завтра?", "options": ["Малювання й музика", "Математика й музика", "Лише малювання"], "answer": "Малювання й музика"}, {"question_ua": "Що взяти, крім пенала й олівців?", "options": ["Зошит", "Читанку", "Книжку"], "answer": "Зошит"}, {"question_ua": "Коли забирати дітей?", "options": ["Опівдні", "О шостій", "Увечері"], "answer": "Опівдні"}]'::jsonb, 31, 0.968, 26, 'PUBLISHED', 'claude_curriculum_a0_study')
on conflict (code) do nothing;

-- Журнал перевірки фраз і текстів
insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
select t.kind, t.id, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.'
  from (select 'phrase' as kind, id from public.phrases where source = 'claude_curriculum_a0_study'
        union all select 'reading_text', id from public.reading_texts where source = 'claude_curriculum_a0_study') t
 where not exists (select 1 from public.content_reviews c where c.entity_id = t.id and c.notes = 'a0_study 20261225: модуль A0.13 «Učenje: prvi koraci» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');

-- Самоперевірка: якщо щось не так — усе відкочується
do $$
declare v_words int; v_new int; v_bad int;
begin
  select count(*) into v_new from public.lexemes where source = 'claude_curriculum_a0_study' and status = 'PUBLISHED';
  select count(*) into v_words from public.lesson_items li join public.lessons l on l.id = li.lesson_id
   where l.unit_id = '9e901671-ff6b-5466-b890-e10caf4295cd' and li.item_type = 'lexeme';
  if v_new <> 77 or v_words <> 106 then raise exception 'Слів: нових %, в уроках % (очікувалось 77 і 106)', v_new, v_words; end if;
  select count(*) into v_bad from public.lessons l where l.unit_id = '9e901671-ff6b-5466-b890-e10caf4295cd'
     and ((select count(*) from public.conversations c where c.lesson_id = l.id and c.status = 'PUBLISHED') <> 2
          or (select count(*) from public.lesson_items li where li.lesson_id = l.id and li.item_type = 'exercise' and li.required) <> 15
          or (select count(*) from public.lesson_items li where li.lesson_id = l.id and li.item_type = 'exercise' and not li.required) <> 2);
  if v_bad > 0 or (select count(*) from public.lessons where unit_id = '9e901671-ff6b-5466-b890-e10caf4295cd' and status = 'PUBLISHED') <> 5 then
    raise exception 'Уроки модуля A0.13: неправильний склад (%)', v_bad;
  end if;
  if (select track from public.modules where id = '6d51f419-b66b-5ee7-afd6-55d04a596f97') <> 'extra' then raise exception 'Модуль A0.13 має бути поза рівнем'; end if;
  if (select count(*) from public.phrases where source = 'claude_curriculum_a0_study') <> 12
     or (select count(*) from public.reading_texts where source = 'claude_curriculum_a0_study') <> 2 then
    raise exception 'Фрази чи тексти: не та кількість (такі вже є з іншим кодом?)';
  end if;
  raise notice 'Готово: 20261225_a0_study_module.sql — уроків 5, слів %, нових %, фраз 12, текстів 2', v_words, v_new;
end $$;

commit;

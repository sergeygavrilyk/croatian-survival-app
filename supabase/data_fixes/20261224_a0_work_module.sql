-- =====================================================================
-- Модуль A0.12 «Posao: prvi dani» (робота: перші дні) — поза рівнем (modules.track = 'extra')
-- Згенеровано: python3 -B scripts/gen_a0_work_module.py (не редагуйте вручну).
--   * 5 уроків «Робота 1…5», 82 нових слів, 12 фраз, 2 тексти, 3 типові помилки.
--   * Модулі рівня, їхні уроки й перевірки не змінюються; нічого не видаляється. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261224_a0_work_module.sql — …».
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

-- 1. Модуль A0.12 — поза рівнем
do $$
begin
  if exists (select 1 from public.modules where id = '154a606b-bef2-55e3-aec7-15327cc2386f') then return; end if;  -- уже створено
  insert into public.modules (id, level_code, title_ua, title_hr, description, order_index, status, track)
  values ('154a606b-bef2-55e3-aec7-15327cc2386f', 'A0', 'Модуль A0.12 — Posao: prvi dani (робота: перші дні)', 'Modul A0.12 — Posao: prvi dani', 'Хто є хто на роботі, речі й інструменти, зміни, запізнення й поломки, прохання керівника.', 12, 'PUBLISHED', 'extra');
  insert into public.units (id, module_id, title_ua, title_hr, objectives, order_index, status)
  values ('428a377c-a102-58d8-b037-e20861d24de3', '154a606b-bef2-55e3-aec7-15327cc2386f', 'Робота: перші дні', 'Posao: prvi dani', '["Познайомитися з колегами", "Зрозуміти свій графік і завдання", "Попередити про запізнення чи поломку"]'::jsonb, 1, 'PUBLISHED');
end $$;

-- 2. Нові слова (82)
insert into public.lexemes (lemma, normalized, language, part_of_speech, cefr, ukrainian_translation, vocabulary_type, forms, examples,
                            register, regionality, usage_tags, status, source)
select t.lemma, t.normalized, 'hr', t.part_of_speech, 'A0', t.ukrainian_translation, t.vocabulary_type, t.forms, t.examples,
       t.register, t.regionality, t.usage_tags, 'PUBLISHED', 'claude_curriculum_a0_work'
  from jsonb_to_recordset('[{"lemma": "šefica", "normalized": "sefica", "ukrainian_translation": "начальниця", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Moja šefica je jako ljubazna."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "direktorica", "normalized": "direktorica", "ukrainian_translation": "директорка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Direktorica danas nije u uredu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pomoćnik", "normalized": "pomocnik", "ukrainian_translation": "помічник", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Kuhar treba pomoćnika u kuhinji."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pomoćnica", "normalized": "pomocnica", "ukrainian_translation": "помічниця", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Daša radi kao pomoćnica u kuhinji."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "radnica", "normalized": "radnica", "ukrainian_translation": "працівниця", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Moja mama je radnica u tvornici."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "vozačica", "normalized": "vozacica", "ukrainian_translation": "водійка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Darja je vozačica autobusa."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pekarica", "normalized": "pekarica", "ukrainian_translation": "пекарка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Pekarica počinje raditi u tri ujutro."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "zaštitar", "normalized": "zastitar", "ukrainian_translation": "охоронець", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Zaštitar stoji na ulazu u banku."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ekipa", "normalized": "ekipa", "ukrainian_translation": "команда; бригада", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Imamo dobru ekipu na poslu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "firma", "normalized": "firma", "ukrainian_translation": "фірма", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Moj brat ima malu firmu."], "register": "informal", "regionality": "general", "usage_tags": []}, {"lemma": "radim kao", "normalized": "radim kao", "ukrainian_translation": "я працюю (ким)", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Radim kao konobarica u Zadru."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "po zanimanju sam", "normalized": "po zanimanju sam", "ukrainian_translation": "за професією я…", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Po zanimanju sam frizer."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "možemo na ti", "normalized": "mozemo na ti", "ukrainian_translation": "можемо на «ти»", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Možemo na ti, ja sam Ivana."], "register": "informal", "regionality": "general", "usage_tags": []}, {"lemma": "nov sam ovdje", "normalized": "nov sam ovdje", "ukrainian_translation": "я тут новий", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nov sam ovdje i još ne znam sve kolege.", "Nova sam ovdje, zovem se Daša."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "dostavljati", "normalized": "dostavljati", "ukrainian_translation": "доставляти", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "ipfv", "pair": "dostaviti"}, "examples": ["Marko dostavlja pizze po gradu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "oprema", "normalized": "oprema", "ukrainian_translation": "спорядження; обладнання", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Oprema za čišćenje je u podrumu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "stroj", "normalized": "stroj", "ukrainian_translation": "машина; верстат", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Ovaj stroj radi dan i noć."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "skener", "normalized": "skener", "ukrainian_translation": "сканер", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Skener čita kodove na kutijama."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "viličar", "normalized": "vilicar", "ukrainian_translation": "вилковий навантажувач", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Viličar vozi robu u skladište."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "paleta", "normalized": "paleta", "ukrainian_translation": "палета; піддон", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Na paleti je trideset kutija."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "vreća", "normalized": "vreca", "ukrainian_translation": "мішок", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Treba nam deset vreća cementa."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "lopata", "normalized": "lopata", "ukrainian_translation": "лопата", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Uzmi lopatu i očisti snijeg."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "četka", "normalized": "cetka", "ukrainian_translation": "щітка", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Ovom četkom čistimo pod."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "spužva", "normalized": "spuzva", "ukrainian_translation": "губка (для миття)", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Operi čaše mekom spužvom."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "sredstvo za čišćenje", "normalized": "sredstvo za ciscenje", "ukrainian_translation": "засіб для чищення", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "n"}, "examples": ["Stavi malo sredstva za čišćenje u vodu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "radne rukavice", "normalized": "radne rukavice", "ukrainian_translation": "робочі рукавиці", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f_pl"}, "examples": ["Radne rukavice su u prvoj ladici."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "radne cipele", "normalized": "radne cipele", "ukrainian_translation": "робоче взуття", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f_pl"}, "examples": ["Na gradilištu su obvezne radne cipele."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pregača", "normalized": "pregaca", "ukrainian_translation": "фартух", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["Kuhar nosi bijelu pregaču."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "bedž", "normalized": "bedz", "ukrainian_translation": "бейдж", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "m"}, "examples": ["Na bedžu piše moje ime."], "register": "standard", "regionality": "general", "usage_tags": ["anglicism"]}, {"lemma": "treba mi", "normalized": "treba mi", "ukrainian_translation": "мені потрібно", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Treba mi nova krpa.", "Trebaju mi tri vreće."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "koliko komada", "normalized": "koliko komada", "ukrainian_translation": "скільки штук", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Koliko komada trebate?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "noćna smjena", "normalized": "nocna smjena", "ukrainian_translation": "нічна зміна", "part_of_speech": "phrase", "vocabulary_type": "chunk", "forms": {"gender": "f"}, "examples": ["Medicinska sestra danas ima noćnu smjenu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "na posao", "normalized": "na posao", "ukrainian_translation": "на роботу (куди?)", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Idem na posao autobusom."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "na poslu", "normalized": "na poslu", "ukrainian_translation": "на роботі (де?)", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Danas sam na poslu do šest."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "s posla", "normalized": "s posla", "ukrainian_translation": "з роботи (звідки?)", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Vraćam se s posla oko pet."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ići kući", "normalized": "ici kuci", "ukrainian_translation": "іти додому", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Kasno je, moramo ići kući."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "počinjem u", "normalized": "pocinjem u", "ukrainian_translation": "я починаю о…", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Sutra počinjem u sedam ujutro."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "završavam u", "normalized": "zavrsavam u", "ukrainian_translation": "я закінчую о…", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Danas završavam u četiri."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "imam slobodno", "normalized": "imam slobodno", "ukrainian_translation": "у мене вихідний", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["U nedjelju imam slobodno."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "na pauzi", "normalized": "na pauzi", "ukrainian_translation": "на перерві", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Kolegica je na pauzi, vraća se za deset minuta."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kantina", "normalized": "kantina", "ukrainian_translation": "їдальня (для працівників)", "part_of_speech": "noun", "vocabulary_type": "core", "forms": {"gender": "f"}, "examples": ["U podne jedemo u kantini."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pola sata", "normalized": "pola sata", "ukrainian_translation": "пів години", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Pauza traje pola sata."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "cijeli dan", "normalized": "cijeli dan", "ukrainian_translation": "весь день", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Subotom radim cijeli dan."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ranije", "normalized": "ranije", "ukrainian_translation": "раніше", "part_of_speech": "adverb", "vocabulary_type": "core", "forms": {}, "examples": ["Mogu li danas završiti ranije?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "dvokratno", "normalized": "dvokratno", "ukrainian_translation": "з довгою перервою посеред дня (графік)", "part_of_speech": "adverb", "vocabulary_type": "core", "forms": {}, "examples": ["Konobari ljeti često rade dvokratno."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "zamijeniti smjenu", "normalized": "zamijeniti smjenu", "ukrainian_translation": "помінятися зміною", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Možeš li zamijeniti smjenu sa mnom?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "po satu", "normalized": "po satu", "ukrainian_translation": "за годину (оплата)", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Plaća je osam eura po satu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kasnim na posao", "normalized": "kasnim na posao", "ukrainian_translation": "я запізнююся на роботу", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Danas opet kasnim na posao."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "na putu sam", "normalized": "na putu sam", "ukrainian_translation": "я вже їду", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Na putu sam, stižem za pet minuta."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ne mogu doći", "normalized": "ne mogu doci", "ukrainian_translation": "я не можу прийти", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Sutra ne mogu doći, dijete mi je bolesno."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "danas ne radim", "normalized": "danas ne radim", "ukrainian_translation": "сьогодні я не працюю", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Danas ne radim, imam slobodan dan."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nisam dobro", "normalized": "nisam dobro", "ukrainian_translation": "мені недобре", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nisam dobro, boli me glava."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "trebam slobodan dan", "normalized": "trebam slobodan dan", "ukrainian_translation": "мені потрібен вихідний", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Trebam slobodan dan u petak."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pokvarilo se", "normalized": "pokvarilo se", "ukrainian_translation": "зламалося (не працює)", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nešto se pokvarilo, stroj ne radi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "razbiti", "normalized": "razbiti", "ukrainian_translation": "розбити", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "razbijati"}, "examples": ["Oprostite, razbila sam čašu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pogriješiti", "normalized": "pogrijesiti", "ukrainian_translation": "помилитися", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "griješiti"}, "examples": ["Oprostite, pogriješio sam."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "zaboravio sam", "normalized": "zaboravio sam", "ukrainian_translation": "я забув", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Zaboravio sam ključeve kod kuće.", "Zaboravila sam bedž u autu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nisam siguran", "normalized": "nisam siguran", "ukrainian_translation": "я не впевнений", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nisam siguran gdje je alat.", "Nisam sigurna kada počinjem."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pokažite mi", "normalized": "pokazite mi", "ukrainian_translation": "покажіть мені", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Pokažite mi, molim vas, gdje je skladište."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "objasnite mi", "normalized": "objasnite mi", "ukrainian_translation": "поясніть мені", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Objasnite mi to još jednom, molim vas."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kako se ovo radi", "normalized": "kako se ovo radi", "ukrainian_translation": "як це робиться", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Ne znam kako se ovo radi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nema veze", "normalized": "nema veze", "ukrainian_translation": "нічого страшного", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nema veze, svi ponekad kasne."], "register": "informal", "regionality": "general", "usage_tags": []}, {"lemma": "drugi put", "normalized": "drugi put", "ukrainian_translation": "іншим разом; удруге", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Drugi put pitaj kolegicu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "porezati se", "normalized": "porezati se", "ukrainian_translation": "порізатися", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv"}, "examples": ["Kuhar se porezao nožem."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "opeći se", "normalized": "opeci se", "ukrainian_translation": "обпектися", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv"}, "examples": ["Pazi, možeš se opeći!"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "što trebam raditi", "normalized": "sto trebam raditi", "ukrainian_translation": "що мені робити", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Dobro jutro, šefe, što trebam raditi?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "kamo s ovim", "normalized": "kamo s ovim", "ukrainian_translation": "куди це", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Kamo s ovim? Kutija je puna."], "register": "informal", "regionality": "general", "usage_tags": []}, {"lemma": "mogu li pomoći", "normalized": "mogu li pomoci", "ukrainian_translation": "чи можу я допомогти", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Imate puno posla, mogu li pomoći?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pomozite mi", "normalized": "pomozite mi", "ukrainian_translation": "допоможіть мені", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Pomozite mi, ova kutija je teška."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "dođite", "normalized": "dodite", "ukrainian_translation": "підійдіть; приходьте", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Dođite sutra u osam."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pričekajte", "normalized": "pricekajte", "ukrainian_translation": "зачекайте", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Pričekajte minutu, molim vas."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pogledajte", "normalized": "pogledajte", "ukrainian_translation": "подивіться", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Pogledajte, stroj opet ne radi."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "nemojte", "normalized": "nemojte", "ukrainian_translation": "не треба; не робіть", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Nemojte to dirati, vruće je!"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "ovako", "normalized": "ovako", "ukrainian_translation": "ось так", "part_of_speech": "adverb", "vocabulary_type": "core", "forms": {}, "examples": ["Gledajte, to se radi ovako."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "još malo", "normalized": "jos malo", "ukrainian_translation": "ще трохи", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Još malo i gotovi smo."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "odmah dolazim", "normalized": "odmah dolazim", "ukrainian_translation": "зараз прийду", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Samo trenutak, odmah dolazim!"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "gotovo je", "normalized": "gotovo je", "ukrainian_translation": "готово", "part_of_speech": "phrase", "vocabulary_type": "formulaic", "forms": {}, "examples": ["Gotovo je, možemo na pauzu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "pomesti", "normalized": "pomesti", "ukrainian_translation": "підмести", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "mesti"}, "examples": ["Navečer treba pomesti skladište."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "složiti", "normalized": "sloziti", "ukrainian_translation": "скласти (рівно, на місце)", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "slagati"}, "examples": ["Molim te, složi kutije na policu."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "isprazniti", "normalized": "isprazniti", "ukrainian_translation": "спорожнити", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "prazniti"}, "examples": ["Možeš li isprazniti kantu?"], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "gurati", "normalized": "gurati", "ukrainian_translation": "штовхати", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "ipfv", "pair": "gurnuti"}, "examples": ["Daša gura kolica u skladište."], "register": "standard", "regionality": "general", "usage_tags": []}, {"lemma": "spustiti", "normalized": "spustiti", "ukrainian_translation": "опустити; спустити", "part_of_speech": "verb", "vocabulary_type": "core", "forms": {"aspect": "pfv", "pair": "spuštati"}, "examples": ["Spustite vreću na pod, molim."], "register": "standard", "regionality": "general", "usage_tags": []}]'::jsonb)
    as t(lemma text, normalized text, ukrainian_translation text, part_of_speech text, vocabulary_type text, forms jsonb, examples jsonb,
         register text, regionality text, usage_tags text[])
 where not exists (select 1 from public.lexemes x where lower(x.lemma) = lower(t.lemma))
on conflict do nothing;

-- 2а. Слова словника: точніший переклад і приклад (6); рівень A0 — словам, які вперше вчать у цьому модулі (8)
do $$
declare r record; v public.lexemes%rowtype; v_examples jsonb; v_cefr text;
begin
  for r in select x.id, f.ua, f.ex, lower(x.lemma) in ('evo', 'kanta', 'baciti', 'brisati', 'blagajnik', 'radionica', 'mušterija', 'papirnati ručnik') as first_here
             from public.lexemes x left join jsonb_to_recordset('[{"lemma": "kolica", "ua": "візок", "ex": "Stavi kutije na kolica."}, {"lemma": "jutarnja smjena", "ua": "ранкова зміна", "ex": null}, {"lemma": "popodnevna smjena", "ua": "післяобідня зміна", "ex": null}, {"lemma": "kaciga", "ua": "шолом; каска", "ex": null}, {"lemma": "baciti", "ua": "кинути; викинути", "ex": null}, {"lemma": "brisati", "ua": "витирати; видаляти", "ex": "Konobarica briše stolove."}]'::jsonb) as f(lemma text, ua text, ex text) on f.lemma = lower(x.lemma)
            where x.status = 'PUBLISHED' and (f.lemma is not null or lower(x.lemma) in ('evo', 'kanta', 'baciti', 'brisati', 'blagajnik', 'radionica', 'mušterija', 'papirnati ručnik')) loop
    select * into v from public.lexemes where id = r.id;
    v_examples := case when r.ex is null or v.examples ? r.ex then v.examples else v.examples || to_jsonb(r.ex) end;
    v_cefr := case when r.first_here then 'A0' else v.cefr end;
    if coalesce(r.ua, v.ukrainian_translation) = v.ukrainian_translation and v_examples = v.examples and v_cefr is not distinct from v.cefr then continue; end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', v.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = v.id), 0) + 1,
            to_jsonb(v), 'a0_work: переклад, приклад чи рівень слова для модуля A0.12 — стара версія');
    update public.lexemes set ukrainian_translation = coalesce(r.ua, ukrainian_translation), examples = v_examples, cefr = v_cefr,
           version = version + 1 where id = v.id;
  end loop;
end $$;

-- 3. Уроки
-- Робота 1: Хто є хто на роботі — 24 слів
do $$
declare
  v_lesson constant uuid := '82089781-6b7d-5f39-8d27-e26f2ec47703';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Теперішній час: radim, radiš, radi' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Теперішній час: radim, radiš, radi»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '428a377c-a102-58d8-b037-e20861d24de3', 'A0', 'Робота 1: Хто є хто на роботі', 'Posao 1: Tko je tko na poslu', '["Сказати, ким ви працюєте і що ви тут нові", "Запитати, хто начальник", "Перейти на «ти», коли запропонували"]'::jsonb, 15, 'PUBLISHED', 1);
  v_pos := pg_temp.word(v_lesson, 'šefica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'direktorica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pomoćnik', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pomoćnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'radnica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'vozačica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pekarica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zaštitar', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ekipa', v_pos);
  v_pos := pg_temp.word(v_lesson, 'firma', v_pos);
  v_pos := pg_temp.word(v_lesson, 'radim kao', v_pos);
  v_pos := pg_temp.word(v_lesson, 'po zanimanju sam', v_pos);
  v_pos := pg_temp.word(v_lesson, 'možemo na ti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nov sam ovdje', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dostavljati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'šef', v_pos);
  v_pos := pg_temp.word(v_lesson, 'blagajnik', v_pos);
  v_pos := pg_temp.word(v_lesson, 'mušterija', v_pos);
  v_pos := pg_temp.word(v_lesson, 'skladište', v_pos);
  v_pos := pg_temp.word(v_lesson, 'gradilište', v_pos);
  v_pos := pg_temp.word(v_lesson, 'tvornica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'radionica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'voditi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pomagati', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '9d5c0f15-3209-50d7-97a1-b9df8ef03d90', 'fill_in_the_blank', 'Ana ___ u tvornici.', 'radi', '["radim", "radiš", "raditi", "radi"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e6a1e87a-0134-577a-8ad1-464d6f5fe284', 'multiple_choice', 'Що означає «pomoćnica»?', 'помічниця', '["помічниця", "команда; бригада", "директорка", "працівниця"]'::jsonb, 'A0', 2, 'PUBLISHED', 'pomoćnica', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd026ff2b-3c65-5ae9-b91d-de49284b3a04', 'multiple_choice', 'Що означає «radnica»?', 'працівниця', '["я тут новий", "начальниця", "працівниця", "помічниця"]'::jsonb, 'A0', 3, 'PUBLISHED', 'radnica', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ed91c8ec-1524-56d6-91c5-a01c9e105dbc', 'multiple_choice', 'Що означає «šef»?', 'начальник / шеф', '["директорка", "начальник / шеф", "доставляти", "клієнт, покупець"]'::jsonb, 'A0', 4, 'PUBLISHED', 'šef', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f11290aa-f584-567c-8eb8-bad48731755a', 'multiple_choice', 'Як хорватською «помічник»?', 'pomoćnik', '["mušterija", "možemo na ti", "voditi", "pomoćnik"]'::jsonb, 'A0', 5, 'PUBLISHED', 'pomoćnik', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3b49c617-c6ea-5c4d-b073-01e4b447a767', 'multiple_choice', 'Як хорватською «водійка»?', 'vozačica', '["šef", "radionica", "skladište", "vozačica"]'::jsonb, 'A0', 6, 'PUBLISHED', 'vozačica', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd741f5f1-62fe-5cfa-8402-1cc60237e8d8', 'type_answer', 'Напишіть хорватською: «склад»', 'skladište', null, 'A0', 7, 'PUBLISHED', 'skladište', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3f610bec-d244-5faf-839f-173420b93fa9', 'type_answer', 'Напишіть хорватською: «пекарка»', 'pekarica', null, 'A0', 8, 'PUBLISHED', 'pekarica', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '95e43571-31ec-5efc-a1ed-f184590438f2', 'type_answer', 'Напишіть хорватською: «фабрика, завод»', 'tvornica', null, 'A0', 9, 'PUBLISHED', 'tvornica', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f2e3b052-7445-5a7c-914f-e55ffbc7496b', 'sentence_builder', 'Я працюю кухарем.', 'Radim kao kuhar.', '["kuhar.", "Radim", "kao"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd3e60004-5aad-552d-9188-9f057d829c50', 'sentence_builder', 'Начальниця керує командою.', 'Šefica vodi ekipu.', '["ekipu.", "Šefica", "vodi"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e63a1b2d-2927-5181-9059-5443d1ba9a55', 'listening', 'Прослухайте і складіть фразу', 'Šefica je gospođa Horvat.', '["Horvat.", "je", "gospođa", "Šefica"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3ee8222a-9629-5f65-ace4-f7baa265c073', 'listening', 'Прослухайте і складіть фразу', 'Po zanimanju sam vozač.', '["Po", "vozač.", "sam", "zanimanju"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd110cc51-7503-5c87-8963-96b4261a53f9', 'speaking', 'Я тут нова.', 'Nova sam ovdje.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3e13fc97-1b96-5b58-9bde-849a1f307794', 'speaking', 'Хто тут начальник?', 'Tko je ovdje šef?', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '29a09322-2025-573f-96de-5a94255daf68', 'write_message', 'Ваш перший день на роботі. Напишіть колегам у робочий чат: як вас звати, ким ви працюєте і що ви тут нові.', 'Bok! Zovem se Daša. Radim kao prodavačica. Nova sam ovdje.', 'A0', 'PUBLISHED', '{"situation_ua": "Ваш перший день на роботі. Напишіть колегам у робочий чат: як вас звати, ким ви працюєте і що ви тут нові.", "points": [{"ua": "як вас звати", "keys": [["zovem"], ["ja sam"]]}, {"ua": "ким ви працюєте", "keys": [["radim kao"], ["po zanimanju"]]}, {"ua": "ви тут нові", "keys": [["nov"]]}], "hints": ["zovem se", "radim kao", "nov sam ovdje", "drago mi je"], "models": ["Bok! Zovem se Daša. Radim kao prodavačica. Nova sam ovdje.", "Dobar dan! Ja sam Oleh, radim kao vozač. Nov sam ovdje. Drago mi je!"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '29a09322-2025-573f-96de-5a94255daf68', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '9bf404c5-d240-5842-9825-0bbd0cef0eb3', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Дар’ї пишуть: ласкаво просимо! Її начальниця — Івана Хорват. Марко — касир, а Ана працює на складі.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Це Дар’ї написали з нової роботи? Хто там начальник і хто ще працює?", "direction": "hr_ua", "points": [{"ua": "начальниця — Івана Хорват", "keys": [["начальниц", "іван"], ["керівниц", "іван"], ["шеф", "іван"]]}, {"ua": "Марко — касир", "keys": [["марко", "касир"]]}, {"ua": "Ана — на складі", "keys": [["ана", "склад"]]}], "hints": [], "models": ["Дар’ї пишуть: ласкаво просимо! Її начальниця — Івана Хорват. Марко — касир, а Ана працює на складі."], "source_hr": "Dobro došla, Darja!\nTvoja šefica je Ivana Horvat.\nMarko je blagajnik, a Ana radi u skladištu."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '9bf404c5-d240-5842-9825-0bbd0cef0eb3', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('5ac1e126-ba4d-5168-bcd9-d44a4503a980', v_lesson, 'Перший день у магазині', 'Prvi dan u trgovini', 3011, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('acba1845-0bb9-55fe-9f5a-5cea9c138370', '5ac1e126-ba4d-5168-bcd9-d44a4503a980', 'Ivana', 'Dobar dan! Jeste li vi nova prodavačica?', 'Добрий день! Ви нова продавчиня?', 1);
  perform pg_temp.turn('35857375-bda1-5e7e-a902-a57cc20115fc', '5ac1e126-ba4d-5168-bcd9-d44a4503a980', 'Daša', 'Da, ja sam Daša. Nova sam ovdje.', 'Так, я Даша. Я тут нова.', 2);
  perform pg_temp.turn('f9b21259-cf3e-591e-bcab-8428aace08c9', '5ac1e126-ba4d-5168-bcd9-d44a4503a980', 'Ivana', 'Drago mi je, ja sam Ivana. Možemo na ti?', 'Дуже приємно, я Івана. Можемо на «ти»?', 3);
  perform pg_temp.turn('ac4dffce-4557-55b7-9164-a9c9d4f92b78', '5ac1e126-ba4d-5168-bcd9-d44a4503a980', 'Daša', 'Naravno! Što ti radiš ovdje?', 'Звичайно! А ти що тут робиш?', 4);
  perform pg_temp.turn('68d8ff95-fef9-58d8-9293-d7045598e053', '5ac1e126-ba4d-5168-bcd9-d44a4503a980', 'Ivana', 'Radim kao pomoćnica u skladištu, a Marko je blagajnik.', 'Я працюю помічницею на складі, а Марко — касир.', 5);
  perform pg_temp.turn('0a33fa37-4b78-5b2c-8aa8-528827de9559', '5ac1e126-ba4d-5168-bcd9-d44a4503a980', 'Daša', 'A tko je ovdje šef?', 'А хто тут начальник?', 6);
  perform pg_temp.turn('51755ed5-a7f5-5af9-92f5-cb10ad6f42f8', '5ac1e126-ba4d-5168-bcd9-d44a4503a980', 'Ivana', 'Šefica je gospođa Horvat. Ona vodi ekipu.', 'Начальниця — пані Хорват. Вона керує командою.', 7);
  perform pg_temp.turn('5e0f572f-c4f3-534a-a47b-8831996dab45', '5ac1e126-ba4d-5168-bcd9-d44a4503a980', 'Daša', 'Super, hvala, Ivana!', 'Чудово, дякую, Івано!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('91d7aeb3-15d0-5efd-bb80-58c8c3248313', v_lesson, 'На будівництві', 'Na gradilištu', 3012, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('6d32b93b-1dc2-5f7a-a1b9-05a1f706990f', '91d7aeb3-15d0-5efd-bb80-58c8c3248313', 'Ivan', 'Bok! Jesi li ti novi radnik?', 'Привіт! Ти новий робітник?', 1);
  perform pg_temp.turn('7de5df98-aa4c-53e4-b9e8-215b9f9fcdda', '91d7aeb3-15d0-5efd-bb80-58c8c3248313', 'Oleh', 'Jesam, nov sam ovdje. Zovem se Oleh.', 'Так, я тут новий. Мене звати Олег.', 2);
  perform pg_temp.turn('85b8ff5b-db26-5259-a47e-4d2370e4a54b', '91d7aeb3-15d0-5efd-bb80-58c8c3248313', 'Ivan', 'Ja sam Ivan. Što si po zanimanju?', 'Я Іван. Хто ти за професією?', 3);
  perform pg_temp.turn('12d1cfc4-d0ee-5292-82b4-ede44f649406', '91d7aeb3-15d0-5efd-bb80-58c8c3248313', 'Oleh', 'Po zanimanju sam vozač. Tko vodi gradilište?', 'За професією я водій. Хто керує будівництвом?', 4);
  perform pg_temp.turn('caf6b078-89e2-5e24-8d42-8c9bb5469f0e', '91d7aeb3-15d0-5efd-bb80-58c8c3248313', 'Ivan', 'Šef je Marko, a Ana je vozačica.', 'Начальник — Марко, а Ана — водійка.', 5);
  perform pg_temp.turn('ca1ba5f3-dfa1-593f-9266-a906becb0eaa', '91d7aeb3-15d0-5efd-bb80-58c8c3248313', 'Oleh', 'Jasno. A što ja radim danas?', 'Зрозуміло. А що я сьогодні роблю?', 6);
  perform pg_temp.turn('a85ddf99-b06f-533d-8c4d-accbdab5ae00', '91d7aeb3-15d0-5efd-bb80-58c8c3248313', 'Ivan', 'Danas ti i ja radimo zajedno.', 'Сьогодні ми з тобою працюємо разом.', 7);
  perform pg_temp.turn('c89804b9-9dcd-5781-b28a-9567e79df6ce', '91d7aeb3-15d0-5efd-bb80-58c8c3248313', 'Oleh', 'Odlično!', 'Чудово!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Робота 2: Речі й інструменти — 25 слів
do $$
declare
  v_lesson constant uuid := 'e30da33b-67ff-5871-bc9a-2eb534ef2b5a';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Числа 0–100' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Числа 0–100»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '428a377c-a102-58d8-b037-e20861d24de3', 'A0', 'Робота 2: Речі й інструменти', 'Posao 2: Stvari i alat', '["Зрозуміти, що принести і скільки", "Попросити потрібну річ", "Назвати робочі речі й інструменти"]'::jsonb, 15, 'PUBLISHED', 2);
  v_pos := pg_temp.word(v_lesson, 'oprema', v_pos);
  v_pos := pg_temp.word(v_lesson, 'stroj', v_pos);
  v_pos := pg_temp.word(v_lesson, 'skener', v_pos);
  v_pos := pg_temp.word(v_lesson, 'viličar', v_pos);
  v_pos := pg_temp.word(v_lesson, 'paleta', v_pos);
  v_pos := pg_temp.word(v_lesson, 'vreća', v_pos);
  v_pos := pg_temp.word(v_lesson, 'lopata', v_pos);
  v_pos := pg_temp.word(v_lesson, 'četka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'spužva', v_pos);
  v_pos := pg_temp.word(v_lesson, 'sredstvo za čišćenje', v_pos);
  v_pos := pg_temp.word(v_lesson, 'radne rukavice', v_pos);
  v_pos := pg_temp.word(v_lesson, 'radne cipele', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pregača', v_pos);
  v_pos := pg_temp.word(v_lesson, 'bedž', v_pos);
  v_pos := pg_temp.word(v_lesson, 'treba mi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'koliko komada', v_pos);
  v_pos := pg_temp.word(v_lesson, 'alat', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kolica', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kanta', v_pos);
  v_pos := pg_temp.word(v_lesson, 'krpa', v_pos);
  v_pos := pg_temp.word(v_lesson, 'papirnati ručnik', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kaciga', v_pos);
  v_pos := pg_temp.word(v_lesson, 'koristiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nositi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'podići', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '7dd7fd1a-db7f-5a7d-8f12-c91a1f0451ca', 'fill_in_the_blank', 'Trebaju mi dvije ___.', 'palete', '["paleti", "paleta", "palete", "paletu"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'fa19d391-fe84-594d-94c1-83f8d06bc741', 'multiple_choice', 'Що означає «viličar»?', 'вилковий навантажувач', '["палета; піддон", "вилковий навантажувач", "ганчірка", "спорядження; обладнання"]'::jsonb, 'A0', 2, 'PUBLISHED', 'viličar', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '30c84b64-4693-5b6d-a18c-5ed506e34d44', 'multiple_choice', 'Що означає «pregača»?', 'фартух', '["робочі рукавиці", "інструмент", "вилковий навантажувач", "фартух"]'::jsonb, 'A0', 3, 'PUBLISHED', 'pregača', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '70fb8355-9cbf-5252-a8fa-b5d53d9838bb', 'multiple_choice', 'Що означає «četka»?', 'щітка', '["лопата", "засіб для чищення", "щітка", "фартух"]'::jsonb, 'A0', 4, 'PUBLISHED', 'četka', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '0a119641-13c0-578f-895a-0e0c94d2da5f', 'multiple_choice', 'Як хорватською «губка (для миття)»?', 'spužva', '["spužva", "oprema", "pregača", "stroj"]'::jsonb, 'A0', 5, 'PUBLISHED', 'spužva', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '26cc08f3-8c19-5238-a47b-134d06e423b4', 'multiple_choice', 'Як хорватською «візок»?', 'kolica', '["bedž", "koliko komada", "nositi", "kolica"]'::jsonb, 'A0', 6, 'PUBLISHED', 'kolica', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3204c6f6-fa9d-51e0-8b93-f58dc798dc44', 'type_answer', 'Напишіть хорватською: «інструмент»', 'alat', null, 'A0', 7, 'PUBLISHED', 'alat', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '5b3ab945-ccf7-5196-841c-a190cbd7245f', 'type_answer', 'Напишіть хорватською: «ганчірка»', 'krpa', null, 'A0', 8, 'PUBLISHED', 'krpa', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'e3f674d1-fe79-5f79-8d04-cb45e25cabd9', 'type_answer', 'Напишіть хорватською: «відро»', 'kanta', null, 'A0', 9, 'PUBLISHED', 'kanta', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'bcf5135f-6c51-51e8-9f12-cd0bde6895d7', 'sentence_builder', 'Мені потрібна губка.', 'Treba mi spužva.', '["Treba", "spužva.", "mi"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'dc6adffd-f530-5577-8438-a5cec1fb6bf7', 'sentence_builder', 'У мене три ганчірки.', 'Imam tri krpe.', '["Imam", "krpe.", "tri"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '6f7542b0-0491-5421-8fe3-3a88072b6295', 'listening', 'Прослухайте і складіть фразу', 'Dvadeset vreća i dvije palete.', '["dvije", "vreća", "i", "Dvadeset", "palete."]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '72d47ddb-da27-5387-8521-72f0c9d1d761', 'listening', 'Прослухайте і складіть фразу', 'Treba mi sredstvo za čišćenje.', '["Treba", "čišćenje.", "za", "sredstvo", "mi"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '70aeafb3-fa91-5d15-b0f4-c3660c39fb27', 'speaking', 'Скільки штук?', 'Koliko komada?', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ac12cd8d-9ca2-54cc-8574-93c2d5cb49d9', 'speaking', 'Мені потрібні робочі рукавиці.', 'Trebaju mi radne rukavice.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '3f11107a-38ce-5315-b325-739ed1dcc431', 'write_message', 'Ви на складі. Напишіть колезі: вам потрібні рукавиці й три мішки; спитайте, де візок.', 'Bok! Trebaju mi radne rukavice i tri vreće. Gdje su kolica?', 'A0', 'PUBLISHED', '{"situation_ua": "Ви на складі. Напишіть колезі: вам потрібні рукавиці й три мішки; спитайте, де візок.", "points": [{"ua": "потрібні рукавиці", "keys": [["treba", "rukavic"]]}, {"ua": "три мішки", "keys": [["tri", "vreć"], ["3", "vreć"]]}, {"ua": "де візок", "keys": [["gdje", "kolica"]]}], "hints": ["trebaju mi", "radne rukavice", "tri vreće", "gdje su kolica"], "models": ["Bok! Trebaju mi radne rukavice i tri vreće. Gdje su kolica?", "Marko, trebam rukavice i tri vreće, molim te. Gdje su kolica?"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '3f11107a-38ce-5315-b325-739ed1dcc431', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '12dbb0df-ee1f-53a9-b5cf-0da73921787b', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Це список речей для прибирання: 10 ганчірок, 5 губок і 2 пари робочих рукавиць.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Це список із готелю? Що там і скільки?", "direction": "hr_ua", "points": [{"ua": "10 ганчірок", "keys": [["10", "ганчір"], ["десять", "ганчір"]]}, {"ua": "5 губок", "keys": [["5", "губ"], ["п’ять", "губ"]]}, {"ua": "2 пари рукавиць", "keys": [["2", "рукави"], ["дві", "рукави"]]}], "hints": [], "models": ["Це список речей для прибирання: 10 ганчірок, 5 губок і 2 пари робочих рукавиць."], "source_hr": "OPREMA ZA ČIŠĆENJE\nkrpe: 10 komada\nspužve: 5 komada\nradne rukavice: 2 para"}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '12dbb0df-ee1f-53a9-b5cf-0da73921787b', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('563ce032-93c5-5dbc-9a91-5f843f865230', v_lesson, 'Мішки й палети', 'Vreće i palete', 3021, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('47209dda-a4bb-57f2-b277-f63998a1faaf', '563ce032-93c5-5dbc-9a91-5f843f865230', 'Ivan', 'Darja, trebaju mi vreće.', 'Дар’є, мені потрібні мішки.', 1);
  perform pg_temp.turn('e0bf8368-4025-57e4-a8a4-4db1891bf220', '563ce032-93c5-5dbc-9a91-5f843f865230', 'Darja', 'Koliko komada?', 'Скільки штук?', 2);
  perform pg_temp.turn('f00e0b44-29e4-5911-9708-de8b14fd8325', '563ce032-93c5-5dbc-9a91-5f843f865230', 'Ivan', 'Dvadeset vreća i dvije palete.', 'Двадцять мішків і дві палети.', 3);
  perform pg_temp.turn('afff5b1c-c91b-55dd-a84c-c4d8341dd2c7', '563ce032-93c5-5dbc-9a91-5f843f865230', 'Darja', 'U redu. Gdje su kolica?', 'Добре. Де візок?', 4);
  perform pg_temp.turn('0c97451f-f35e-5519-a689-5424dc36e867', '563ce032-93c5-5dbc-9a91-5f843f865230', 'Ivan', 'Kolica su ovdje. Imaš li radne rukavice?', 'Візок тут. У тебе є робочі рукавиці?', 5);
  perform pg_temp.turn('0d4e5cdb-a36c-576e-9515-4d95f7d30f48', '563ce032-93c5-5dbc-9a91-5f843f865230', 'Darja', 'Imam. Treba mi još skener.', 'Є. Мені потрібен ще сканер.', 6);
  perform pg_temp.turn('79baf9fa-e389-5b03-96b1-cbd57ea3ab5d', '563ce032-93c5-5dbc-9a91-5f843f865230', 'Ivan', 'Skener je u uredu. I kaciga!', 'Сканер в офісі. І каска!', 7);
  perform pg_temp.turn('e6f5e13e-68f6-5a2a-83d2-302d00892a92', '563ce032-93c5-5dbc-9a91-5f843f865230', 'Darja', 'Jasno, hvala!', 'Зрозуміло, дякую!', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('9c07e813-da5d-5a03-acc9-c4c812bc37e2', v_lesson, 'Візок для прибирання', 'Kolica za čišćenje', 3022, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('d5faf4fe-2bcf-5721-baca-2d55477868dd', '9c07e813-da5d-5a03-acc9-c4c812bc37e2', 'Ana', 'Dašo, imaš li sve na kolicima?', 'Дашо, у тебе все є на візку?', 1);
  perform pg_temp.turn('013dbab4-6ea6-51a0-8595-df8e4c47c566', '9c07e813-da5d-5a03-acc9-c4c812bc37e2', 'Daša', 'Nemam. Treba mi sredstvo za čišćenje.', 'Ні. Мені потрібен засіб для чищення.', 2);
  perform pg_temp.turn('0b776dbd-a324-5b78-bd15-26e59b74d3ea', '9c07e813-da5d-5a03-acc9-c4c812bc37e2', 'Ana', 'A krpe i spužve?', 'А ганчірки й губки?', 3);
  perform pg_temp.turn('d72e59c8-dab0-5b99-8ecd-380e7d0d80ae', '9c07e813-da5d-5a03-acc9-c4c812bc37e2', 'Daša', 'Imam tri krpe, ali samo jednu spužvu.', 'У мене три ганчірки, але лише одна губка.', 4);
  perform pg_temp.turn('26f57134-26c6-5e26-9959-a7de03193fd2', '9c07e813-da5d-5a03-acc9-c4c812bc37e2', 'Ana', 'U redu. Trebaš li papirnate ručnike?', 'Гаразд. Тобі потрібні паперові рушники?', 5);
  perform pg_temp.turn('6a749a4a-d8fc-5929-8c06-ee0c29b049bb', '9c07e813-da5d-5a03-acc9-c4c812bc37e2', 'Daša', 'Da, deset komada, molim.', 'Так, десять штук, будь ласка.', 6);
  perform pg_temp.turn('d00d39ae-0ea2-5044-b253-cf3e3428a800', '9c07e813-da5d-5a03-acc9-c4c812bc37e2', 'Ana', 'Može. A gdje je kanta?', 'Добре. А де відро?', 7);
  perform pg_temp.turn('0bb138e7-637e-5f20-b48e-32659363fed8', '9c07e813-da5d-5a03-acc9-c4c812bc37e2', 'Daša', 'Kanta je ovdje. Hvala, Ana!', 'Відро тут. Дякую, Ано!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Робота 3: Мій графік: зміни — 24 слів
do $$
declare
  v_lesson constant uuid := 'bf343891-9405-5703-8645-c19d543c0e6b';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Час: дні, години, місяці' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Час: дні, години, місяці»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '428a377c-a102-58d8-b037-e20861d24de3', 'A0', 'Робота 3: Мій графік: зміни', 'Posao 3: Moj raspored: smjene', '["Сказати, коли ви починаєте й закінчуєте", "Зрозуміти розклад змін", "Домовитися помінятися зміною"]'::jsonb, 15, 'PUBLISHED', 3);
  v_pos := pg_temp.word(v_lesson, 'noćna smjena', v_pos);
  v_pos := pg_temp.word(v_lesson, 'na posao', v_pos);
  v_pos := pg_temp.word(v_lesson, 'na poslu', v_pos);
  v_pos := pg_temp.word(v_lesson, 's posla', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ići kući', v_pos);
  v_pos := pg_temp.word(v_lesson, 'počinjem u', v_pos);
  v_pos := pg_temp.word(v_lesson, 'završavam u', v_pos);
  v_pos := pg_temp.word(v_lesson, 'imam slobodno', v_pos);
  v_pos := pg_temp.word(v_lesson, 'na pauzi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kantina', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pola sata', v_pos);
  v_pos := pg_temp.word(v_lesson, 'cijeli dan', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ranije', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dvokratno', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zamijeniti smjenu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'po satu', v_pos);
  v_pos := pg_temp.word(v_lesson, 'smjena', v_pos);
  v_pos := pg_temp.word(v_lesson, 'jutarnja smjena', v_pos);
  v_pos := pg_temp.word(v_lesson, 'popodnevna smjena', v_pos);
  v_pos := pg_temp.word(v_lesson, 'raspored', v_pos);
  v_pos := pg_temp.word(v_lesson, 'početi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'završiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'odmoriti se', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zaraditi', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '0f7fb859-3651-5a0c-8408-ee490304f141', 'fill_in_the_blank', 'Danas sam ___ do pet sati.', 'na poslu', '["na poslu", "na posao", "u posao", "s posla"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3159a9c3-72f4-5360-ade0-e053bfc3e250', 'multiple_choice', 'Що означає «početi»?', 'почати', '["закінчити", "у мене вихідний", "з довгою перервою посеред дня (графік)", "почати"]'::jsonb, 'A0', 2, 'PUBLISHED', 'početi', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '39d5e4de-93f7-5ed4-955e-8761b427f4f5', 'multiple_choice', 'Що означає «odmoriti se»?', 'відпочити', '["на роботі (де?)", "заробити", "на роботу (куди?)", "відпочити"]'::jsonb, 'A0', 3, 'PUBLISHED', 'odmoriti se', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '2440ac02-adc3-5913-ab80-05bff78913cc', 'multiple_choice', 'Що означає «popodnevna smjena»?', 'післяобідня зміна', '["післяобідня зміна", "заробити", "на роботі (де?)", "я починаю о…"]'::jsonb, 'A0', 4, 'PUBLISHED', 'popodnevna smjena', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '8f96518c-005a-51e9-a621-1cc1e16c0731', 'multiple_choice', 'Як хорватською «помінятися зміною»?', 'zamijeniti smjenu', '["na pauzi", "završavam u", "zamijeniti smjenu", "početi"]'::jsonb, 'A0', 5, 'PUBLISHED', 'zamijeniti smjenu', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '69901d14-e621-5191-8286-d09922542d7b', 'multiple_choice', 'Як хорватською «заробити»?', 'zaraditi', '["zaraditi", "imam slobodno", "popodnevna smjena", "ranije"]'::jsonb, 'A0', 6, 'PUBLISHED', 'zaraditi', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cdfcccf1-e206-5447-b752-47ac3a3bcb28', 'type_answer', 'Напишіть хорватською: «їдальня (для працівників)»', 'kantina', null, 'A0', 7, 'PUBLISHED', 'kantina', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '0322149e-cc34-52b1-a6d8-23c679e94e46', 'type_answer', 'Напишіть хорватською: «на перерві»', 'na pauzi', null, 'A0', 8, 'PUBLISHED', 'na pauzi', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cef200cd-e05b-5ec8-9330-2e039aba5981', 'type_answer', 'Напишіть хорватською: «закінчити»', 'završiti', null, 'A0', 9, 'PUBLISHED', 'završiti', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '0f9d7f65-33ed-5b49-be52-516e0f4b583e', 'sentence_builder', 'Моя зміна починається о восьмій.', 'Moja smjena počinje u osam.', '["Moja", "smjena", "osam.", "u", "počinje"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'c54cde74-0612-5054-aa08-826f2f236b05', 'sentence_builder', 'Завтра у мене вихідний.', 'Sutra imam slobodno.', '["slobodno.", "Sutra", "imam"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '7e9e3369-4854-52a4-81d8-7e2ffeba65aa', 'listening', 'Прослухайте і складіть фразу', 'U koliko sati počinjem?', '["počinjem?", "sati", "U", "koliko"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '4e76fe66-b5bb-567f-95b7-d14104193e39', 'listening', 'Прослухайте і складіть фразу', 'Možemo li zamijeniti smjenu?', '["smjenu?", "zamijeniti", "Možemo", "li"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '9c2f2213-7580-5a33-8883-5cbdeb2e0022', 'speaking', 'Я починаю о сьомій.', 'Počinjem u sedam.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a5f8e261-2175-5777-8286-fe3e84d7b0d9', 'speaking', 'У п’ятницю в мене вихідний.', 'U petak imam slobodno.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '0fad659d-593f-593f-8273-9901dd48f6fd', 'write_message', 'У п’ятницю у вас нічна зміна, а ви не можете. Напишіть колезі Марку: яка у вас зміна і коли; попросіть помінятися.', 'Bok, Marko! U petak imam noćnu smjenu, ali ne mogu raditi. Možemo li zamijeniti smjenu?', 'A0', 'PUBLISHED', '{"situation_ua": "У п’ятницю у вас нічна зміна, а ви не можете. Напишіть колезі Марку: яка у вас зміна і коли; попросіть помінятися.", "points": [{"ua": "нічна зміна", "keys": [["noćn", "smjen"]]}, {"ua": "у п’ятницю", "keys": [["petak"]]}, {"ua": "попросіть помінятися", "keys": [["zamijeni"]]}], "hints": ["u petak", "noćna smjena", "ne mogu", "zamijeniti smjenu"], "models": ["Bok, Marko! U petak imam noćnu smjenu, ali ne mogu raditi. Možemo li zamijeniti smjenu?", "Marko, u petak radim noćnu smjenu. Možeš li zamijeniti smjenu sa mnom? Hvala!"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '0fad659d-593f-593f-8273-9901dd48f6fd', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '28e26f3a-2110-54af-883f-667a3ccae44f', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'З понеділка по середу в Даші ранкова зміна, з 7 до 15. У четвер і п’ятницю — післяобідня, з 14 до 22. Субота й неділя — вихідні.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Це розклад Даші? Коли вона працює і коли вихідна?", "direction": "hr_ua", "points": [{"ua": "понеділок – середа: ранкова", "keys": [["понеділ", "ранков"], ["понеділ", "7"]]}, {"ua": "четвер – п’ятниця: післяобідня", "keys": [["четвер", "післяобід"], ["четвер", "14"]]}, {"ua": "вихідні — субота й неділя", "keys": [["субот", "вихідн"], ["субот", "вільн"]]}], "hints": [], "models": ["З понеділка по середу в Даші ранкова зміна, з 7 до 15. У четвер і п’ятницю — післяобідня, з 14 до 22. Субота й неділя — вихідні."], "source_hr": "RASPORED – DAŠA\npon – sri: jutarnja smjena, 7 – 15\nčet – pet: popodnevna smjena, 14 – 22\nsub – ned: slobodno"}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '28e26f3a-2110-54af-883f-667a3ccae44f', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('d631662c-ae62-5a7d-bd3f-cdbe5d029f93', v_lesson, 'Коли я працюю цього тижня?', 'Kada radim ovaj tjedan?', 3031, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('7e7a93f8-e306-5610-b9da-efe5b78e3868', 'd631662c-ae62-5a7d-bd3f-cdbe5d029f93', 'Daša', 'Ivana, kada radim ovaj tjedan?', 'Івано, коли я працюю цього тижня?', 1);
  perform pg_temp.turn('97e02e66-0ca8-5e27-9f06-72ec12bc01bc', 'd631662c-ae62-5a7d-bd3f-cdbe5d029f93', 'Ivana', 'Ovo je raspored. U ponedjeljak i utorak imaš jutarnju smjenu.', 'Ось розклад. У понеділок і вівторок у тебе ранкова зміна.', 2);
  perform pg_temp.turn('f7214660-3edc-5c38-8071-1c7a000c93bb', 'd631662c-ae62-5a7d-bd3f-cdbe5d029f93', 'Daša', 'A u srijedu?', 'А в середу?', 3);
  perform pg_temp.turn('49fe04bb-8c2c-5b38-873e-d1758e7082f0', 'd631662c-ae62-5a7d-bd3f-cdbe5d029f93', 'Ivana', 'U srijedu i četvrtak radiš popodnevnu smjenu.', 'У середу й четвер ти працюєш у післяобідню зміну.', 4);
  perform pg_temp.turn('9a523158-a3a8-5058-a741-688928693c66', 'd631662c-ae62-5a7d-bd3f-cdbe5d029f93', 'Daša', 'U koliko sati počinjem?', 'О котрій я починаю?', 5);
  perform pg_temp.turn('b03bbd75-3583-5b6f-9433-c4c66c122ca4', 'd631662c-ae62-5a7d-bd3f-cdbe5d029f93', 'Ivana', 'Počinješ u dva, a završavaš u deset.', 'Починаєш о другій, а закінчуєш о десятій.', 6);
  perform pg_temp.turn('850538d2-7504-5160-abe2-7f15ab04cd5d', 'd631662c-ae62-5a7d-bd3f-cdbe5d029f93', 'Daša', 'Imam li slobodno u petak?', 'У п’ятницю в мене вихідний?', 7);
  perform pg_temp.turn('e17ad307-2974-55e8-836a-ea068c7ae775', 'd631662c-ae62-5a7d-bd3f-cdbe5d029f93', 'Ivana', 'Da, u petak i subotu imaš slobodno.', 'Так, у п’ятницю й суботу в тебе вихідні.', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('d129c6fd-acc2-5fcc-9e74-14775010a231', v_lesson, 'Поміняймося зміною', 'Zamjena smjene', 3032, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('e047ac07-48a3-5ef6-9658-392b4801fe6c', 'd129c6fd-acc2-5fcc-9e74-14775010a231', 'Darja', 'Marko, radiš li u petak?', 'Марку, ти працюєш у п’ятницю?', 1);
  perform pg_temp.turn('7439f0d0-5fac-59f6-ab86-ebef2c0e3d3a', 'd129c6fd-acc2-5fcc-9e74-14775010a231', 'Marko', 'Radim, imam jutarnju smjenu. Zašto?', 'Працюю, у мене ранкова зміна. А що?', 2);
  perform pg_temp.turn('87b75c92-e80f-59d7-b24c-b6f025a3bcf3', 'd129c6fd-acc2-5fcc-9e74-14775010a231', 'Darja', 'Ja imam noćnu smjenu, a navečer slavim rođendan.', 'У мене нічна зміна, а ввечері я святкую день народження.', 3);
  perform pg_temp.turn('3e0e5c60-ff40-5bf0-bbde-71f0c7d83aad', 'd129c6fd-acc2-5fcc-9e74-14775010a231', 'Marko', 'Sretan rođendan!', 'З днем народження!', 4);
  perform pg_temp.turn('d5bb3d5a-ccec-5461-80c9-3f914ca6d3e1', 'd129c6fd-acc2-5fcc-9e74-14775010a231', 'Darja', 'Hvala! Možemo li zamijeniti smjenu?', 'Дякую! Можемо помінятися зміною?', 5);
  perform pg_temp.turn('20b1a9e7-fe59-56a3-b21b-3a75c650b3e0', 'd129c6fd-acc2-5fcc-9e74-14775010a231', 'Marko', 'Može. Ti radiš ujutro, a ja noću.', 'Гаразд. Ти працюєш уранці, а я вночі.', 6);
  perform pg_temp.turn('a020e849-ba29-5705-b55e-23a8b5555592', 'd129c6fd-acc2-5fcc-9e74-14775010a231', 'Darja', 'Super! U koliko sati počinjem?', 'Супер! О котрій я починаю?', 7);
  perform pg_temp.turn('0909d055-6608-5c7f-84a7-f00db1e6f359', 'd129c6fd-acc2-5fcc-9e74-14775010a231', 'Marko', 'U sedam. Pitaj i šeficu!', 'О сьомій. Спитай ще й начальницю!', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Робота 4: Запізнююся, не можу, не працює — 23 слів
do $$
declare
  v_lesson constant uuid := '2077d4b7-8631-5a39-a2a9-941d63177f01';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Заперечення і питання з «biti»' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Заперечення і питання з «biti»»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '428a377c-a102-58d8-b037-e20861d24de3', 'A0', 'Робота 4: Запізнююся, не можу, не працює', 'Posao 4: Kasnim, ne mogu, ne radi', '["Попередити про запізнення чи хворобу", "Сказати, що щось зламалося", "Попросити показати або пояснити"]'::jsonb, 15, 'PUBLISHED', 4);
  v_pos := pg_temp.word(v_lesson, 'kasnim na posao', v_pos);
  v_pos := pg_temp.word(v_lesson, 'na putu sam', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ne mogu doći', v_pos);
  v_pos := pg_temp.word(v_lesson, 'danas ne radim', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nisam dobro', v_pos);
  v_pos := pg_temp.word(v_lesson, 'trebam slobodan dan', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pokvarilo se', v_pos);
  v_pos := pg_temp.word(v_lesson, 'razbiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pogriješiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'zaboravio sam', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nisam siguran', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pokažite mi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'objasnite mi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kako se ovo radi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nema veze', v_pos);
  v_pos := pg_temp.word(v_lesson, 'drugi put', v_pos);
  v_pos := pg_temp.word(v_lesson, 'porezati se', v_pos);
  v_pos := pg_temp.word(v_lesson, 'opeći se', v_pos);
  v_pos := pg_temp.word(v_lesson, 'poruka', v_pos);
  v_pos := pg_temp.word(v_lesson, 'javiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'prva pomoć', v_pos);
  v_pos := pg_temp.word(v_lesson, 'slomiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'riješiti', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '22fa73a6-c80f-527e-a613-6bb71f7bafc0', 'fill_in_the_blank', 'Ja danas ___ na poslu.', 'nisam', '["nije", "nisam", "nisi", "nismo"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '783ea585-2003-58e6-890d-41cc2655b24c', 'multiple_choice', 'Що означає «prva pomoć»?', 'перша допомога', '["перша допомога", "помилитися", "повідомлення", "я забув"]'::jsonb, 'A0', 2, 'PUBLISHED', 'prva pomoć', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '1706b840-86b1-5464-99fe-48e6f49413ed', 'multiple_choice', 'Що означає «riješiti»?', 'вирішити (проблему)', '["я забув", "мені недобре", "зламати", "вирішити (проблему)"]'::jsonb, 'A0', 3, 'PUBLISHED', 'riješiti', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '12f9fa64-787f-5227-a12b-77303bd72bd6', 'multiple_choice', 'Що означає «pogriješiti»?', 'помилитися', '["повідомити", "помилитися", "я запізнююся на роботу", "я забув"]'::jsonb, 'A0', 4, 'PUBLISHED', 'pogriješiti', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '4de83416-1767-5d72-b5d9-ba4a741ff0d6', 'multiple_choice', 'Як хорватською «поясніть мені»?', 'objasnite mi', '["riješiti", "objasnite mi", "nisam siguran", "razbiti"]'::jsonb, 'A0', 5, 'PUBLISHED', 'objasnite mi', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '766dbfec-fdd0-571c-a2f8-d0797e58ceed', 'multiple_choice', 'Як хорватською «як це робиться»?', 'kako se ovo radi', '["javiti", "kako se ovo radi", "trebam slobodan dan", "riješiti"]'::jsonb, 'A0', 6, 'PUBLISHED', 'kako se ovo radi', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b3d86f86-6b31-5d86-a031-5e572fa5bd78', 'type_answer', 'Напишіть хорватською: «зламати»', 'slomiti', null, 'A0', 7, 'PUBLISHED', 'slomiti', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '342b0af7-8930-5ef6-8b01-969ab3ae2042', 'type_answer', 'Напишіть хорватською: «я забув»', 'zaboravio sam', null, 'A0', 8, 'PUBLISHED', 'zaboravio sam', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '043880b0-7af7-5dad-8b78-b8b22f49fbf2', 'type_answer', 'Напишіть хорватською: «повідомлення»', 'poruka', null, 'A0', 9, 'PUBLISHED', 'poruka', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'fa7c40e0-138a-5b4e-af0f-949e88970450', 'sentence_builder', 'Сьогодні я не можу прийти.', 'Danas ne mogu doći.', '["Danas", "doći.", "mogu", "ne"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'd0a0d766-bfe6-5c1c-9581-0ee2ab3e6f25', 'sentence_builder', 'Верстат сьогодні не працює.', 'Stroj danas ne radi.', '["radi.", "ne", "Stroj", "danas"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b613c74a-a491-58b2-a006-8822060be0fd', 'listening', 'Прослухайте і складіть фразу', 'Autobus kasni dvadeset minuta.', '["kasni", "minuta.", "Autobus", "dvadeset"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'ea3925ff-1240-5738-bff5-56f643a8409c', 'listening', 'Прослухайте і складіть фразу', 'Kako se ovo radi?', '["ovo", "se", "radi?", "Kako"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, '96b3c9bc-00a4-527d-b8b6-4e7cf01a1b40', 'speaking', 'Я запізнююся на роботу.', 'Kasnim na posao.', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'f3571062-cfea-5985-91c1-99d64b9196c0', 'speaking', 'Покажіть мені, будь ласка.', 'Pokažite mi, molim vas.', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '952a4a11-b6d8-5300-9ffa-11f1d6346638', 'write_message', 'Уранці вам недобре. Напишіть начальниці: сьогодні ви не можете прийти; що у вас болить; коли прийдете.', 'Dobro jutro! Nisam dobro, boli me glava. Danas ne mogu doći. Dolazim sutra.', 'A0', 'PUBLISHED', '{"situation_ua": "Уранці вам недобре. Напишіть начальниці: сьогодні ви не можете прийти; що у вас болить; коли прийдете.", "points": [{"ua": "сьогодні не можете прийти", "keys": [["ne mogu doći"], ["ne mogu raditi"], ["ne dolazim"]]}, {"ua": "що болить / недобре", "keys": [["boli"], ["nisam dobro"], ["boles"], ["temperatur"]]}, {"ua": "коли прийдете", "keys": [["sutra"], ["prekosutra"], ["ponedjelj"]]}], "hints": ["danas ne mogu doći", "nisam dobro", "boli me glava", "dolazim sutra"], "models": ["Dobro jutro! Nisam dobro, boli me glava. Danas ne mogu doći. Dolazim sutra.", "Dobro jutro, šefice! Danas ne mogu doći na posao. Imam temperaturu. Dolazim u ponedjeljak."]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '952a4a11-b6d8-5300-9ffa-11f1d6346638', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '4807b868-ad15-5b2e-9533-35c1ae26b5a9', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Написано: обережно, верстат не працює, не користуйтеся ним. Майстер прийде завтра о 9.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Що написано на цій табличці біля верстата? Можна вмикати?", "direction": "hr_ua", "points": [{"ua": "верстат не працює", "keys": [["не працює"]]}, {"ua": "не користуватися", "keys": [["не користу"], ["не вмика"], ["не можна"]]}, {"ua": "майстер завтра о дев’ятій", "keys": [["завтра", "9"], ["завтра", "дев’ят"]]}], "hints": [], "models": ["Написано: обережно, верстат не працює, не користуйтеся ним. Майстер прийде завтра о 9."], "source_hr": "OPREZ!\nStroj ne radi. Nemojte ga koristiti!\nMajstor dolazi sutra u devet."}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '4807b868-ad15-5b2e-9533-35c1ae26b5a9', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('53140542-5310-5435-82c1-45501f2e57ee', v_lesson, 'Дзвінок начальниці', 'Poziv šefici', 3041, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('f2a65fe7-6d71-5cfa-9ebc-2d8e93b093cd', '53140542-5310-5435-82c1-45501f2e57ee', 'Daša', 'Dobro jutro, Ivana! Ovdje Daša. Kasnim na posao.', 'Доброго ранку, Івано! Це Даша. Я запізнююся на роботу.', 1);
  perform pg_temp.turn('a021a795-7ce7-5843-891d-3d6b837cd8c8', '53140542-5310-5435-82c1-45501f2e57ee', 'Ivana', 'Dobro jutro! Zašto kasniš?', 'Доброго ранку! Чому ти запізнюєшся?', 2);
  perform pg_temp.turn('c8c8461d-e7c1-5b30-941f-967a8ff12851', '53140542-5310-5435-82c1-45501f2e57ee', 'Daša', 'Autobus kasni dvadeset minuta.', 'Автобус запізнюється на двадцять хвилин.', 3);
  perform pg_temp.turn('3b106071-14f6-555d-94ee-1cd979ccb606', '53140542-5310-5435-82c1-45501f2e57ee', 'Ivana', 'Gdje si sada?', 'Де ти зараз?', 4);
  perform pg_temp.turn('e383904e-acce-5ecb-910b-0aded7fe0fef', '53140542-5310-5435-82c1-45501f2e57ee', 'Daša', 'Na putu sam. Dolazim za pola sata.', 'Я вже їду. Буду за пів години.', 5);
  perform pg_temp.turn('0c5f4a3e-6e97-599d-99c3-e45d66ccfefc', '53140542-5310-5435-82c1-45501f2e57ee', 'Ivana', 'Nema veze. Hvala na poruci!', 'Нічого страшного. Дякую за повідомлення!', 6);
  perform pg_temp.turn('7ef68e17-3387-598f-8f7b-143272328d13', '53140542-5310-5435-82c1-45501f2e57ee', 'Daša', 'Hvala i tebi. Vidimo se!', 'І тобі дякую. Побачимось!', 7);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('4d0e7531-9348-57b5-96aa-92c26ffa0446', v_lesson, 'Кавоварка не працює', 'Aparat za kavu ne radi', 3042, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('e34cc038-94ea-522c-81bb-14bc872a6044', '4d0e7531-9348-57b5-96aa-92c26ffa0446', 'Darja', 'Luka, nešto se pokvarilo!', 'Луко, щось зламалося!', 1);
  perform pg_temp.turn('d5178347-7447-55c0-9317-093e3bdef626', '4d0e7531-9348-57b5-96aa-92c26ffa0446', 'Luka', 'Što ne radi?', 'Що не працює?', 2);
  perform pg_temp.turn('64b0818e-e8af-556e-9d94-6b9d526de41c', '4d0e7531-9348-57b5-96aa-92c26ffa0446', 'Darja', 'Aparat za kavu. Jesam li pogriješila?', 'Кавоварка. Я щось зробила не так?', 3);
  perform pg_temp.turn('ecc22ea2-99a4-5a1f-a182-190c43ce633b', '4d0e7531-9348-57b5-96aa-92c26ffa0446', 'Luka', 'Nisi. Aparat je jako star.', 'Ні. Кавоварка дуже стара.', 4);
  perform pg_temp.turn('1479c91d-01df-5a04-a56d-b7a347670b34', '4d0e7531-9348-57b5-96aa-92c26ffa0446', 'Darja', 'Pokaži mi, molim te. Kako se ovo radi?', 'Покажи мені, будь ласка. Як це робиться?', 5);
  perform pg_temp.turn('23b91a1a-5e78-5203-b413-41136441499a', '4d0e7531-9348-57b5-96aa-92c26ffa0446', 'Luka', 'Prvo voda, onda kava… Ne, ne radi.', 'Спершу вода, потім кава… Ні, не працює.', 6);
  perform pg_temp.turn('4c2bea94-44bf-5fe5-a8ec-ae8fd8b13c3d', '4d0e7531-9348-57b5-96aa-92c26ffa0446', 'Darja', 'Nisam sigurna što sada. Da javim šefici?', 'Не впевнена, що тепер. Повідомити начальницю?', 7);
  perform pg_temp.turn('4e5c177a-07bf-5dd5-b47f-937438798a17', '4d0e7531-9348-57b5-96aa-92c26ffa0446', 'Luka', 'Da. Ona će to riješiti.', 'Так. Вона це вирішить.', 8);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- Робота 5: Що мені робити? — 25 слів
do $$
declare
  v_lesson constant uuid := '7c5deb2e-7ffe-548e-a1e2-01ec487eb0f4';
  v_gid uuid;
  v_pos int := 0;
begin
  if exists (select 1 from public.lessons where id = v_lesson) then return; end if;  -- уже створено
  select id into v_gid from public.grammar_topics where cefr = 'A0' and title_ua = 'Можна чи не можна? Smjeti і команди' and status = 'PUBLISHED' order by created_at limit 1;
  if v_gid is null then raise exception 'Немає теми граматики «Можна чи не можна? Smjeti і команди»'; end if;
  insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, objectives, estimated_minutes, status, order_index)
  values (v_lesson, '428a377c-a102-58d8-b037-e20861d24de3', 'A0', 'Робота 5: Що мені робити?', 'Posao 5: Što trebam raditi?', '["Зрозуміти коротке прохання керівника", "Перепитати, що і куди", "Сказати, що готово, і запропонувати допомогу"]'::jsonb, 15, 'PUBLISHED', 5);
  v_pos := pg_temp.word(v_lesson, 'što trebam raditi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'kamo s ovim', v_pos);
  v_pos := pg_temp.word(v_lesson, 'mogu li pomoći', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pomozite mi', v_pos);
  v_pos := pg_temp.word(v_lesson, 'dođite', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pričekajte', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pogledajte', v_pos);
  v_pos := pg_temp.word(v_lesson, 'nemojte', v_pos);
  v_pos := pg_temp.word(v_lesson, 'ovako', v_pos);
  v_pos := pg_temp.word(v_lesson, 'još malo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'odmah dolazim', v_pos);
  v_pos := pg_temp.word(v_lesson, 'gotovo je', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pomesti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'složiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'isprazniti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'gurati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'spustiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'evo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pažljivo', v_pos);
  v_pos := pg_temp.word(v_lesson, 'oprati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'pripremiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'baciti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'držati', v_pos);
  v_pos := pg_temp.word(v_lesson, 'čistiti', v_pos);
  v_pos := pg_temp.word(v_lesson, 'brisati', v_pos);
  v_pos := v_pos + 1;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_gid, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_gid) on conflict do nothing;
  v_pos := pg_temp.ex(v_lesson, v_pos, '76ff125a-c00a-59b5-83e1-4083068256c8', 'fill_in_the_blank', 'Radnici ne ___ ući bez kacige.', 'smiju', '["smijem", "smije", "smijemo", "smiju"]'::jsonb, 'A0', 1, 'PUBLISHED', null, 'grammar');
  v_pos := pg_temp.ex(v_lesson, v_pos, '5d51a9cb-ff15-5650-bf2e-d6a162dc8f0d', 'multiple_choice', 'Що означає «odmah dolazim»?', 'зараз прийду', '["штовхати", "куди це", "зараз прийду", "допоможіть мені"]'::jsonb, 'A0', 2, 'PUBLISHED', 'odmah dolazim', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '2e966e4a-5dd4-54f7-8f7c-ab538fab6b73', 'multiple_choice', 'Що означає «oprati»?', 'помити', '["підготувати / приготувати", "опустити; спустити", "чи можу я допомогти", "помити"]'::jsonb, 'A0', 3, 'PUBLISHED', 'oprati', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '51c23f64-a6b5-53e1-aca2-dbba9f0a8ee7', 'multiple_choice', 'Що означає «pomozite mi»?', 'допоможіть мені', '["витирати; видаляти", "допоможіть мені", "що мені робити", "тримати"]'::jsonb, 'A0', 4, 'PUBLISHED', 'pomozite mi', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '59c5b49b-25e5-52ff-97c9-d70210bc3d9c', 'multiple_choice', 'Як хорватською «витирати; видаляти»?', 'brisati', '["oprati", "gotovo je", "brisati", "kamo s ovim"]'::jsonb, 'A0', 5, 'PUBLISHED', 'brisati', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'b1e84066-2171-532f-a5d9-10852f2b048b', 'multiple_choice', 'Як хорватською «опустити; спустити»?', 'spustiti', '["oprati", "spustiti", "pričekajte", "čistiti"]'::jsonb, 'A0', 6, 'PUBLISHED', 'spustiti', 'vocabulary');
  v_pos := pg_temp.ex(v_lesson, v_pos, '7e8c9048-d16c-5d4f-a14e-25015f70a92d', 'type_answer', 'Напишіть хорватською: «спорожнити»', 'isprazniti', null, 'A0', 7, 'PUBLISHED', 'isprazniti', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'cdf1f2f1-7904-5288-8fae-f9d1e7995df6', 'type_answer', 'Напишіть хорватською: «тримати»', 'držati', null, 'A0', 8, 'PUBLISHED', 'držati', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '200473b8-e009-5142-8249-e65073224ac1', 'type_answer', 'Напишіть хорватською: «штовхати»', 'gurati', null, 'A0', 9, 'PUBLISHED', 'gurati', 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '31fb3c24-c1e0-52c1-9d72-a1258da68959', 'sentence_builder', 'Що мені робити?', 'Što trebam raditi?', '["raditi?", "Što", "trebam"]'::jsonb, 'A0', 10, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, '96d6547c-57f0-5152-ae71-29f8dba82d02', 'sentence_builder', 'Чи можу я вам допомогти?', 'Mogu li vam pomoći?', '["Mogu", "vam", "pomoći?", "li"]'::jsonb, 'A0', 11, 'PUBLISHED', null, 'writing');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'bb161821-b758-5696-8e28-f19ad5c0b49c', 'listening', 'Прослухайте і складіть фразу', 'To možeš baciti.', '["možeš", "baciti.", "To"]'::jsonb, 'A0', 12, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'a6637f56-982f-5c57-9d80-ae6839af507c', 'listening', 'Прослухайте і складіть фразу', 'Treba isprazniti kantu.', '["Treba", "kantu.", "isprazniti"]'::jsonb, 'A0', 13, 'PUBLISHED', null, 'listening');
  v_pos := pg_temp.ex(v_lesson, v_pos, 'bc08ca6e-3745-5fc8-bd23-f66368c8c5d6', 'speaking', 'Куди це?', 'Kamo s ovim?', null, 'A0', 14, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex(v_lesson, v_pos, '3f7ae50f-9c73-50b4-beb7-e05f61c20a28', 'speaking', 'Готово! Що тепер?', 'Gotovo je! Što sada?', null, 'A0', 15, 'PUBLISHED', null, 'speaking');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '490fa0ad-c63e-51f3-8cc6-9c924f37d9a8', 'write_message', 'Кінець зміни. Напишіть начальниці, що готово (наприклад, відро порожнє або склад підметено), і спитайте, що ще робити.', 'Gotovo je! Kanta je prazna i skladište je čisto. Što još trebam raditi?', 'A0', 'PUBLISHED', '{"situation_ua": "Кінець зміни. Напишіть начальниці, що готово (наприклад, відро порожнє або склад підметено), і спитайте, що ще робити.", "points": [{"ua": "готово", "keys": [["gotov"]]}, {"ua": "що зроблено", "keys": [["prazn"], ["isprazni"], ["pome"], ["opra"], ["složi"], ["čist"]]}, {"ua": "що ще робити", "keys": [["što još"], ["što sada"], ["trebam raditi"]]}], "hints": ["gotovo je", "kanta je prazna", "skladište je čisto", "što još trebam raditi"], "models": ["Gotovo je! Kanta je prazna i skladište je čisto. Što još trebam raditi?", "Sve je gotovo. Oprala sam čaše i ispraznila kantu. Što sada?"]}'::jsonb, false, 'writing');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '490fa0ad-c63e-51f3-8cc6-9c924f37d9a8', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  v_pos := pg_temp.ex_task(v_lesson, v_pos, '82bb7e2a-db37-5475-84c7-6b5f9bdc46f5', 'mediation', 'Друг не знає хорватської. Перекажіть йому українською головне.', 'Івана просить Дар’ю помити склянки, скласти стільці й спорожнити відро.', 'A0', 'PUBLISHED', '{"situation_ua": "Друг не знає хорватської. Перекажіть йому українською головне.", "friend_ua": "Це начальниця написала Дар’ї? Що вона просить зробити?", "direction": "hr_ua", "points": [{"ua": "помити склянки", "keys": [["поми", "склян"], ["поми", "стакан"]]}, {"ua": "скласти стільці", "keys": [["стіль"]]}, {"ua": "спорожнити відро", "keys": [["відр"], ["смітт"]]}], "hints": [], "models": ["Івана просить Дар’ю помити склянки, скласти стільці й спорожнити відро."], "source_hr": "Darja, molim te:\n1. operi čaše\n2. složi stolice\n3. isprazni kantu\nHvala! Ivana"}'::jsonb, false, 'mediation');
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('exercise', '82bb7e2a-db37-5475-84c7-6b5f9bdc46f5', null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('489e4703-0696-57e2-b863-7d11804e18aa', v_lesson, 'До відкриття ресторану', 'Prije otvaranja restorana', 3051, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('25c62a50-125d-592a-913f-4a9820893b15', '489e4703-0696-57e2-b863-7d11804e18aa', 'Daša', 'Dobro jutro! Što trebam raditi?', 'Доброго ранку! Що мені робити?', 1);
  perform pg_temp.turn('0523896d-1fd3-58cd-8d79-8fdb126c6f21', '489e4703-0696-57e2-b863-7d11804e18aa', 'Kuhar', 'Dobro jutro, Dašo! Prvo treba pomesti kuhinju.', 'Доброго ранку, Дашо! Спершу треба підмести кухню.', 2);
  perform pg_temp.turn('a06dc495-902c-542c-8ca4-5e9ff328cab4', '489e4703-0696-57e2-b863-7d11804e18aa', 'Daša', 'U redu. A onda?', 'Добре. А потім?', 3);
  perform pg_temp.turn('8e517e12-d7b3-538d-bb18-9dba16fd3e29', '489e4703-0696-57e2-b863-7d11804e18aa', 'Kuhar', 'Onda treba oprati čaše i pripremiti kavu.', 'Потім треба помити склянки й приготувати каву.', 4);
  perform pg_temp.turn('89126a77-1612-5306-ae54-5a6497fce54d', '489e4703-0696-57e2-b863-7d11804e18aa', 'Daša', 'Dobro. A kamo s ovim?', 'Добре. А це куди?', 5);
  perform pg_temp.turn('9b3388a4-9a5a-5dae-bb0e-b2d1eb9644ea', '489e4703-0696-57e2-b863-7d11804e18aa', 'Kuhar', 'To možeš baciti.', 'Це можеш викинути.', 6);
  perform pg_temp.turn('eb430f77-5f29-5b8e-a4ef-c6ef2fdb9610', '489e4703-0696-57e2-b863-7d11804e18aa', 'Daša', 'Gotovo je! Mogu li pomoći?', 'Готово! Чи можу я допомогти?', 7);
  perform pg_temp.turn('64b7f2a3-b0dc-5834-be66-1d78572c04f8', '489e4703-0696-57e2-b863-7d11804e18aa', 'Kuhar', 'Bravo! Sada je pauza.', 'Молодець! Зараз перерва.', 8);
  insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status, source)
  values ('59065338-49d2-56db-9063-f8c817bf7f88', v_lesson, 'Кінець зміни', 'Kraj smjene', 3052, 'A0', 'work', 'PUBLISHED', 'claude_curriculum_a0_work');
  perform pg_temp.turn('b2c0ff13-78d7-5f90-b4af-c4303f24737b', '59065338-49d2-56db-9063-f8c817bf7f88', 'Šefica', 'Darja, dođite, molim vas!', 'Дар’є, підійдіть, будь ласка!', 1);
  perform pg_temp.turn('456ab071-2398-5c12-b1fe-cbf1593258f3', '59065338-49d2-56db-9063-f8c817bf7f88', 'Darja', 'Odmah dolazim! Što još trebam raditi?', 'Зараз прийду! Що мені ще зробити?', 2);
  perform pg_temp.turn('ce870303-e127-517a-8af0-f9ba3494178a', '59065338-49d2-56db-9063-f8c817bf7f88', 'Šefica', 'Pogledajte: kanta je puna. Treba isprazniti kantu.', 'Подивіться: відро повне. Треба спорожнити відро.', 3);
  perform pg_temp.turn('13477deb-4834-5c52-aa0f-7d241d5f001d', '59065338-49d2-56db-9063-f8c817bf7f88', 'Darja', 'Jasno. Smijem li gurati ova kolica?', 'Зрозуміло. Мені можна штовхати цей візок?', 4);
  perform pg_temp.turn('b62605ca-4d2d-5124-a1d6-7c7622e40d46', '59065338-49d2-56db-9063-f8c817bf7f88', 'Šefica', 'Smijete, ali pažljivo.', 'Можна, але обережно.', 5);
  perform pg_temp.turn('d5eb3e61-5649-536e-89df-79326f783a35', '59065338-49d2-56db-9063-f8c817bf7f88', 'Darja', 'Još malo… Evo, gotovo je!', 'Ще трохи… Ось, готово!', 6);
  perform pg_temp.turn('cd4b2546-4cfa-5369-8ddd-691b6d9d896e', '59065338-49d2-56db-9063-f8c817bf7f88', 'Šefica', 'Odlično. Hvala, Darja, i laku noć!', 'Чудово. Дякую, Дар’є, і на добраніч!', 7);
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');
end $$;

-- 4. Фрази для «Ситуацій» → «Робота» (12)
insert into public.phrases (id, text_hr, normalized, ukrainian_translation, cefr, situation, phrase_type, examples, status, source,
                            register, regionality, usage_tags, published_at)
select x.id, x.text_hr, x.normalized, x.ua, 'A0', 'work', x.phrase_type, '[]'::jsonb, 'PUBLISHED', 'claude_curriculum_a0_work', 'standard', 'general', '{}', now()
  from jsonb_to_recordset('[{"id": "b4a1f904-ed13-5dbc-93d3-d50ce66921f5", "text_hr": "Danas mi je prvi dan.", "normalized": "danas mi je prvi dan.", "ua": "Сьогодні мій перший день.", "phrase_type": "phrase"}, {"id": "4c540fa8-960a-50e7-81a4-ab05c28f1a39", "text_hr": "Tko je ovdje šef?", "normalized": "tko je ovdje sef?", "ua": "Хто тут начальник?", "phrase_type": "question"}, {"id": "8c1f2a18-3c13-5cea-9725-821a5cbccea3", "text_hr": "Kada počinje moja smjena?", "normalized": "kada pocinje moja smjena?", "ua": "Коли починається моя зміна?", "phrase_type": "question"}, {"id": "2dadaeae-1b9f-562a-a25c-6f3f9a56f49d", "text_hr": "Možemo li zamijeniti smjenu?", "normalized": "mozemo li zamijeniti smjenu?", "ua": "Можемо помінятися зміною?", "phrase_type": "question"}, {"id": "2db62a59-b212-5019-9bb2-d3096e9c07ba", "text_hr": "Kasnim deset minuta.", "normalized": "kasnim deset minuta.", "ua": "Я запізнююся на десять хвилин.", "phrase_type": "phrase"}, {"id": "6bcd7967-c659-51e8-b489-af55b19be331", "text_hr": "Danas ne mogu doći, imam temperaturu.", "normalized": "danas ne mogu doci, imam temperaturu.", "ua": "Сьогодні не можу прийти, у мене температура.", "phrase_type": "phrase"}, {"id": "65176203-d0fa-5de8-8bff-3a9803d2ca14", "text_hr": "Gdje da ovo stavim?", "normalized": "gdje da ovo stavim?", "ua": "Куди це поставити?", "phrase_type": "question"}, {"id": "425540e8-5f98-5bc0-8fce-c810d3306b7e", "text_hr": "Gotovo je. Što sada?", "normalized": "gotovo je. sto sada?", "ua": "Готово. Що тепер?", "phrase_type": "question"}, {"id": "7f08e444-f540-538c-b074-c8f61c7b0919", "text_hr": "Stroj ne radi.", "normalized": "stroj ne radi.", "ua": "Машина не працює.", "phrase_type": "phrase"}, {"id": "c08bbad5-06b1-5ef1-a293-3e25a6805a26", "text_hr": "Možete li mi to pokazati?", "normalized": "mozete li mi to pokazati?", "ua": "Можете мені це показати?", "phrase_type": "question"}, {"id": "e272b538-bed1-57cb-9c4a-238d17dd1aec", "text_hr": "Trebaju mi rukavice.", "normalized": "trebaju mi rukavice.", "ua": "Мені потрібні рукавиці.", "phrase_type": "phrase"}, {"id": "b7a4c350-1f0b-58a4-88b0-96df939c3dfb", "text_hr": "Do koliko sati danas radimo?", "normalized": "do koliko sati danas radimo?", "ua": "До котрої ми сьогодні працюємо?", "phrase_type": "question"}]'::jsonb) as x(id uuid, text_hr text, normalized text, ua text, phrase_type text)
on conflict do nothing;

-- 5. Тексти для читання (2)
insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)
values ('RD-A0-023', 'A0', 'message', 'work', 12, 'Записка: що зробити до відкриття', 'Poruka: prije otvaranja',
        'Dobro jutro, Dašo!
Prije otvaranja treba:
– pomesti skladište
– isprazniti kantu
– oprati čaše.
Počinjemo u osam. Danas dolazim kasnije.
Hvala! Ivana',
        'Доброго ранку, Дашо!
До відкриття треба:
– підмести склад
– спорожнити відро
– помити склянки.
Починаємо о восьмій. Сьогодні я прийду пізніше.
Дякую! Івана',
        '[{"form": "dobro", "lemma": "dobro jutro", "ua": "доброго ранку", "lesson": true, "pos": "сталий вираз", "gram": "частина вітання «dobro jutro»"}, {"form": "jutro", "lemma": "jutro", "ua": "ранок", "lesson": true, "pos": "іменник, середній рід"}, {"form": "dašo", "lemma": "Daša", "ua": "Даша", "lesson": false, "pos": "ім’я", "gram": "кличний відмінок (звертання)"}, {"form": "prije", "lemma": "prije", "ua": "до; перед", "lesson": true, "pos": "прийменник + родовий відмінок"}, {"form": "otvaranja", "lemma": "otvaranje", "ua": "відкриття", "lesson": false, "pos": "іменник, середній рід", "gram": "родовий відмінок (кого? чого?), однина (після «prije»)"}, {"form": "treba", "lemma": "trebati", "ua": "потребувати; «treba» — треба", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час, безособово: «treba» + інфінітив — треба"}, {"form": "pomesti", "lemma": "pomesti", "ua": "підмести", "lesson": true, "pos": "дієслово, доконаний вид (що зробити?)"}, {"form": "skladište", "lemma": "skladište", "ua": "склад", "lesson": true, "pos": "іменник, середній рід"}, {"form": "isprazniti", "lemma": "isprazniti", "ua": "спорожнити", "lesson": true, "pos": "дієслово, доконаний вид (що зробити?)"}, {"form": "kantu", "lemma": "kanta", "ua": "відро", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), однина"}, {"form": "oprati", "lemma": "oprati", "ua": "помити", "lesson": true, "pos": "дієслово, доконаний вид (що зробити?)"}, {"form": "čaše", "lemma": "čaša", "ua": "склянка", "lesson": true, "pos": "іменник, жіночий рід", "gram": "знахідний відмінок (кого? що?), множина"}, {"form": "počinjemo", "lemma": "počinjati", "ua": "починати", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: ми"}, {"form": "u", "lemma": "u", "ua": "у; в; о (котрій годині)", "lesson": false, "pos": "прийменник", "gram": "у «u osam» — о котрій?"}, {"form": "osam", "lemma": "osam", "ua": "вісім", "lesson": true, "pos": "числівник"}, {"form": "danas", "lemma": "danas", "ua": "сьогодні", "lesson": true, "pos": "прислівник"}, {"form": "dolazim", "lemma": "dolaziti", "ua": "приходити", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "теперішній час: я"}, {"form": "kasnije", "lemma": "kasnije", "ua": "пізніше", "lesson": true, "pos": "прислівник"}, {"form": "hvala", "lemma": "hvala", "ua": "дякую", "lesson": true, "pos": "сталий вираз"}, {"form": "ivana", "lemma": "Ivana", "ua": "Івана", "lesson": false, "pos": "ім’я"}]'::jsonb,
        '[{"question_ua": "Що треба підмести?", "options": ["Склад", "Кухню", "Офіс"], "answer": "Склад"}, {"question_ua": "О котрій починають?", "options": ["О восьмій", "О сьомій", "О дев’ятій"], "answer": "О восьмій"}, {"question_ua": "Хто сьогодні прийде пізніше?", "options": ["Івана", "Даша", "Ніхто"], "answer": "Івана"}]'::jsonb, 20, 0.850, 23, 'PUBLISHED', 'claude_curriculum_a0_work')
on conflict (code) do nothing;
insert into public.reading_texts (code, cefr, text_type, situation, module_order, title_ua, title_hr, body_hr, body_ua, glossary, questions, word_count, known_ratio, order_index, status, source)
values ('RD-A0-024', 'A0', 'sign', 'work', 12, 'Табличка на складі', 'Natpis u skladištu',
        'SKLADIŠTE
Oprez, viličar!
Ulaz samo s kacigom.
Nosite radne cipele i rukavice.
Bez bedža ulaz je zabranjen.
Prva pomoć je u uredu.',
        'СКЛАД
Обережно, навантажувач!
Вхід лише в касці.
Носіть робоче взуття й рукавиці.
Без бейджа вхід заборонено.
Аптечка — в офісі.',
        '[{"form": "skladište", "lemma": "skladište", "ua": "склад", "lesson": true, "pos": "іменник, середній рід"}, {"form": "oprez", "lemma": "oprez", "ua": "обережно", "lesson": true, "pos": "іменник, чоловічий рід; на табличках — вигук"}, {"form": "viličar", "lemma": "viličar", "ua": "вилковий навантажувач", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "ulaz", "lemma": "ulaz", "ua": "вхід", "lesson": true, "pos": "іменник, чоловічий рід"}, {"form": "samo", "lemma": "samo", "ua": "тільки; лише", "lesson": true, "pos": "прислівник"}, {"form": "s", "lemma": "s", "ua": "з (разом із)", "lesson": false, "pos": "прийменник «з» + орудний відмінок"}, {"form": "kacigom", "lemma": "kaciga", "ua": "шолом; каска", "lesson": true, "pos": "іменник, жіночий рід", "gram": "орудний відмінок (ким? чим?), однина: «s kacigom» — у касці"}, {"form": "nosite", "lemma": "nositi", "ua": "носити", "lesson": true, "pos": "дієслово, недоконаний вид (що робити?)", "gram": "наказовий спосіб: ви (носіть!)"}, {"form": "radne", "lemma": "radne cipele", "ua": "робоче взуття", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «radne cipele»"}, {"form": "cipele", "lemma": "cipele", "ua": "взуття; туфлі", "lesson": true, "pos": "іменник, жіночий рід, множина", "gram": "знахідний відмінок (кого? що?)"}, {"form": "i", "lemma": "i", "ua": "і; та", "lesson": false, "pos": "сполучник"}, {"form": "rukavice", "lemma": "rukavice", "ua": "рукавиці", "lesson": true, "pos": "іменник, жіночий рід, множина", "gram": "знахідний відмінок (кого? що?)"}, {"form": "bez", "lemma": "bez", "ua": "без", "lesson": false, "pos": "прийменник + родовий відмінок"}, {"form": "bedža", "lemma": "bedž", "ua": "бейдж", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "родовий відмінок (кого? чого?), однина (після «bez»)"}, {"form": "je", "lemma": "biti", "ua": "бути; є", "lesson": true, "pos": "дієслово «бути» (недоконаний вид)", "gram": "теперішній час: він / вона / воно"}, {"form": "zabranjen", "lemma": "zabranjen", "ua": "заборонений", "lesson": true, "pos": "прикметник"}, {"form": "prva", "lemma": "prva pomoć", "ua": "перша допомога; аптечка", "lesson": true, "pos": "сталий вираз", "gram": "частина виразу «prva pomoć»"}, {"form": "pomoć", "lemma": "pomoć", "ua": "допомога", "lesson": true, "pos": "іменник, жіночий рід"}, {"form": "u", "lemma": "u", "ua": "у; в", "lesson": false, "pos": "прийменник + місцевий відмінок — де?"}, {"form": "uredu", "lemma": "ured", "ua": "офіс", "lesson": true, "pos": "іменник, чоловічий рід", "gram": "місцевий відмінок (де?), однина"}]'::jsonb,
        '[{"question_ua": "У чому можна заходити на склад?", "options": ["У касці", "У фартусі", "У будь-якому одязі"], "answer": "У касці"}, {"question_ua": "Без чого не пустять?", "options": ["Без бейджа", "Без сканера", "Без візка"], "answer": "Без бейджа"}, {"question_ua": "Де аптечка?", "options": ["В офісі", "Біля входу", "На палеті"], "answer": "В офісі"}]'::jsonb, 22, 0.955, 24, 'PUBLISHED', 'claude_curriculum_a0_work')
on conflict (code) do nothing;

-- 6. Типові помилки (3) — картка в уроці зі словом
insert into public.linguistic_errors (code, category, cefr, title_ua, incorrect_text, correct_text, explanation_ua, examples, lexeme_id, status, source)
values ('UKR-HR-0087', 'cases', 'A0', '«Працюю ким» — «radim kao» + називний', 'Radim konobaricom.', 'Radim kao konobarica.', 'Українською — орудний відмінок: «працюю офіціанткою». Хорватською — radim kao і професія в називному: radim kao konobarica, kao vozač, kao kuhar.', '[{"hr": "Daša radi kao prodavačica.", "ua": "Даша працює продавчинею."}, {"hr": "Radim kao vozač.", "ua": "Я працюю водієм."}]'::jsonb,
        (select id from public.lexemes where lower(lemma) = 'radim kao' and status = 'PUBLISHED'), 'PUBLISHED', 'claude_curriculum_a0_work')
on conflict (code) do nothing;
insert into public.linguistic_errors (code, category, cefr, title_ua, incorrect_text, correct_text, explanation_ua, examples, lexeme_id, status, source)
values ('UKR-HR-0088', 'prepositions', 'A0', 'Na posao, na poslu — а не «u»', 'Idem u posao.', 'Idem na posao.', 'З posao — прийменник na: куди? — na posao, де? — na poslu. Звідки? — s posla. Змінюється закінчення, а не лише прийменник.', '[{"hr": "Ujutro idem na posao.", "ua": "Уранці я йду на роботу."}, {"hr": "Marko je na poslu.", "ua": "Марко на роботі."}]'::jsonb,
        (select id from public.lexemes where lower(lemma) = 'na posao' and status = 'PUBLISHED'), 'PUBLISHED', 'claude_curriculum_a0_work')
on conflict (code) do nothing;
insert into public.linguistic_errors (code, category, cefr, title_ua, incorrect_text, correct_text, explanation_ua, examples, lexeme_id, status, source)
values ('UKR-HR-0089', 'verb_patterns', 'A0', 'Trebaju mi rukavice: дієслово — за річчю', 'Treba mi rukavice.', 'Trebaju mi rukavice.', 'Дієслово узгоджується з річчю, яка потрібна: одна — treba mi (treba mi kanta), кілька — trebaju mi (trebaju mi krpe). Так само українською: «потрібне відро», але «потрібні ганчірки».', '[{"hr": "Treba mi alat.", "ua": "Мені потрібен інструмент."}, {"hr": "Trebaju mi tri vreće.", "ua": "Мені потрібні три мішки."}]'::jsonb,
        (select id from public.lexemes where lower(lemma) = 'treba mi' and status = 'PUBLISHED'), 'PUBLISHED', 'claude_curriculum_a0_work')
on conflict (code) do nothing;

-- Журнал перевірки фраз, текстів і типових помилок
insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
select t.kind, t.id, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.'
  from (select 'phrase' as kind, id from public.phrases where source = 'claude_curriculum_a0_work'
        union all select 'reading_text', id from public.reading_texts where source = 'claude_curriculum_a0_work'
        union all select 'linguistic_error', id from public.linguistic_errors where source = 'claude_curriculum_a0_work') t
 where not exists (select 1 from public.content_reviews c where c.entity_id = t.id and c.notes = 'a0_work 20261224: модуль A0.12 «Posao: prvi dani» (поза рівнем) за схемою уроків за темою (curriculum_a0_v4). Бета, потрібна перевірка носієм.');

-- Самоперевірка: якщо щось не так — усе відкочується
do $$
declare v_words int; v_new int; v_bad int;
begin
  select count(*) into v_new from public.lexemes where source = 'claude_curriculum_a0_work' and status = 'PUBLISHED';
  select count(*) into v_words from public.lesson_items li join public.lessons l on l.id = li.lesson_id
   where l.unit_id = '428a377c-a102-58d8-b037-e20861d24de3' and li.item_type = 'lexeme';
  if v_new <> 82 or v_words <> 121 then raise exception 'Слів: нових %, в уроках % (очікувалось 82 і 121)', v_new, v_words; end if;
  select count(*) into v_bad from public.lessons l where l.unit_id = '428a377c-a102-58d8-b037-e20861d24de3'
     and ((select count(*) from public.conversations c where c.lesson_id = l.id and c.status = 'PUBLISHED') <> 2
          or (select count(*) from public.lesson_items li where li.lesson_id = l.id and li.item_type = 'exercise' and li.required) <> 15
          or (select count(*) from public.lesson_items li where li.lesson_id = l.id and li.item_type = 'exercise' and not li.required) <> 2);
  if v_bad > 0 or (select count(*) from public.lessons where unit_id = '428a377c-a102-58d8-b037-e20861d24de3' and status = 'PUBLISHED') <> 5 then
    raise exception 'Уроки модуля A0.12: неправильний склад (%)', v_bad;
  end if;
  if (select track from public.modules where id = '154a606b-bef2-55e3-aec7-15327cc2386f') <> 'extra' then raise exception 'Модуль A0.12 має бути поза рівнем'; end if;
  if (select count(*) from public.phrases where source = 'claude_curriculum_a0_work') <> 12
     or (select count(*) from public.reading_texts where source = 'claude_curriculum_a0_work') <> 2
     or (select count(*) from public.linguistic_errors where source = 'claude_curriculum_a0_work' and lexeme_id is not null) <> 3 then
    raise exception 'Фрази, тексти чи типові помилки: не та кількість (такі вже є з іншим кодом?)';
  end if;
  raise notice 'Готово: 20261224_a0_work_module.sql — уроків 5, слів %, нових %, фраз 12, текстів 2, типових помилок 3', v_words, v_new;
end $$;

commit;

-- =====================================================================
-- «Змініть форму слова»: проба на 3 темах граматики
-- Згенеровано: python3 -B scripts/gen_change_form.py (не редагуйте вручну). Після міграції M44.
--   * 30 нових вправ change_form (Прикметники: узгодження з іменником, Знахідний відмінок, Теперішній час); в уроки не додаються — лише «Потренувати тему».
--   * 19 наявних «Вставте слово» отримують тему (grammar_topic_id). Поле нове й порожнє, тож старої версії немає; тексти не змінюються.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20270113_1_change_form_trial.sql — нових вправ: 30, позначених: 19» (у копії бази з нуля позначених може бути менше).
-- =====================================================================

do $$
declare
  v_new constant jsonb := '[{"id": "4dbd4a6e-e1af-5563-8fdf-7fc1eb86f67b", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "Ovo je ___ kuća.", "a": "nova", "n": 1, "task": {"base": "nov", "ua": "Це новий будинок.", "rule_ua": "«Kuća» — жіночий рід, хоч українською «будинок» — чоловічий. Прикметник — на «-a»."}},
{"id": "3f903218-6422-5f42-bf94-9118b17fe722", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "More je danas ___.", "a": "hladno", "n": 2, "task": {"base": "hladan", "ua": "Море сьогодні холодне.", "rule_ua": "«More» — середній рід, прикметник — на «-o». Голосна «a» перед «n» випадає."}},
{"id": "bb7f3a5a-dd34-581b-a6b6-16ef61484380", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "Juha je jako ___.", "a": "slana", "n": 3, "task": {"base": "slan", "ua": "Суп дуже солоний.", "rule_ua": "«Juha» — жіночий рід, хоч українською «суп» — чоловічий. Прикметник — на «-a»."}},
{"id": "4c200e8f-50a9-5e6a-82d1-2e80a7c0a623", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "Ovo je ___ vino.", "a": "dobro", "n": 4, "task": {"base": "dobar", "ua": "Це добре вино.", "rule_ua": "«Vino» — середній рід, прикметник — на «-o». Голосна «a» перед «r» випадає."}},
{"id": "7a0ee011-9908-5eec-acf8-edbcf7782fa4", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "Moja sestra je ___.", "a": "umorna", "n": 5, "task": {"base": "umoran", "ua": "Моя сестра втомлена.", "rule_ua": "«Sestra» — жіночий рід, прикметник — на «-a». Голосна «a» перед «n» випадає."}},
{"id": "1cb86a0f-122e-5840-a943-baa750ad2083", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "Mlijeko je ___.", "a": "svježe", "n": 6, "task": {"base": "svjež", "ua": "Молоко свіже.", "rule_ua": "«Mlijeko» — середній рід. Після м’якого приголосного («ž, š, č, ć») — «-e», а не «-o»."}},
{"id": "461248c9-d600-5d6e-b7fd-e94b025e1b31", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "Moje cipele su ___.", "a": "prljave", "n": 7, "task": {"base": "prljav", "ua": "Мої черевики брудні.", "rule_ua": "«Cipele» — множина жіночого роду («cipela»), прикметник — на «-e»."}},
{"id": "00b31331-63c7-5137-a790-02668505e368", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "Moji susjedi su jako ___.", "a": "ljubazni", "n": 8, "task": {"base": "ljubazan", "ua": "Мої сусіди дуже люб’язні.", "rule_ua": "«Susjedi» — множина чоловічого роду, прикметник — на «-i». Голосна «a» перед «n» випадає."}},
{"id": "549dc078-ab9a-5c60-9b06-8c9692646d7c", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "Ova haljina je jako ___.", "a": "lijepa", "n": 9, "task": {"base": "lijep", "ua": "Ця сукня дуже гарна.", "rule_ua": "«Haljina» — жіночий рід, прикметник — на «-a»."}},
{"id": "d46e12b3-f2a6-572a-9e5a-9faf245017cf", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "level": "A0", "q": "Ovo je ___ pitanje.", "a": "važno", "n": 10, "task": {"base": "važan", "ua": "Це важливе запитання.", "rule_ua": "«Pitanje» — середній рід, прикметник — на «-o». Голосна «a» перед «n» випадає."}},
{"id": "1dbde47d-a71e-54bd-a1bc-feab08586384", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Trebam ___ za Zadar.", "a": "kartu", "n": 1, "task": {"base": "karta", "ua": "Мені потрібен квиток до Задара.", "rule_ua": "«Trebam» — кого? що? Це знахідний відмінок. Жіночий рід: «-a» → «-u»."}},
{"id": "eeb81b8e-4bfa-5f2a-a20c-d3cdfe4c0a0e", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Čekam ___ ispred kina.", "a": "prijatelja", "n": 2, "task": {"base": "prijatelj", "ua": "Я чекаю на друга перед кінотеатром.", "rule_ua": "«Čekam» — кого? що? Чоловічий рід, жива істота: додаємо «-a»."}},
{"id": "8d050d1b-1e14-5141-b5f8-5ee0c2251af8", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Imam ___ i brata.", "a": "sestru", "n": 3, "task": {"base": "sestra", "ua": "У мене є сестра й брат.", "rule_ua": "Українською «у мене є» — хто? А хорватською «imam» — кого? що? Жіночий рід: «-a» → «-u»."}},
{"id": "c09fcf50-3483-539b-bcd9-2b142235b5c4", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Zovem ___ jer dijete ima temperaturu.", "a": "liječnika", "n": 4, "task": {"base": "liječnik", "ua": "Я телефоную лікареві, бо в дитини температура.", "rule_ua": "Українською телефонуємо кому, а хорватською «zovem» — кого? Чоловічий рід, жива істота: додаємо «-a»."}},
{"id": "53a57eb2-766d-5ef0-8844-093c6e5f4d5c", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Djeca vole ___.", "a": "kolače", "n": 5, "task": {"base": "kolač", "ua": "Діти люблять тістечка.", "rule_ua": "«Vole» — кого? що? У перекладі — множина: чоловічий рід у знахідному множини має «-e»."}},
{"id": "76c4cc17-5236-59ac-925c-06bb2a2429b9", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Tražim ___ jaknu.", "a": "novu", "n": 6, "task": {"base": "nov", "ua": "Я шукаю нову куртку.", "rule_ua": "Прикметник змінюється разом з іменником: «jaknu» — знахідний, жіночий рід, тож і прикметник — на «-u»."}},
{"id": "5e0cf34d-fc0d-508c-afa0-0318fc9bc53c", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Svaki dan hranim ___.", "a": "psa", "n": 7, "task": {"base": "pas", "ua": "Я щодня годую собаку.", "rule_ua": "«Hranim» — кого? Чоловічий рід, жива істота: додаємо «-a», а голосна «a» всередині слова випадає."}},
{"id": "6d19ca4e-a860-5b88-a661-f6d3f2a475fd", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Ovo je poklon za ___.", "a": "baku", "n": 8, "task": {"base": "baka", "ua": "Це подарунок для бабусі.", "rule_ua": "Після «za» — знахідний, а не родовий, як після українського «для». Жіночий рід: «-a» → «-u»."}},
{"id": "4cdf27c7-6a3b-531b-b8fb-58cb1ede4cd5", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Pijemo ___ s limunom.", "a": "vodu", "n": 9, "task": {"base": "voda", "ua": "Ми п’ємо воду з лимоном.", "rule_ua": "«Pijemo» — кого? що? Це знахідний відмінок. Жіночий рід: «-a» → «-u»."}},
{"id": "ca8f2774-8ac1-5831-add5-62fc0af4263f", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "level": "A1", "q": "Jedem samo zelene ___.", "a": "jabuke", "n": 10, "task": {"base": "jabuka", "ua": "Я їм лише зелені яблука.", "rule_ua": "«Jedem» — кого? що? «Zelene» — множина: жіночий рід у знахідному множини має «-e»."}},
{"id": "3e932bd9-8209-57c9-8b31-f5d666b894af", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Oni ___ u banci.", "a": "rade", "n": 1, "task": {"base": "raditi", "ua": "Вони працюють у банку.", "rule_ua": "Дієслово групи «-im» («radim»): «вони» — закінчення «-e»."}},
{"id": "b566c106-2d62-5345-acec-f05ac404d922", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Mi ___ vlak za Split.", "a": "čekamo", "n": 2, "task": {"base": "čekati", "ua": "Ми чекаємо на потяг до Спліта.", "rule_ua": "Дієслово групи «-am» («čekam»): «ми» — закінчення «-amo»."}},
{"id": "a53389a4-1bfa-52ea-a705-b883cee7abaf", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Kamo ___ sutra?", "a": "ideš", "n": 3, "task": {"base": "ići", "ua": "Куди ти йдеш завтра?", "rule_ua": "Дієслово «ići» треба запам’ятати: «ja idem». «Ти» — закінчення «-eš»."}},
{"id": "385a76ec-89a0-5549-bf56-b5ad005f42eb", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Moji roditelji ___ čaj.", "a": "piju", "n": 4, "task": {"base": "piti", "ua": "Мої батьки п’ють чай.", "rule_ua": "Дієслово групи «-em» («pijem»): «вони» — закінчення «-u»."}},
{"id": "50c7c6db-e5a4-5844-9e33-f3965c03f558", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Daša ___ popis za kupovinu.", "a": "piše", "n": 5, "task": {"base": "pisati", "ua": "Даша пише список покупок.", "rule_ua": "Основа змінюється: «ja pišem». «Вона» — та сама основа без «-m»."}},
{"id": "7a86f9a3-a623-53d8-be93-40f2a1c0d83d", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Ja ___ kruh u pekari.", "a": "kupujem", "n": 6, "task": {"base": "kupovati", "ua": "Я купую хліб у пекарні.", "rule_ua": "Дієслова на «-ovati» у теперішньому часі мають «-uj-»: «putovati» → «putujem»."}},
{"id": "0acfbd54-5f62-5fcb-9812-d08f69b109a0", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Vi jako dobro ___ hrvatski.", "a": "govorite", "n": 7, "task": {"base": "govoriti", "ua": "Ви дуже добре говорите хорватською.", "rule_ua": "Дієслово групи «-im» («govorim»): «ви» — закінчення «-ite»."}},
{"id": "5b2f284d-89e1-5505-b124-7405e39f72af", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Gdje ___ auto?", "a": "parkiraš", "n": 8, "task": {"base": "parkirati", "ua": "Де ти паркуєш авто?", "rule_ua": "Дієслова на «-irati» змінюються як «čitati» («čitaš»), без «-uj-»."}},
{"id": "a1cff8c9-6557-5334-818c-53894cc5345d", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Danas ne ___ doći.", "a": "mogu", "n": 9, "task": {"base": "moći", "ua": "Сьогодні я не можу прийти.", "rule_ua": "Дієслово «moći» — виняток: «ja» має закінчення «-u», а основа — «g» замість «ć»."}},
{"id": "f812dec1-a51d-51bc-ae92-e728673c0379", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "level": "A1", "q": "Moja sestra ___ u Zadru.", "a": "živi", "n": 10, "task": {"base": "živjeti", "ua": "Моя сестра живе в Задарі.", "rule_ua": "Дієслово групи «-im» («živim»): «вона» — закінчення «-i»."}}]';
  v_tags constant jsonb := '[{"id": "2f5efc2d-a1bf-547f-96bc-e92d06e4e31f", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "a": "sretna"},
{"id": "fdbeb230-09ea-5e88-94fb-46548737282d", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "a": "Sretna"},
{"id": "f4e9383c-71b6-547d-bfd4-23dd776f7012", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "a": "visoka"},
{"id": "fa3a799d-6c2a-56c5-9be3-f58870544239", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "a": "prugasta"},
{"id": "34af4302-290b-5968-bd6c-c3d1da045457", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "a": "mala"},
{"id": "e3d0997c-5227-5ceb-b195-117c16a3c1cd", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "a": "ukusna"},
{"id": "aa0884f6-607c-544b-bf7c-9df1316e5d2b", "topic": "87d9e203-7b7e-5937-a36b-46e64d4ab14a", "a": "stare"},
{"id": "ce472855-7f0c-5642-8500-150f697c08a6", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "a": "mačića"},
{"id": "c077a8a9-d139-52bb-8a91-1431358b5ce2", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "a": "kajganu"},
{"id": "a0233116-8869-5334-858c-65baff0d4155", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "a": "pitu"},
{"id": "ad66e3bc-f97a-5bf9-a19a-27198bc59014", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "a": "toplu"},
{"id": "f52a15f1-645f-5988-9e1f-82c1bc275007", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "a": "narukvicu"},
{"id": "40e1f701-3a5a-5f35-b402-ae752b092f01", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "a": "žarulju"},
{"id": "0406bcd1-bd81-5471-b973-c09a72e2211b", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "a": "medvjeda"},
{"id": "08c6d73f-0a8c-584e-a550-385cb85a9439", "topic": "0db658cb-b2ed-5719-bced-f95a93cf15ce", "a": "tekući"},
{"id": "46ef9f03-2233-51aa-b884-09ceaf0aeec4", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "a": "čistim"},
{"id": "151cfdcc-882c-53d9-ab7c-277767c3f8ae", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "a": "počinje"},
{"id": "17a5827d-31aa-5efb-83cf-3fd54bf89e8e", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "a": "plete"},
{"id": "d1d212c3-9e4f-5131-b738-3aa1a8fd2448", "topic": "387f7bea-839e-56ae-bbfd-213aacbe7c26", "a": "zanimam"}]';
  v_n integer;
  v_t integer;
begin
  select count(*) into v_n from public.grammar_topics where status = 'PUBLISHED' and id in (select (x ->> 'topic')::uuid from jsonb_array_elements(v_new) x);
  if v_n <> 3 then raise exception 'Тем граматики: % замість 3 — звірте базу', v_n; end if;
  if exists (select 1 from jsonb_to_recordset(v_tags) d(id uuid, a text) join public.exercises e on e.id = d.id
              where e.correct_answer <> d.a or e.exercise_type <> 'fill_in_the_blank') then
    raise exception 'Вправа для позначки — не та, що очікували: звірте базу';
  end if;

  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, task, grammar_topic_id)
  select d.id, 'change_form', d.q, d.a, null, d.level, d.n, 'PUBLISHED', d.task, d.topic
    from jsonb_to_recordset(v_new) d(id uuid, topic uuid, level text, q text, a text, n integer, task jsonb)
  on conflict (id) do nothing;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  select 'exercise', d.id, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'change_form_trial: «Змініть форму слова». Бета, потрібна перевірка носієм.'
    from jsonb_to_recordset(v_new) d(id uuid)
   where not exists (select 1 from public.content_reviews c where c.entity_type = 'exercise' and c.entity_id = d.id and c.notes like 'change_form_trial:%');

  update public.exercises e set grammar_topic_id = d.topic
    from jsonb_to_recordset(v_tags) d(id uuid, topic uuid)
   where e.id = d.id and e.grammar_topic_id is null;

  select count(*) filter (where exercise_type = 'change_form'), count(*) filter (where exercise_type = 'fill_in_the_blank') into v_n, v_t
    from public.exercises where grammar_topic_id is not null and status = 'PUBLISHED'
     and id in (select (x ->> 'id')::uuid from jsonb_array_elements(v_new || v_tags) x);
  if v_n <> 30 then raise exception 'Нових вправ: % замість 30', v_n; end if;
  raise notice 'Готово: 20270113_1_change_form_trial.sql — нових вправ: %, позначених: %', v_n, v_t;
end $$;

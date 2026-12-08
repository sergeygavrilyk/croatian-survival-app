-- =====================================================================
-- Вправи переказу: ясно, хто пише (говорить) і кому · 2026-12-08
-- Генератор: scripts/gen_mediation_who_fix.py (файл не правити вручну).
--
-- 60 опублікованих вправ «Перекажіть другу» (exercise_type = 'mediation'):
--   * питання (33): «друг / він» → «подруга / вона», де друг у зразку — жінка;
--   * репліка друга (29): названо, хто написав чи сказав і кому, або до кого звернутися.
-- Хорватський текст (source_hr), зразки (models), пункти й ключі перевірки — без змін.
-- Стара версія кожної вправи — content_versions, запис — content_reviews.
-- Повторний запуск нічого не змінює.
-- Тест: supabase/tests/mediation_who_to_whom.test.sql → «ALL TESTS PASSED».
-- =====================================================================
do $mwho$
declare
  c_note constant text := 'mediation_who_to_whom 2026-12-08: ясно, хто пише і кому';
  r record;
  v_q text;
  v_f text;
  v_changed int := 0;
  v_missing int := 0;
begin
  for r in select * from jsonb_to_recordset($json$
    [
    {
    "id": "03333f71-e37f-5388-8b1b-59d1829c75a5",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку moja kolegica"
    },
    {
    "id": "059fbc55-cec5-5148-acad-ee58af2a9acd",
    "q": null,
    "f": "Скажи Марку, що я планую відкрити своє кафе і хочу з ним порадитися.",
    "why": "«Скажи йому» — невідомо кому"
    },
    {
    "id": "06a9df00-9e96-5102-9e3c-f762099763e4",
    "q": null,
    "f": "Даша тобі пише? Що вона хоче?",
    "why": "не сказано, кому пише Даша"
    },
    {
    "id": "0b580f49-e5b5-5f22-9a9d-adb4ba6c9625",
    "q": null,
    "f": "Що мені написали з фірми після співбесіди?",
    "why": "«вони» — невідомо хто"
    },
    {
    "id": "146c51be-b748-5f0e-bb1b-0f4ade15435e",
    "q": null,
    "f": "Спитай у службовиці, чи потрібен апостиль на дипломі і чи можна подати заяву онлайн.",
    "why": "не сказано, у кого спитати"
    },
    {
    "id": "17bb2967-0ed6-5b3d-b14f-4be3981369fa",
    "q": null,
    "f": "Що мені написав новий колега?",
    "why": "«він» — невідомо хто"
    },
    {
    "id": "1a44f4b3-4b2a-5a6e-b32a-3a26a68bb069",
    "q": null,
    "f": "Спитай у податковій, чи може мій бухгалтер отримати доступ до моєї е-Порезної.",
    "why": "не сказано, у кого спитати"
    },
    {
    "id": "1ca861b8-f822-53b0-9d10-8fd0b4d502a3",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку moja kolegica"
    },
    {
    "id": "241f187b-a24c-57f2-a845-e6bab1c6a569",
    "q": "Подруга не знає хорватської. Передайте хорватською те, що вона просить.",
    "f": null,
    "why": "у зразку moja prijateljica"
    },
    {
    "id": "26102497-87b7-5bad-83fc-a765587ff085",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку njezina kći"
    },
    {
    "id": "26caf34d-a6c3-5eb3-9889-15cf23c6a70e",
    "q": null,
    "f": "Колега тобі щось розповідає. Що в неї завтра?",
    "why": "«в неї» — невідомо хто"
    },
    {
    "id": "2af5c20f-5f7c-5e0a-9a50-cd7ae6f24815",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку moja prijateljica"
    },
    {
    "id": "2db0d7cf-56b8-550d-9e72-9ffe929bccd3",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку osim ako je šef ne zadrži (je — її)"
    },
    {
    "id": "30998a4e-b71c-59bc-94dc-5adc29871f54",
    "q": null,
    "f": "Що пишуть у нашому чаті про Марка?",
    "why": "не сказано, хто й де це пише"
    },
    {
    "id": "34b7a720-5d68-5285-83ea-d484e99050c3",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку njezin sin"
    },
    {
    "id": "35667583-1a15-5994-ba39-4cd2bfdf0155",
    "q": null,
    "f": "Спитай у службі зайнятості, чи можна отримати грант на самозайнятість, якщо я іноземець з тимчасовим захистом.",
    "why": "не сказано, у кого спитати"
    },
    {
    "id": "39786143-e03e-5ebe-9c59-6e0dad9e1784",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку njezinoj kćeri"
    },
    {
    "id": "39f951e9-597d-56fe-af55-e6864c32b277",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "подруга: «я дуже вдячна», у зразку je zahvalna"
    },
    {
    "id": "3c53bd90-30fa-55de-a3f5-12f6800c7777",
    "q": null,
    "f": "Спитай у секретарки школи, які документи потрібні для переходу дитини в іншу школу.",
    "why": "не сказано, у кого спитати"
    },
    {
    "id": "3d98721e-44fe-5cd9-90c8-728e26c9bbc7",
    "q": null,
    "f": "Що мені написала сусідка по квартирі?",
    "why": "не сказано, кому пише сусідка"
    },
    {
    "id": "45087d73-b58d-5058-80bc-6081d9c34102",
    "q": "Подруга не знає хорватської. Передайте хорватською те, що вона просить.",
    "f": null,
    "why": "у зразку moja prijateljica"
    },
    {
    "id": "4580690a-c144-5cca-962d-036e6bf4cbf4",
    "q": "Подруга не знає хорватської. Передайте хорватською те, що вона просить.",
    "f": null,
    "why": "у зразку moja prijateljica"
    },
    {
    "id": "46074d2f-6bb7-5f59-af22-2a9ae1f152ad",
    "q": null,
    "f": "Даша показує тобі фото. Що вона розповідає?",
    "why": "«вона» — невідомо хто"
    },
    {
    "id": "4855fc97-e51d-5c0d-a963-7d628db21f3a",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "подруга: «я була відмінницею»"
    },
    {
    "id": "4a2d2d44-5974-53a2-87f4-5bb99c3ba06c",
    "q": "Подруга не знає хорватської. Передайте хорватською те, що вона просить.",
    "f": null,
    "why": "у зразку njezin sin"
    },
    {
    "id": "5035b0fd-194f-5736-92ce-6f7f00e2a9ab",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "подруга: «я б теж хотіла», у зразку ona"
    },
    {
    "id": "50bcad89-1636-535e-9f5f-d5f9d34c8fb7",
    "q": null,
    "f": "Що відповідають у лікаря? Ти ж туди телефонуєш.",
    "why": "«Ти дзвонила» — друг звертався до учня як до жінки"
    },
    {
    "id": "60bd05ff-7132-5bd2-8dc4-d7173c0f3734",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку njezina baka"
    },
    {
    "id": "75a8ee13-0847-5452-b4c3-9ae37c167ed1",
    "q": "Подруга не знає хорватської. Передайте хорватською те, що вона просить.",
    "f": "Спитай на курсах, чи є вечірні заняття — я вдень працюю.",
    "why": "у зразку moja prijateljica; не сказано, у кого спитати"
    },
    {
    "id": "7f1128e9-0200-5063-9fab-cfb5eb9c2fb6",
    "q": "Подруга не знає хорватської. Перекажіть їй українською головне.",
    "f": null,
    "why": "друг каже «Я ж доглядальниця» — це подруга"
    },
    {
    "id": "8452572a-0cbf-55bc-9e26-9d409b81a2b5",
    "q": null,
    "f": "Моя колега прокоментувала моє фото. Що вона пише?",
    "why": "«вона» — невідомо хто"
    },
    {
    "id": "862f0c61-eb82-5c99-bc0e-26a26689186b",
    "q": "Подруга не знає хорватської. Перекажіть їй українською головне.",
    "f": null,
    "why": "друг каже «Я вже зрізала бирку» — це подруга"
    },
    {
    "id": "86dc17ed-640f-5309-85db-38fe87ec69b6",
    "q": "Подруга не знає хорватської. Передайте хорватською те, що вона просить.",
    "f": null,
    "why": "у зразку moja prijateljica"
    },
    {
    "id": "8ae6f3d8-b813-56b9-b8c2-c2114c0a3752",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "подруга: «я замкнулася»"
    },
    {
    "id": "91477bd3-c470-50a1-b62c-d064d85d274a",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку ona"
    },
    {
    "id": "9210a5ff-f74f-5d0e-8ede-57203ae80d46",
    "q": null,
    "f": "Спитай у сусіда, куди здати стару пральну машину й фарби.",
    "why": "не сказано, у кого спитати"
    },
    {
    "id": "9306b2ec-b99b-5e5c-aa8f-694b5891376b",
    "q": null,
    "f": "Даша відповіла на мій коментар про фільм. Що вона пише?",
    "why": "«вона» — невідомо хто"
    },
    {
    "id": "949a8887-0330-5c95-be3a-7413680dd0e1",
    "q": null,
    "f": "Олена переслала мені повідомлення від Даші. Що пише Даша? Як у неї справи?",
    "why": "повідомлення адресоване Олені, а хто його написав — невідомо"
    },
    {
    "id": "998bf6ce-b2fa-58b6-95b1-a450c1521b35",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "подруга: «я прийшла»"
    },
    {
    "id": "9b1bd2df-2306-54f3-8016-c47aab67c670",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "подруга: «мій чоловік», у зразку njezin muž"
    },
    {
    "id": "9ce9fd3a-0873-5033-b7e4-d8fe6d86cd22",
    "q": "Подруга не знає хорватської. Передайте хорватською те, що вона просить.",
    "f": null,
    "why": "у зразку moja prijateljica"
    },
    {
    "id": "9d0bca8b-a509-5ec3-83dd-f6d43a893db4",
    "q": "Подруга не знає хорватської. Передайте хорватською те, що вона просить.",
    "f": "Познайом мене зі своєю колегою: скажи, що я з Одеси, працюю медсестрою і тут уже рік.",
    "why": "у зразку moja prijateljica; «з нею» — невідомо з ким"
    },
    {
    "id": "a5dfea66-55f7-5b31-a312-a55bd236e7e9",
    "q": null,
    "f": "Що Даша каже тобі про соус?",
    "why": "«вона» — невідомо хто"
    },
    {
    "id": "a7612467-eae7-5b3b-9819-b675d14976b0",
    "q": null,
    "f": "Ми звернулися до продавчині англійською. Що вона каже?",
    "why": "«вона» — невідомо хто"
    },
    {
    "id": "a8c4e4fa-ab3f-5fe8-9fcc-d46ff425a688",
    "q": null,
    "f": "Що написали з автосервісу? Скільки коштує?",
    "why": "«вони» — невідомо хто"
    },
    {
    "id": "ab37609d-cf38-5368-8f60-83bd29321c0a",
    "q": null,
    "f": "Хто ці люди біля дверей?",
    "why": "«вони» — невідомо хто"
    },
    {
    "id": "b3df27fc-f720-535d-afa7-b2e9e5e9f771",
    "q": null,
    "f": "Даша переслала мені повідомлення від своєї подруги. Що та пише?",
    "why": "повідомлення адресоване Даші — незрозуміло, чому його читаємо ми"
    },
    {
    "id": "b40e5d2c-602c-585b-809b-1a116ea44d37",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку njezin sin"
    },
    {
    "id": "ba7f788c-804e-5319-8a5a-5142154116d5",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку njezina kći"
    },
    {
    "id": "c46cf143-ced3-5282-b33a-5031e20e860f",
    "q": null,
    "f": "Що тобі пише сусідка по квартирі?",
    "why": "не сказано, кому пише сусідка"
    },
    {
    "id": "c90569df-2a46-57f8-bf14-7af10a320d49",
    "q": null,
    "f": "Спитай на факультеті, чи можна вчитися заочно й одночасно працювати.",
    "why": "не сказано, у кого спитати"
    },
    {
    "id": "c9db7dd1-ee0c-5235-b098-8a9d09daa7fa",
    "q": null,
    "f": "Даша тобі пише? Коли вона буде?",
    "why": "«вона» — невідомо хто"
    },
    {
    "id": "d4afa5d4-dc7c-5eb2-90ef-5003e649fb81",
    "q": null,
    "f": "Спитай у поліцейського, о котрій починається хода і де краще стати, щоб усе бачити.",
    "why": "не сказано, у кого спитати"
    },
    {
    "id": "d51dedb4-bd4e-51ba-b8d9-a7457dd0ab75",
    "q": "Подруга не знає хорватської. Передайте хорватською те, що вона просить.",
    "f": null,
    "why": "у зразку moja prijateljica"
    },
    {
    "id": "e19054d3-dfcd-55d6-8425-360548025e42",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "подруга: «я вдячна»"
    },
    {
    "id": "e2042a49-a7d2-5045-a4da-21e80d5e1e41",
    "q": null,
    "f": "Твоя нова колега розповідає про себе. Звідки вона?",
    "why": "«вона» — невідомо хто"
    },
    {
    "id": "ea60f5db-5783-56ec-ac0d-5600a3840aa7",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку ona"
    },
    {
    "id": "eb4ffa89-62f4-52d8-8496-538aaaf55a11",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "подруга: «хотіла б», у зразку moja prijateljica"
    },
    {
    "id": "f240a6ad-11ef-5170-8685-b541b9607795",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку je boli (її)"
    },
    {
    "id": "f4e50df2-5a70-5880-851e-56324cb215cb",
    "q": "Ваша подруга не говорить хорватською. Передайте її слова хорватською.",
    "f": null,
    "why": "у зразку moja prijateljica"
    }
    ]
  $json$::jsonb) as x(id uuid, q text, f text, why text)
  loop
    select e.question_text, e.task ->> 'friend_ua' into v_q, v_f
      from public.exercises e where e.id = r.id and e.exercise_type = 'mediation' and e.status = 'PUBLISHED';
    if not found then
      v_missing := v_missing + 1;
      raise notice 'немає опублікованої вправи переказу %', r.id;
      continue;
    end if;
    if (r.q is null or v_q = r.q) and (r.f is null or v_f is not distinct from r.f) then
      continue;  -- уже виправлено
    end if;

    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'exercise', e.id, coalesce((select max(version) from public.content_versions where entity_type = 'exercise' and entity_id = e.id), 0) + 1,
           to_jsonb(e), c_note || ' — стара версія'
    from public.exercises e where e.id = r.id;

    update public.exercises e set
      question_text = coalesce(r.q, e.question_text),
      task = case when r.q is null then e.task else jsonb_set(e.task, '{situation_ua}', to_jsonb(r.q)) end
             || case when r.f is null then '{}'::jsonb else jsonb_build_object('friend_ua', r.f) end
    where e.id = r.id;

    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('exercise', r.id, 'PUBLISHED', 'PUBLISHED', 'approved', 'ai',
            jsonb_build_array(jsonb_strip_nulls(jsonb_build_object(
              'reason', r.why,
              'question_old', case when r.q is not null and v_q <> r.q then v_q end,
              'question_new', case when r.q is not null and v_q <> r.q then r.q end,
              'friend_old', case when r.f is not null and v_f is distinct from r.f then v_f end,
              'friend_new', case when r.f is not null and v_f is distinct from r.f then r.f end))),
            c_note);
    v_changed := v_changed + 1;
  end loop;
  raise notice 'mediation_who_to_whom: змінено вправ — %, не знайдено — %', v_changed, v_missing;
end $mwho$;

-- ---------------------------------------------------------------- самоперевірка
do $check$
declare n int;
begin
  -- 1. жодна опублікована вправа переказу не питає «Що вона пише?» без того, хто «вона»
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED'
      and task ->> 'friend_ua' ~ '^(Що|Звідки|Хто)\s+(вона|він|вони)\M';
  if n <> 0 then raise exception 'Репліка друга з «вона / він / вони» без того, хто це: %', n; end if;
  -- 2. прохання передати — з адресатом
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and task ->> 'direction' = 'ua_hr'
      and (task ->> 'friend_ua' ~ '^Спитай,\s*(чи|які|який|яка|куди|коли|скільки|де|що|як|о котрій)\M' or task ->> 'friend_ua' ~ '(Скажи|Спитай|Передай) (йому|їй|їм)\M'
           or task ->> 'friend_ua' ~ '^Познайом мене з (ним|нею)\M');
  if n <> 0 then raise exception 'Прохання друга без адресата: %', n; end if;
  -- 3. «друг / він» у питанні, а у зразку — жінка
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and question_text ~ '\m[Дд]руг\M'
      and task -> 'models' ->> 0 ~* '(moja (prijateljica|kolegica)|\mnjezin|\mona (će|bi|želi)\M|\mje boli\M|osim ako je\M|\m(bila|došla|zaključala|zahvalna)\M)';
  if n <> 0 then raise exception 'У питанні «друг», а у зразку — подруга: %', n; end if;
  -- 4. питання й ситуація однакові
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and question_text is distinct from task ->> 'situation_ua';
  if n <> 0 then raise exception 'question_text ≠ task.situation_ua: %', n; end if;
  select count(*) into n from public.content_reviews where notes = 'mediation_who_to_whom 2026-12-08: ясно, хто пише і кому';
  raise notice 'Готово: 20261208_mediation_who_to_whom.sql — у вправах переказу ясно, хто пише і кому (записів перевірки — %)', n;
end $check$;

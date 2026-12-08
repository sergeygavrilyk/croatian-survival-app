-- =====================================================================
-- Переказ hr → ua: свій початок відповіді в полі (task.starter_ua) · 2026-12-08
-- Генератор: scripts/gen_mediation_starter.py (файл не правити вручну).
--
-- 52 опублікованих вправ переказу хорватського тексту українською — листи, повідомлення, жива мова:
-- task.starter_ua = «Вона пише, що » / «Кажуть, що » / «Оголосили, що »… Без поля застосунок
-- підставляє «Там написано, що » (вивіски, оголошення). Решта task — без змін.
-- Стара версія — content_versions, запис — content_reviews. Повторний запуск нічого не змінює.
-- Тест: supabase/tests/mediation_starter.test.sql → «ALL TESTS PASSED».
-- =====================================================================
do $mstart$
declare
  c_note constant text := 'mediation_starter 2026-12-08: свій початок відповіді';
  r record;
  v_old text;
  v_changed int := 0;
  v_missing int := 0;
begin
  for r in select * from jsonb_to_recordset($json$
    [
    {
    "id": "06a9df00-9e96-5102-9e3c-f762099763e4",
    "s": "Вона питає, "
    },
    {
    "id": "07d8376a-68e6-58b3-ac55-e802fda3d068",
    "s": "Кажуть, що "
    },
    {
    "id": "0b580f49-e5b5-5f22-9a9d-adb4ba6c9625",
    "s": "Пишуть, що "
    },
    {
    "id": "131511db-a192-5d11-9e33-1bb7f82e730a",
    "s": "Пишуть, що "
    },
    {
    "id": "145008fc-2128-5005-8031-7a489a56798e",
    "s": "Пишуть, що "
    },
    {
    "id": "17bb2967-0ed6-5b3d-b14f-4be3981369fa",
    "s": "Він пише, що "
    },
    {
    "id": "26caf34d-a6c3-5eb3-9889-15cf23c6a70e",
    "s": "Вона каже, що "
    },
    {
    "id": "30998a4e-b71c-59bc-94dc-5adc29871f54",
    "s": "Пишуть, що "
    },
    {
    "id": "3d98721e-44fe-5cd9-90c8-728e26c9bbc7",
    "s": "Вона пише, що "
    },
    {
    "id": "3d9adc49-0b85-5628-9e05-3f33f098ca82",
    "s": "Автовідповідач каже, що "
    },
    {
    "id": "4206fdc3-9fc7-54ec-8b6f-f063fe98f832",
    "s": "Пишуть, що "
    },
    {
    "id": "4209f93d-3fe5-5e80-9630-64b4170d5eb0",
    "s": "Лікар сказав, що "
    },
    {
    "id": "46074d2f-6bb7-5f59-af22-2a9ae1f152ad",
    "s": "Вона каже, що "
    },
    {
    "id": "50bcad89-1636-535e-9f5f-d5f9d34c8fb7",
    "s": "Секретарка каже, що "
    },
    {
    "id": "5ba3e778-875b-583e-83b3-91ba7d101ef3",
    "s": "Пишуть, що "
    },
    {
    "id": "5c19d67b-b9de-5cb9-8313-52375ac07459",
    "s": "Офіціант каже: "
    },
    {
    "id": "65d48f16-28b9-5bd7-9d40-f5c9742c183f",
    "s": "Пишуть, що "
    },
    {
    "id": "66ab08a8-1655-5234-af02-f145024615de",
    "s": "Телефон пише, що "
    },
    {
    "id": "712b457d-a85f-56eb-8a33-13b1c2170021",
    "s": "Пишуть, що "
    },
    {
    "id": "7134c896-86cd-5132-83ab-7b6bee28ded4",
    "s": "Пишуть, що "
    },
    {
    "id": "776ecce6-fd6d-55f4-afa4-6ee40c689b21",
    "s": "Пишуть, що "
    },
    {
    "id": "7f180082-98ed-540e-b50c-7a2c46630b71",
    "s": "Пишуть, що "
    },
    {
    "id": "8452572a-0cbf-55bc-9e26-9d409b81a2b5",
    "s": "Вона пише, що "
    },
    {
    "id": "8893561e-2286-50c0-be7f-30db48537456",
    "s": "Вона пише, що "
    },
    {
    "id": "88c94fe6-6556-55c0-a4fa-8299efe269e9",
    "s": "Тобі сказали, що "
    },
    {
    "id": "9306b2ec-b99b-5e5c-aa8f-694b5891376b",
    "s": "Вона пише, що "
    },
    {
    "id": "93cb533b-4994-5819-b94c-5b0ec7e58649",
    "s": "Кажуть, що "
    },
    {
    "id": "949a8887-0330-5c95-be3a-7413680dd0e1",
    "s": "Вона пише, що "
    },
    {
    "id": "9e3c2463-1b1a-59ee-9671-a695419e64ce",
    "s": "Оголосили, що "
    },
    {
    "id": "9e9a6bf5-1a23-5078-9625-2c5d3dbacaa5",
    "s": "Кажуть, що "
    },
    {
    "id": "a127cd2d-a5ad-5207-86a4-e6965b197c13",
    "s": "Лікар написав, що "
    },
    {
    "id": "a5dfea66-55f7-5b31-a312-a55bd236e7e9",
    "s": "Вона каже, що "
    },
    {
    "id": "a7612467-eae7-5b3b-9819-b675d14976b0",
    "s": "Вона каже, що "
    },
    {
    "id": "a8c4e4fa-ab3f-5fe8-9fcc-d46ff425a688",
    "s": "Пишуть, що "
    },
    {
    "id": "ab37609d-cf38-5368-8f60-83bd29321c0a",
    "s": "Вони кажуть, що "
    },
    {
    "id": "ade239b5-e95e-56fc-9af5-80dc3c23b397",
    "s": "Вчителька пише, що "
    },
    {
    "id": "af2fcb5e-cef2-55dd-8ea5-a9d52f64abf7",
    "s": "Продавець каже, що "
    },
    {
    "id": "b3df27fc-f720-535d-afa7-b2e9e5e9f771",
    "s": "Вона пише, що "
    },
    {
    "id": "b5bd3473-8151-5f34-8ad8-dca5d7778547",
    "s": "Оголошують, що "
    },
    {
    "id": "c46cf143-ced3-5282-b33a-5031e20e860f",
    "s": "Вона пише, що "
    },
    {
    "id": "c600d9fd-c987-52a1-b484-3e38ee513d3e",
    "s": "Шеф пише, що "
    },
    {
    "id": "c606340d-ef0e-5544-bc91-75ffbd51bc21",
    "s": "Соцмережа пише, що "
    },
    {
    "id": "c9db7dd1-ee0c-5235-b098-8a9d09daa7fa",
    "s": "Вона пише, що "
    },
    {
    "id": "cfb30d4d-fe07-54c5-ad44-457a49897477",
    "s": "Пишуть, що "
    },
    {
    "id": "d61bdfbe-e235-5ac1-a261-ba635ac8d443",
    "s": "Кажуть, що "
    },
    {
    "id": "d6fad3a4-687e-54e2-ac82-02ae8d0cc73d",
    "s": "Оператор пише, що "
    },
    {
    "id": "dea8498a-0948-53f9-8d7a-4dc0431718a8",
    "s": "Продавчиня каже, що "
    },
    {
    "id": "e2042a49-a7d2-5045-a4da-21e80d5e1e41",
    "s": "Вона каже, що "
    },
    {
    "id": "e634d559-36a8-5e55-a8c4-b9b1709f40bf",
    "s": "Вона каже, що "
    },
    {
    "id": "e7ded340-8267-5cfe-af82-1705ecf143d6",
    "s": "Кажуть, що "
    },
    {
    "id": "e8bdbe7f-a97e-5588-a128-9d946963ff21",
    "s": "Пишуть, що "
    },
    {
    "id": "fa1df667-7d53-5cad-831c-3b46f938e3a9",
    "s": "Оголосили, що "
    }
    ]
  $json$::jsonb) as x(id uuid, s text)
  loop
    select e.task ->> 'starter_ua' into v_old from public.exercises e
      where e.id = r.id and e.exercise_type = 'mediation' and e.status = 'PUBLISHED' and e.task ->> 'direction' = 'hr_ua';
    if not found then
      v_missing := v_missing + 1;
      raise notice 'немає опублікованої вправи переказу hr_ua %', r.id;
      continue;
    end if;
    if v_old is not distinct from r.s then continue; end if;

    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'exercise', e.id, coalesce((select max(version) from public.content_versions where entity_type = 'exercise' and entity_id = e.id), 0) + 1,
           to_jsonb(e), c_note || ' — стара версія'
    from public.exercises e where e.id = r.id;

    update public.exercises e set task = e.task || jsonb_build_object('starter_ua', r.s) where e.id = r.id;

    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('exercise', r.id, 'PUBLISHED', 'PUBLISHED', 'approved', 'ai',
            jsonb_build_array(jsonb_build_object('reason', 'лист чи жива мова, а не вивіска', 'starter_old', coalesce(v_old, 'Там написано, що '), 'starter_new', r.s)),
            c_note);
    v_changed := v_changed + 1;
  end loop;
  raise notice 'mediation_starter: змінено вправ — %, не знайдено — %', v_changed, v_missing;
end $mstart$;

-- ---------------------------------------------------------------- самоперевірка
do $check$
declare n int;
begin
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and task ? 'starter_ua' and task ->> 'direction' <> 'hr_ua';
  if n <> 0 then raise exception 'starter_ua у вправі не hr_ua: %', n; end if;
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and task ? 'starter_ua'
      and task ->> 'starter_ua' !~ '^[А-ЯІЇЄҐ][а-яіїєґʼ’ ]{1,40}(, що |, |: )$';
  if n <> 0 then raise exception 'starter_ua не за формою: %', n; end if;
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and task ? 'starter_ua';
  raise notice 'Готово: 20261208_mediation_starter.sql — свій початок відповіді у % вправах переказу', n;
end $check$;

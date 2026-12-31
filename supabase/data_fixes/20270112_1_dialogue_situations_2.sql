-- =====================================================================
-- Ситуації ще 16 діалогів A0–A2
--   * small_talk → health (2), education (8); bank → housing (2: страхування житла), administration (1: посилка);
--     administration → bank (3: рахунок, виписка, банкомат).
--   * Міняється лише conversations.situation; репліки й уроки — без змін. Стара версія рядка — у content_versions.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20270112_1_dialogue_situations_2.sql — діалогів у своїй ситуації: 16»
-- =====================================================================

do $$
declare
  v_data jsonb;
  v_n integer;
begin
  select jsonb_agg(jsonb_build_object('id', id, 'hr', hr, 'was', was, 'want', want)) into v_data from (values
    ('b6dd8e3b-1702-5439-bdc2-3524feecf7d1'::uuid, 'Kod liječnice', 'small_talk', 'health'),
    ('6c4768c0-e6c4-5ac0-b4d3-953f655a0cb4'::uuid, 'Otkazivanje termina', 'small_talk', 'health'),
    ('9f4f9ff7-6d4c-5988-ae7a-b3e32cf1bb4d'::uuid, 'Kako napredujem?', 'small_talk', 'education'),
    ('478c52ca-ccf4-5b83-8f0e-2d35adfccfb9'::uuid, 'Nakon nastave', 'small_talk', 'education'),
    ('420004fb-40ca-5b0b-8ea6-a602d5b3ff5a'::uuid, 'Prije ispita', 'small_talk', 'education'),
    ('d8bce6ec-0316-5fe5-a79c-7a3f296ddf01'::uuid, 'Nakon ispita', 'small_talk', 'education'),
    ('06850f31-dc68-5110-ac28-0f86e98b1791'::uuid, 'Na informacijama', 'small_talk', 'education'),
    ('f17c113b-71a5-50a2-9b00-03d781e34eb2'::uuid, 'Izostanci', 'small_talk', 'education'),
    ('b2f1d008-6695-5461-bba0-4495732d5145'::uuid, 'Cjelodnevni boravak', 'small_talk', 'education'),
    ('32fbae58-4fa2-52ed-ab9c-e3045f0b36fe'::uuid, 'Koja aktivnost?', 'small_talk', 'education'),
    ('7e25e3e7-161a-5d8b-8b2b-65e08ddeacdc'::uuid, 'Osiguranje stana', 'bank', 'housing'),
    ('2fb6ce2d-1734-5a31-994e-3b96d36c0522'::uuid, 'Poplava', 'bank', 'housing'),
    ('24206769-8574-5525-b2ef-a8e2e29dbcb5'::uuid, 'Paket mami', 'bank', 'administration'),
    ('3f4fb8ff-2285-5d71-b0e7-f87fc265df15'::uuid, 'Otvaram račun', 'administration', 'bank'),
    ('15ccc6bf-00ef-531e-8a1a-ce0ef852febd'::uuid, 'Izvod i štednja', 'administration', 'bank'),
    ('3c745497-6d3c-55f1-8258-16ce417fbbbf'::uuid, 'Na bankomatu', 'administration', 'bank')
  ) as t(id, hr, was, want);

  select count(*) into v_n
    from jsonb_to_recordset(v_data) d(id uuid, hr text, was text, want text)
    join public.conversations c on c.id = d.id and c.title_hr = d.hr and c.status = 'PUBLISHED' and c.situation in (d.was, d.want);
  if v_n <> 16 then raise exception 'Очікували 16 діалогів, знайдено % — звірте базу', v_n; end if;

  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'conversation', c.id,
         coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'conversation' and v.entity_id = c.id), 0) + 1,
         to_jsonb(c), 'dialogue_situations_2: ' || d.was || ' → ' || d.want || ' — стара версія'
    from jsonb_to_recordset(v_data) d(id uuid, was text, want text)
    join public.conversations c on c.id = d.id
   where c.situation = d.was;

  update public.conversations c set situation = d.want
    from jsonb_to_recordset(v_data) d(id uuid, was text, want text)
   where c.id = d.id and c.situation = d.was;

  select count(*) into v_n
    from jsonb_to_recordset(v_data) d(id uuid, want text)
    join public.conversations c on c.id = d.id and c.situation = d.want and c.status = 'PUBLISHED';
  if v_n <> 16 then raise exception 'Діалогів у своїй ситуації: % замість 16', v_n; end if;
  raise notice 'Готово: 20270112_1_dialogue_situations_2.sql — діалогів у своїй ситуації: %', v_n;
end $$;

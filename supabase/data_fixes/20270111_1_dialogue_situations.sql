-- =====================================================================
-- Ситуація двох діалогів A0: «У банку» → «Банк», «У поліклініці» → «Здоров'я і аптека»
--   * Було — small_talk («Дружня розмова»). Міняється лише conversations.situation; репліки й уроки — без змін.
--   * Стара версія рядка — у content_versions. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20270111_1_dialogue_situations.sql — діалогів у своїй ситуації: 2»
-- =====================================================================

do $$
declare
  v_data constant jsonb := '[
    {"id": "0f598eed-50bd-539c-8fdd-a5634c0c4626", "hr": "U banci", "to": "bank"},
    {"id": "2c6bdf66-d1c0-5db4-bb83-1fb938e373bb", "hr": "U ambulanti", "to": "health"}
  ]';
  v_n integer;
begin
  select count(*) into v_n
    from jsonb_to_recordset(v_data) d(id uuid, hr text, "to" text)
    join public.conversations c on c.id = d.id and c.title_hr = d.hr and c.level = 'A0' and c.status = 'PUBLISHED'
     and c.situation in ('small_talk', d."to");
  if v_n <> 2 then raise exception 'Очікували 2 діалоги, знайдено % — звірте базу', v_n; end if;

  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'conversation', c.id,
         coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'conversation' and v.entity_id = c.id), 0) + 1,
         to_jsonb(c), 'dialogue_situations: small_talk → ' || d."to" || ' — стара версія'
    from jsonb_to_recordset(v_data) d(id uuid, hr text, "to" text)
    join public.conversations c on c.id = d.id
   where c.situation <> d."to";

  update public.conversations c set situation = d."to"
    from jsonb_to_recordset(v_data) d(id uuid, hr text, "to" text)
   where c.id = d.id and c.situation <> d."to";

  select count(*) into v_n
    from jsonb_to_recordset(v_data) d(id uuid, hr text, "to" text)
    join public.conversations c on c.id = d.id and c.situation = d."to" and c.status = 'PUBLISHED';
  if v_n <> 2 then raise exception 'Діалогів у своїй ситуації: % замість 2', v_n; end if;
  raise notice 'Готово: 20270111_1_dialogue_situations.sql — діалогів у своїй ситуації: %', v_n;
end $$;

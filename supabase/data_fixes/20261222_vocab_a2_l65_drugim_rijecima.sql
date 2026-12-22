-- =====================================================================
-- A2, урок 65 «Що ти про це думаєш?»: «primjerice» → «drugim riječima» · 2026-12-22
--   * «наприклад» тепер учать в A1 («na primjer», урок 85 — 20261222_vocab_a1_to20_m11_m13.sql),
--     тож на місці «primjerice» — нове слово «drugim riječima»; у репліці діалогу й вправі на слух — «Na primjer».
--   * «primjerice» лишається в словнику (PUBLISHED): прогрес користувачів не змінюється.
--   * Старі версії — у content_versions; стара вправа — DEPRECATED. Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261222_vocab_a2_l65_drugim_rijecima.sql».
-- =====================================================================

begin;

insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, forms, examples, register, regionality, usage_tags, status, source)
select 'drugim riječima', 'drugim rijecima', 'іншими словами', 'phrase', 'A2', 'chunk', '{}'::jsonb,
       '["Drugim riječima, moramo naći novi stan."]'::jsonb, 'standard', 'general', '{}'::text[], 'PUBLISHED', 'claude_vocab_a2_l65'
 where not exists (select 1 from public.lexemes where lower(lemma) = 'drugim riječima');

do $$
declare
  v_lesson constant uuid := 'd6b9db92-a933-5d45-8f17-f6e911a97ab1';
  v_type   constant uuid := '2ab38857-a19a-5293-8a82-ec975fc58055';  -- «Напишіть»: primjerice
  v_new_ex constant uuid := '7c0f2c1e-5a0b-5d0e-9b65-2a1d6c65d265';
  v_listen constant uuid := '3db5a050-b7df-50f6-b5a1-eecfadc9e765';  -- «Прослухайте і складіть»
  v_turn   constant uuid := '92f98c7d-d58d-5524-a626-b4353721b65a';  -- «Turizam u Splitu», репліка 4
  v_reason constant text := 'vocab_a2 урок 65: primjerice → drugim riječima — стара версія';
  v_old uuid; v_new uuid; v_n int;
begin
  if exists (select 1 from public.content_versions where entity_type = 'lesson' and entity_id = v_lesson and change_reason = v_reason) then
    return;  -- уже зроблено
  end if;
  select id into v_old from public.lexemes where lower(lemma) = 'primjerice';
  select id into v_new from public.lexemes where lower(lemma) = 'drugim riječima' and status = 'PUBLISHED';

  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)), v_reason
    from public.lessons l where l.id = v_lesson and l.status = 'PUBLISHED';
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Немає уроку A2 65 — звірте базу'; end if;

  -- слово — на тому самому місці
  update public.lesson_items set item_id = v_new where lesson_id = v_lesson and item_type = 'lexeme' and item_id = v_old;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception '«primjerice» немає в уроці 65 — звірте базу'; end if;

  -- вправа «Напишіть» — нова на місці старої
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, lexeme_id)
  select v_new_ex, e.exercise_type, 'Напишіть хорватською: «іншими словами»', 'drugim riječima', null, e.level, e.order_index, 'PUBLISHED', v_new
    from public.exercises e where e.id = v_type and e.lexeme_id = v_old;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Вправа «primjerice» не та, що очікувалась'; end if;
  update public.lesson_items set item_id = v_new_ex where lesson_id = v_lesson and item_type = 'exercise' and item_id = v_type;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Вправи «primjerice» немає в уроці 65'; end if;
  update public.exercises set status = 'DEPRECATED' where id = v_type;

  -- репліка діалогу й вправа на слух: «Primjerice, …» → «Na primjer, …»
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'conversation_turn', t.id, coalesce((select max(version) from public.content_versions where entity_type = 'conversation_turn' and entity_id = t.id), 0) + 1, to_jsonb(t), v_reason
    from public.conversation_turns t where t.id = v_turn;
  update public.conversation_turns set hr_text = 'Najam. Na primjer, mladi ne mogu naći stan zato što su svi stanovi za turiste.'
   where id = v_turn and hr_text = 'Najam. Primjerice, mladi ne mogu naći stan zato što su svi stanovi za turiste.';
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Репліка уроку 65 не та, що очікувалась'; end if;

  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'exercise', e.id, coalesce((select max(version) from public.content_versions where entity_type = 'exercise' and entity_id = e.id), 0) + 1, to_jsonb(e), v_reason
    from public.exercises e where e.id = v_listen;
  update public.exercises set correct_answer = 'Najam. Na primjer, mladi ne mogu naći stan zato što su svi stanovi za turiste.',
         options = '["što", "stan", "Na", "za", "mladi", "ne", "stanovi", "turiste.", "svi", "su", "primjer,", "Najam.", "mogu", "zato", "naći"]'::jsonb
   where id = v_listen and correct_answer = 'Najam. Primjerice, mladi ne mogu naći stan zato što su svi stanovi za turiste.';
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Вправа на слух уроку 65 не та, що очікувалась'; end if;

  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('lesson', v_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb,
          'vocab_a2 урок 65: «primjerice» → «drugim riječima», у діалозі — «Na primjer». Бета, потрібна перевірка носієм.');
end $$;

-- Самоперевірка
do $$
begin
  if (select count(*) from public.lesson_items li join public.lexemes x on x.id = li.item_id
       where li.lesson_id = 'd6b9db92-a933-5d45-8f17-f6e911a97ab1' and li.item_type = 'lexeme' and x.status = 'PUBLISHED' and x.lemma <> 'primjerice') <> 20
     or (select count(*) from public.lesson_items li join public.exercises e on e.id = li.item_id
          where li.lesson_id = 'd6b9db92-a933-5d45-8f17-f6e911a97ab1' and li.item_type = 'exercise' and li.required and e.status = 'PUBLISHED') <> 15 then
    raise exception 'Урок 65: кількість слів або вправ не та, що очікувалась';
  end if;
  raise notice 'Готово: 20261222_vocab_a2_l65_drugim_rijecima.sql';
end $$;

commit;

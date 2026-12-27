-- =====================================================================
-- Тест пакета 20270101_2_a0_geography.sql: «Навчання 6» і «Навчання 7» — уроки географії в модулі A0.13.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view g_lessons as
  select l.* from public.lessons l join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
   where m.level_code = 'A0' and m.order_index = 13 and l.status = 'PUBLISHED' and l.order_index in (6, 7);
create temp view g_words as
  select l.order_index as n, x.* from g_lessons l join public.lesson_items i on i.lesson_id = l.id and i.item_type = 'lexeme' join public.lexemes x on x.id = i.item_id;

select pg_temp.ok((select array_agg(title_ua order by order_index) from g_lessons)
  = array['Навчання 6: Країни, столиці й народи', 'Навчання 7: Карта: море, гори, річки'], 'два уроки після уроку 5');
select pg_temp.ok((select array_agg(c order by n) from (select n, count(*) as c from g_words group by n) t) = array[24, 20]::bigint[], 'слів в уроках: 24 і 20');
select pg_temp.ok((select count(*) = 35 and bool_and(cefr = 'A0' and status = 'PUBLISHED' and normalized !~ '[čćđšž]' and lemma !~ '[Ѐ-ӿ]'
  and ukrainian_translation ~ '[Ѐ-ӿ]' and jsonb_array_length(examples) = 1 and register = 'standard' and regionality = 'general' and (part_of_speech <> 'noun' or forms ? 'gender'))
  from public.lexemes where source = 'claude_curriculum_a0_geography'), '35 нових слів: A0, рід, приклад, мітки');
select pg_temp.ok((select count(*) = 7 and bool_and(x.cefr = 'A0' and exists (select 1 from public.content_versions v where v.entity_type = 'lexeme'
    and v.entity_id = x.id and v.change_reason like 'a0_geography:%')) from public.lexemes x
  where lower(x.lemma) in ('češka', 'slovačka', 'rumunjska', 'grčka', 'ocean', 'gora', 'županija')), '7 слів словника вперше вчать тут — рівень A0; старі версії — у content_versions');
select pg_temp.ok((select bool_and(req = 15 and opt = 2 and types = 6 and gram = 1) from (
  select l.id, count(*) filter (where i.item_type = 'exercise' and i.required) as req,
         count(*) filter (where e.exercise_type in ('write_message', 'mediation') and not i.required) as opt,
         count(distinct e.exercise_type) filter (where i.required) as types, count(*) filter (where i.item_type = 'grammar') as gram
    from g_lessons l join public.lesson_items i on i.lesson_id = l.id
    left join public.exercises e on i.item_type = 'exercise' and e.id = i.item_id group by l.id) t),
  'кожен урок: 15 вправ 6 типів, граматика, письмо й переказ (необов’язкові)');
select pg_temp.ok((select count(*) = 4 and bool_and(situation = 'education' and turns between 6 and 8) from (
  select c.id, c.situation, count(*) as turns from g_lessons l join public.conversations c on c.lesson_id = l.id and c.status = 'PUBLISHED'
    join public.conversation_turns t on t.conversation_id = c.id group by c.id) t), '4 діалоги ситуації «Навчання» по 6–8 реплік');
select pg_temp.ok((select cefr = 'A0' and module_order = 13 and known_ratio >= 0.85 and jsonb_array_length(questions) = 3 and status = 'PUBLISHED'
  from public.reading_texts where code = 'RD-A0-030'), 'текст «Листівка з дороги»: 3 питання, ≥ 85 % знайомих слів');

select 'ALL TESTS PASSED' as result;
rollback;

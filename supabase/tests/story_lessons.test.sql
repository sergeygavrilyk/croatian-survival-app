-- =====================================================================
-- Тести: урок з історією й картинами — reading_texts.lesson_id, reading_texts.images (M37) і пакет 20270101_1_eu_story_lessons.sql
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

-- true — база не прийняла таке значення images
create or replace function pg_temp.rejects(v jsonb) returns boolean language plpgsql as $$
begin
  update public.reading_texts set images = v where code = 'RD-A2-060';
  return false;
exception when check_violation or not_null_violation then
  return true;
end $$;
create or replace function pg_temp.pic(over jsonb) returns jsonb language sql as $$
  select '{"kind":"picture","file":"eu-27.svg","title_ua":"Карта","alt_ua":"Карта Європи","author":"Автор","source":"Джерело","license":"CC BY 4.0"}'::jsonb || over
$$;
create or replace function pg_temp.person(over jsonb) returns jsonb language sql as $$
  select '{"kind":"person","name":"Marin Držić","role_hr":"književnik","role_ua":"письменник","years":"1508–1567","work_ua":"Комедія"}'::jsonb || over
$$;

create temp view s_texts as select t.*, l.title_ua as lesson_title from public.reading_texts t join public.lessons l on l.id = t.lesson_id where t.status = 'PUBLISHED';

select pg_temp.ok((select array_agg(code || ' ' || lesson_title order by code) from s_texts where code in ('RD-A2-059', 'RD-A2-061'))
  = array['RD-A2-059 Історія створення ЄС', 'RD-A2-061 Цікаві факти про ЄС'], 'дві історії — у своїх уроках');
select pg_temp.ok((select bool_and(word_count between 120 and 180 and known_ratio >= 0.9 and jsonb_array_length(questions) = 3
  and (select count(*) from jsonb_array_elements(images) x where x ->> 'kind' = 'picture') = 2
  and (select count(*) from jsonb_array_elements(images) x where x ->> 'kind' = 'person') >= 2) from s_texts where code in ('RD-A2-059', 'RD-A2-061')),
  'історія: 120–180 слів, ≥ 90 % знайомих, 3 запитання, 2 малюнки, «Хто є хто»');
select pg_temp.ok(not exists (select 1 from s_texts t, jsonb_array_elements(t.images) x where x ? 'exercise' and not exists (
    select 1 from public.lesson_items i join public.exercises e on e.id = i.item_id
     where i.lesson_id = t.lesson_id and i.item_type = 'exercise' and i.required and e.id = (x ->> 'exercise')::uuid and e.status = 'PUBLISHED'
       and e.exercise_type = 'multiple_choice')), 'вправа про малюнок — обов’язкова вправа того самого уроку');
select pg_temp.ok((select count(*) from s_texts t, jsonb_array_elements(t.images) x where x ? 'exercise' and t.code in ('RD-A2-059', 'RD-A2-061')) = 4, '4 вправи про малюнок');
select pg_temp.ok(exists (select 1 from public.content_versions v join public.reading_texts t on t.id = v.entity_id
  where t.code = 'RD-A2-059' and v.change_reason like 'eu_story 20270101:%'), 'старий текст RD-A2-059 — у content_versions');
select pg_temp.ok((select count(*) from public.content_versions where entity_type = 'lesson' and change_reason like 'eu_story 20270101:%') = 7
  and (select count(*) from public.content_versions v join public.exercises e on e.id = v.entity_id and e.status = 'DEPRECATED'
        where v.entity_type = 'exercise' and v.change_reason like 'eu_story 20270101:%') = 4, 'старі версії 7 уроків і 4 вправ — без повторів');

-- обмеження колонок
select pg_temp.ok(not pg_temp.rejects('[]') and not pg_temp.rejects(jsonb_build_array(pg_temp.pic('{}'), pg_temp.person('{}'))), 'порожній список, малюнок і людина приймаються');
select pg_temp.ok(pg_temp.rejects(null) and pg_temp.rejects('{}') and pg_temp.rejects('["x"]') and pg_temp.rejects('[null]') and pg_temp.rejects('[[]]')
  and pg_temp.rejects('[{}]') and pg_temp.rejects(jsonb_build_array(pg_temp.pic('{"kind":"video"}'))), 'не список об’єктів чи невідомий вид — відхилено');
select pg_temp.ok(bool_and(pg_temp.rejects(jsonb_build_array(pg_temp.pic('{}') - f)) and pg_temp.rejects(jsonb_build_array(pg_temp.pic(jsonb_build_object(f, ' '))))),
  'малюнок без підпису, опису, автора, джерела чи ліцензії — відхилено') from unnest(array['file', 'title_ua', 'alt_ua', 'author', 'source', 'license']) f;
select pg_temp.ok(bool_and(pg_temp.rejects(jsonb_build_array(pg_temp.person('{}') - f))), 'людина без імені, фаху, років чи твору — відхилено')
  from unnest(array['name', 'role_hr', 'role_ua', 'years', 'work_ua']) f;
select pg_temp.ok(bool_and(pg_temp.rejects(jsonb_build_array(pg_temp.pic(jsonb_build_object('file', f))))), 'файл — лише назва в папці малюнків')
  from unnest(array['../secret.svg', 'https://example.org/a.svg', 'a.png.exe', 'A b.svg', '/a.svg']) f;
select pg_temp.ok(pg_temp.rejects((select jsonb_agg(pg_temp.pic('{}')) from generate_series(1, 13))), 'понад 12 записів — відхилено');

create or replace function pg_temp.second_story() returns boolean language plpgsql as $$
begin
  update public.reading_texts set lesson_id = (select lesson_id from public.reading_texts where code = 'RD-A2-059') where code = 'RD-A2-060';
  return true;
exception when unique_violation then
  return false;
end $$;
select pg_temp.ok(not pg_temp.second_story(), 'в уроку — одна опублікована історія');

grant select, update on public.reading_texts to authenticated;
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
update public.reading_texts set images = '[]', lesson_id = null where code = 'RD-A2-059';
reset role;
select pg_temp.ok((select lesson_id is not null and jsonb_array_length(images) = 6 from public.reading_texts where code = 'RD-A2-059'), 'звичайний користувач історію не змінює (RLS)');

select 'ALL TESTS PASSED' as result;
rollback;

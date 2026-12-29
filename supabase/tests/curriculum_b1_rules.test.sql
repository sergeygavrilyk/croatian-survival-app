-- =====================================================================
-- Правила уроку B1 (основні модулі 1–14): 3 діалоги по 8–10 реплік з кодом ситуації, 20–25 одиниць, з них ≥ 5 сталих словосполучень
-- і ≥ 4 дієслова окремим словом (уроки-винятки — перелік b1_few_verbs),
-- не більше 2 слів з уроків A0–A2; 15 обов'язкових вправ, серед них — одна «Виправте помилку» й одне слухання; переказ. Письмо —
-- повідомлення, а в останньому уроці модуля — лист по кроках, і запис там довгий. Поки уроків B1 у базі немає, правила перевіряються на пробних уроках у цій транзакції;
-- щойно з'явиться перший модуль — і на справжніх. Кількість модулів і уроків перевірятиме curriculum_b1.test.sql разом із контентом.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

-- Уроки B1, де тема не дає 4 дієслів: lessons.id. Дописувати лише погоджені (у даних генератора — few_verbs з причиною)
create temp table b1_few_verbs (lesson_id uuid primary key) on commit drop;

-- Порушення правил у опублікованих уроках B1: рядок на порушення
create temp view b1_bad as
  with b1 as (
    select l.id, row_number() over (partition by m.id order by u.order_index desc, l.order_index desc) = 1 as is_last
      from public.lessons l join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
     where m.level_code = 'B1' and m.order_index between 1 and 14 and l.status = 'PUBLISHED'
  ), c as (
    select b1.id, c.id as conv, c.situation, (select count(*) from public.conversation_turns t where t.conversation_id = c.id) as turns
      from b1 join public.conversations c on c.lesson_id = b1.id and c.status = 'PUBLISHED'
  ), w as (
    select b1.id, x.part_of_speech, x.lemma
      from b1 join public.lesson_items i on i.lesson_id = b1.id and i.item_type = 'lexeme' join public.lexemes x on x.id = i.item_id
  ), e as (
    select b1.id, b1.is_last, x.exercise_type as kind, i.required, coalesce(x.task -> 'long' = 'true'::jsonb, false) as long
      from b1 join public.lesson_items i on i.lesson_id = b1.id and i.item_type = 'exercise' join public.exercises x on x.id = i.item_id
  )
  select b1.id, 'діалогів не 3' as rule from b1 where (select count(*) from c where c.id = b1.id) <> 3
  union all select c.id, 'реплік не 8–10' from c where c.turns not between 8 and 10
  union all select c.id, 'діалог без коду ситуації' from c where c.situation is null
  union all select b1.id, 'слів не 20–25' from b1 where (select count(*) from w where w.id = b1.id) not between 20 and 25
  union all select b1.id, 'словосполучень менше 5' from b1
    where (select count(*) from w where w.id = b1.id and w.part_of_speech = 'phrase' and w.lemma like '% %') < 5
  union all select b1.id, 'дієслів менше 4' from b1
    where (select count(*) from w where w.id = b1.id and w.part_of_speech = 'verb') < 4
      and not exists (select 1 from b1_few_verbs f where f.lesson_id = b1.id)
  union all select b1.id, 'обов''язкових вправ не 15' from b1
    where (select count(*) from public.lesson_items i where i.lesson_id = b1.id and i.item_type = 'exercise' and i.required) <> 15
  union all select b1.id, 'слів з уроків A0–A2 понад 2' from b1
    where (select count(distinct o.item_id) from public.lesson_items i
             join public.lesson_items o on o.item_type = 'lexeme' and o.item_id = i.item_id
             join public.lessons l on l.id = o.lesson_id and l.status = 'PUBLISHED' and l.level_code in ('A0', 'A1', 'A2')
            where i.lesson_id = b1.id and i.item_type = 'lexeme') > 2
  union all select b1.id, '«Виправте помилку» не одна' from b1
    where (select count(*) from e where e.id = b1.id and e.kind = 'fix_error' and e.required) <> 1
  union all select b1.id, 'слухання не те' from b1
    where (select count(*) from e where e.id = b1.id and e.kind = 'listening_dialogue' and e.required and e.long = e.is_last) <> 1
       or (select count(*) from e where e.id = b1.id and e.kind = 'listening_dialogue') <> 1
  union all select b1.id, 'письмо не те' from b1
    where (select count(*) from e where e.id = b1.id and e.kind = case when e.is_last then 'letter' else 'write_message' end and not e.required) <> 1
       or (select count(*) from e where e.id = b1.id and e.kind in ('letter', 'write_message')) <> 1
  union all select b1.id, 'переказ не один' from b1
    where (select count(*) from e where e.id = b1.id and e.kind = 'mediation' and not e.required) <> 1;

select pg_temp.ok((select count(*) from b1_bad) = 0,
  'усі опубліковані уроки B1 — за правилами: ' || coalesce((select string_agg(distinct rule, ', ') from b1_bad), 'порушень немає'));

-- ---------------------------------------------------------------- самоперевірка правил на пробному уроці
insert into public.units (id, module_id, title_ua, title_hr, order_index, status)
  select 'b1000000-0000-4000-8000-000000000002', m.id, 'Проба', 'Proba', 999, 'DRAFT'
    from public.modules m where m.level_code = 'B1' and m.order_index = 1;
insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, order_index, status)
  values ('b1000000-0000-4000-8000-000000000003', 'b1000000-0000-4000-8000-000000000002', 'B1', 'Проба', 'Proba', 1, 'PUBLISHED');
insert into public.conversations (id, lesson_id, title_ua, title_hr, order_index, level, situation, status)
  select ('b1000000-0000-4000-8000-0000000001' || lpad(n::text, 2, '0'))::uuid, 'b1000000-0000-4000-8000-000000000003',
         'Проба', 'Proba', n, 'B1', 'opinions', 'PUBLISHED' from generate_series(1, 3) n;
insert into public.conversation_turns (conversation_id, speaker_name, hr_text, ua_translation, order_index)
  select c.id, 'Daša', 'Proba.', 'Проба.', n from public.conversations c, generate_series(1, 8) n
   where c.lesson_id = 'b1000000-0000-4000-8000-000000000003';
insert into public.lesson_items (lesson_id, item_type, item_id, order_index)
  select 'b1000000-0000-4000-8000-000000000003', 'lexeme', x.id, row_number() over (order by x.lemma)
    from ((select id, lemma from public.lexemes f where part_of_speech = 'phrase' and lemma like '% %'
              and not exists (select 1 from public.lesson_items i where i.item_type = 'lexeme' and i.item_id = f.id) order by lemma limit 16)
          union all (select id, lemma from public.lexemes f where part_of_speech = 'verb'
              and not exists (select 1 from public.lesson_items i where i.item_type = 'lexeme' and i.item_id = f.id) order by lemma limit 4)) x;
-- Пробний урок — останній у модулі: 13 звичайних вправ, «Виправте помилку», довгий запис; необов'язкові — лист і переказ.
-- Короткий запис і повідомлення — поза уроком, для перевірок нижче
insert into public.exercises (id, exercise_type, question_text, correct_answer, task)
  select ('b1000000-0000-4000-8000-0000000002' || t.n)::uuid, t.kind, 'Proba', 'Proba.', t.task from (values
    ('14', 'fix_error', '{"why_ua": "Проба"}'::jsonb),
    ('15', 'listening_dialogue', jsonb_build_object('kind', 'news', 'long', true, 'situation_ua', 'Проба',
      'script', (select jsonb_agg('{"hr": "Proba.", "ua": "Проба."}'::jsonb) from generate_series(1, 8)),
      'questions', (select jsonb_agg('{"q_ua": "Що?"}'::jsonb) from generate_series(1, 4)))),
    ('16', 'letter', '{"steps": [{}, {}, {}]}'::jsonb),
    ('17', 'mediation', '{"points": [{}], "models": ["Proba."], "direction": "ua_hr"}'::jsonb),
    ('18', 'write_message', '{"points": [{}], "models": ["Proba."]}'::jsonb),
    ('19', 'listening_dialogue', '{"kind": "news", "situation_ua": "Проба", "script": [{}], "questions": [{}]}'::jsonb)) as t(n, kind, task);
insert into public.lesson_items (lesson_id, item_type, item_id, order_index, required)
  select 'b1000000-0000-4000-8000-000000000003'::uuid, 'exercise', e.id, 100 + row_number() over (order by e.id), true
    from (select id from public.exercises where exercise_type = 'speaking' order by id limit 13) e
  union all select 'b1000000-0000-4000-8000-000000000003', 'exercise', ('b1000000-0000-4000-8000-0000000002' || n)::uuid, 100 + n, n < 16
    from generate_series(14, 17) n;

create or replace function pg_temp.rules() returns text language sql as $$
  select coalesce(string_agg(distinct rule, ', ' order by rule), '') from b1_bad where id = 'b1000000-0000-4000-8000-000000000003' $$;

select pg_temp.ok(pg_temp.rules() = '', 'пробний урок за правилами — без порушень: ' || pg_temp.rules());

-- Зламати пробний урок командою q, прочитати порушення, скасувати зміну (підблок з exception — без savepoint: його не дозволяє «Apply SQL»)
create or replace function pg_temp.broken(q text) returns text language plpgsql as $$
declare r text;
begin
  begin
    execute q;
    r := pg_temp.rules();
    raise exception 'undo' using errcode = 'P0B1X';
  exception when sqlstate 'P0B1X' then null;
  end;
  return r;
end $$;

select pg_temp.ok(pg_temp.broken($q$delete from public.conversations where id = 'b1000000-0000-4000-8000-000000000103'$q$) = 'діалогів не 3',
  'два діалоги — порушення');
select pg_temp.ok(pg_temp.broken($q$delete from public.conversation_turns where conversation_id = 'b1000000-0000-4000-8000-000000000101' and order_index = 8$q$)
  = 'реплік не 8–10', 'сім реплік — порушення');
select pg_temp.ok(pg_temp.broken($q$update public.conversations set situation = null where id = 'b1000000-0000-4000-8000-000000000102'$q$)
  = 'діалог без коду ситуації', 'діалог без ситуації — порушення');
select pg_temp.ok(r like '%слів не 20–25%' and r like '%словосполучень менше 5%', 'чотири слова — порушення обох правил про слова')
  from pg_temp.broken($q$delete from public.lesson_items where lesson_id = 'b1000000-0000-4000-8000-000000000003' and item_type = 'lexeme' and order_index > 4$q$) r;
-- Одне дієслово → іменник зі словника: слів і словосполучень стільки ж, дієслів — 3
select pg_temp.ok(pg_temp.broken($q$update public.lesson_items set item_id = (select id from public.lexemes where part_of_speech = 'noun' order by lemma limit 1)
   where id = (select i.id from public.lesson_items i join public.lexemes x on x.id = i.item_id
                where i.lesson_id = 'b1000000-0000-4000-8000-000000000003' and i.item_type = 'lexeme' and x.part_of_speech = 'verb' limit 1)$q$)
  = 'дієслів менше 4', 'три дієслова — порушення');
select pg_temp.ok(pg_temp.broken($q$with f as (insert into b1_few_verbs values ('b1000000-0000-4000-8000-000000000003') returning 1)
  delete from public.lesson_items i using public.lexemes x where x.id = i.item_id and i.lesson_id = 'b1000000-0000-4000-8000-000000000003'
    and i.item_type = 'lexeme' and x.part_of_speech = 'verb'$q$) = 'слів не 20–25', 'урок з переліку винятків — дієслова не рахуємо');
select pg_temp.ok(pg_temp.broken($q$delete from public.lesson_items where lesson_id = 'b1000000-0000-4000-8000-000000000003' and order_index = 101$q$)
  = 'обов''язкових вправ не 15', '14 вправ — порушення');
-- Склад вправ: замінити вправу пробного уроку на іншу
create or replace function pg_temp.swap(a int, b int) returns text language sql as $f$
  select pg_temp.broken(format('update public.lesson_items set item_id = %L where lesson_id = %L and item_id = %L',
    'b1000000-0000-4000-8000-0000000002' || b, 'b1000000-0000-4000-8000-000000000003', 'b1000000-0000-4000-8000-0000000002' || a)) $f$;
select pg_temp.ok(pg_temp.swap(14, 18) like '%«Виправте помилку» не одна%', 'урок без «Виправте помилку» — порушення');
select pg_temp.ok(pg_temp.swap(15, 19) = 'слухання не те', 'короткий запис в останньому уроці модуля — порушення');
select pg_temp.ok(pg_temp.swap(16, 18) = 'письмо не те', 'повідомлення замість листа в останньому уроці — порушення');
select pg_temp.ok(pg_temp.swap(17, 18) like '%переказ не один%', 'урок без переказу — порушення');
select pg_temp.ok(pg_temp.broken($q$insert into public.lessons (id, unit_id, level_code, title_ua, title_hr, order_index, status)
  values ('b1000000-0000-4000-8000-000000000004', 'b1000000-0000-4000-8000-000000000002', 'B1', 'Далі', 'Dalje', 2, 'PUBLISHED')$q$)
  = 'письмо не те, слухання не те', 'лист і довгий запис не в останньому уроці — порушення');
select pg_temp.ok(pg_temp.broken($q$update public.lesson_items i set item_id = o.item_id
   from (select item_id, row_number() over (order by item_id) as n from (select distinct i.item_id from public.lesson_items i
           join public.lessons l on l.id = i.lesson_id and l.status = 'PUBLISHED' and l.level_code = 'A0' join public.lexemes x on x.id = i.item_id
          where i.item_type = 'lexeme' and x.part_of_speech = 'phrase' and x.lemma like '% %') d) o
  where i.lesson_id = 'b1000000-0000-4000-8000-000000000003' and i.item_type = 'lexeme' and o.n <= 3
    and i.id = (select id from (select w.id, row_number() over (order by w.order_index) as n from public.lesson_items w join public.lexemes x on x.id = w.item_id
          where w.lesson_id = 'b1000000-0000-4000-8000-000000000003' and w.item_type = 'lexeme' and x.part_of_speech = 'phrase') z where z.n = o.n)$q$)
  = 'слів з уроків A0–A2 понад 2', 'три слова з уроків A0 — порушення');
select pg_temp.ok(pg_temp.rules() = '', 'після проб пробний урок знову без порушень');

select 'ALL TESTS PASSED' as result;
rollback;

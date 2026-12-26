-- =====================================================================
-- Правила уроку B1 (основні модулі 1–14): 3 діалоги по 8–10 реплік з кодом ситуації, 20–25 одиниць, з них ≥ 5 сталих словосполучень
-- і ≥ 4 дієслова окремим словом (уроки-винятки — перелік b1_few_verbs),
-- 15 обов'язкових вправ. Поки уроків B1 у базі немає, правила перевіряються на пробних уроках у цій транзакції;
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
    select l.id, l.title_ua
      from public.lessons l join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
     where m.level_code = 'B1' and m.order_index between 1 and 14 and l.status = 'PUBLISHED'
  ), c as (
    select b1.id, c.id as conv, c.situation, (select count(*) from public.conversation_turns t where t.conversation_id = c.id) as turns
      from b1 join public.conversations c on c.lesson_id = b1.id and c.status = 'PUBLISHED'
  ), w as (
    select b1.id, x.part_of_speech, x.lemma
      from b1 join public.lesson_items i on i.lesson_id = b1.id and i.item_type = 'lexeme' join public.lexemes x on x.id = i.item_id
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
    where (select count(*) from public.lesson_items i where i.lesson_id = b1.id and i.item_type = 'exercise' and i.required) <> 15;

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
    from ((select id, lemma from public.lexemes where part_of_speech = 'phrase' and lemma like '% %' order by lemma limit 16)
          union all (select id, lemma from public.lexemes where part_of_speech = 'verb' order by lemma limit 4)) x;
insert into public.lesson_items (lesson_id, item_type, item_id, order_index, required)
  select 'b1000000-0000-4000-8000-000000000003', 'exercise', e.id, 100 + row_number() over (order by e.id), true
    from (select id from public.exercises order by id limit 15) e;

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
select pg_temp.ok(pg_temp.rules() = '', 'після проб пробний урок знову без порушень');

select 'ALL TESTS PASSED' as result;
rollback;

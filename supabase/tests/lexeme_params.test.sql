-- =====================================================================
-- Тести: параметри слів (M42, пакет 20270106_1_lexeme_params.sql) · 2026-12-31
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

-- Код помилки замість «якась помилка»: 23505 — дубль, 23514 — CHECK
create or replace function pg_temp.err(q text) returns text language plpgsql as $$
begin
  execute q;
  return null;
exception when others then
  return sqlstate;
end $$;

create or replace function pg_temp.add_word(p_lemma text, p_pos text, p_type text, p_base text) returns text language sql as $$
  select pg_temp.err(format($q$insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, base_level,
    status, register, regionality, usage_tags) values (%L, 'm42test', 'тест', %L, 'B2', %L, %L, 'DRAFT', 'standard', 'general', '{}')$q$,
    p_lemma, p_pos, p_type, p_base))
$$;

-- ---------------------------------------------------------------- тип слова
select pg_temp.ok(not exists (select 1 from public.lexemes where vocabulary_type = 'core'), 'типу core немає в жодному слові');
select pg_temp.ok(pg_temp.add_word('m42core', 'noun', 'core', null) = '23514', 'тип core більше не дозволений');
select pg_temp.ok(not exists (select 1 from public.lexemes where vocabulary_type = 'word'
  and part_of_speech in ('pronoun', 'preposition', 'conjunction', 'particle')), 'займенники, прийменники, сполучники й частки — не word');

-- ---------------------------------------------------------------- база
select pg_temp.ok(pg_temp.add_word('m42base', 'noun', 'word', 'A0') is null, 'base_level — рівень');
select pg_temp.ok(pg_temp.add_word('m42topic', 'noun', 'word', null) is null, 'base_level порожній — слово за темою');
select pg_temp.ok(pg_temp.add_word('m42bad', 'noun', 'word', 'C1') = '23514', 'base_level поза переліком — ні');

-- ---------------------------------------------------------------- однакове слово з різною частиною мови
select pg_temp.ok(pg_temp.add_word('m42kod', 'noun', 'word', null) is null
  and pg_temp.add_word('m42kod', 'preposition', 'function_word', 'A0') is null, 'та сама лема з іншою частиною мови — можна');
select pg_temp.ok(pg_temp.add_word('M42kod', 'noun', 'word', null) = '23505', 'та сама лема з тією самою частиною мови — ні, також з великої літери');
select pg_temp.ok(pg_temp.add_word('m42nopos', null, 'word', null) is null and pg_temp.add_word('m42nopos', null, 'word', null) = '23505',
  'без частини мови — теж лише один раз');

-- ---------------------------------------------------------------- рівень слова = рівень першого уроку
create or replace function pg_temp.wrong_level() returns bigint language sql as $$
  select count(*) from public.lexemes x
    join (select i.item_id, coalesce(min(l.level_code) filter (where m.track = 'core'), min(l.level_code)) as lv
            from public.lesson_items i join public.lessons l on l.id = i.lesson_id and l.status = 'PUBLISHED'
            join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id
           where i.item_type = 'lexeme' group by 1) f on f.item_id = x.id
   where x.status = 'PUBLISHED' and x.cefr is distinct from f.lv
$$;
select pg_temp.ok(pg_temp.wrong_level() = 0, 'cefr кожного слова уроків — рівень першого уроку');

-- Слово стає не того рівня → функція виправляє саме його й лишає стару версію
create temp table m42 on commit drop as
  select i.item_id as id, x.cefr from public.lesson_items i join public.lexemes x on x.id = i.item_id and x.status = 'PUBLISHED'
    join public.lessons l on l.id = i.lesson_id and l.status = 'PUBLISHED' where i.item_type = 'lexeme' and x.cefr = 'A0' order by 1 limit 1;
update public.lexemes set cefr = 'B2' where id = (select id from m42);
select pg_temp.ok(ops.sync_lexeme_levels('m42test') = 1, 'виправлено рівно одне слово');
select pg_temp.ok((select x.cefr = m42.cefr from public.lexemes x join m42 using (id)), 'рівень повернувся');
select pg_temp.ok((select count(*) from public.content_versions where change_reason = 'm42test' and payload ->> 'cefr' = 'B2') = 1
  and (select count(*) from public.content_reviews where notes = 'm42test: рівень B2 → A0') = 1, 'стара версія і запис перевірки — є');
select pg_temp.ok(ops.sync_lexeme_levels('m42test') = 0, 'повторний запуск нічого не змінює');
select pg_temp.ok(not has_function_privilege('anon', 'ops.sync_lexeme_levels(text)', 'execute')
  and not has_function_privilege('authenticated', 'ops.sync_lexeme_levels(text)', 'execute'), 'людям функція недоступна');

select 'ALL TESTS PASSED';
rollback;

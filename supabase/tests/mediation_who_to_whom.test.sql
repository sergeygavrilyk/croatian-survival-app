-- =====================================================================
-- Тести: у вправах переказу ясно, хто пише (говорить) і кому · 2026-12-08
-- Запускати ПІСЛЯ пакета 20261208_mediation_who_to_whom.sql.
-- Загальні правила (1–4) — для ВСІХ опублікованих вправ переказу, тож ловлять і нові пакети.
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create or replace function pg_temp.n(q text) returns bigint language plpgsql as $$
declare r bigint;
begin
  execute 'select count(*) from (' || q || ') s' into r;
  return r;
end $$;

create temp view mx as
select * from public.exercises where exercise_type = 'mediation' and status = 'PUBLISHED';

-- ---------------------------------------------------------------- загальні правила
select pg_temp.ok(pg_temp.n($q$select 1 from mx where task ->> 'friend_ua' ~ '^(Що|Звідки|Хто)\s+(вона|він|вони)\M'$q$) = 0,
  '1. репліка друга не питає «Що вона пише?», не сказавши, хто «вона»');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where task ->> 'direction' = 'ua_hr'
  and (task ->> 'friend_ua' ~ '^Спитай,\s*(чи|які|який|яка|куди|коли|скільки|де|що|як|о котрій)\M'
       or task ->> 'friend_ua' ~ '(Скажи|Спитай|Передай) (йому|їй|їм)\M'
       or task ->> 'friend_ua' ~ '^Познайом мене з (ним|нею)\M')$q$) = 0,
  '2. прохання друга передати — з адресатом (у кого спитати, кому сказати)');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where question_text ~ '\m[Дд]руг\M'
  and task -> 'models' ->> 0 ~* '(moja (prijateljica|kolegica)|\mnjezin|\mona (će|bi|želi)\M|\mje boli\M|osim ako je\M|\m(bila|došla|zaključala|zahvalna)\M)'$q$) = 0,
  '3. у питанні «друг», лише коли у зразку не подруга');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where question_text ~ '\m[Дд]руг\M'
  and task ->> 'friend_ua' ~ '(\mя ((вже|ж|теж|б|дуже) ){0,2}(зрізала|доглядальниця|вдячна|була|хотіла|замкнулася|прийшла)\M|працюю медсестрою)'$q$) = 0,
  '4. у питанні «друг», лише коли друг у своїй репліці не говорить про себе як жінка');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where question_text is distinct from task ->> 'situation_ua'$q$) = 0,
  '5. питання вправи й ситуація в task однакові');

-- ---------------------------------------------------------------- пакет 2026-12-08
select pg_temp.ok((select task ->> 'friend_ua' from mx where id = '949a8887-0330-5c95-be3a-7413680dd0e1')
  = 'Олена переслала мені повідомлення від Даші. Що пише Даша? Як у неї справи?'
  and (select task ->> 'source_hr' from mx where id = '949a8887-0330-5c95-be3a-7413680dd0e1')
  = 'Bok, Olena! Kako si? Ja sam dobro, samo malo umorna.',
  '«Bok, Olena!»: ясно, що Даша написала Олені; хорватський текст той самий');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where question_text = 'Подруга не знає хорватської. Перекажіть їй українською головне.'$q$) = 2,
  'A1: 2 вправи «Перекажіть їй» (подруга)');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where question_text = 'Подруга не знає хорватської. Передайте хорватською те, що вона просить.'$q$) = 9,
  'A1: 9 вправ «те, що вона просить» (подруга)');
select pg_temp.ok(pg_temp.n($q$select 1 from mx where question_text = 'Ваша подруга не говорить хорватською. Передайте її слова хорватською.'$q$) = 22,
  'A2: 22 вправи «Передайте її слова» (подруга)');
select pg_temp.ok(pg_temp.n($q$select distinct c.entity_id from public.content_versions c
  where c.entity_type = 'exercise' and c.change_reason like 'mediation_who_to_whom 2026-12-08%'$q$) = 60,
  'стара версія збережена для всіх 60 змінених вправ');
select pg_temp.ok(pg_temp.n($q$select distinct r.entity_id from public.content_reviews r
  where r.entity_type = 'exercise' and r.notes like 'mediation_who_to_whom 2026-12-08%'$q$) = 60,
  'запис перевірки для всіх 60 змінених вправ');
select pg_temp.ok(pg_temp.n($q$select 1 from public.content_versions c join public.exercises e on e.id = c.entity_id
  where c.entity_type = 'exercise' and c.change_reason like 'mediation_who_to_whom 2026-12-08%'
    and (c.payload -> 'task' -> 'models' is distinct from e.task -> 'models'
         -- ключі пунктів згодом уточнив writing_keys (20270109_1): порівнюємо зі станом, який він зберіг перед зміною
         or c.payload -> 'task' -> 'points' is distinct from coalesce(
              (select n.payload -> 'task' -> 'points' from public.content_versions n
                where n.entity_type = 'exercise' and n.entity_id = c.entity_id and n.change_reason like 'writing_keys:%'
                order by n.version limit 1), e.task -> 'points')
         or c.payload -> 'task' ->> 'source_hr' is distinct from e.task ->> 'source_hr'
         or c.payload ->> 'correct_answer' is distinct from e.correct_answer)$q$) = 0,
  'хорватський текст, зразки, пункти й відповіді не змінилися');

select 'ALL TESTS PASSED' as result;
rollback;

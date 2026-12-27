-- =====================================================================
-- Тест пакета 20270102_extra_lesson_titles.sql і правило для всіх рівнів: номер у назві — лише «Урок N:» / «Lekcija N:».
-- БЕЗПЕЧНО для робочої бази: одна транзакція, у кінці ROLLBACK. Успіх: «ALL TESTS PASSED».
-- =====================================================================
begin;

create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end $$;

create temp view x_lessons as
  select l.*, m.level_code as lvl, m.track, m.order_index as mo from public.lessons l
    join public.units u on u.id = l.unit_id join public.modules m on m.id = u.module_id where l.status = 'PUBLISHED';

select pg_temp.ok((select array_agg(title_ua || ' | ' || title_hr order by mo, order_index) from x_lessons where lvl = 'A0' and mo in (12, 13, 14)) = array[
  'Хто є хто на роботі | Tko je tko na poslu', 'Речі й інструменти | Stvari i alat', 'Мій графік: зміни | Moj raspored: smjene',
  'Запізнююся, не можу, не працює | Kasnim, ne mogu, ne radi', 'Що мені робити? | Što trebam raditi?',
  'На курсі: хто й що в класі | Na tečaju: ljudi i stvari u učionici', 'Що каже викладачка | Što kaže nastavnica', 'Записуюся на курс | Upisujem tečaj',
  'Дитина йде до школи | Dijete ide u školu', 'Питаю і вчуся сам | Pitam i učim sam', 'Країни, столиці й народи | Zemlje, glavni gradovi i narodi',
  'Карта: море, гори, річки | Karta: more, gore i rijeke',
  'Мої документи | Moji dokumenti', 'Диктую свої дані | Moji podaci, slovo po slovo', 'Запис і черга в MUP | Termin u MUP-u',
  'Документи дітей і сім’ї | Dokumenti za djecu i obitelj', 'Чого ще бракує? | Što još trebam?', 'Страхування і лікар | HZZO i moj liječnik',
  'Червоний Хрест і допомога біженцям | Crveni križ i pomoć', 'Лист із суду | Pismo sa suda'], '20 уроків A0.12–A0.14: назви без номерів, порядок той самий');

select pg_temp.ok((select count(distinct entity_id) from public.content_versions where entity_type = 'lesson' and change_reason like 'extra_titles 20270102:%'
  and payload ->> 'title_ua' ~ '^(Робота|Навчання|Документи) [0-9]: ') = 20, 'старі назви — у content_versions');

-- Правило для всіх рівнів, також майбутніх
select pg_temp.ok(not exists (select 1 from x_lessons where track <> 'core' and (title_ua ~ '^\S+ [0-9]+:' or title_hr ~ '^\S+ [0-9]+:')),
  'модулі поза рівнем: назва уроку не починається зі слова й номера');
select pg_temp.ok(not exists (select 1 from x_lessons where (title_ua ~ '^\S+ [0-9]+:' and title_ua !~ '^Урок [0-9]+:') or (title_hr ~ '^\S+ [0-9]+:' and title_hr !~ '^Lekcija [0-9]+:')),
  'у програмі рівня номер — лише «Урок N:» / «Lekcija N:»');

select 'ALL TESTS PASSED' as result;
rollback;

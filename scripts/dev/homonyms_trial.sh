#!/usr/bin/env bash
# Однакові слова в словнику (kod «код» і kod «у, біля») — чи не бере генератор не те слово: SQL з scripts/lexeme_lookup.py
# і спільних функцій full_lessons.py у локальній базі.
#
#   bash scripts/dev/homonyms_trial.sh      # спершу bash scripts/dev/curdb.sh; свій сервер — CURDB_HOST / CURDB_PORT
#
# Одна транзакція з ROLLBACK, лише локальна база.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
P="${CURDB_PORT:-5491}"; H="${CURDB_HOST:-/tmp}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
(cd "$ROOT/scripts" && python3 -B -c 'from full_lessons import HELPERS_SQL; print(HELPERS_SQL)') > "$TMP/helpers.sql"

cat > "$TMP/run.sql" <<SQL
begin;
create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as \$\$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end \$\$;
create or replace function pg_temp.fails(p_sql text) returns text language plpgsql as \$\$
declare v text;
begin
  execute p_sql into v;
  return 'пропущено: ' || coalesce(v, 'null');
exception when raise_exception then return sqlerrm;
end \$\$;
\i $TMP/helpers.sql
insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, register, regionality, usage_tags, status)
  select t.lemma, t.lemma, t.ua, t.pos, 'A1', t.vt, 'standard', 'general', '{}', t.status
    from (values ('probnikod', 'код', 'noun', 'word', 'PUBLISHED'), ('probnired', 'черга', 'noun', 'word', 'DEPRECATED')) t(lemma, ua, pos, vt, status);

select pg_temp.ok(pg_temp.lexeme('Probnikod') = (select id from public.lexemes where lemma = 'probnikod'), 'одне слово з такою лемою — частина мови не потрібна');
select pg_temp.ok(pg_temp.fails(\$\$select pg_temp.lexeme('probnired')\$\$) like 'Немає опублікованого слова «probnired»%', 'приховане слово не береться');
select pg_temp.ok(not pg_temp.is_new_word('probnikod', 'noun'), 'те саме слово вдруге не додається');
select pg_temp.ok(pg_temp.fails(\$\$select pg_temp.is_new_word('probnikod', 'preposition')\$\$) like 'Слово «probnikod» (preposition) уже є в словнику як noun «код»%',
  'інша частина мови без позначки — помилка, а не мовчки старе слово');
select pg_temp.ok(pg_temp.is_new_word('probnikod|preposition', 'preposition'), 'інша частина мови з позначкою — додається');

insert into public.lexemes (lemma, normalized, ukrainian_translation, part_of_speech, cefr, vocabulary_type, register, regionality, usage_tags, status)
  select 'probnikod', 'probnikod', 'у, біля', 'preposition', 'A0', 'function_word', 'standard', 'general', '{}', 'PUBLISHED'
   where pg_temp.is_new_word('probnikod|preposition', 'preposition');
select pg_temp.ok(not pg_temp.is_new_word('probnikod|preposition', 'preposition'), 'повторний запуск другого слова не додає');
select pg_temp.ok(pg_temp.fails(\$\$select pg_temp.lexeme('probnikod')\$\$) = 'Слів «probnikod» у словнику кілька: noun «код», preposition «у, біля». Допишіть частину мови: «probnikod|…»',
  'двоє однакових слів без позначки — пакет зупиняється з поясненням');
select pg_temp.ok((select ukrainian_translation from public.lexemes where id = pg_temp.lexeme('probnikod|preposition')) = 'у, біля', 'з позначкою — саме те слово');
select pg_temp.ok((select ukrainian_translation from public.lexemes where id = pg_temp.lexeme('probnikod|noun')) = 'код', 'і перше слово — теж');

-- слово уроку й вправа на нього
select id as lesson from public.lessons where status = 'PUBLISHED' order by id limit 1 \gset
select pg_temp.word(:'lesson', 'probnikod|preposition', 900);
select pg_temp.ex(:'lesson', 901, 'b0000000-0000-4000-8000-00000000c0d1', 'type_answer', 'Напишіть хорватською: «у, біля»', 'probnikod', null, 'A0', 1, 'PUBLISHED',
  'probnikod|preposition', 'writing');
select pg_temp.ok((select x.part_of_speech from public.lesson_items i join public.lexemes x on x.id = i.item_id where i.lesson_id = :'lesson' and i.order_index = 901)
  = 'preposition', 'в уроці — прийменник, а не іменник');
select pg_temp.ok((select x.part_of_speech from public.exercises e join public.lexemes x on x.id = e.lexeme_id where e.id = 'b0000000-0000-4000-8000-00000000c0d1')
  = 'preposition', 'вправа — на прийменник');
select pg_temp.ok(pg_temp.fails(format(\$\$select pg_temp.word(%L, 'probnikod', 902)\$\$, :'lesson')) like 'Слів «probnikod» у словнику кілька%', 'слово уроку без позначки — помилка');
select 'HOMONYMS PASSED' as result;
rollback;
SQL

if out=$(psql -h "$H" -p "$P" -U postgres -X -q -At -v ON_ERROR_STOP=1 -f "$TMP/run.sql" 2>&1) && grep -q 'HOMONYMS PASSED' <<<"$out"; then
  echo "Однакові слова: $(grep -c '^ok - ' <<<"$out") перевірок пройдено"
else
  echo "Перевірка однакових слів не пройшла:"; grep -vE '^ok - ' <<<"$out" | head -20; exit 1
fi

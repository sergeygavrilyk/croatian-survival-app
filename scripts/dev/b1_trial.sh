#!/usr/bin/env bash
# Пробний модуль B1 (scripts/curriculum_b1_trial.py) у локальній базі: чи працює SQL генератора — від слів до публікації модуля.
#
#   bash scripts/dev/b1_trial.sh      # спершу bash scripts/dev/curdb.sh; свій сервер — CURDB_HOST / CURDB_PORT
#
# Одна транзакція з ROLLBACK, лише локальна база. Кроки: юніт і теми граматики проби → SQL модуля двічі (другий раз нічого не
# змінює) → SQL-тести, які перевірятимуть і справжні уроки B1: правила уроку, форма вправ, «лише впізнавати», плитки.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
P="${CURDB_PORT:-5491}"; H="${CURDB_HOST:-/tmp}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
GEN="$ROOT/scripts/gen_curriculum_b1.py"

python3 -B "$GEN" --trial > "$TMP/module.sql"
python3 -B "$GEN" --trial --ids > "$TMP/ids.json"
for t in curriculum_b1_rules b1_exercises recognition_words sentence_tiles; do
  # тест — власна транзакція; тут — частина проби, тож без begin / rollback
  sed -E '/^(begin|rollback);$/d' "$ROOT/supabase/tests/$t.test.sql" > "$TMP/$t.sql"
done

cat > "$TMP/run.sql" <<SQL
begin;
create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as \$\$
begin
  if cond is distinct from true then raise exception 'FAIL: %', msg; end if;
  return 'ok - ' || msg;
end \$\$;
\set ids \`cat "$TMP/ids.json"\`
-- Слова проби — з уроків A2: ховаємо уроки, де вони є; 5 слів перейменовуємо, щоб пакет додав їх як нові (у трьох із них і переклад у словнику інший)
update public.lessons set status = 'DRAFT' where id in (select i.lesson_id from public.lesson_items i join public.lexemes x on x.id = i.item_id
  where i.item_type = 'lexeme' and lower(x.lemma) in (select lower(w) from jsonb_array_elements_text(:'ids'::jsonb -> 'words') w));
update public.lexemes set lemma = 'stara ' || lemma where lemma in ('pohađati', 'vježbati', 'napredovati', 'humanitarna akcija', 'donirati');
insert into public.modules (id, level_code, title_ua, title_hr, order_index, status)
  select (:'ids'::jsonb ->> 'module')::uuid, 'B1', 'Проба', 'Proba', 14, 'DRAFT';
insert into public.units (id, module_id, title_ua, title_hr, order_index, status)
  select (:'ids'::jsonb ->> 'unit')::uuid, (:'ids'::jsonb ->> 'module')::uuid, 'Проба', 'Proba', 1, 'DRAFT';
insert into public.grammar_topics (id, cefr, title_ua, title_hr, description, status)
  select value::uuid, 'B1', 'Проба ' || key, 'Proba ' || key, 'Проба', 'PUBLISHED' from jsonb_each_text(:'ids'::jsonb -> 'grammar');

create or replace function pg_temp.state() returns text language sql as \$\$
  select md5(string_agg(t, '|' order by t)) from (
    select x::text as t from public.lexemes x union all select x::text from public.lessons x union all select x::text from public.lesson_items x
    union all select x::text from public.exercises x union all select x::text from public.conversations x union all select x::text from public.conversation_turns x
    union all select x::text from public.modules x union all select x::text from public.units x union all select x::text from public.content_reviews x) s \$\$;

\i $TMP/module.sql
-- Наявне слово з іншим перекладом зупиняє пакет, а не лягає в урок мовчки
create or replace function pg_temp.other_ua() returns text language plpgsql as \$\$
begin
  perform pg_temp.b1_word((select id from public.lessons where level_code = 'B1' and status = 'PUBLISHED' limit 1), 'školarina', 'школа', 900, 'vocabulary');
  return 'пропущено';
exception when raise_exception then return sqlerrm;
end \$\$;
select pg_temp.ok(pg_temp.other_ua() like 'Слово «školarina» уже є з перекладом%', 'слово з іншим перекладом — помилка');
select pg_temp.state() as first \gset
\i $TMP/module.sql
select pg_temp.ok(pg_temp.state() = :'first', 'повторний запуск нічого не змінює');
select pg_temp.ok((select count(*) from public.lexemes where source = 'claude_curriculum_b1') = 6, 'додано лише слова, яких не було: 5 перейменованих і kužiti');
select pg_temp.ok((select s.lemma from public.lexemes x join public.lexemes s on s.id = x.standard_lexeme_id where x.lemma = 'kužiti') = 'razumjeti',
  'розмовне слово має стандартний відповідник');
select pg_temp.ok((select count(*) from public.lessons where level_code = 'B1' and status = 'PUBLISHED') = 2, 'уроки пробного модуля опубліковано');
\i $TMP/curriculum_b1_rules.sql
\i $TMP/b1_exercises.sql
\i $TMP/recognition_words.sql
\i $TMP/sentence_tiles.sql
select 'B1 TRIAL PASSED' as result;
rollback;
SQL

if out=$(psql -h "$H" -p "$P" -U postgres -X -q -At -v ON_ERROR_STOP=1 -f "$TMP/run.sql" 2>&1) && grep -q 'B1 TRIAL PASSED' <<<"$out"; then
  echo "Пробний модуль B1: $(grep -c '^ok - ' <<<"$out") перевірок пройдено"
else
  echo "Пробний модуль B1 не пройшов:"; grep -vE '^ok - ' <<<"$out" | head -20; exit 1
fi

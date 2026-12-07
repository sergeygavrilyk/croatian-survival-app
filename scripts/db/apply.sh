#!/usr/bin/env bash
# Запуск нових SQL-файлів у робочій базі Supabase (workflow .github/workflows/db-apply.yml, після «Approve» власника).
#
#   SUPABASE_DB_URL=postgresql://... bash scripts/db/apply.sh [тест.test.sql ...]
#
# 1. Журнал ops.sql_journal (міграція M20 — запускається щоразу, ідемпотентна) + baseline (supabase/sql_journal_baseline.txt).
# 2. Перевірка без змін у базі: нові файли (яких немає в журналі) — спершу supabase/migrations/*.sql, потім
#    supabase/data_fixes/*.sql, за назвою (дата на початку); тести з аргументів (supabase/tests/*.test.sql).
#    Власні рядки «begin;» / «commit;» файлу прибираються з робочої копії (усе й так в одній транзакції). Інші команди
#    транзакцій (rollback, savepoint, start transaction…) у новому файлі чи «зайве» в тесті — зупинка до запуску.
# 3. ОДНА транзакція на весь запуск (рішення власника 2026-12-07): файли по черзі → запис кожного в журнал → тести.
#    Помилка будь-де (файл, тест, COMMIT посеред файлу) → ROLLBACK: у базі й журналі не змінюється нічого.
#    * тест — у точці збереження (savepoint): його «rollback;» відкочує лише тест; провал тесту = exception = відкат усього;
#    * між файлами — reset role / reset all і видалення тимчасових функцій pg_temp.* (раніше кожен файл ішов окремим
#      підключенням, тож однакові назви pg_temp.word(…) з різними типами не заважали одна одній);
#    * запобіжник: відкладений тригер на тимчасовій таблиці падає на будь-якому COMMIT, крім останнього (наприклад, «end;»
#      у файлі), а після кожного файлу перевіряється, що транзакція та сама.
# 4. Файл, уже записаний у журнал, не запускається вдруге, навіть якщо його змінили (лише попередження).
#    Список пропущених (supabase/sql_journal_skip.txt, рішення власника 2026-12-07): змерджений файл, що впав у робочій
#    базі, записується в журнал як «skipped: <причина>» у тій самій транзакції і більше не запускається; виправлення —
#    новим файлом у тому самому PR. Файл зі списку, якого немає в репозиторії, чи рядок без причини — зупинка до запуску;
#    файл, уже запущений раніше, — рядок ігнорується з попередженням.
# 5. Наприкінці (і після помилки), якщо запускався хоч один файл, — очищення статистики запитів
#    (extensions.pg_stat_statements_reset()): довгі тексти контентних пакетів у ній змушували моніторинг Supabase
#    щохвилини писати тимчасові файли на диск і вичерпали бюджет Disk IO (2026-11-12). Дані й схему не зачіпає;
#    не вдалося — лише попередження.
#
# SQL_ROOT — інша тека supabase/ (самоперевірка скрипта: scripts/dev/apply_selftest.sh).
# APPLY_RESET_STATS=0 — без кроку 5, APPLY_TARGET — підпис бази в заголовку (локальна база: scripts/dev/curdb.sh
# і scripts/dev/apply_like_prod.sh у CI).
set -euo pipefail

: "${SUPABASE_DB_URL:?Немає SUPABASE_DB_URL (секрет середовища production)}"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="${SQL_ROOT:-$(cd "$HERE/../../supabase" && pwd)}"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
RUN_URL="${GITHUB_SERVER_URL:-}/${GITHUB_REPOSITORY:-}/actions/runs/${GITHUB_RUN_ID:-local}"
BY="github-actions:${GITHUB_ACTOR:-local}"
WORK="$(mktemp -d)"
LOG="$WORK/log"
trap 'rm -rf "$WORK"' EXIT

psql_db() { psql "$SUPABASE_DB_URL" -X -q -v ON_ERROR_STOP=1 "$@"; }
say() { echo "$*"; echo "$*" >> "$SUMMARY"; }
# Повідомлення psql (NOTICE «Готово…», помилки) без префікса «psql:файл:рядок:»
clean() { grep -E "NOTICE|WARNING|ERROR|DETAIL|HINT|CONTEXT" | grep -v "there is no transaction in progress" | sed 's/^psql:[^ ]* //' | head -40 || true; }
show() { echo '```' >> "$SUMMARY"; clean | tee -a "$SUMMARY"; echo '```' >> "$SUMMARY"; }
sq() { printf "%s" "$1" | sed "s/'/''/g"; }   # текст у SQL-рядку '…'

say "## Застосування SQL ${APPLY_TARGET:-у робочій базі}"

# 5. Очищення статистики запитів після запуску файлів (див. шапку). Спрацьовує й тоді, коли запуск упав.
touched=0
reset_stats() {
  [ "$touched" -eq 1 ] || return 0
  [ "${APPLY_RESET_STATS:-1}" = 1 ] || return 0   # локальна база в CI / curdb.sh — статистики Supabase там немає
  if psql_db -c "select extensions.pg_stat_statements_reset()" >/dev/null 2>&1; then
    say "🧹 Статистику запитів (pg_stat_statements) очищено — щоб моніторинг Supabase не витрачав Disk IO."
  else
    say "⚠️ Не вдалося очистити статистику запитів (pg_stat_statements) — на дані це не впливає."
  fi
}
trap 'reset_stats; rm -rf "$WORK"' EXIT

# 1. Журнал і baseline
psql_db -f "$ROOT/migrations/20261107120000_m20_sql_journal.sql" > "$LOG" 2>&1 || { cat "$LOG"; say "❌ Не вдалося створити журнал ops.sql_journal (адреса бази / доступ?)."; exit 1; }
BASE_LIST="$(grep -vE '^\s*(#|$)' "$ROOT/sql_journal_baseline.txt" | tr -d '\r' | paste -sd ',' -)"
psql_db -v list="$BASE_LIST" <<'SQL' >/dev/null
insert into ops.sql_journal (filename, applied_by)
select f, 'baseline' from unnest(string_to_array(:'list', ',')) as f
on conflict (filename) do nothing;
SQL

declare -A DONE_SHA=() DONE_BY=()
while IFS='|' read -r name sha by; do DONE_SHA["$name"]="$sha"; DONE_BY["$name"]="$by"; done \
  < <(psql_db -At -F '|' -c "select filename, coalesce(sha256, ''), applied_by from ops.sql_journal")

# Список пропущених: «<migrations|data_fixes>/<файл>.sql  # причина»
declare -A SKIP=()
skip_names=(); bad=0
SKIP_FILE="$ROOT/sql_journal_skip.txt"
if [ -e "$SKIP_FILE" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    [[ "$line" =~ ^[[:space:]]*(#|$) ]] && continue
    if [[ "$line" =~ ^[[:space:]]*((migrations|data_fixes)/[^/[:space:]]+\.sql)[[:space:]]+#[[:space:]]*(.*[^[:space:]])[[:space:]]*$ ]]; then
      sname="${BASH_REMATCH[1]}"; reason="${BASH_REMATCH[3]}"
    else
      say "❌ \`sql_journal_skip.txt\`: рядок не у форматі «data_fixes/<файл>.sql  # причина»: $line"; bad=1; continue
    fi
    if [ ! -e "$ROOT/$sname" ]; then
      say "❌ \`sql_journal_skip.txt\`: файлу \`$sname\` немає в репозиторії."; bad=1; continue
    fi
    if [ -n "${DONE_SHA[$sname]+x}" ]; then
      case "${DONE_BY[$sname]}" in
        skipped*) ;;   # уже пропущено раніше
        *) say "⚠️ \`$sname\` у списку пропущених, але вже запущений (${DONE_BY[$sname]}) — рядок ігнорується." ;;
      esac
      continue
    fi
    [ -n "${SKIP[$sname]+x}" ] && continue
    SKIP["$sname"]="${reason:0:200}"; skip_names+=("$sname")
  done < "$SKIP_FILE"
fi

# 2. Нові файли й тести: перевірка і робочі копії (у базі ще нічого не змінюється)
TXCTL='^[[:space:]]*(rollback|abort|savepoint|release|prepare[[:space:]]+transaction|start[[:space:]]+transaction|(begin|commit|end)[[:space:]]+(work|transaction))\b'
BEGIN_COMMIT='^[[:space:]]*(begin|commit)[[:space:]]*;[[:space:]]*(--.*)?$'
# у тесті дозволено лише рядки «begin;» і «rollback;» (їх замінює точка збереження)
TEST_TXCTL='^[[:space:]]*(commit[[:space:]]*;|(rollback[[:space:]]+to|abort|savepoint|release|prepare[[:space:]]+transaction|start[[:space:]]+transaction|(begin|commit|end|rollback)[[:space:]]+(work|transaction))\b)'
files=(); shas=(); skipped_changed=0
for dir in migrations data_fixes; do
  for path in "$ROOT/$dir"/*.sql; do
    [ -e "$path" ] || continue
    name="$dir/$(basename "$path")"
    sha="$(sha256sum "$path" | cut -d' ' -f1)"
    if [ -n "${DONE_SHA[$name]+x}" ]; then
      if [ -n "${DONE_SHA[$name]}" ] && [ "${DONE_SHA[$name]}" != "$sha" ]; then
        say "⚠️ \`$name\` уже запущено раніше, але файл змінився — НЕ запускаю. Потрібна зміна — новий файл."
        skipped_changed=$((skipped_changed + 1))
      fi
      continue
    fi
    [ -n "${SKIP[$name]+x}" ] && continue   # у списку пропущених — запишеться в журнал як skipped
    if grep -qiE '^[[:space:]]*\\' "$path"; then
      say "❌ \`$name\`: команди psql (рядок з «\\») у SQL-файлі не підтримуються."; bad=1
    fi
    if grep -niE "$TXCTL" "$path" > "$LOG"; then
      say "❌ \`$name\`: команда транзакції, якої не можна в спільній транзакції запуску (дозволено лише рядки «begin;» і «commit;»):"
      echo '```' >> "$SUMMARY"; head -5 "$LOG" | tee -a "$SUMMARY"; echo '```' >> "$SUMMARY"; bad=1
    fi
    mkdir -p "$WORK/$dir"
    sed -E "s/$BEGIN_COMMIT/-- [apply.sh] &  ← прибрано: увесь запуск — одна транзакція/I" "$path" > "$WORK/$name"
    files+=("$name"); shas+=("$sha")
  done
done

tests=(); missing=()
for t in "$@"; do
  tp="$ROOT/tests/$(basename "$t")"
  if [ ! -e "$tp" ]; then missing+=("$(basename "$t")"); continue; fi
  nb=$(grep -ciE '^[[:space:]]*begin[[:space:]]*;' "$tp" || true)
  nr=$(grep -ciE '^[[:space:]]*rollback[[:space:]]*;' "$tp" || true)
  other=$(grep -ciE "$TEST_TXCTL" "$tp" || true)
  if [ "$nb" != 1 ] || [ "$nr" != 1 ] || [ "$other" != 0 ]; then
    say "❌ Тест \`$(basename "$tp")\`: потрібні рівно один рядок «begin;» і один «rollback;», без commit / savepoint."; bad=1
  fi
  mkdir -p "$WORK/tests"
  sed -E -e 's/^([[:space:]]*)begin[[:space:]]*;/\1savepoint apply_test;  -- [apply.sh] замість begin;/I' \
         -e 's/^([[:space:]]*)rollback[[:space:]]*;/\1rollback to savepoint apply_test; release savepoint apply_test;  -- [apply.sh] замість rollback;/I' \
         "$tp" > "$WORK/tests/$(basename "$tp")"
  tests+=("$(basename "$tp")")
done
[ "$bad" -eq 0 ] || { say ""; say "❌ **Зупинено до запуску:** у базі нічого не змінено."; exit 1; }

# 3. Одна транзакція: файли → журнал → тести
if [ "${#files[@]}" -eq 0 ] && [ "${#tests[@]}" -eq 0 ] && [ "${#skip_names[@]}" -eq 0 ]; then
  say ""; say "Нових SQL-файлів немає."
  for m in "${missing[@]}"; do say "– \`$m\` — файлу тесту немає, пропущено"; done
  say ""; say "Разом: запущено файлів — 0; змінених уже запущених (пропущено) — $skipped_changed."
  exit 0
fi

D="$WORK/run.sql"
{
  echo "-- [apply.sh] увесь запуск — одна транзакція (psql --single-transaction)"
  echo "select txid_current() as apply_tx \\gset"
  # Запобіжник від COMMIT посеред файлу: відкладений тригер падає на будь-якому COMMIT, доки не встановлено apply.commit_ok
  cat <<'SQL'
create temp table apply_guard (x int) on commit drop;
create function pg_temp.apply_guard_check() returns trigger language plpgsql as $g$
begin
  if coalesce(current_setting('apply.commit_ok', true), '') <> 'yes' then
    raise exception 'apply.sh: COMMIT посеред запуску (у файлі є commit / end) — усе відкочено';
  end if;
  return null;
end $g$;
create constraint trigger apply_guard_trg after insert on pg_temp.apply_guard
  deferrable initially deferred for each row execute function pg_temp.apply_guard_check();
insert into pg_temp.apply_guard values (1);
SQL
  for sname in "${skip_names[@]}"; do
    echo "\\warn @@SKIP $sname"
    echo "insert into ops.sql_journal (filename, sha256, applied_by, run_url) values ('$(sq "$sname")', '$(sha256sum "$ROOT/$sname" | cut -d' ' -f1)', 'skipped: $(sq "${SKIP[$sname]}")', '$(sq "$RUN_URL")');"
  done
  for i in "${!files[@]}"; do
    name="${files[$i]}"
    echo "\\warn @@FILE $name"
    echo "\\i '$WORK/$name'"
    cat <<'SQL'
reset role;
reset all;
do $c$ declare r record; begin
  for r in select p.oid::regprocedure as f from pg_catalog.pg_proc p
            where p.pronamespace = pg_catalog.pg_my_temp_schema() and p.proname <> 'apply_guard_check' loop
    execute 'drop function ' || r.f::text;
  end loop;
end $c$;
select txid_current() = :apply_tx as apply_same_tx \gset
\if :apply_same_tx
\else
\warn @@TXBREAK
do $x$ begin raise exception 'apply.sh: файл завершив транзакцію сам — зупинено'; end $x$;
\endif
SQL
    echo "insert into ops.sql_journal (filename, sha256, applied_by, run_url) values ('$(sq "$name")', '${shas[$i]}', '$(sq "$BY")', '$(sq "$RUN_URL")')"
    echo "  on conflict (filename) do update set sha256 = excluded.sha256, applied_at = now(), applied_by = excluded.applied_by, run_url = excluded.run_url;"
  done
  for t in "${tests[@]}"; do
    echo "\\warn @@TEST $t"
    echo "\\i '$WORK/tests/$t'"
    echo "reset role;"
  done
  echo "\\warn @@COMMIT"
  echo "set local apply.commit_ok = 'yes';"
} > "$D"

[ "${#files[@]}" -gt 0 ] && touched=1 || true
OUT="$WORK/out"
rc=0
psql "$SUPABASE_DB_URL" -X -q -v ON_ERROR_STOP=1 --single-transaction -f "$D" > "$OUT" 2> "$LOG" || rc=$?

# Чи справді зафіксовано: усі нові файли — у журналі з тим самим sha256
committed=0
if [ "$rc" -eq 0 ]; then
  committed=1
  for sname in "${skip_names[@]}"; do
    case "$(psql_db -At -c "select applied_by from ops.sql_journal where filename = '$(sq "$sname")'")" in skipped*) ;; *) committed=0 ;; esac
  done
  for i in "${!files[@]}"; do
    got="$(psql_db -At -c "select sha256 from ops.sql_journal where filename = '$(sq "${files[$i]}")'")"
    [ "$got" = "${shas[$i]}" ] || committed=0
  done
fi

# Підсумок: повідомлення кожного файлу й тесту (між мітками @@)
segment() { awk -v m="$1" '$0 == m {on=1; next} /^@@/ {on=0} on' "$LOG"; }
last="$(grep -E '^@@(SKIP|FILE|TEST|COMMIT|TXBREAK)' "$LOG" | tail -1 || true)"
for sname in "${skip_names[@]}"; do
  say ""; say "### ⏭ \`$sname\` — у списку пропущених (\`sql_journal_skip.txt\`): ${SKIP[$sname]}"
  if [ "$committed" -eq 1 ]; then say "✅ записано в журнал як пропущений — більше не запускатиметься"
  else say "↩️ не записано (запуск упав)"; fi
done
for name in "${files[@]}"; do
  say ""; say "### ▶ \`$name\`"
  segment "@@FILE $name" | show
  if [ "$committed" -eq 1 ]; then say "✅ запущено"
  elif [ "$last" = "@@FILE $name" ]; then say "❌ **помилка в цьому файлі**"
  elif grep -qxF "@@FILE $name" "$LOG"; then say "↩️ відкочено (виконався, але запуск упав далі)"
  else say "⏭ не запускався"; fi
done
if [ "${#tests[@]}" -gt 0 ] || [ "${#missing[@]}" -gt 0 ]; then
  say ""; say "### Тести (у тій самій транзакції, до запису)"
  for t in "${tests[@]}"; do
    if [ "$committed" -eq 1 ]; then say "✅ \`$t\` — ALL TESTS PASSED"
    elif [ "$last" = "@@TEST $t" ]; then say "❌ \`$t\`"; segment "@@TEST $t" | show
    elif grep -qxF "@@TEST $t" "$LOG"; then say "✅ \`$t\` — пройшов (але запуск упав далі)"
    else say "⏭ \`$t\` — не запускався"; fi
  done
  for m in "${missing[@]}"; do say "– \`$m\` — файлу тесту немає, пропущено"; done
fi

say ""
if [ "$committed" -eq 1 ]; then
  say "Разом: запущено файлів — ${#files[@]}, тестів — ${#tests[@]}, пропущено за списком — ${#skip_names[@]} (одна транзакція, зафіксовано); змінених уже запущених (пропущено) — $skipped_changed."
  exit 0
fi
case "$last" in
  @@TXBREAK) say "❌ Файл завершив транзакцію сам (rollback / commit) — запуск перервано." ;;
  @@COMMIT|"") echo '```' >> "$SUMMARY"; clean < "$LOG" | tail -10 | tee -a "$SUMMARY"; echo '```' >> "$SUMMARY" ;;
esac
say "❌ **Помилка — нічого не записано.** Усі файли цього запуску, записи журналу й тести відкочено (ROLLBACK); робоча база — як до запуску."
exit 1

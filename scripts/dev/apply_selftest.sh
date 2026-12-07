#!/usr/bin/env bash
# Самоперевірка scripts/db/apply.sh (рішення власника 2026-12-07: файли й тести — одна транзакція, помилка → нічого не змінено).
# Окрема тимчасова база apply_selftest на локальному сервері (як у curdb.sh: сокет /tmp, порт 5491; CI — CURDB_HOST / CURDB_PORT).
#
#   bash scripts/dev/apply_selftest.sh
#
# Випадки: успіх (два файли з однаковою pg_temp.word(…) різних типів, тест) · помилка в другому файлі · тест упав ·
# «rollback;» у файлі (зупинка до запуску) · «end;» посеред файлу (запобіжник COMMIT) · тест без «rollback;» чи з «commit;» ·
# повторний успішний запуск · список пропущених (sql_journal_skip.txt): пропуск + виправлення, уже запущений файл,
# файлу немає, рядок без причини. Після кожної помилки журнал і дані — як до запуску.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
P="${CURDB_PORT:-5491}"; H="${CURDB_HOST:-/tmp}"
PSQL=(psql -h "$H" -p "$P" -U postgres -X -q -v ON_ERROR_STOP=1)
DB=apply_selftest
"${PSQL[@]}" -d postgres -c "set client_min_messages = warning" -c "drop database if exists $DB" -c "create database $DB" >/dev/null
if [ "${H#/}" != "$H" ]; then URL="postgresql:///$DB?host=$H&port=$P&user=postgres"; else URL="postgresql://postgres@$H:$P/$DB"; fi

R="$(mktemp -d)"
cleanup() { rm -rf "$R"; "${PSQL[@]}" -d postgres -c "drop database if exists $DB" >/dev/null 2>&1 || true; }
trap cleanup EXIT
mkdir -p "$R/migrations" "$R/data_fixes" "$R/tests"
cp "$REPO/supabase/migrations/20261107120000_m20_sql_journal.sql" "$R/migrations/"
printf "# selftest\ndata_fixes/20000101_baseline.sql\n" > "$R/sql_journal_baseline.txt"   # baseline не порожній, як у репозиторії

fails=0
apply() { SQL_ROOT="$R" SUPABASE_DB_URL="$URL" APPLY_RESET_STATS=0 APPLY_TARGET="(самоперевірка)" \
            bash "$REPO/scripts/db/apply.sh" "$@" > "$R/out" 2>&1; }
q() { "${PSQL[@]}" -d "$DB" -Atc "$1"; }
rows() { if [ -n "$(q "select to_regclass('public.t1')")" ]; then q "select count(*) from public.t1"; else echo "-"; fi; }
state() { echo "журнал=$(q "select count(*) from ops.sql_journal where applied_by <> 'baseline' and filename not like '%_m20_sql_journal.sql'") рядків=$(rows)"; }
check() {   # check <назва> <очікуваний код виходу 0|1> <очікуваний стан>
  local name="$1" want_rc="$2" want="$3" rc=0
  shift 3
  apply "$@" || rc=$?
  local got; got="$(state)"
  if { [ "$want_rc" = 0 ] && [ "$rc" = 0 ]; } || { [ "$want_rc" = 1 ] && [ "$rc" != 0 ]; }; then :; else
    echo "FAIL $name: код виходу $rc, очікувано $want_rc"; sed 's/^/    /' "$R/out" | tail -25; fails=$((fails + 1)); return 0
  fi
  if [ "$got" != "$want" ]; then
    echo "FAIL $name: $got, очікувано $want"; sed 's/^/    /' "$R/out" | tail -25; fails=$((fails + 1)); return 0
  fi
  echo "PASS $name ($got)"
}

# 1. Успіх: міграція без begin/commit, пакет з begin/commit; pg_temp.word() з різними типами; тест бачить обидва файли
cat > "$R/migrations/20990101000000_t1.sql" <<'SQL'
create table public.t1 (x int primary key);
create or replace function pg_temp.word() returns int language sql as 'select 1';
insert into public.t1 values (pg_temp.word());
set statement_timeout = '1s';
SQL
cat > "$R/data_fixes/20990101_a.sql" <<'SQL'
-- пакет у форматі content-sql-pack: власні begin / commit
begin;
create or replace function pg_temp.word() returns text language sql as $$select 'два'$$;
do $$ begin perform pg_sleep(1.5); end $$;   -- statement_timeout з попереднього файлу скинуто
insert into public.t1 values (2);
do $$ begin raise notice 'Готово: пакет a'; end $$;
commit;
SQL
cat > "$R/tests/t_ok.test.sql" <<'SQL'
begin;
create or replace function pg_temp.ok(cond boolean, msg text) returns text language plpgsql as $$
begin if cond is distinct from true then raise exception 'FAIL: %', msg; end if; return 'ok - ' || msg; end $$;
select pg_temp.ok((select count(*) from public.t1) >= 2, 'обидва файли видно');
set local role postgres;
select 'ALL TESTS PASSED' as result;
rollback;
SQL
check "успіх: 2 файли + тест" 0 "журнал=2 рядків=2" t_ok.test.sql
grep -q "Готово: пакет a" "$R/out" || { echo "FAIL у підсумку немає «Готово: пакет a»"; fails=$((fails + 1)); }

# 2. Помилка в другому файлі: перший теж відкочено
cat > "$R/data_fixes/20990102_b.sql" <<'SQL'
insert into public.t1 values (3);
SQL
cat > "$R/data_fixes/20990102_c.sql" <<'SQL'
begin;
insert into public.no_such_table values (1);
commit;
SQL
check "помилка в 2-му файлі" 1 "журнал=2 рядків=2"
grep -q "помилка в цьому файлі" "$R/out" || { echo "FAIL не названо файл з помилкою"; fails=$((fails + 1)); }
rm "$R/data_fixes/20990102_c.sql"

# 3. Тест упав: файл b відкочено
cat > "$R/tests/t_fail.test.sql" <<'SQL'
begin;
do $$ begin if (select count(*) from public.t1) <> 99 then raise exception 'FAIL: очікувано 99 рядків'; end if; end $$;
select 'ALL TESTS PASSED';
rollback;
SQL
check "тест упав" 1 "журнал=2 рядків=2" t_ok.test.sql t_fail.test.sql

# 4. «rollback;» у файлі — зупинка до запуску
cat > "$R/data_fixes/20990102_d.sql" <<'SQL'
insert into public.t1 values (4);
rollback;
SQL
check "rollback; у файлі" 1 "журнал=2 рядків=2"
rm "$R/data_fixes/20990102_d.sql"

# 5. «end;» посеред файлу (= COMMIT) — запобіжник відкочує все
cat > "$R/data_fixes/20990102_e.sql" <<'SQL'
insert into public.t1 values (5);
end;
insert into public.t1 values (6);
SQL
check "end; посеред файлу" 1 "журнал=2 рядків=2"
rm "$R/data_fixes/20990102_e.sql"

# 6. Тест без «rollback;» — зупинка до запуску
printf "begin;\nselect 'ALL TESTS PASSED';\n" > "$R/tests/t_bad.test.sql"
check "тест без rollback;" 1 "журнал=2 рядків=2" t_bad.test.sql
printf "begin;\nselect 'ALL TESTS PASSED';\ncommit;\nrollback;\n" > "$R/tests/t_bad.test.sql"
check "commit; у тесті" 1 "журнал=2 рядків=2" t_bad.test.sql

# 7. Повторний запуск після виправлень: лише b, тест проходить
check "повторний успіх" 0 "журнал=3 рядків=3" t_ok.test.sql
check "нових файлів немає" 0 "журнал=3 рядків=3"

# 8. Список пропущених (sql_journal_skip.txt): змерджений файл упав → рядок у списку + виправлення новим файлом
cat > "$R/data_fixes/20990103_g.sql" <<'SQL'
insert into public.no_such_table values (1);
SQL
check "файл g упав" 1 "журнал=3 рядків=3"
cat > "$R/data_fixes/20990104_h.sql" <<'SQL'
insert into public.t1 values (7);
SQL
printf "# коментар\ndata_fixes/20990103_g.sql  # впав: немає таблиці · виправлення — 20990104_h\n" > "$R/sql_journal_skip.txt"
check "g пропущено, h запущено" 0 "журнал=5 рядків=4"
by="$(q "select applied_by from ops.sql_journal where filename = 'data_fixes/20990103_g.sql'")"
case "$by" in "skipped: впав: немає таблиці"*) echo "PASS у журналі g — $by";; *) echo "FAIL у журналі g: «$by»"; fails=$((fails + 1));; esac
check "g більше не запускається" 0 "журнал=5 рядків=4"
cp "$R/sql_journal_skip.txt" "$R/skip.ok"
echo "data_fixes/20990102_b.sql  # уже запущений" >> "$R/sql_journal_skip.txt"
check "у списку вже запущений файл — попередження" 0 "журнал=5 рядків=4"
grep -q "але вже запущений" "$R/out" || { echo "FAIL немає попередження про вже запущений файл"; fails=$((fails + 1)); }
cp "$R/skip.ok" "$R/sql_journal_skip.txt"; echo "data_fixes/20990199_nope.sql  # немає файлу" >> "$R/sql_journal_skip.txt"
check "у списку файл, якого немає" 1 "журнал=5 рядків=4"
cp "$R/skip.ok" "$R/sql_journal_skip.txt"; echo "data_fixes/20990104_h.sql" >> "$R/sql_journal_skip.txt"
check "рядок без причини" 1 "журнал=5 рядків=4"
cp "$R/skip.ok" "$R/sql_journal_skip.txt"

echo "Самоперевірка apply.sh: впало $fails"
[ "$fails" -eq 0 ]

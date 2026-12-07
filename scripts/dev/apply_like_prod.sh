#!/usr/bin/env bash
# Нові SQL-файли гілки — так, як їх запустить «Apply SQL (production)» після мержу (рішення власника 2026-12-07).
#
#   bash scripts/dev/apply_like_prod.sh [база]      # локально: база = origin/main; CI: HEAD^1 (main)
#
# 1. Локальна база = стан <бази>: scripts/dev/curdb.sh з даними з git worktree цього коміту (CURDB_ROOT).
#    Усі SQL-файли <бази> після цього — у журналі ops.sql_journal, як у робочій базі.
# 2. Нові сиди гілки (scripts/dev/seed/, слова й уроки, які вже є в робочій базі) — за назвою.
# 3. scripts/db/apply.sh — той самий скрипт, що в «Apply SQL»: лише файли, яких немає в журналі, у тому самому
#    порядку (migrations/, потім data_fixes/, за назвою; файл без BEGIN / COMMIT — однією транзакцією), потім
#    нові й змінені тести гілки (supabase/tests/*.test.sql) — як план «Apply SQL» після мержу.
# Після цього CI запускає всі SQL-тести: bash scripts/dev/sqltests.sh.
# Свій сервер чи контейнер — як у curdb.sh (CURDB_HOST / CURDB_PORT).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
cd "$REPO"
BASE_REF="${1:-origin/main}"
BASE="$(git merge-base "$BASE_REF" HEAD)"
P="${CURDB_PORT:-5491}"; H="${CURDB_HOST:-/tmp}"

TMP="$(mktemp -d)"; WT="$TMP/base"
git worktree add --detach --quiet "$WT" "$BASE"
cleanup() { git worktree remove --force "$WT" >/dev/null 2>&1 || true; rm -rf "$TMP"; }
trap cleanup EXIT

echo "## 1. Локальна база = $(git log -1 --format='%h %s' "$BASE")"
CURDB_ROOT="$WT" bash "$HERE/curdb.sh"

echo "## 2. Нові сиди гілки"
seeds="$(git diff --name-only --diff-filter=A "$BASE" HEAD -- 'scripts/dev/seed/*.sql' | sort)"
if [ -z "$seeds" ]; then echo "(немає)"; fi
for f in $seeds; do
  psql -h "$H" -p "$P" -U postgres -X -q -v ON_ERROR_STOP=1 -f "$f" >/dev/null || { echo "FAILED: $f"; exit 1; }
  echo "applied $(basename "$f")"
done

echo "## 3. Нові SQL-файли гілки — як «Apply SQL (production)»"
git diff --name-only --diff-filter=AM "$BASE" HEAD -- supabase/migrations supabase/data_fixes | sed 's/^/  /'
tests="$(git diff --name-only --diff-filter=AM "$BASE" HEAD -- 'supabase/tests/*.test.sql' | xargs -r -n1 basename | tr '\n' ' ')"
echo "Тести після запуску: ${tests:-(немає)}"
if [ "${H#/}" != "$H" ]; then DB_URL="postgresql:///postgres?host=$H&port=$P&user=postgres"; else DB_URL="postgresql://postgres@$H:$P/postgres"; fi
# shellcheck disable=SC2086
SUPABASE_DB_URL="$DB_URL" APPLY_RESET_STATS=0 APPLY_TARGET="на локальній копії: нові файли гілки, як після мержу" bash "$REPO/scripts/db/apply.sh" $tests

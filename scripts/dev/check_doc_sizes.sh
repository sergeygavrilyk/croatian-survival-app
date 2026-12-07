#!/usr/bin/env bash
# Ліміти розміру документів (рішення власника 2026-11-14, у CI — з 2026-12-07; 1 КБ = 1024 байти):
#   docs/PROJECT_STATE.md ≤ 15 КБ, docs/HISTORY.md і docs/SPEC_CHANGELOG.md ≤ 30 КБ, інші docs/*.md (ТЗ і довідники) ≤ 60 КБ;
#   docs/DECISIONS.md — без ліміту, але рішення за минулі місяці — в docs/archive/DECISIONS_<рік>-<місяць>.md
#   (рішення 2026-11-19; тут — лише попередження). docs/archive/ не перевіряємо (заморожено).
# Більше ліміту — старе (минулі місяці, виконане) переносимо в docs/archive/ новим файлом.
# Запуск: bash scripts/dev/check_doc_sizes.sh   (код виходу 1 — є документ понад ліміт)
set -euo pipefail
cd "$(dirname "$0")/../.."
fail=0
check() {
  local f=$1 lim=$2 n
  n=$(wc -c < "$f")
  if [ "$n" -gt $((lim * 1024)) ]; then
    echo "::error file=$f::$f — $n байтів, ліміт $lim КБ ($((lim * 1024)) байтів): старе — в docs/archive/ новим файлом"
    fail=1
  else
    printf '%-26s %6d / %6d байтів\n' "$f" "$n" $((lim * 1024))
  fi
}
for f in docs/*.md; do
  case "$(basename "$f")" in
    PROJECT_STATE.md) check "$f" 15 ;;
    HISTORY.md | SPEC_CHANGELOG.md) check "$f" 30 ;;
    DECISIONS.md) ;;
    *) check "$f" 60 ;;
  esac
done
# DECISIONS.md: рядки таблиці з датою минулого місяця — нагадування перенести в архів
month="$(date -u +%Y-%m)"
old="$(grep -oE '^\| 20[0-9]{2}-[0-9]{2}-[0-9]{2} ' docs/DECISIONS.md | cut -c3-9 | sort -u | awk -v m="$month" '$0 < m' | paste -sd ' ' -)"
if [ -n "$old" ]; then
  echo "::warning file=docs/DECISIONS.md::Рішення за минулі місяці ($old) — перенести в docs/archive/DECISIONS_<рік>-<місяць>.md"
fi
exit $fail

#!/usr/bin/env bash
# Чи не скасовує гілка чужих змін: порівнює main із тим, яким він стане після мержу, і шукає сліди скасування 20 останніх PR.
# Звичайне «гілка відстала» такого не ловить: гілка від свіжого main зі старими файлами виглядає правильною.
#
#   bash scripts/dev/check_no_reverts.sh                    # локально, перед push: гілка (усе закомічено) проти origin/main
#   bash scripts/dev/check_no_reverts.sh HEAD^1 HEAD^2      # CI на pull_request: main і гілка
#   bash scripts/dev/check_no_reverts.sh --selftest         # самоперевірка на тимчасовому репозиторії
#
#   СКАСОВАНО — файл став таким, як до того PR, або повернулися рядки, які той PR прибрав. Випадково — повернути зміни з main;
#               свідомо (перенесено код, скасовано за рішенням) — назвати файл і причину в описі PR.
#   змінено   — зникли рядки, які той PR додав: переглянути, чи правка справді своя.
# Код виходу: 0 — чисто, 1 — є «СКАСОВАНО» або конфлікт. У CI (GITHUB_ACTIONS) — лише попередження, код 0.
# Не бачить змін, старших за 20 PR, і змін за змістом (те саме переписано іншими словами).
set -uo pipefail

if [ "${1:-}" = "--selftest" ]; then
  me="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"; R="$(mktemp -d)"; trap 'rm -rf "$R"' EXIT; cd "$R" || exit 2
  export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t; unset GITHUB_ACTIONS
  save() { git add -A; git commit -q -m "$1"; }
  git init -q -b main; printf 'перший рядок файлу\nстара назва уроку\nостанній рядок файлу\n' > a.txt; echo 'спільний файл' > b.txt; save base
  git checkout -q -b behind; echo 'нова робота в гілці' > c.txt; save behind
  git checkout -q main; sed -i 's/стара назва/нова назва/' a.txt; echo 'файл іншого чату' > d.txt; save 'PR 1'
  git checkout -q -b stale; sed -i 's/нова назва/стара назва/' a.txt; rm d.txt; echo 'нова робота' > e.txt; save stale
  git checkout -q -b own main; sed -i 's/нова назва/зовсім інша назва/' a.txt; save own
  git checkout -q -b conflict behind; sed -i 's/стара назва/третя назва/' a.txt; save conflict
  bad=0
  expect() { bash "$me" main "$1" > out.log 2>&1; got=$?; if [ "$got" = "$2" ] && grep -q "$3" out.log; then echo "ok - $4"; else echo "FAIL - $4 (код $got)"; cat out.log; bad=1; fi; }
  expect stale 1 'СКАСОВАНО a.txt' 'старі файли поверх свіжого main — СКАСОВАНО'
  expect stale 1 'СКАСОВАНО d.txt' 'видалений файл іншого PR — СКАСОВАНО'
  expect behind 0 'OK' 'гілка просто відстала — без тривоги'
  expect own 0 'змінено   a.txt' 'своя правка недавнього рядка — лише «змінено»'
  expect conflict 1 'КОНФЛІКТ' 'конфлікт — окреме повідомлення'
  exit $bad
fi

M="${1:-origin/main}"; H="${2:-HEAD}"; D="$(mktemp -d)"; trap 'rm -rf "$D"' EXIT
if [ $# -eq 0 ]; then
  shallow=(); [ "$(git rev-parse --is-shallow-repository)" != true ] || shallow=(--unshallow)
  git fetch -q ${shallow[@]+"${shallow[@]}"} origin main || exit 2
fi
finish() {  # finish <код> <повідомлення>: у CI — попередження й підсумок запуску, код 0
  echo "$2"
  if [ -n "${GITHUB_ACTIONS:-}" ]; then
    if [ "$1" != 0 ]; then echo "::warning title=PR може скасовувати чужі зміни::$2 Подробиці — у лозі й підсумку запуску."; fi
    { echo '### Чи не скасовує PR чужих змін'; echo "$2"; if [ -s "$D/report" ]; then echo '```'; cat "$D/report"; echo '```'; fi; } >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
    exit 0
  fi
  exit "$1"
}

t="$(git merge-tree --write-tree "$M" "$H")" || finish 1 "КОНФЛІКТ з main: git merge origin/main, зберегти обидві сторони, повторити."
# Рядки diff $2 → $3 зі знаком $1 як «файл<TAB>рядок»; дуже короткі (дужки, порожні) — пропускаємо
lines() {
  git -c core.quotePath=false diff --no-renames --no-color -U0 "$2" "$3" | LC_ALL=C awk -v s="$1" '
    /^diff --git/ { h = 1 } /^@@/ { h = 0; next }
    h && /^(---|\+\+\+) [ab]\// { f = substr($0, 7); sub(/\t$/, "", f) }
    !h && substr($0, 1, 1) == s && length($0) > 8 { print f "\t" substr($0, 2) }' | LC_ALL=C sort -u
}
blob() { git rev-parse -q --verify "$1:$2" || echo -; }
count() { cut -f1 "$1" | grep -cxF -- "$2"; }
lines - "$M" "$t" > "$D/gone"; lines + "$M" "$t" > "$D/back"; : > "$D/report"

for c in $(git rev-list --first-parent -20 "$M"); do
  git rev-parse -q --verify "$c^1" > /dev/null || continue
  lines + "$c^1" "$c" | LC_ALL=C comm -12 "$D/gone" - > "$D/x"
  lines - "$c^1" "$c" | LC_ALL=C comm -12 "$D/back" - > "$D/y"
  while IFS= read -r f; do
    after="$(blob "$t" "$f")"; x="$(count "$D/x" "$f")"; y="$(count "$D/y" "$f")"
    if { [ "$after" = "$(blob "$c^1" "$f")" ] && [ "$after" != "$(blob "$M" "$f")" ]; } || [ "$y" -gt 0 ]; then k='СКАСОВАНО'
    elif [ "$x" -gt 0 ]; then k='змінено  '; else continue; fi
    echo "$k $f (зникло рядків: $x, повернулося старих: $y) <- $(git log -1 --format='%h %s' "$c" | cut -c1-90)" >> "$D/report"
  done < <(git -c core.quotePath=false diff --no-renames --name-only "$c^1" "$c")
done
cat "$D/report"
n="$(grep -c '^СКАСОВАНО' "$D/report")"
if [ "$n" = 0 ]; then finish 0 "OK: чужих змін не скасовано."; fi
finish 1 "СТОП: файлів «СКАСОВАНО» — $n. Розібрати кожен: повернути зміни з main або пояснити в описі PR."

#!/usr/bin/env bash
# Чи не скасовує гілка чужих змін: порівнює main із тим, яким він стане після мержу, і шукає сліди скасування 20 останніх PR.
# Звичайне «гілка відстала» такого не ловить: гілка від свіжого main зі старими файлами виглядає правильною.
#
#   bash scripts/dev/check_no_reverts.sh                    # локально, перед push: гілка (усе закомічено) проти origin/main
#   bash scripts/dev/check_no_reverts.sh HEAD^1 HEAD^2      # CI на pull_request: main і гілка
#   bash scripts/dev/check_no_reverts.sh --selftest         # самоперевірка на тимчасовому репозиторії
#
#   СКАСОВАНО — файл став таким, як до того PR; або повернувся рядок, якого в main у цьому файлі вже немає; або зник запис
#               журналу (DECISIONS, HISTORY, SPEC_CHANGELOG) чи назва автотесту, які той PR додав. Самі рядки — у звіті.
#               Випадково — повернути зміни з main; свідомо (скасовано за рішенням) — назвати файл і причину в описі PR.
#   змінено   — зникли інші рядки, які той PR додав: переглянути, чи правка справді своя.
# Відступи, самі дужки й закривні теги не рахуємо; перенесений в інший файл запис чи тест — не зник.
# Код виходу: 0 — чисто, 1 — є «СКАСОВАНО» або конфлікт. У CI (GITHUB_ACTIONS) — лише попередження, код 0.
# Не бачить змін, старших за 20 PR, і змін за змістом (те саме переписано іншими словами).
set -uo pipefail
export LC_ALL=C.UTF-8   # кирилиця у звіті; сортування й порівняння рядків — окремо, з LC_ALL=C

if [ "${1:-}" = "--selftest" ]; then
  me="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"; R="$(mktemp -d)"; trap 'rm -rf "$R"' EXIT; cd "$R" || exit 2
  export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t; unset GITHUB_ACTIONS
  save() { git add -A; git commit -q -m "$1"; }
  git init -q -b main; printf 'перший рядок файлу\nстара назва уроку\nостанній рядок файлу\n' > a.txt; echo 'спільний файл' > b.txt
  printf '| дата | рішення |\n| 01 | перше рішення |\n' > DECISIONS.md; printf "test('перший сценарій', run);\n" > a.test.ts
  printf '<div>\n  <p>старий абзац</p>\n</div>\n' > view.txt; save base
  git checkout -q -b behind; echo 'нова робота в гілці' > c.txt; save behind
  git checkout -q main; sed -i 's/стара назва/нова назва/' a.txt; echo 'файл іншого чату' > d.txt; save 'PR 1'
  echo '| 02 | рішення іншого чату |' >> DECISIONS.md; echo "test('сценарій іншого чату', run);" >> a.test.ts
  printf '<main>\n  <div>\n    <p>старий абзац</p>\n  </div>\n</main>\n' > view.txt; save 'PR 2'
  git checkout -q -b stale; sed -i 's/нова назва/стара назва/' a.txt; rm d.txt; echo 'нова робота' > e.txt; save stale
  git checkout -q -b own main; sed -i 's/нова назва/зовсім інша назва/' a.txt; save own
  git checkout -q -b log main; sed -i 's/02 | рішення іншого чату/02 | моє рішення/' DECISIONS.md; save log
  git checkout -q -b tests main; sed -i "s/сценарій іншого чату/мій сценарій/" a.test.ts; save tests
  git checkout -q -b archive main; mkdir archive; sed -n '3p' DECISIONS.md > archive/old.md; sed -i '3s/.*/| 03 | моє рішення |/' DECISIONS.md; save archive
  git checkout -q -b indent main; printf '<section>\n  <p>старий абзац</p>\n</section>\n<div>\n</div>\n' > view.txt; save indent
  git checkout -q -b conflict behind; sed -i 's/стара назва/третя назва/' a.txt; save conflict
  bad=0
  expect() { bash "$me" main "$1" > out.log 2>&1; got=$?; if [ "$got" = "$2" ] && grep -q "$3" out.log; then echo "ok - $4"; else echo "FAIL - $4 (код $got)"; cat out.log; bad=1; fi; }
  expect stale 1 'СКАСОВАНО a.txt' 'старі файли поверх свіжого main — СКАСОВАНО'
  expect stale 1 'СКАСОВАНО d.txt' 'видалений файл іншого PR — СКАСОВАНО'
  expect behind 0 'OK' 'гілка просто відстала — без тривоги'
  expect own 0 'змінено   a.txt' 'своя правка недавнього рядка — лише «змінено»'
  expect log 1 '− | 02 | рішення іншого чату |' 'зник запис журналу, доданий іншим PR, — СКАСОВАНО, рядок у звіті'
  expect tests 1 'СКАСОВАНО a.test.ts' 'зник автотест, доданий іншим PR, — СКАСОВАНО'
  expect archive 0 'OK' 'запис перенесено в архів — без тривоги'
  expect indent 0 'OK' 'інший відступ, дужки й теги — без тривоги'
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
# Рядок без відступу; самі дужки й закривні теги нічого не доводять — пропускаємо (байти від \200 — кирилиця й діакритика)
TRIM='function key(s,  k) { gsub(/^[ \t]+|[ \t\r]+$/, "", s); k = s; gsub(/<\/[A-Za-z0-9_.]*>/, "", k); return k ~ /[A-Za-z0-9_\200-\377]/ ? s : "" }'
# Рядки diff $2 → $3 зі знаком $1 як «файл<TAB>рядок»
lines() {
  git -c core.quotePath=false diff --no-renames --no-color --no-ext-diff -U0 "$2" "$3" -- | LC_ALL=C awk -v s="$1" "$TRIM"'
    /^diff --git/ { h = 1 } /^@@/ { h = 0; next }
    h && /^(---|\+\+\+) [ab]\// { f = substr($0, 7); sub(/\t$/, "", f) }
    !h && substr($0, 1, 1) == s { k = key(substr($0, 2)); if (k != "") print f "\t" k }' | LC_ALL=C sort -u
}
# Усі рядки файлу $2 у версії $1 — так само, без відступів
content() { git show "$1:$2" 2> /dev/null | LC_ALL=C awk "$TRIM"'{ k = key($0); if (k != "") print k }' | LC_ALL=C sort -u; }
of() { LC_ALL=C awk -F '\t' -v f="$2" '$1 == f { print substr($0, length(f) + 2) }' "$1"; }   # рядки файлу $2 зі списку $1
show() { head -n 3 "$2" | while IFS= read -r l; do echo "            $1 ${l:0:200}"; done; }
blob() { git rev-parse -q --verify "$1:$2" || echo -; }
lines - "$M" "$t" > "$D/gone"; lines + "$M" "$t" > "$D/back"; cut -f2- "$D/back" | LC_ALL=C sort -u > "$D/added"; : > "$D/report"

for c in $(git rev-list --first-parent -20 "$M"); do
  git rev-parse -q --verify "$c^1" > /dev/null || continue
  lines + "$c^1" "$c" | LC_ALL=C comm -12 "$D/gone" - > "$D/x"
  lines - "$c^1" "$c" | LC_ALL=C comm -12 "$D/back" - > "$D/y"
  while IFS= read -r f; do
    after="$(blob "$t" "$f")"; [ "$after" != "$(blob "$M" "$f")" ] || continue
    # повернулися: PR прибрав, у файлі main їх немає; зникли: PR додав, у файлі після мержу їх немає
    of "$D/y" "$f" > "$D/yf"; if [ -s "$D/yf" ]; then content "$M" "$f" | LC_ALL=C comm -23 "$D/yf" - > "$D/yn"; else : > "$D/yn"; fi
    of "$D/x" "$f" > "$D/xf"; if [ -s "$D/xf" ]; then content "$t" "$f" | LC_ALL=C comm -23 "$D/xf" - > "$D/xn"; else : > "$D/xn"; fi
    case "$f" in   # тут кожен доданий рядок — окремий запис чи тест: якщо його немає ніде, він загубився
      DECISIONS.md | */DECISIONS.md | HISTORY.md | */HISTORY.md | SPEC_CHANGELOG.md | */SPEC_CHANGELOG.md) only='^[|-]' ;;
      *.spec.ts | *.spec.tsx | *.test.ts | *.test.tsx) only="^(test|it|describe)(\\.[a-z]+)*\\([[:space:]]*['\"\`]" ;;
      *) only='' ;;
    esac
    if [ -n "$only" ]; then LC_ALL=C comm -23 "$D/xn" "$D/added" | grep -E -- "$only" > "$D/lost"; else : > "$D/lost"; fi
    x="$(wc -l < "$D/xn")"; y="$(wc -l < "$D/yn")"
    if [ "$after" = "$(blob "$c^1" "$f")" ] || [ "$y" -gt 0 ] || [ -s "$D/lost" ]; then k='СКАСОВАНО'
    elif [ "$x" -gt 0 ]; then k='змінено  '; else continue; fi
    { echo "$k $f (зникло рядків: $x, повернулося старих: $y) <- $(git log -1 --format='%h %s' "$c" | cut -c1-90)"
      if [ "$k" = 'СКАСОВАНО' ]; then show '+' "$D/yn"; if [ -s "$D/lost" ]; then show '−' "$D/lost"; else show '−' "$D/xn"; fi; fi; } >> "$D/report"
  done < <(git -c core.quotePath=false diff --no-renames --name-only "$c^1" "$c" --)
done
cat "$D/report"
n="$(grep -c '^СКАСОВАНО' "$D/report")"
if [ "$n" = 0 ]; then finish 0 "OK: чужих змін не скасовано."; fi
finish 1 "СТОП: файлів «СКАСОВАНО» — $n. Розібрати кожен: повернути зміни з main або пояснити в описі PR."

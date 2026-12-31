#!/bin/bash
# Локальна копія бази для перевірки міграцій, пакетів контенту й SQL-тестів (хмарні сесії Claude і CI; Linux + PostgreSQL).
# Запуск: bash scripts/dev/curdb.sh   (~1 хв). Лише підняти вже створену базу після перезапуску машини: --start
#   Свій сервер: найновіший PostgreSQL з /usr/lib/postgresql, сокет /tmp, порт 5491, дані — /tmp/pgcur;
#   сортування en_US.UTF-8, як у робочій базі (Supabase), якщо локаль є (немає — попередження і стандартне).
#   Чужий порожній сервер (CI: контейнер postgres:17): CURDB_HOST=127.0.0.1 CURDB_PORT=5491 bash scripts/dev/curdb.sh
#   Дані з іншої копії репозиторію (CI: стан main, scripts/dev/apply_like_prod.sh): CURDB_ROOT=<тека>
# Сиди (scripts/dev/seed/) — мінімальна імітація Supabase і слова з робочої бази, яких немає в пакетах; даних користувачів немає.
#
# Список нижче — історія до 2026-11-28 (заморожено, рішення власника 2026-12-07): нових рядків не дописувати.
# Нові файли запускаються в кінці самі: спершу нові сиди, потім scripts/db/apply.sh — той самий скрипт і той самий
# порядок, що й «Apply SQL (production)» (migrations/, потім data_fixes/, за назвою).
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="${CURDB_ROOT:-$(cd "$HERE/../.." && pwd)}"
A="$(cd "$ROOT/supabase" && pwd)"; S="$ROOT/scripts/dev/seed"
D=/tmp/pgcur; P="${CURDB_PORT:-5491}"; H="${CURDB_HOST:-/tmp}"
B="$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | sort -V | tail -1)"
PSQL=(psql -h "$H" -p "$P" -U postgres -X)
if [ "$1" = "--start" ]; then
  su postgres -c "$B/pg_ctl -D $D/data -o '-p $P -k /tmp' -l $D/log start" >/dev/null 2>&1 || true
  sleep 1; "${PSQL[@]}" -Atc "select 'ok: lexemes=' || count(*) from lexemes"; exit 0
fi
if [ -n "${CURDB_HOST:-}" ]; then
  # Чужий сервер: лише порожній (свіжий контейнер), бо базу не перестворюємо
  if [ "$("${PSQL[@]}" -Atc "select count(*) from pg_namespace where nspname in ('ops', 'auth')")" != "0" ]; then
    echo "Сервер $H:$P не порожній (є схеми ops / auth) — curdb.sh потрібен свіжий сервер."; exit 1
  fi
else
  LOCALE=()
  if locale -a 2>/dev/null | grep -qiE '^en_US\.utf-?8$'; then
    LOCALE=(--locale=en_US.UTF-8 -E UTF8)
  else
    echo "Увага: немає локалі en_US.UTF-8 — сортування не як у робочій базі (додати: localedef -i en_US -f UTF-8 en_US.UTF-8)."
  fi
  su postgres -c "$B/pg_ctl -D $D/data stop -m fast" >/dev/null 2>&1 || true
  rm -rf $D; mkdir -p $D; chown postgres $D
  su postgres -c "$B/initdb -D $D/data -A trust -U postgres ${LOCALE[*]} >/dev/null"
  su postgres -c "$B/pg_ctl -D $D/data -o '-p $P -k /tmp' -l $D/log start >/dev/null"
  sleep 1
fi
"${PSQL[@]}" -Atc "select 'PostgreSQL ' || current_setting('server_version') || ', сортування ' || datcollate from pg_database where datname = current_database()"
declare -A RAN=()   # запущені файли: migrations/…, data_fixes/…, seed/…
run() {
  [ -e "$1" ] || { echo "FAILED: немає файлу $1 (нові файли в цей список не дописують — вони запускаються в кінці самі)"; exit 1; }
  "${PSQL[@]}" -q -v ON_ERROR_STOP=1 -f "$1" >/dev/null || { echo "FAILED: $1"; exit 1; }
  RAN["$(basename "$(dirname "$1")")/$(basename "$1")"]=1
  echo "applied $(basename "$1")"
}
run $S/supabase_stub.sql
for f in $A/migrations/*.sql; do
  case "$f" in *m10_*|*m11_*|*m12_*|*m13_*|*m24_*|*m25_*) continue;; esac
  # Нові міграції — у кінці, через apply.sh, як у робочій базі: старі файли списку нижче ще раз запускають M19 і M23
  # й повернули б старі обмеження (так M38 зникала з тестової бази після мержу)
  [[ "$(basename "$f")" < 20261228 ]] || continue
  run "$f"
done
run $S/seed_curr.sql
run $A/migrations/20261012240000_m10_lesson_order.sql
run $A/data_fixes/20261012_curriculum_a0_v1.sql
run $S/seed_v2_supplement.sql
run $S/seed_a1_supplement.sql
run $S/seed_a1v2_supplement.sql
run $S/seed_interf_supplement.sql
run $A/migrations/20261013100000_m11_translation_cache.sql
run $A/migrations/20261013120000_m12_user_errors_review.sql
run $A/migrations/20261013140000_m13_exercise_types.sql
run $A/data_fixes/20261013_curriculum_a0_v2.sql
run $A/data_fixes/20261013_curriculum_a0_v3.sql
for f in $A/data_fixes/20261013_curriculum_a1_v1_part*.sql $A/data_fixes/20261013_curriculum_a1_v2_part*.sql; do run "$f"; done
run $S/seed_interf.sql
run $A/data_fixes/20261013_interference_v1.sql
run $A/data_fixes/20261014_reading_a1_v1.sql
run $A/data_fixes/20261015_reading_a1_grammar.sql
run $A/data_fixes/20261015_reading_a0_v1.sql
run $A/data_fixes/20261015_reading_a0_questions.sql
run $A/data_fixes/20261015_reading_a2_v1_part1.sql
run $A/data_fixes/20261015_reading_a2_v1_part2.sql
run $A/data_fixes/20261015_assessments_a0_v1.sql
run $A/data_fixes/20261015_assessments_a1_v1.sql
run $S/seed_a0v4_supplement.sql
run $A/data_fixes/20261015_curriculum_a0_v4_m01.sql
run $A/data_fixes/20261015_curriculum_a0_v4_names.sql
run $S/seed_a0v4_m02_supplement.sql
run $A/data_fixes/20261019_curriculum_a0_v4_m02.sql
run $A/data_fixes/20261019_assessments_a0_v4.sql
for f in $A/data_fixes/20261019_reading_known_a0v4_part[0-9].sql; do run "$f"; done
run $S/seed_a0v4_m03_supplement.sql
run $A/data_fixes/20261019_curriculum_a0_v4_m03.sql
run $A/data_fixes/20261019_assessments_a0_v4_m03.sql
for f in $A/data_fixes/20261019_reading_known_a0v4_m03_part*.sql; do run "$f"; done
run $S/seed_a0v4_m04_supplement.sql
run $A/data_fixes/20261019_curriculum_a0_v4_m04.sql
run $A/data_fixes/20261019_assessments_a0_v4_m04.sql
for f in $A/data_fixes/20261019_reading_known_a0v4_m04_part*.sql; do run "$f"; done
run $S/seed_a0v4_m05_supplement.sql
run $A/data_fixes/20261019_curriculum_a0_v4_m05.sql
run $A/data_fixes/20261019_assessments_a0_v4_m05.sql
run $S/seed_a0v4_m06_supplement.sql
run $A/data_fixes/20261019_curriculum_a0_v4_m06.sql
run $A/data_fixes/20261019_assessments_a0_v4_m06.sql
for f in $A/data_fixes/20261019_reading_known_a0v4_m06_part*.sql; do run "$f"; done
run $S/seed_a0v4_m07_m08_supplement.sql
run $A/data_fixes/20261019_curriculum_a0_v4_m07.sql
run $A/data_fixes/20261019_curriculum_a0_v4_m08.sql
run $A/data_fixes/20261019_assessments_a0_v4_m07.sql
run $A/data_fixes/20261019_assessments_a0_v4_m08.sql
for f in $A/data_fixes/20261019_reading_known_a0v4_m08_part*.sql; do run "$f"; done
run $S/seed_a0v4_m09_supplement.sql
run $A/data_fixes/20261019_curriculum_a0_v4_m09.sql
run $A/data_fixes/20261019_assessments_a0_v4_m09.sql
for f in $A/data_fixes/20261019_reading_known_a0v4_m09_part*.sql; do run "$f"; done
run $S/seed_a0v4_m10_supplement.sql
run $A/data_fixes/20261020_curriculum_a0_v4_m10.sql
run $A/data_fixes/20261020_assessments_a0_v4_m10.sql
for f in $A/data_fixes/20261020_reading_known_a0v4_m10_part*.sql; do run "$f"; done
run $A/data_fixes/20261020_translation_cache_truncated.sql
run $A/data_fixes/20261015_reading_a2_publish.sql
run $S/seed_lexemes_fix_20261020.sql
run $A/data_fixes/20261020_lexemes_a0_problem_words.sql
run $A/data_fixes/20261020_assessments_a0_v4_level.sql
run $S/seed_lexemes_quality_20261021.sql
run $A/data_fixes/20261021_lexemes_grammar_fields.sql
run $A/data_fixes/20261021_lexemes_examples_a0_a1.sql
run $A/data_fixes/20261021_lexemes_examples_a2_b1.sql
run $A/data_fixes/20261021_lexemes_examples_cyrillic.sql
run $A/data_fixes/20261026_curriculum_a1_v3_structure.sql
run $S/seed_a1v3_m01_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m01.sql
run $A/data_fixes/20261026_assessments_a1_v3_m01.sql
for f in $A/data_fixes/20261026_reading_known_a1v3_m01_part*.sql; do run "$f"; done
run $S/seed_a1v3_m02_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m02.sql
run $A/data_fixes/20261026_assessments_a1_v3_m02.sql
run $S/seed_a1v3_m03_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m03.sql
run $A/data_fixes/20261026_assessments_a1_v3_m03.sql
run $S/seed_a1v3_m04_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m04.sql
run $A/data_fixes/20261026_assessments_a1_v3_m04.sql
run $S/seed_a1v3_m05_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m05.sql
run $A/data_fixes/20261026_assessments_a1_v3_m05.sql
run $S/seed_a1v3_m06_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m06.sql
run $A/data_fixes/20261026_assessments_a1_v3_m06.sql
run $S/seed_a1v3_m07_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m07.sql
run $A/data_fixes/20261026_assessments_a1_v3_m07.sql
run $S/seed_a1v3_m08_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m08.sql
run $A/data_fixes/20261026_assessments_a1_v3_m08.sql
run $S/seed_a1v3_m09_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m09.sql
run $A/data_fixes/20261026_assessments_a1_v3_m09.sql
run $S/seed_a1v3_m10_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m10.sql
run $A/data_fixes/20261026_assessments_a1_v3_m10.sql
run $S/seed_a1v3_m11_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m11.sql
run $A/data_fixes/20261026_assessments_a1_v3_m11.sql
run $S/seed_a1v3_m12_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m12.sql
run $A/data_fixes/20261026_assessments_a1_v3_m12.sql
run $S/seed_a1v3_m13_supplement.sql
run $A/data_fixes/20261026_curriculum_a1_v3_m13.sql
run $A/data_fixes/20261026_assessments_a1_v3_m13.sql
run $A/data_fixes/20261026_assessments_a1_v3_mid_final.sql
for f in $A/data_fixes/20261026_reading_known_a1v3_m13_part*.sql; do run "$f"; done
run $A/data_fixes/20261103_assessments_distinct_options.sql
run $A/data_fixes/20261104_core_words_grammar.sql
run $A/data_fixes/20261104_reading_a1_v3_new.sql
run $A/data_fixes/20261104_reading_a1_rewrite.sql
for f in $A/data_fixes/20261104_reading_known_core_part*.sql; do run "$f"; done
run $A/data_fixes/20261104_vocab_cleanup.sql
# старі пакети curriculum_* перевизначають exercises_type_check без нових типів — M19 ще раз (ідемпотентна)
run $A/migrations/20261105100000_m19_writing_mediation.sql
run $A/data_fixes/20261105_writing_pilot.sql
run $A/data_fixes/20261107_writing_a0_m02_m05.sql
run $A/data_fixes/20261107_writing_a0_m06_m10.sql
run $S/seed_vocab_a2_fix_20261112.sql
run $A/data_fixes/20261112_vocab_a2_fix.sql
# старі пакети curriculum_* і M19 перевизначають exercises_type_check — M23 ще раз (ідемпотентна)
run $A/migrations/20261112100000_m23_listening_dialogue.sql
run $A/data_fixes/20261112_listening_pilot.sql
# програма A2 v2 (2026-11-12): структура, граматика, модулі (порядок — за назвою файлу)
for f in $A/data_fixes/20261112_curriculum_a2_v2_*.sql; do run "$f"; done
# регістр наявних слів (informal / colloquial / slang), 2026-11-12 — після всіх пакетів слів
run $A/data_fixes/20261112_lexeme_register.sql
# M24 (маркування слів, 2026-11-13) — після всіх пакетів слів: старі пакети пишуть register regional / non_standard
run $A/migrations/20261113100000_m24_lexeme_labels.sql
# розмітка всіх слів і речень (крок 2 плану маркування), 2026-11-13 — після M24
run $A/data_fixes/20261113_lexeme_labels.sql
# M25 «замок» (мітки обов'язкові) — після пакета розмітки 20261113_lexeme_labels.sql
run $A/migrations/20261113120000_m25_lexeme_labels_lock.sql
# борг контенту 2026-11-13: učitelj в уроці A1 99; типові помилки v2 (вид, артиклі, вимова) — після M25
run $A/data_fixes/20261113_ucitelj_lesson.sql
run $A/data_fixes/20261113_interference_v2.sql
run $A/data_fixes/20261113_ucitelj_explanation_fix.sql
# стандартні відповідники (standard_lexeme_id) і переклади без позначок, 2026-11-13 — після M25
run $A/data_fixes/20261113_lexeme_standard_links.sql
# A2 v2: 36 нових текстів для читання (4 на модуль) і 56 фраз A2, 2026-11-13 — після M24/M25 (фрази з мітками)
for f in $A/data_fixes/20261113_reading_a2_v2_part*.sql; do run "$f"; done
run $A/data_fixes/20261113_phrases_a2_v2.sql
# A2 v2: діалоги ≥ 6 реплік (118 нових реплік у 97 діалогах), 2026-11-15
run $A/data_fixes/20261115_a2_v2_dialogues_6_turns.sql
# A2 v2: 20 старих текстів — знайомі слова за уроками A2, 6 текстів наново (≥ 90 % знайомих), 2026-11-15
run $A/data_fixes/20261115_reading_a2_old_v2.sql
# перевірки рівня (2026-11-16): M27 — інші порядки слів у «Складіть»; A2 — інші порядки; A0 / A1 — схема 2026-11-07 (v5)
run $A/migrations/20261116100000_m27_assessment_answer_alternatives.sql
run $A/data_fixes/20261116_assessment_sentence_orders_a2.sql
for f in $A/data_fixes/20261116_assessments_a0_v5.sql $A/data_fixes/20261116_assessments_a1_v5_part*.sql; do run "$f"; done
# нові назви 7 уроків і 2 модулів (план «Дублі й сенс уроків», П1), 2026-11-17
run $A/data_fixes/20261117_course_titles.sql
# урок A1 5: лема pelena замість форми pelene (як у робочій базі), 2026-11-17
run $A/data_fixes/20261117_pelena_a1_5.sql
# модуль A0.6 «Kućni ljubimci» (план «Дублі й сенс уроків», PR 2а), 2026-11-17: модулі A0.6–A0.10 → A0.7–A0.11, 6 нових уроків
run $S/seed_a0_pets_supplement.sql
run $A/data_fixes/20261117_a0_pets_module.sql
run $A/data_fixes/20261117_a0_pets_tests_m05_m06.sql
# дублі A0 (план «Дублі й сенс уроків», PR 2б), 2026-11-17: «У лікаря» + новий «В аптеці», Д4, Д9, Д10, Д11; тексти A0.6; перевірки
run $S/seed_a0_dupes_supplement.sql
run $A/data_fixes/20261117_a0_dupes_1_lessons.sql
run $A/data_fixes/20261117_a0_dupes_2_reading.sql
run $A/data_fixes/20261117_a0_dupes_3_tests.sql
# дублі A1 (план «Дублі й сенс уроків», PR 3), 2026-11-17: урок 105 → A1.8, Д2, Д3, Д12, Д13, 3 нові уроки A1.11, назви діалогів; перевірки
run $S/seed_a1_dupes_supplement.sql
run $A/data_fixes/20261117_a1_dupes_1_lessons.sql
run $A/data_fixes/20261117_a1_dupes_2_tests.sql
# дублі A2 (план «Дублі й сенс уроків», PR 4), 2026-11-19: Д1, Д2, Д5–Д8, новий урок A2.11 «Далмація: Задар і околиці», назви діалогів;
# перевірки рівнів A1 і A2 наново (задача власника 2026-11-19)
run $S/seed_a2_dupes_supplement.sql
run $A/data_fixes/20261119_a2_dupes_1_lessons.sql
for f in $A/data_fixes/20261119_a2_dupes_2_tests_a1_part*.sql $A/data_fixes/20261119_a2_dupes_2_tests_a2_part*.sql; do run "$f"; done
# письмо й переказ у решті уроків A1 (A1.2–A1.13), 2026-11-28; з A1.11 переказ — ua → hr
for f in $A/data_fixes/20261128_writing_a1_*.sql; do run "$f"; done
# ── Кінець історичного списку. Далі — як у робочій базі (рішення власника 2026-12-07) ──
# 0. M42 — до сидів: нові сиди пишуть vocabulary_type = 'word', а старе обмеження знає лише core (у гілці, де її ще немає в main, — крок 3)
M42=$A/migrations/20261231100000_m42_lexeme_params.sql
if [ -e "$M42" ]; then run "$M42"; fi
# 1. Сиди, яких немає в списку вище (дані, що вже є в робочій базі), — за назвою, до нових пакетів
for f in "$S"/*.sql; do
  [ -n "${RAN["seed/$(basename "$f")"]+x}" ] || run "$f"
done
# seed_lexeme_word_fixes_20261222.sql додає «na primjer» раніше за пакет 20261222_vocab_a1_to20_m11_m13.sql, який рахує
# 45 своїх слів за source: ставимо source, як у робочій базі (там це слово додав саме той пакет)
"${PSQL[@]}" -q -v ON_ERROR_STOP=1 -c "update public.lexemes set source = 'claude_vocab_a1_to20_m11_m13', cefr = 'A1' where lemma = 'na primjer'" >/dev/null
# 2. Усе, що запущено вище, — у журнал ops.sql_journal як уже запущене (журнал створює міграція M20 зі списку вище)
done_list="$(printf '%s\n' "${!RAN[@]}" | grep -E '^(migrations|data_fixes)/' | sort | paste -sd ',' -)"
"${PSQL[@]}" -q -v ON_ERROR_STOP=1 -v list="$done_list" >/dev/null <<'SQL'
insert into ops.sql_journal (filename, applied_by)
select f, 'curdb' from unnest(string_to_array(:'list', ',')) as f
on conflict (filename) do nothing;
SQL
# 3. Решта SQL-файлів — тим самим скриптом і в тому самому порядку, що й «Apply SQL (production)»
if [ "${H#/}" != "$H" ]; then DB_URL="postgresql:///postgres?host=$H&port=$P&user=postgres"; else DB_URL="postgresql://postgres@$H:$P/postgres"; fi
SQL_ROOT="$A" SUPABASE_DB_URL="$DB_URL" APPLY_RESET_STATS=0 APPLY_TARGET="на локальній базі (curdb.sh)" GITHUB_STEP_SUMMARY=/dev/null bash "$HERE/../db/apply.sh"
echo "Готово. Тести: bash scripts/dev/sqltests.sh"

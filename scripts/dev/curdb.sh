#!/bin/bash
# Локальна копія бази для перевірки міграцій, пакетів контенту й SQL-тестів (для хмарних сесій Claude; Linux + PostgreSQL 16).
# Postgres на сокеті /tmp, порт 5491, дані — /tmp/pgcur. Запуск: bash scripts/dev/curdb.sh   (~1 хв)
# Лише підняти вже створену базу після перезапуску машини: bash scripts/dev/curdb.sh --start
# Сиди (scripts/dev/seed/) — мінімальна імітація Supabase і слова з робочої бази, яких немає в пакетах; даних користувачів немає.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
A="$(cd "$HERE/../../supabase" && pwd)"; S="$HERE/seed"
D=/tmp/pgcur; P=5491; B=/usr/lib/postgresql/16/bin
if [ "$1" = "--start" ]; then
  su postgres -c "$B/pg_ctl -D $D/data -o '-p $P -k /tmp' -l $D/log start" >/dev/null 2>&1 || true
  sleep 1; psql -h /tmp -p $P -U postgres -Atc "select 'ok: lexemes=' || count(*) from lexemes"; exit 0
fi
su postgres -c "$B/pg_ctl -D $D/data stop -m fast" >/dev/null 2>&1 || true
rm -rf $D; mkdir -p $D; chown postgres $D
su postgres -c "$B/initdb -D $D/data -A trust -U postgres >/dev/null"
su postgres -c "$B/pg_ctl -D $D/data -o '-p $P -k /tmp' -l $D/log start >/dev/null"
sleep 1
run() { psql -h /tmp -p $P -U postgres -q -v ON_ERROR_STOP=1 -f "$1" >/dev/null || { echo "FAILED: $1"; exit 1; }; echo "applied $(basename "$1")"; }
run $S/supabase_stub.sql
for f in $A/migrations/*.sql; do
  case "$f" in *m10_*|*m11_*|*m12_*|*m13_*|*m24_*|*m25_*) continue;; esac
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
echo "Готово. Тести: for t in supabase/tests/*.sql; do psql -h /tmp -p $P -U postgres -q -v ON_ERROR_STOP=1 -f \$t | tail -1; done"

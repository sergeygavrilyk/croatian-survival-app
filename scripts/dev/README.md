# Інструменти розробника (для хмарних сесій Claude)

Перенесено з тимчасової папки сесії 2026-10-19, щоб кожна нова сесія не створювала їх заново. Даних користувачів і ключів тут немає.

| Файл | Навіщо |
|---|---|
| `curdb.sh` | Локальна копія бази: імітація Supabase → історичний список міграцій, пакетів і сидів (до 2026-11-28, заморожено) → M42 і нові сиди → решта SQL-файлів через `scripts/db/apply.sh`, як «Apply SQL» (з 2026-12-07). Найновіший PostgreSQL з `/usr/lib/postgresql`, сокет `/tmp`, порт 5491, сортування `en_US.UTF-8` (немає локалі — `localedef -i en_US -f UTF-8 en_US.UTF-8`). `bash scripts/dev/curdb.sh` — з нуля (~30 с); `--start` — лише підняти наявну. Чужий порожній сервер — `CURDB_HOST` / `CURDB_PORT` (CI: контейнер `postgres:17`), дані з іншої копії — `CURDB_ROOT`. |
| `apply_like_prod.sh` | Нові SQL-файли гілки так, як їх запустить «Apply SQL» після мержу: база = стан `main` (`curdb.sh` з копії `main`), нові сиди гілки, потім `scripts/db/apply.sh` — лише нові файли, `migrations/` → `data_fixes/` за назвою, і нові / змінені тести. `bash scripts/dev/apply_like_prod.sh` (база — `origin/main`); у CI — `HEAD^1`. |
| `seed/` | `supabase_stub.sql` — ролі `anon` / `authenticated`, схеми `auth`, `extensions`; `seed_*.sql` — модулі, уроки й слова з робочої бази, на які посилаються пакети. |
| `tscheck.sh` + `tscheck/stubs.d.ts` | Перевірка типів окремих файлів без `node_modules`: `bash scripts/dev/tscheck.sh <файли>`. Помилки «implicitly any» — артефакти заглушок. |
| `apply_selftest.sh` | Самоперевірка `scripts/db/apply.sh` в окремій тимчасовій базі `apply_selftest`: файли, журнал і тести — одна транзакція; після помилки (файл, тест, `rollback;` / `end;` у файлі, `commit;` у тесті) журнал і дані як до запуску; список пропущених `sql_journal_skip.txt`. `bash scripts/dev/apply_selftest.sh`; у CI — на кожному PR. |
| `sqltests.sh` | Усі SQL-тести (`supabase/tests/*.test.sql`) на локальній базі (той самий `CURDB_HOST` / `CURDB_PORT`, що й у `curdb.sh`): PASS / FAIL на файл, код виходу ≠ 0, якщо щось упало. Так само запускає CI (`.github/workflows/ci.yml`). |
| `b1_trial.sh` | SQL генератора B1 (`scripts/gen_curriculum_b1.py`) на пробному модулі: юніт і теми граматики проби → SQL модуля двічі → тести правил B1. Одна транзакція з відкатом, лише локальна база. `bash scripts/dev/b1_trial.sh`; у CI — після SQL-тестів. |
| `homonyms_trial.sh` | Однакові слова (*kod* «код» і *kod* «у, біля»): функції пошуку з `scripts/lexeme_lookup.py` беруть саме те слово, а без позначки `kod\|preposition` зупиняють пакет. Одна транзакція з відкатом, лише локальна база; у CI — після `b1_trial.sh`. |
| `check_exercises.mts` | Вправи генератора — кодом застосунку (`lib/content-check.ts`): JSON у stdin → перелік помилок. Викликає `scripts/curriculum_b1_rules.py`; потрібен Node 22.6+. |
| `check_frozen_sql.sh` | Чи гілка не змінює й не видаляє SQL-файли, які вже є в `main` (`supabase/migrations/`, `supabase/data_fixes/`): «Apply SQL» запускає кожен файл один раз, тож виправлення — лише новим файлом. Запускати перед push; у CI — на кожному PR. |
| `check_no_reverts.sh` | Чи не скасовує гілка чужих змін: порівнює `main` із тим, яким він стане після мержу, і шукає сліди скасування 20 останніх PR (файл як до того PR, повернувся прибраний рядок, зник доданий запис журналу чи автотест); у звіті — самі рядки. Запускати перед кожним push, коли все закомічено; у CI — на кожному PR, лише попередження. `--selftest` — самоперевірка. |

## Як перевіряти зміни

1. `bash scripts/dev/curdb.sh` (або `--start`, якщо база вже є). Перевірити гілку так, як після мержу, — `bash scripts/dev/apply_like_prod.sh` (так робить CI).
2. Новий пакет SQL — запустити **двічі** (`psql -h /tmp -p 5491 -U postgres -v ON_ERROR_STOP=1 -f <файл>`), потім усі тести: `bash scripts/dev/sqltests.sh`.
3. Unit-тести: команда зі скрипту `test` у `package.json` (`node --test --experimental-strip-types …`).
4. Новий пакет контенту — рядок у `curdb.sh` **не потрібен** (з 2026-12-07): нові файли запускаються самі, за назвою, як у робочій базі. Тому порядок пакетів — лише через назву файлу (дата, потім `_1_`, `_2_`… чи `m01`, `t1`). Сид (`seed/seed_<…>_supplement.sql`) — якщо пакет посилається на слова робочої бази, яких немає в локальній: нові сиди запускаються до нових пакетів.

Повну збірку (`npm run build`, `npm run typecheck`, `npm run lint`) з 2026-10-21 робить CI після кожного push; E2E з тестовим акаунтом (`npm run e2e`) — власник на своєму комп'ютері.

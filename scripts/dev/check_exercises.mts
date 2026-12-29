// Перевірка вправ генератора кодом застосунку (lib/content-check.ts). Вхід (stdin) — JSON-масив вправ із полем `where`,
// вихід — JSON-масив рядків «де: що не так» (порожній — усе гаразд). Викликає scripts/gen_curriculum_b1.py.
// Запуск: node --experimental-strip-types --no-warnings scripts/dev/check_exercises.mts < exercises.json
import { readFileSync } from 'node:fs';
import { exerciseProblems, type CheckedExercise } from '../../lib/content-check.ts';

const items = JSON.parse(readFileSync(0, 'utf8')) as Array<CheckedExercise & { where: string }>;
process.stdout.write(JSON.stringify(items.flatMap((e) => exerciseProblems(e).map((p) => `${e.where}: ${p}`))));

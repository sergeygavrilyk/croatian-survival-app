/**
 * Ключі письма й переказу: добрі відповіді зараховуються, погані — ні, зразок має всі пункти.
 * Вхід (stdin) — рядки з scripts/gen_writing_keys.py. Перевіряє код застосунку — lib/writing.ts.
 */
import { readFileSync } from 'node:fs';
import { checkWriting, parseWritingTask } from '../../lib/writing.ts';

interface Row { id: string; type: string; lesson: string; new: unknown; cases: { ua: string; good: string[]; bad: string[] }[] }

const rows = JSON.parse(readFileSync(0, 'utf8')) as Row[];
const problems: string[] = [];
let answers = 0;
for (const row of rows) {
  const task = parseWritingTask(row.type, row.new);
  if (!task) {
    problems.push(`${row.id}: завдання не читається`);
    continue;
  }
  for (const model of task.models) {
    const missing = checkWriting(task, model).points.filter((p) => !p.done).map((p) => p.ua);
    if (missing.length) problems.push(`${row.lesson}: зразок не має «${missing.join('», «')}»: ${model}`);
  }
  for (const { ua, good, bad } of row.cases) {
    const done = (text: string) => checkWriting(task, text).points.find((p) => p.ua === ua)?.done;
    for (const text of good) if (!done(text)) problems.push(`${row.lesson} «${ua}»: не зараховано «${text}»`);
    for (const text of bad) if (done(text)) problems.push(`${row.lesson} «${ua}»: зараховано хибне «${text}»`);
    answers += good.length + bad.length;
  }
}
console.log(problems.length ? problems.join('\n') : `Ключі: вправ ${rows.length}, відповідей перевірено ${answers}`);
process.exitCode = problems.length ? 1 : 0;

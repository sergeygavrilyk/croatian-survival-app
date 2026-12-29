// Вага JavaScript кожної сторінки після `npm run build` проти меж lib/js-budget.ts.
// Запуск: node --experimental-strip-types scripts/dev/check_js_size.mts   (код виходу 1 — є сторінка понад межу)
import { appendFileSync } from 'node:fs';
import { join } from 'node:path';
import { checkBudget, type PageSize } from '../../lib/js-budget.ts';
import { readBuiltJs } from './js-build.ts';

/** Сторінки з вагою в КБ і вага того, що може довантажити будь-яка сторінка, — в таблиці одним рядком. */
function measure(): { sizes: PageSize[]; laterEverywhereKb: number } {
  const { pages, laterEverywhere, bytes } = readBuiltJs(join(import.meta.dirname, '..', '..', '.next'));
  const kb = (list: readonly string[]) => Math.round(list.reduce((sum, f) => sum + bytes(f), 0) / 1024);
  const sizes = pages.map((p) => ({
    page: p.page, kb: kb(p.first), laterKb: kb(p.later.filter((f) => !laterEverywhere.includes(f))),
  }));
  if (sizes.some((p) => p.kb < 50)) throw new Error('є сторінка, легша за 50 КБ');
  return { sizes, laterEverywhereKb: kb(laterEverywhere) };
}

let measured: ReturnType<typeof measure>;
try {
  measured = measure();
} catch (e) {
  console.error(`::error::Не вдалося порахувати вагу сторінок: ${e instanceof Error ? e.message : e}. Перевірте формат .next (lib/js-budget.ts)`);
  process.exit(1);
}

const rows = checkBudget(measured.sizes);
const table = [
  '| Сторінка | JavaScript, КБ (gzip) | Межа | | Після відкриття, до КБ |',
  '|---|---|---|---|---|',
  ...rows.map((r) => `| \`${r.page}\` | ${r.kb} | ${r.limit} | ${r.over ? '❌' : '✅'} | ${r.laterKb || '—'} |`),
  '',
  `«Після відкриття» — найбільше, що сторінка може довантажити через import(); межі немає. Ще до ${measured.laterEverywhereKb} КБ — спільне для всіх сторінок (збір помилок, офлайн).`,
].join('\n');
console.log(table);
if (process.env.GITHUB_STEP_SUMMARY) appendFileSync(process.env.GITHUB_STEP_SUMMARY, `### Вага JavaScript сторінок\n\n${table}\n`);

const over = rows.filter((r) => r.over);
for (const r of over) console.log(`::error::${r.page}: ${r.kb} КБ JavaScript, межа ${r.limit} КБ (lib/js-budget.ts)`);
process.exit(over.length ? 1 : 0);

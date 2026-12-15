// Вага JavaScript кожної сторінки після `npm run build` проти меж lib/js-budget.ts.
// Запуск: node --experimental-strip-types scripts/dev/check_js_size.mts   (код виходу 1 — є сторінка понад межу)
import { appendFileSync, existsSync, readdirSync, readFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { gzipSync } from 'node:zlib';
import { checkBudget, chunksInManifest, routeOf, type PageSize } from '../../lib/js-budget.ts';

const NEXT = join(import.meta.dirname, '..', '..', '.next');
const APP = join(NEXT, 'server', 'app');
const SUFFIX = 'page_client-reference-manifest.js';

if (!existsSync(APP)) {
  console.error('Немає .next/server/app — спершу npm run build');
  process.exit(1);
}

const gzipped = new Map<string, number>();
function gzipSize(chunk: string): number {
  const known = gzipped.get(chunk);
  if (known !== undefined) return known;
  const size = gzipSync(readFileSync(join(NEXT, chunk))).length;
  gzipped.set(chunk, size);
  return size;
}

const build = JSON.parse(readFileSync(join(NEXT, 'build-manifest.json'), 'utf8')) as { rootMainFiles?: string[] };
const shared = build.rootMainFiles ?? [];
const pages: PageSize[] = (readdirSync(APP, { recursive: true }) as string[])
  .filter((f) => f.endsWith(SUFFIX))
  .map((f) => {
    const chunks = new Set([...shared, ...chunksInManifest(readFileSync(join(APP, f), 'utf8'))]);
    const bytes = [...chunks].reduce((sum, c) => sum + gzipSize(c), 0);
    const page = relative(APP, join(APP, f)).split('\\').join('/').replace('_client-reference-manifest.js', '');
    return { page: routeOf(page), kb: Math.round(bytes / 1024) };
  });

// Формат збірки Next.js змінився — краще червоний CI, ніж перевірка, яка нічого не перевіряє
if (shared.length === 0 || pages.length < 10 || pages.some((p) => p.kb < 50)) {
  console.error(`Не вдалося порахувати вагу сторінок (спільних файлів ${shared.length}, сторінок ${pages.length}): перевірте формат .next`);
  process.exit(1);
}

const rows = checkBudget(pages);
const table = [
  '| Сторінка | JavaScript, КБ (gzip) | Межа | |',
  '|---|---|---|---|',
  ...rows.map((r) => `| \`${r.page}\` | ${r.kb} | ${r.limit} | ${r.over ? '❌' : '✅'} |`),
].join('\n');
console.log(table);
if (process.env.GITHUB_STEP_SUMMARY) appendFileSync(process.env.GITHUB_STEP_SUMMARY, `### Вага JavaScript сторінок\n\n${table}\n`);

const over = rows.filter((r) => r.over);
for (const r of over) console.log(`::error::${r.page}: ${r.kb} КБ JavaScript, межа ${r.limit} КБ (lib/js-budget.ts)`);
process.exit(over.length ? 1 : 0);

// Вага JavaScript кожної сторінки після `npm run build` проти меж lib/js-budget.ts.
// Запуск: node --experimental-strip-types scripts/dev/check_js_size.mts   (код виходу 1 — є сторінка понад межу)
import { appendFileSync, existsSync, readdirSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { gzipSync } from 'node:zlib';
import {
  checkBudget, chunkIds, clientModules, importedChunkIds, laterFiles, pageFiles, routeOf, type PageSize,
} from '../../lib/js-budget.ts';

const NEXT = join(import.meta.dirname, '..', '..', '.next');
const APP = join(NEXT, 'server', 'app');
const SUFFIX = '_client-reference-manifest.js';

if (!existsSync(APP)) {
  console.error('Немає .next/server/app — спершу npm run build');
  process.exit(1);
}

/** Формат збірки Next.js змінився — краще червоний CI, ніж перевірка, яка нічого не перевіряє. */
function unknownFormat(why: string): never {
  console.error(`::error::Не вдалося порахувати вагу сторінок: ${why}. Перевірте формат .next (lib/js-budget.ts)`);
  process.exit(1);
}

const posix = (path: string) => path.split('\\').join('/');
const files = new Map((readdirSync(join(NEXT, 'static', 'chunks'), { recursive: true }) as string[])
  .filter((f) => f.endsWith('.js'))
  .map((f) => {
    const source = readFileSync(join(NEXT, 'static', 'chunks', f));
    const text = source.toString('utf8');
    return [`static/chunks/${posix(f)}`, { bytes: gzipSync(source).length, ids: chunkIds(text), imports: importedChunkIds(text) }];
  }));
const byId = new Map([...files].flatMap(([file, { ids }]) => ids.map((id) => [id, file])));
const fileInfo = (file: string) => files.get(file) ?? unknownFormat(`немає файлу ${file}`);
const importsOf = (file: string) => fileInfo(file).imports;
const fileOf = (id: string) => byId.get(id);
const kb = (list: Iterable<string>) => Math.round([...list].reduce((sum, f) => sum + fileInfo(f).bytes, 0) / 1024);

/** Код сторінки на сервері: page.js і файли, які він підключає (перелік — page.js.nft.json). */
function serverCode(page: string): string {
  const file = join(APP, `${page}.js`);
  const { files: parts } = JSON.parse(readFileSync(`${file}.nft.json`, 'utf8')) as { files: string[] };
  const chunks = parts.map(posix).filter((f) => /^(\.\.\/)+chunks\/[^/]+\.js$/.test(f));
  return [file, ...chunks.map((f) => join(dirname(file), f))].map((f) => readFileSync(f, 'utf8')).join('\n');
}

const build = JSON.parse(readFileSync(join(NEXT, 'build-manifest.json'), 'utf8')) as { rootMainFiles?: string[] };
const shared = build.rootMainFiles ?? [];
const pages = (readdirSync(APP, { recursive: true }) as string[])
  .map(posix)
  .filter((f) => f.endsWith(`page${SUFFIX}`))
  .map((f) => {
    const page = f.slice(0, -SUFFIX.length);
    try {
      const first = [...new Set([...shared, ...pageFiles(page, clientModules(readFileSync(join(APP, f), 'utf8')), serverCode(page))])];
      return { page: routeOf(page), first, later: laterFiles(first, importsOf, fileOf) };
    } catch (e) {
      return unknownFormat(`${page} — ${e instanceof Error ? e.message : e}`);
    }
  });
if (shared.length === 0 || pages.length < 10) unknownFormat(`спільних файлів ${shared.length}, сторінок ${pages.length}`);

// Те, що довантажує будь-яка сторінка (збір помилок, офлайн, малюнок помилки), — одним рядком, а не в кожному рядку таблиці
const everywhere = pages[0].first.filter((f) => pages.every((p) => p.first.includes(f)));
const laterEverywhere = laterFiles(everywhere, importsOf, fileOf);
if (laterEverywhere.length === 0) unknownFormat('не знайдено жодного import() у спільному коді');

const sizes: PageSize[] = pages.map((p) => ({
  page: p.page, kb: kb(p.first), laterKb: kb(p.later.filter((f) => !laterEverywhere.includes(f))),
}));
if (sizes.some((p) => p.kb < 50)) unknownFormat('є сторінка, легша за 50 КБ');

const rows = checkBudget(sizes);
const table = [
  '| Сторінка | JavaScript, КБ (gzip) | Межа | | Після відкриття, до КБ |',
  '|---|---|---|---|---|',
  ...rows.map((r) => `| \`${r.page}\` | ${r.kb} | ${r.limit} | ${r.over ? '❌' : '✅'} | ${r.laterKb || '—'} |`),
  '',
  `«Після відкриття» — найбільше, що сторінка може довантажити через import(); межі немає. Ще до ${kb(laterEverywhere)} КБ — спільне для всіх сторінок (збір помилок, офлайн).`,
].join('\n');
console.log(table);
if (process.env.GITHUB_STEP_SUMMARY) appendFileSync(process.env.GITHUB_STEP_SUMMARY, `### Вага JavaScript сторінок\n\n${table}\n`);

const over = rows.filter((r) => r.over);
for (const r of over) console.log(`::error::${r.page}: ${r.kb} КБ JavaScript, межа ${r.limit} КБ (lib/js-budget.ts)`);
process.exit(over.length ? 1 : 0);

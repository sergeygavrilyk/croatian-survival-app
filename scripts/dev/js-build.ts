// Що завантажує кожна сторінка — за готовою збіркою (.next). Спільне для перевірки ваги (check_js_size.mts) і
// E2E, який звіряє цей підрахунок із браузером (e2e/smoke.spec.ts). Чиста логіка — lib/js-budget.ts.
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { gzipSync } from 'node:zlib';
import { chunkIds, clientModules, importedChunkIds, laterFiles, pageFiles, routeOf } from '../../lib/js-budget.ts';

export interface BuiltPage {
  page: string;
  /** Файли, без яких сторінка не відкриється: «static/chunks/…» */
  first: string[];
  /** Файли, які вона може довантажити через import() */
  later: string[];
}

export interface BuiltJs {
  pages: BuiltPage[];
  /** З них — ті, що може довантажити будь-яка сторінка (збір помилок, офлайн, малюнок помилки) */
  laterEverywhere: string[];
  /** Стиснений розмір (gzip), байти */
  bytes(file: string): number;
}

const SUFFIX = '_client-reference-manifest.js';
const posix = (path: string) => path.split('\\').join('/');

/** @param next тека .next. Формат збірки не той, що очікуємо, — помилка: краще червоний CI, ніж порожня перевірка. */
export function readBuiltJs(next: string): BuiltJs {
  const app = join(next, 'server', 'app');
  if (!existsSync(app)) throw new Error('немає .next/server/app — спершу npm run build');

  const files = new Map((readdirSync(join(next, 'static', 'chunks'), { recursive: true }) as string[])
    .filter((f) => f.endsWith('.js'))
    .map((f) => {
      const source = readFileSync(join(next, 'static', 'chunks', f));
      const text = source.toString('utf8');
      return [`static/chunks/${posix(f)}`, { source, ids: chunkIds(text), imports: importedChunkIds(text) }];
    }));
  const bytes = (file: string) => {
    const info = files.get(file);
    if (!info) throw new Error(`немає файлу ${file}`);
    return gzipSync(info.source).length;
  };

  /** Код сторінки на сервері: page.js і файли, які він підключає (перелік — page.js.nft.json). */
  const serverCode = (page: string) => {
    const file = join(app, `${page}.js`);
    const { files: parts } = JSON.parse(readFileSync(`${file}.nft.json`, 'utf8')) as { files: string[] };
    const chunks = parts.map(posix).filter((f) => /^(\.\.\/)+chunks\/[^/]+\.js$/.test(f));
    return [file, ...chunks.map((f) => join(dirname(file), f))].map((f) => readFileSync(f, 'utf8')).join('\n');
  };

  const build = JSON.parse(readFileSync(join(next, 'build-manifest.json'), 'utf8')) as { rootMainFiles?: string[] };
  const shared = build.rootMainFiles ?? [];
  const pages = (readdirSync(app, { recursive: true }) as string[])
    .map(posix)
    .filter((f) => f.endsWith(`page${SUFFIX}`))
    .map((f): BuiltPage => {
      const page = f.slice(0, -SUFFIX.length);
      try {
        const modules = clientModules(readFileSync(join(app, f), 'utf8'));
        const first = [...new Set([...shared, ...pageFiles(page, modules, serverCode(page))])];
        return { page: routeOf(page), first, later: laterFiles(first, files) };
      } catch (e) {
        throw new Error(`${page} — ${e instanceof Error ? e.message : e}`);
      }
    });
  if (shared.length === 0 || pages.length < 10) throw new Error(`спільних файлів ${shared.length}, сторінок ${pages.length}`);

  const laterEverywhere = laterFiles(pages[0].first.filter((f) => pages.every((p) => p.first.includes(f))), files);
  if (laterEverywhere.length === 0) throw new Error('не знайдено жодного import() у спільному коді');
  return { pages, laterEverywhere, bytes };
}

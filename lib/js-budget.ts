/**
 * Межа ваги JavaScript на сторінку, КБ стиснених (gzip, 1 КБ = 1024 байти). Перевіряє CI після збірки:
 * scripts/dev/check_js_size.mts. Без неї приріст видно лише в наступному аудиті, а не в PR.
 *
 * Рахуємо файли, які сторінка потребує одразу (спільні + свої); те, що приходить через import(), — ні.
 * PR перевищив межу — спершу шукаємо причину (важка залежність, імпорт у спільному компоненті, чи можна import()).
 * Підняти межу — як послабити тест: лише з дозволу власника.
 */
export const DEFAULT_LIMIT_KB = 215;

/** Замір 2026-12-15 + ~10 КБ запасу. «/» — найлегша: її межа ловить приріст спільного коду всіх сторінок. */
export const PAGE_LIMITS_KB: Record<string, number> = {
  '/': 195,
  '/trainer': 325,
  '/dictionary': 285,
  '/admin': 275,
  '/login': 265,
  '/reset-password': 265,
  '/lessons/grammar/[id]': 250,
  '/lessons/grammar/review': 250,
  '/lesson/[id]': 235,
  '/situations/[code]/roleplay': 225,
  '/lessons/grammar': 220,
};

export interface PageSize {
  page: string;
  kb: number;
}

export interface BudgetRow extends PageSize {
  limit: number;
  over: boolean;
}

/** «(main)/lesson/[id]/page» → «/lesson/[id]»: як у переліку маршрутів Next.js. */
export function routeOf(manifestPage: string): string {
  const parts = manifestPage.split('/').filter((p) => p && p !== 'page' && !/^\(.*\)$/.test(p));
  return `/${parts.join('/')}`;
}

/** Файли JavaScript, згадані в маніфесті клієнтських компонентів сторінки (`page_client-reference-manifest.js`). */
export function chunksInManifest(source: string): string[] {
  return [...new Set([...source.matchAll(/static\/chunks\/[^"'\\]+?\.js/g)].map((m) => decodeURIComponent(m[0])))];
}

/** Найважчі — вгорі. */
export function checkBudget(
  pages: readonly PageSize[],
  limits: Readonly<Record<string, number>> = PAGE_LIMITS_KB,
  fallback: number = DEFAULT_LIMIT_KB,
): BudgetRow[] {
  return pages
    .map((p) => {
      const limit = limits[p.page] ?? fallback;
      return { ...p, limit, over: p.kb > limit };
    })
    .sort((a, b) => b.kb - a.kb || a.page.localeCompare(b.page));
}

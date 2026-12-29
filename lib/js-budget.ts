/**
 * Межа ваги JavaScript на сторінку, КБ стиснених (gzip, 1 КБ = 1024 байти). Перевіряє CI після збірки:
 * scripts/dev/check_js_size.mts. Без неї приріст видно лише в наступному аудиті, а не в PR.
 *
 * Рахуємо файли, які браузер завантажує, щоб відкрити саме цю сторінку (спільні + свої). Те, що приходить через
 * import(), у межу не входить: його показує окрема колонка таблиці — щоб було видно, коли код лише перенесли.
 * PR перевищив межу — спершу шукаємо причину (важка залежність, імпорт у спільному компоненті, чи можна import()).
 * Підняти межу — як послабити тест: лише з дозволу власника.
 */

/** Нова сторінка без своєї межі нижче — не важча за «Сьогодні». */
export const DEFAULT_LIMIT_KB = 195;

/** Замір 2026-12-29 + 10 КБ запасу. «/situations» — найлегша: її межа ловить приріст спільного коду всіх сторінок. */
export const PAGE_LIMITS_KB: Record<string, number> = {
  '/trainer': 310,
  '/dictionary': 265,
  '/admin': 251,
  '/login': 251,
  '/reset-password': 245,
  '/lesson/[id]': 221,
  '/situations/[code]': 204,
  '/lessons/grammar/[id]': 201,
  '/lessons/grammar/review': 199,
  '/profile': 199,
  '/': 195,
  '/reading/[id]': 194,
  '/situations/[code]/roleplay': 194,
  '/assessment/[slug]': 193,
  '/lessons': 187,
  '/onboarding': 187,
  '/mistakes': 186,
  '/mistakes/typical/quiz': 184,
  '/practice': 182,
  '/lessons/grammar': 180,
  '/mistakes/typical': 180,
  '/samples': 179,
  '/situations/songs': 178,
  '/lessons/tests': 174,
  '/profile/progress': 174,
  '/reading': 174,
  '/situations': 172,
  '/_global-error': 171,
  '/_not-found': 171,
};

export interface PageSize {
  page: string;
  /** Файли, потрібні одразу */
  kb: number;
  /** Найбільше, що може прийти потім через import(), крім спільного для всіх сторінок */
  laterKb: number;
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

export interface ClientModule {
  /** Повний шлях файлу компонента */
  path: string;
  /** Файли JavaScript, з якими його завантажує браузер */
  files: string[];
}

/** Клієнтські компоненти з `page_client-reference-manifest.js`. Невідомий формат — помилка, а не порожній перелік. */
export function clientModules(manifest: string): ClientModule[] {
  const json = manifest.match(/__RSC_MANIFEST\["[^"]*"\]\s*=\s*(\{[\s\S]*\})\s*;?\s*$/)?.[1];
  const modules = json && (JSON.parse(json) as { clientModules?: Record<string, { chunks?: string[] }> }).clientModules;
  if (!modules) throw new Error('невідомий формат маніфесту клієнтських компонентів');
  return Object.entries(modules).map(([path, { chunks = [] }]) => ({
    path,
    files: chunks.filter((c) => c.endsWith('.js')).map((c) => decodeURIComponent(c)),
  }));
}

const PAGE_FILE = /^static\/chunks\/app\/(?:.*\/)?page-[^/]+\.js$/;
const slashes = (s: string) => s.replace(/\\+/g, '/'); // шляхи Windows і лапки, екрановані в коді

/**
 * Файли, які бере саме ця сторінка. Маніфест Next.js містить і компоненти сторінок, вищих за адресою: у
 * «/lessons/grammar» — ще «Уроки» й «Сьогодні», яких браузер там не завантажує. Тому компонент із файлу іншої
 * сторінки рахуємо, лише коли його згадує серверний код цієї: спільний `Link` справді може лежати в чужому файлі.
 *
 * @param page «lessons/grammar/page» — шлях маніфесту в `.next/server/app` без закінчення
 * @param serverCode `page.js` і його серверні файли разом
 */
export function pageFiles(page: string, modules: readonly ClientModule[], serverCode: string): string[] {
  const code = slashes(serverCode);
  const own = `static/chunks/app/${page}-`;
  const files = new Set<string>();
  let used = 0;
  for (const m of modules) {
    const path = slashes(m.path);
    const mentioned = code.includes(`${path}"`) || code.includes(`${path}/"`);
    if (mentioned) used += 1;
    if (mentioned || !m.files.some((f) => PAGE_FILE.test(f) && !f.startsWith(own))) m.files.forEach((f) => files.add(f));
  }
  if (used === 0) throw new Error('серверний код не згадує жодного клієнтського компонента');
  return [...files];
}

/** Номери, під якими webpack знає файл: `….push([[5577],{…`. Їх буває кілька: файл містить і код менших. */
export function chunkIds(source: string): string[] {
  return source.match(/\.push\(\[\[([\d,]+)\]/)?.[1].split(',') ?? [];
}

/** Номери файлів, які код може довантажити через import(): `n.e(4366)`. */
export function importedChunkIds(source: string): string[] {
  return [...new Set([...source.matchAll(/\b[\w$]+\.e\((\d+)\)/g)].map((m) => m[1]))];
}

export interface ChunkInfo {
  ids: readonly string[];
  imports: readonly string[];
}

/** Файл, який webpack завантажить за номером: номер — у назві («4366.3bbc.js», «2400-d707.js») або лише в цьому файлі. */
function fileOfChunk(id: string, chunks: ReadonlyMap<string, ChunkInfo>): string {
  const named = [...chunks.keys()].filter((f) => new RegExp(`(^|/)${id}[.-][^/]*$`).test(f));
  const found = named.length > 0 ? named : [...chunks].filter(([, c]) => c.ids.includes(id)).map(([f]) => f);
  if (found.length !== 1) throw new Error(`номер ${id} з import() має файлів: ${found.length}`);
  return found[0];
}

/**
 * Усе, що може прийти після відкриття: import() з файлів сторінки, потім import() із самих довантажених. Як і webpack,
 * не завантажуємо номер, який уже є в завантаженому файлі.
 */
export function laterFiles(first: readonly string[], chunks: ReadonlyMap<string, ChunkInfo>): string[] {
  const loaded = new Set(first.flatMap((f) => chunks.get(f)?.ids ?? []));
  const later: string[] = [];
  const queue = [...first];
  for (let file = queue.shift(); file !== undefined; file = queue.shift()) {
    for (const id of chunks.get(file)?.imports ?? []) {
      if (loaded.has(id)) continue;
      const next = fileOfChunk(id, chunks);
      [id, ...(chunks.get(next)?.ids ?? [])].forEach((i) => loaded.add(i));
      later.push(next);
      queue.push(next);
    }
  }
  return later;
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

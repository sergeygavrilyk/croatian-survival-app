/**
 * Браузерна частина «уроки й фрази наперед» (§76, 2026-11-16): перевірки, запит сторінок, чистка кешу при виході.
 * Логіка без браузера — lib/offline-prefetch.ts.
 */
import { PREFETCH_HEADER, PREFETCH_HEADER_VALUE, REFRESH_HEADER_VALUE, shouldPrefetch } from './offline-prefetch.ts';
import { REFRESH_LIMIT, pickRefreshPaths, refreshHeaderValue, refreshOutcome } from './offline-refresh.ts';
import { OLD_START_CACHE, OTHER_PERSONAL_CACHES, PAGE_CACHE_NAMES } from './pwa-cache.ts';

type NavigatorWithConnection = Navigator & { connection?: { saveData?: boolean } };

/** Чи можна зараз зберігати наперед (мережа є, service worker керує сторінкою, без економії трафіку). */
export function canPrefetchNow(): boolean {
  if (typeof navigator === 'undefined' || typeof window === 'undefined') return false;
  return shouldPrefetch({
    online: navigator.onLine,
    saveData: Boolean((navigator as NavigatorWithConnection).connection?.saveData),
    hasController: Boolean(navigator.serviceWorker?.controller) && typeof caches !== 'undefined',
  });
}

/**
 * Зберегти сторінки по одній. Сторінку, що вже є в кеші, не чіпаємо: відвідану онлайн (повну, з назвами діалогів) не
 * переписуємо, а кеш і так оновлюється, коли людина її відкриває. Збій однієї сторінки не зупиняє інших.
 */
export async function prefetchPages(urls: readonly string[]): Promise<{ fetched: number; skipped: number; failed: number }> {
  const result = { fetched: 0, skipped: 0, failed: 0 };
  let cache: Cache;
  try {
    cache = await caches.open('pages');
  } catch {
    return { ...result, failed: urls.length };
  }
  for (const url of urls) {
    if (!navigator.onLine) {
      result.failed++;
      continue;
    }
    try {
      if (await cache.match(url)) {
        result.skipped++;
        continue;
      }
      // redirect: 'manual' — сесія скінчилась → переадресація не стане «уроком» у кеші (правило бере лише 200)
      const res = await fetch(url, {
        headers: { [PREFETCH_HEADER]: PREFETCH_HEADER_VALUE },
        credentials: 'same-origin',
        redirect: 'manual',
        cache: 'no-store',
      });
      if (res.status === 200) result.fetched++;
      else result.failed++;
    } catch {
      result.failed++;
    }
  }
  return result;
}

/** Вихід з акаунта: прибрати збережені сторінки (там «Сьогодні», ім'я, прогрес). Черга й копії уроків лишаються. */
export async function clearPageCaches(): Promise<void> {
  if (typeof caches === 'undefined') return;
  await Promise.all([...PAGE_CACHE_NAMES, ...OTHER_PERSONAL_CACHES].map((name) => caches.delete(name).catch(() => false)));
}

/** Зберегти сторінку на телефоні зараз (тим самим правилом service worker, що й збереження наперед; лише відповідь 200). */
export async function savePage(path: string): Promise<boolean> {
  const res = await fetch(path, {
    headers: { [PREFETCH_HEADER]: REFRESH_HEADER_VALUE },
    credentials: 'same-origin',
    redirect: 'manual',
    cache: 'no-store',
  });
  return res.status === 200;
}

/** Копія «Сьогодні» зі старого кешу → у спільний кеш сторінок; старий кеш прибираємо, лише коли є чим замінити. */
export async function replaceOldStartCopy(): Promise<void> {
  try {
    if (!(await caches.has(OLD_START_CACHE))) return;
    const pages = await caches.open('pages');
    if ((await pages.match('/', { ignoreVary: true })) || (await savePage('/'))) await caches.delete(OLD_START_CACHE);
  } catch {
    // мережа пропала — спробуємо наступного разу
  }
}

/** Сторінка входу: тут ніхто не ввійшов, тож «Сьогодні» попередньої людини на телефоні не лишаємо (уроки лишаються). */
export async function forgetTodayCopy(): Promise<void> {
  if (typeof caches === 'undefined' || !navigator.onLine) return;
  try {
    await (await caches.open('pages')).delete('/', { ignoreVary: true });
    await caches.delete(OLD_START_CACHE);
  } catch {
    // сховище недоступне — копії теж немає
  }
}

/**
 * Після оновлення застосунку — оновити найсвіжіші збережені сторінки (lib/offline-refresh.ts).
 * Сторінки, якої вже немає (404), — прибрати з телефона; вхід скінчився (переадресація) — зупинитися.
 */
export async function refreshCachedPages(limit = REFRESH_LIMIT): Promise<{ updated: number; gone: number; failed: number; complete: boolean }> {
  const result = { updated: 0, gone: 0, failed: 0, complete: true };
  let cache: Cache;
  try {
    cache = await caches.open('pages');
  } catch {
    return { ...result, complete: false };
  }
  const keys = await cache.keys();
  const paths = pickRefreshPaths(keys.map((k) => k.url), location.origin, limit);
  for (const path of paths) {
    if (!navigator.onLine) {
      result.complete = false;
      break;
    }
    try {
      const old = path.startsWith('/situations/') ? await cache.match(path, { ignoreVary: true }) : undefined;
      const html = old ? await old.text() : null;
      const res = await fetch(path, {
        headers: { [PREFETCH_HEADER]: refreshHeaderValue(path, html) },
        credentials: 'same-origin',
        redirect: 'manual',
        cache: 'no-store',
      });
      const outcome = refreshOutcome(res.status, res.type);
      if (outcome === 'updated') result.updated++;
      else if (outcome === 'gone') {
        await cache.delete(path, { ignoreVary: true });
        result.gone++;
      } else if (outcome === 'signed_out') {
        result.complete = false;
        break;
      } else result.failed++;
    } catch {
      result.failed++;
    }
  }
  if (result.failed > 0) result.complete = false;
  return result;
}

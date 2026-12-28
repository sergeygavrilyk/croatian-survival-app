/**
 * Після оновлення застосунку тихо оновити збережені для офлайну сторінки (§76, рішення 2026-11-16: «а»).
 * Окремим файлом: components/OfflineRefresh.tsx бере його через import() за кілька секунд після відкриття,
 * тож у вагу сторінок він не входить.
 */
import { track } from './analytics-client';
import { browserStorage } from './offline-copy';
import { BUILD_KEY, buildAction } from './offline-refresh';
import { canPrefetchNow, refreshCachedPages, replaceOldStartCopy } from './offline-prefetch-client';

/** Скільки чекати, поки нова версія service worker візьме керування. */
const WORKER_WAIT_MS = 60_000;

export async function refreshAfterUpdate(buildId: string, cancelled: () => boolean): Promise<void> {
  if (!canPrefetchNow()) return;
  const storage = browserStorage();
  let stored: string | null = null;
  try {
    stored = storage?.getItem(BUILD_KEY) ?? null;
  } catch {
    return;
  }
  await workerSettled();
  if (cancelled() || !canPrefetchNow()) return;
  await replaceOldStartCopy();

  const action = buildAction(stored, buildId);
  if (action === 'none') return;
  const remember = () => {
    try {
      storage?.setItem(BUILD_KEY, buildId);
    } catch {
      // сховище переповнене — спробуємо наступного разу
    }
  };
  if (action === 'record') return remember();
  try {
    const result = await refreshCachedPages();
    if (result.complete) remember();
    if (result.updated + result.gone + result.failed > 0) {
      track('offline_prefetched', { source: 'update', kind: 'refresh', count: result.updated, failed: result.failed });
    }
  } catch {
    // мережа пропала посеред — спробуємо наступного разу
  }
}

/** Якщо нова версія service worker ще встановлюється — дочекатися, поки вона візьме керування (або до хвилини). */
async function workerSettled(): Promise<void> {
  try {
    const reg = await navigator.serviceWorker.getRegistration();
    if (!reg || (!reg.installing && !reg.waiting)) return;
    await new Promise<void>((resolve) => {
      const done = () => {
        navigator.serviceWorker.removeEventListener('controllerchange', done);
        resolve();
      };
      navigator.serviceWorker.addEventListener('controllerchange', done);
      window.setTimeout(done, WORKER_WAIT_MS);
    });
  } catch {
    // немає service worker — оновлювати нічого
  }
}

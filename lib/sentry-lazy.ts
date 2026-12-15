/**
 * Sentry у браузері — після відкриття сторінки (логіка — lib/lazy-monitor.ts). Лише для клієнта.
 * Без NEXT_PUBLIC_SENTRY_DSN — вимкнено: код SDK навіть не завантажується.
 */
import { createLazyMonitor, type LazyMonitor } from '@/lib/lazy-monitor';

type SentryBrowser = typeof import('@/lib/sentry-browser');

/** Найбільше чекаємо вільного браузера після відкриття сторінки */
const IDLE_TIMEOUT_MS = 5_000;
/** Safari без requestIdleCallback */
const NO_IDLE_DELAY_MS = 2_000;

let monitor: LazyMonitor<SentryBrowser> | null = null;

function whenIdle(run: () => void): void {
  const idle = () => {
    if (typeof window.requestIdleCallback === 'function') window.requestIdleCallback(run, { timeout: IDLE_TIMEOUT_MS });
    else setTimeout(run, NO_IDLE_DELAY_MS);
  };
  if (document.readyState === 'complete') idle();
  else window.addEventListener('load', idle, { once: true });
}

/** Викликає instrumentation-client.ts — до першого малювання, щоб не пропустити ранніх помилок. */
export function startSentryLater(): void {
  if (monitor || !process.env.NEXT_PUBLIC_SENTRY_DSN) return;
  monitor = createLazyMonitor<SentryBrowser>({
    target: window,
    start: async () => {
      const sentry = await import('@/lib/sentry-browser');
      sentry.startSentry();
      return sentry;
    },
    whenIdle,
  });
}

/** Помилка, яку спіймала сторінка помилки (app/error.tsx, app/global-error.tsx). */
export function reportError(error: unknown): void {
  monitor?.load().then((sentry) => sentry.captureException(error)).catch(() => {
    // моніторинг ніколи не ламає застосунок
  });
}

/** Перехід між сторінками — для трасувань; поки SDK не завантажився, пропускаємо. */
export function trackRouterTransition(href: string, navigationType: string): void {
  monitor?.current()?.captureRouterTransitionStart(href, navigationType);
}

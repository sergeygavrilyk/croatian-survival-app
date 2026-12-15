/**
 * Збір помилок, який завантажується після відкриття сторінки (lib/sentry-lazy.ts). Чиста логіка без SDK і без
 * браузера: усе потрібне передають параметрами (тести — lazy-monitor.test.ts).
 *
 * Код Sentry — ~70 КБ стиснених, а для показу сторінки він не потрібен. Тому:
 *   * поки його немає, помилки сторінки складаємо в чергу (до MAX_HELD);
 *   * завантажуємо, коли сторінка відкрилась і браузер вільний, а якщо сталася помилка — одразу;
 *   * після завантаження віддаємо чергу через `window.onerror` / `window.onunhandledrejection`, де слухає SDK: подія
 *     виходить така сама, ніби він був від початку (необроблена, зі стеком);
 *   * не завантажилося (немає мережі) — черга лишається; наступна спроба — з мережею або з новою помилкою.
 * Збій збору помилок ніколи не ламає застосунок.
 */

/** Скільки ранніх помилок тримаємо: помилка в циклі не має забити пам'ять. */
export const MAX_HELD = 20;

type Held = { kind: 'error'; event: ErrorEvent } | { kind: 'rejection'; event: PromiseRejectionEvent };

export interface MonitorTarget {
  addEventListener(type: string, listener: (event: Event) => void): void;
  removeEventListener(type: string, listener: (event: Event) => void): void;
  onerror: OnErrorEventHandler;
  onunhandledrejection: ((event: PromiseRejectionEvent) => unknown) | null;
}

export interface LazyMonitor<T> {
  /** Завантажити зараз (повторний виклик — той самий результат). */
  load(): Promise<T>;
  /** Уже завантажений SDK або null. */
  current(): T | null;
}

export function createLazyMonitor<T>(opts: {
  target: MonitorTarget;
  /** Завантажує й запускає SDK */
  start: () => Promise<T>;
  /** Викликає аргумент, коли сторінка відкрилась і браузер вільний */
  whenIdle: (run: () => void) => void;
}): LazyMonitor<T> {
  const { target, start, whenIdle } = opts;
  const held: Held[] = [];
  let loaded: T | null = null;
  let pending: Promise<T> | null = null;

  const hold = (item: Held) => {
    if (held.length < MAX_HELD) held.push(item);
    loadQuietly();
  };
  const onError = (event: Event) => hold({ kind: 'error', event: event as ErrorEvent });
  const onRejection = (event: Event) => hold({ kind: 'rejection', event: event as PromiseRejectionEvent });
  const onOnline = () => loadQuietly();

  function release() {
    target.removeEventListener('error', onError);
    target.removeEventListener('unhandledrejection', onRejection);
    target.removeEventListener('online', onOnline);
    for (const item of held.splice(0)) {
      try {
        if (item.kind === 'error') {
          const { message, filename, lineno, colno, error } = item.event;
          target.onerror?.(message, filename, lineno, colno, error);
        } else {
          target.onunhandledrejection?.(item.event);
        }
      } catch {
        /* одна зіпсована подія не зупиняє решту */
      }
    }
  }

  function load(): Promise<T> {
    pending ??= start().then(
      (sdk) => {
        loaded = sdk;
        release();
        return sdk;
      },
      (err) => {
        pending = null; // наступна спроба почне спочатку
        throw err;
      },
    );
    return pending;
  }

  function loadQuietly() {
    load().catch(() => {});
  }

  target.addEventListener('error', onError);
  target.addEventListener('unhandledrejection', onRejection);
  target.addEventListener('online', onOnline);
  whenIdle(loadQuietly);

  return { load, current: () => loaded };
}

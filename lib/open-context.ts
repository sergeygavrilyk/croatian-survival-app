/**
 * Чому відкриття було швидким чи повільним: поля до заміру LCP (`web_vital`, lib/web-vitals.ts). Знімаємо один раз,
 * щойно сторінка ожила: пізніше номер збірки вже запам'ятовано, а позначки «Сьогодні» оновлено.
 */
import { browserStorage } from './offline-copy.ts';
import { BUILD_KEY } from './offline-build.ts';

const LAST_OPEN_KEY = 'cs_last_open';
const COPY_AFTER_MS = 60_000;

export interface OpenContext {
  /** Скільки чекали перший байт сторінки, мс */
  ttfb?: number;
  /** Скільки хвилин минуло від попереднього відкриття на цьому телефоні */
  pause_min?: number;
  /** Перше відкриття після оновлення сайту */
  after_update?: boolean;
  /** «Сьогодні»: скільки працював сервер, чи щойно він прокинувся, чи показано копію з телефона і скільки їй хвилин */
  server_ms?: number;
  cold?: boolean;
  from_copy?: boolean;
  copy_age_min?: number;
}

export function readOpenContext(buildId: string | undefined): OpenContext {
  const out: OpenContext = {};
  try {
    const nav = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming | undefined;
    const now = Date.now();
    if (nav && nav.responseStart > 0) out.ttfb = Math.round(nav.responseStart);
    const mark = document.querySelector<HTMLElement>('[data-rendered]')?.dataset;
    if (mark) {
      const age = performance.timeOrigin + (nav?.responseEnd ?? 0) - Number(mark.rendered);
      out.from_copy = age > COPY_AFTER_MS;
      if (out.from_copy) out.copy_age_min = Math.round(age / 60_000);
      else {
        out.server_ms = Number(mark.ms);
        out.cold = mark.cold === '1';
      }
    }
    const storage = browserStorage();
    const last = Number(storage?.getItem(LAST_OPEN_KEY) ?? 0);
    if (last > 0) out.pause_min = Math.max(0, Math.round((now - last) / 60_000));
    const build = storage?.getItem(BUILD_KEY);
    if (build && buildId) out.after_update = build !== buildId;
    storage?.setItem(LAST_OPEN_KEY, String(now));
  } catch {
    // сховище чи замір недоступні — відправимо те, що є
  }
  return out;
}

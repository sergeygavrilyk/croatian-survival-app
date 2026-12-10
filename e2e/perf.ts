import { appendFileSync } from 'node:fs';
import type { Page } from '@playwright/test';

/**
 * Лабораторний замір швидкості сторінок для E2E «телефон + повільна мережа» (e2e/user.spec.ts).
 * Профіль — як мобільний замір Lighthouse у DevTools: Pixel 7 (з playwright.config.ts), процесор ×4 повільніше,
 * мережа «повільна 4G». Це не дані реальних людей (їх збирає подія web_vital), а повторюваний замір у CI,
 * щоб бачити зміни від PR до PR.
 */
export const SLOW_4G = {
  offline: false,
  latency: 562.5, // мс на запит (DevTools / Lighthouse «Slow 4G»: 150 мс × 3,75)
  downloadThroughput: Math.round((1474.56 * 1024) / 8), // байтів/с
  uploadThroughput: Math.round((675 * 1024) / 8),
};
export const CPU_SLOWDOWN = 4;

/** Ціль на телефоні (P75 реальних людей); у лабораторному замірі — орієнтир, тест від неї не падає. */
export const TARGET = { lcpMs: 2500, cls: 0.1 };

export interface PageTiming {
  path: string;
  /** До перших байтів HTML (сервер + мережа), мс */
  ttfbMs: number;
  /** DOMContentLoaded, мс від початку переходу */
  domContentLoadedMs: number;
  /** Подія load, мс */
  loadMs: number;
  /** Largest Contentful Paint, мс (null — браузер не віддав) */
  lcpMs: number | null;
  cls: number;
  requests: number;
  /** Передано мережею, КБ (з кешу — 0) */
  transferredKb: number;
}

/** Повільніший процесор для вкладки (Chromium, CDP), без обмеження мережі. */
export async function slowCpu(page: Page, rate: number = CPU_SLOWDOWN): Promise<void> {
  const cdp = await page.context().newCDPSession(page);
  await cdp.send('Emulation.setCPUThrottlingRate', { rate });
}

/** Вмикає профіль «телефон + повільна мережа» для вкладки (Chromium, CDP). */
export async function throttle(page: Page): Promise<void> {
  const cdp = await page.context().newCDPSession(page);
  await cdp.send('Network.enable');
  await cdp.send('Network.emulateNetworkConditions', SLOW_4G);
  await cdp.send('Emulation.setCPUThrottlingRate', { rate: CPU_SLOWDOWN });
}

/** Знімає показники щойно відкритої сторінки з Performance API браузера. */
export async function readTiming(page: Page, path: string): Promise<PageTiming> {
  const raw = await page.evaluate(async () => {
    const observe = (type: string, pick: (entries: PerformanceEntry[]) => number) =>
      new Promise<number | null>((resolve) => {
        try {
          const seen: PerformanceEntry[] = [];
          const po = new PerformanceObserver((list) => seen.push(...list.getEntries()));
          po.observe({ type, buffered: true });
          setTimeout(() => {
            po.disconnect();
            resolve(seen.length ? pick(seen) : null);
          }, 300);
        } catch {
          resolve(null);
        }
      });
    const nav = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming | undefined;
    const resources = performance.getEntriesByType('resource') as PerformanceResourceTiming[];
    const lcp = await observe('largest-contentful-paint', (e) => e[e.length - 1].startTime);
    const cls = await observe('layout-shift', (e) =>
      e.reduce((sum, s) => {
        const shift = s as PerformanceEntry & { value: number; hadRecentInput: boolean };
        return shift.hadRecentInput ? sum : sum + shift.value;
      }, 0));
    const bytes = (nav?.transferSize ?? 0) + resources.reduce((sum, r) => sum + (r.transferSize || 0), 0);
    return {
      ttfb: nav?.responseStart ?? 0,
      dcl: nav?.domContentLoadedEventEnd ?? 0,
      load: nav?.loadEventEnd ?? 0,
      lcp,
      cls: cls ?? 0,
      requests: resources.length + 1,
      bytes,
    };
  });
  return {
    path,
    ttfbMs: Math.round(raw.ttfb),
    domContentLoadedMs: Math.round(raw.dcl),
    loadMs: Math.round(raw.load),
    lcpMs: raw.lcp === null ? null : Math.round(raw.lcp),
    cls: Math.round(raw.cls * 1000) / 1000,
    requests: raw.requests,
    transferredKb: Math.round(raw.bytes / 1024),
  };
}

const fmtMs = (ms: number | null) => (ms === null ? '—' : `${(ms / 1000).toFixed(2).replace('.', ',')} с`);
const fmtCls = (v: number) => v.toFixed(3).replace('.', ',');

/** Сторінки понад ціль — для попередження в звіті. */
export function overTarget(rows: PageTiming[]): string[] {
  return rows.flatMap((r) => [
    ...(r.lcpMs !== null && r.lcpMs > TARGET.lcpMs ? [`${r.path}: LCP ${fmtMs(r.lcpMs)} > ${fmtMs(TARGET.lcpMs)}`] : []),
    ...(r.cls > TARGET.cls ? [`${r.path}: CLS ${fmtCls(r.cls)} > ${fmtCls(TARGET.cls)}`] : []),
  ]);
}

/** Таблиця Markdown для підсумку запуску в GitHub Actions і для локального логу. */
export function timingTable(rows: PageTiming[]): string {
  const lines = [
    '### Швидкість сторінок після входу (телефон: Pixel 7, процесор ×4, повільна 4G)',
    '',
    '| Сторінка | Перші байти | DOMContentLoaded | load | LCP | CLS | Запитів | Передано, КБ |',
    '|---|---|---|---|---|---|---|---|',
    ...rows.map((r) =>
      `| \`${r.path}\` | ${fmtMs(r.ttfbMs)} | ${fmtMs(r.domContentLoadedMs)} | ${fmtMs(r.loadMs)} | ${r.lcpMs !== null && r.lcpMs > TARGET.lcpMs ? '⚠️ ' : ''}${fmtMs(r.lcpMs)} | ${r.cls > TARGET.cls ? '⚠️ ' : ''}${fmtCls(r.cls)} | ${r.requests} | ${r.transferredKb} |`),
    '',
    `Ціль на телефоні: LCP ≤ ${fmtMs(TARGET.lcpMs)}, CLS ≤ ${fmtCls(TARGET.cls)} (INP — лише з реальних натискань, подія web_vital). ` +
      'Лабораторний замір: спільний JavaScript уже в кеші (повторний відвідувач), service worker вимкнено; ' +
      'у CI сервер і база в різних регіонах — «перші байти» більші, ніж у робочого застосунку.',
    '',
  ];
  return lines.join('\n');
}

/** Пише таблицю в підсумок запуску GitHub Actions (якщо є), інакше нічого. */
export function writeStepSummary(markdown: string): void {
  const file = process.env.GITHUB_STEP_SUMMARY;
  if (!file) return;
  try {
    appendFileSync(file, `${markdown}\n`);
  } catch {
    // підсумок — лише для зручності
  }
}

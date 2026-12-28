'use client';

import { useEffect } from 'react';
import { useReportWebVitals } from 'next/web-vitals';
import { isWebVitalName, shouldReportWebVitals, type WebVitalPayload } from '@/lib/web-vitals';
import { APP_VERSION } from '@/lib/app-version';
import type { OpenContext } from '@/lib/open-context';

type Metric = Parameters<Parameters<typeof useReportWebVitals>[0]>[0];

const ENDPOINT = '/api/vitals';

/** Обставини цього відкриття (lib/open-context.ts) — разом із LCP, щоб бачити, чому було повільно. */
let opened: OpenContext | null = null;

/**
 * Відправляє LCP / INP / CLS справжніх користувачів у власну аналітику (подія `web_vital`, lib/web-vitals.ts).
 * Вимірює вбудований у Next.js `useReportWebVitals` — без нових залежностей. Функція — поза компонентом:
 * незмінне посилання, інакше Next.js повторно віддає вже виміряне (дублікати).
 */
function report(metric: Metric): void {
  try {
    if (!isWebVitalName(metric.name)) return;
    if (!shouldReportWebVitals({
      production: process.env.NODE_ENV === 'production',
      webdriver: navigator.webdriver,
      online: navigator.onLine,
    })) return;

    const connection = (navigator as Navigator & { connection?: { effectiveType?: string } }).connection;
    const payload: WebVitalPayload = {
      name: metric.name,
      value: metric.value,
      url: metric.navigationURL || location.href,
      navigation_type: metric.navigationType,
      effective_type: connection?.effectiveType,
      app_version: APP_VERSION,
      ...(metric.name === 'LCP' && metric.navigationType !== 'soft-navigation' ? opened : null),
    };
    const body = JSON.stringify(payload);
    // sendBeacon доходить і під час закриття сторінки; без нього — fetch з keepalive
    if (typeof navigator.sendBeacon === 'function' && navigator.sendBeacon(ENDPOINT, new Blob([body], { type: 'application/json' }))) return;
    void fetch(ENDPOINT, { method: 'POST', body, keepalive: true, headers: { 'Content-Type': 'application/json' } }).catch(() => {});
  } catch {
    // аналітика ніколи не ламає інтерфейс
  }
}

export default function WebVitals() {
  useEffect(() => {
    // Окремим файлом, щоб не важив у кожній сторінці; LCP приходить пізніше — з першим дотиком або коли сторінку ховають
    import('@/lib/open-context').then((m) => (opened ??= m.readOpenContext(process.env.NEXT_PUBLIC_BUILD_ID))).catch(() => {});
  }, []);
  useReportWebVitals(report);
  return null;
}

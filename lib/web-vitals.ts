/**
 * Web Vitals реальних користувачів (подія `web_vital`, §71) — чиста логіка без браузера й бази.
 *
 * Браузер міряє LCP, INP і CLS через вбудований у Next.js `useReportWebVitals` (components/WebVitals.tsx, без нових
 * залежностей) і відправляє `navigator.sendBeacon` на /api/vitals; маршрут перевіряє тіло тут і пише подію в
 * analytics_events. Адресу зводимо до шаблону маршруту (`/lesson/[id]`), щоб рахувати P75 по сторінках,
 * а не по кожному уроку окремо, і щоб в аналітиці не лежали ідентифікатори з адреси.
 */
import type { EventProps } from './analytics.ts';
import type { OpenContext } from './open-context.ts';

/** Лише Core Web Vitals; FCP і TTFB не відправляємо — менше записів, цілі задано саме для цих трьох. */
export const WEB_VITAL_NAMES = ['LCP', 'INP', 'CLS'] as const;
export type WebVitalName = (typeof WEB_VITAL_NAMES)[number];

export type WebVitalRating = 'good' | 'needs-improvement' | 'poor';

/**
 * Межі «добре» / «погано» — як у web.dev і Chrome (≤ good — добре, > poor — погано). Ціль застосунку —
 * «добре» на телефоні (P75): LCP ≤ 2,5 с, INP ≤ 200 мс, CLS ≤ 0,1.
 */
export const WEB_VITAL_THRESHOLDS: Record<WebVitalName, { good: number; poor: number }> = {
  LCP: { good: 2500, poor: 4000 },
  INP: { good: 200, poor: 500 },
  CLS: { good: 0.1, poor: 0.25 },
};

/** Найбільше значення, яке ще записуємо: усе вище — збій вимірювання (сторінку тримали у фоні тощо). */
const MAX_VALUE: Record<WebVitalName, number> = { LCP: 120_000, INP: 60_000, CLS: 50 };

/** Найбільший розмір тіла запиту /api/vitals, байтів. */
export const MAX_WEB_VITAL_BODY_BYTES = 2048;

const NAVIGATION_TYPES = new Set([
  'navigate', 'reload', 'prerender', 'back-forward', 'back-forward-cache', 'restore', 'soft-navigation',
]);
const EFFECTIVE_TYPES = new Set(['slow-2g', '2g', '3g', '4g']);
const UUID_SEGMENT = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function isWebVitalName(name: unknown): name is WebVitalName {
  return typeof name === 'string' && (WEB_VITAL_NAMES as readonly string[]).includes(name);
}

export function rateWebVital(name: WebVitalName, value: number): WebVitalRating {
  const { good, poor } = WEB_VITAL_THRESHOLDS[name];
  if (value <= good) return 'good';
  if (value <= poor) return 'needs-improvement';
  return 'poor';
}

/** LCP та INP — цілі мілісекунди; CLS — без одиниць, 3 знаки після коми. */
export function roundWebVital(name: WebVitalName, value: number): number {
  return name === 'CLS' ? Math.round(value * 1000) / 1000 : Math.round(value);
}

/**
 * Динамічні сегменти маршрутів застосунку (app/…/[id] тощо): батьківський шлях → назва сегмента; `except` — статичні
 * сторінки на тому ж рівні (`/lessons/grammar/review`, `/situations/songs`).
 */
const DYNAMIC_ROUTES: { parent: string; name: string; except?: string[] }[] = [
  { parent: '/lesson', name: '[id]' },
  { parent: '/assessment', name: '[slug]' },
  { parent: '/reading', name: '[id]' },
  { parent: '/lessons/grammar', name: '[id]', except: ['review'] },
  { parent: '/situations', name: '[code]', except: ['songs'] },
];

/**
 * Шаблон маршруту з адреси: без домену, `?query` і `#hash`; динамічні сегменти — як у app/ (`/lesson/[id]`,
 * `/situations/[code]/roleplay`), інші UUID → `[id]`, числа → `[n]`. Так P75 рахується по сторінках, а в аналітиці
 * не лежать ідентифікатори з адреси.
 */
export function routePattern(url: unknown): string | null {
  if (typeof url !== 'string' || !url.trim()) return null;
  let pathname: string;
  try {
    pathname = new URL(url, 'http://local').pathname;
  } catch {
    return null;
  }
  const out: string[] = [];
  for (const raw of pathname.split('/').filter(Boolean)) {
    const segment = raw.slice(0, 40).toLowerCase();
    const parent = `/${out.join('/')}`;
    const dynamic = DYNAMIC_ROUTES.find((r) => r.parent === parent && !r.except?.includes(segment));
    if (dynamic) out.push(dynamic.name);
    else if (UUID_SEGMENT.test(segment)) out.push('[id]');
    else if (/^\d+$/.test(segment)) out.push('[n]');
    else out.push(segment);
    if (out.length >= 6) break;
  }
  return `/${out.join('/')}`;
}

/** Тіло, яке надсилає браузер (components/WebVitals.tsx). */
export interface WebVitalPayload extends OpenContext {
  name: string;
  value: number;
  /** Адреса сторінки, для якої виміряно (navigationURL — для переходів усередині застосунку) */
  url?: string;
  navigation_type?: string;
  /** navigator.connection.effectiveType (лише Chromium) */
  effective_type?: string;
  /** Збірка відкритої сторінки (lib/app-version.ts); перевіряє сервер — eventAppVersion() */
  app_version?: string;
}

/** Обставини відкриття (lib/open-context.ts): найбільше правдоподібне значення; усе інше просто не пишемо. */
const OPEN_NUMBERS = { ttfb: 120_000, server_ms: 120_000, pause_min: 525_600, copy_age_min: 525_600 } as const;
const OPEN_FLAGS = ['after_update', 'cold', 'from_copy'] as const;

/**
 * Перевіряє виміряне значення і перетворює на властивості події `web_vital`.
 * Повертає null для чужих метрик, нечислових і неправдоподібних значень — такі не пишемо.
 */
export function buildWebVitalProps(payload: unknown): EventProps | null {
  if (!payload || typeof payload !== 'object' || Array.isArray(payload)) return null;
  const p = payload as Partial<WebVitalPayload>;
  if (!isWebVitalName(p.name)) return null;
  if (typeof p.value !== 'number' || !Number.isFinite(p.value) || p.value < 0 || p.value > MAX_VALUE[p.name]) return null;

  const value = roundWebVital(p.name, p.value);
  const rating = rateWebVital(p.name, value);
  // success (колонка) — «у межах цілі»: так частку «добре» видно простим запитом без розбору properties
  const props: EventProps = { metric: p.name, value, rating, success: rating === 'good' };
  const path = routePattern(p.url);
  if (path) props.path = path;
  if (typeof p.navigation_type === 'string' && NAVIGATION_TYPES.has(p.navigation_type)) props.navigation_type = p.navigation_type;
  if (typeof p.effective_type === 'string' && EFFECTIVE_TYPES.has(p.effective_type)) props.effective_type = p.effective_type;
  if (p.name === 'LCP') {
    for (const key of Object.keys(OPEN_NUMBERS) as (keyof typeof OPEN_NUMBERS)[]) {
      const n = p[key];
      if (typeof n === 'number' && Number.isFinite(n) && n >= 0 && n <= OPEN_NUMBERS[key]) props[key] = Math.round(n);
    }
    for (const key of OPEN_FLAGS) if (typeof p[key] === 'boolean') props[key] = p[key];
  }
  if (typeof p.app_version === 'string') props.app_version = p.app_version.slice(0, 32);
  return props;
}

/** Розбирає тіло запиту /api/vitals (текст JSON, до MAX_WEB_VITAL_BODY_BYTES). */
export function parseWebVitalBody(text: string): EventProps | null {
  if (!text || text.length > MAX_WEB_VITAL_BODY_BYTES) return null;
  try {
    return buildWebVitalProps(JSON.parse(text));
  } catch {
    return null;
  }
}

/**
 * Чи міряти в цьому браузері: лише справжні користувачі. Автотести (Playwright ставить navigator.webdriver)
 * і сторінки без мережі пропускаємо — вони спотворили б P75 реальних людей.
 */
export function shouldReportWebVitals(env: { webdriver?: boolean; online?: boolean; production: boolean }): boolean {
  return env.production && env.webdriver !== true && env.online !== false;
}

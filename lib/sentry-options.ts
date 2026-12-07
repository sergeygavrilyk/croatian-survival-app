// Моніторинг помилок Sentry (рішення власника 2026-12-07): спільні налаштування для браузера, сервера й edge.
// Чиста логіка без SDK — щоб тестувати через `node --test` і щоб збій Sentry ніколи не ламав навчання.
// Особисті дані не надсилаємо: без email, IP, cookies, заголовків входу, тексту відповідей і query-рядків.

export type SentryEnv = {
  dsn?: string;
  nodeEnv?: string;
  vercelEnv?: string;
};

export type SentryBaseOptions = {
  enabled: boolean;
  dsn: string | undefined;
  environment: string;
  tracesSampleRate: number;
  sendDefaultPii: false;
};

/** Частка запитів із трасуванням: локально — усі, у продакшні — 10 %. */
export const PROD_TRACES_SAMPLE_RATE = 0.1;

/** DSN не задано (CI, чужа копія репозиторію) — Sentry вимкнено, нічого нікуди не надсилається. */
export function sentryBaseOptions(env: SentryEnv): SentryBaseOptions {
  const dsn = env.dsn?.trim() || undefined;
  const isProd = env.nodeEnv === 'production';
  return {
    enabled: Boolean(dsn),
    dsn,
    environment: env.vercelEnv || (isProd ? 'production' : 'development'),
    tracesSampleRate: isProd ? PROD_TRACES_SAMPLE_RATE : 1.0,
    sendDefaultPii: false,
  };
}

const SENSITIVE_HEADERS = new Set(['cookie', 'set-cookie', 'authorization', 'x-forwarded-for', 'x-real-ip']);

type Loose = Record<string, unknown>;

function isObject(v: unknown): v is Loose {
  return typeof v === 'object' && v !== null;
}

/** Адреса без query і hash: у них можуть бути токени (вхід, скидання пароля) чи відповіді. */
export function stripQuery(url: string): string {
  const cut = url.search(/[?#]/);
  return cut === -1 ? url : url.slice(0, cut);
}

/**
 * Прибирає з події Sentry особисте: користувач лишається лише як id (без email, IP, імені),
 * у запиті — без cookies, тіла, query і заголовків входу. Будь-який збій — подію не надсилаємо.
 */
export function scrubEvent<T>(event: T): T | null {
  try {
    if (!isObject(event)) return event;
    const e = event as Loose;
    const user = e.user;
    if (isObject(user)) {
      e.user = typeof user.id === 'string' || typeof user.id === 'number' ? { id: user.id } : undefined;
    }
    const request = e.request;
    if (isObject(request)) {
      delete request.cookies;
      delete request.data;
      delete request.query_string;
      if (typeof request.url === 'string') request.url = stripQuery(request.url);
      const headers = request.headers;
      if (isObject(headers)) {
        for (const key of Object.keys(headers)) {
          if (SENSITIVE_HEADERS.has(key.toLowerCase())) delete headers[key];
        }
      }
    }
    return event;
  } catch {
    return null;
  }
}

/** Сліди перед помилкою (переходи, запити): адреси без query — там бувають токени й id користувача. */
export function scrubBreadcrumb<T>(crumb: T): T | null {
  try {
    if (!isObject(crumb)) return crumb;
    const data = (crumb as Loose).data;
    if (isObject(data)) {
      for (const key of ['url', 'from', 'to']) {
        if (typeof data[key] === 'string') data[key] = stripQuery(data[key] as string);
      }
    }
    return crumb;
  } catch {
    return null;
  }
}

/** Тестова помилка для перевірки (лише не в продакшні): упізнаваний текст для пошуку в Sentry. */
export function sentryTestMessage(nowMs: number): string {
  return `Sentry test error ${new Date(nowMs).toISOString()}`;
}

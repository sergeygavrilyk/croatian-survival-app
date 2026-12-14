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
  traceLifecycle: 'static';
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
    // Режим транзакцій (не «stream», що став типовим у SDK 11): лише в ньому діє beforeSendTransaction,
    // яким прибираємо особисте з трасувань (2026-12-07; SDK попереджав «beforeSendTransaction … ignored»).
    traceLifecycle: 'static',
  };
}

/** Поля трасувань з адресами: лишаємо шлях без query. */
const SPAN_URL_KEYS = ['url', 'http.url', 'url.full', 'http.target', 'url.path'];
/** Поля трасувань лише з query — прибираємо цілком. */
const SPAN_QUERY_KEYS = ['http.query', 'url.query'];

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
    scrubSpanData(isObject(e.contexts) ? e.contexts.trace : undefined);
    if (Array.isArray(e.spans)) for (const span of e.spans) scrubSpanData(span);
    return event;
  } catch {
    return null;
  }
}

/** Дані одного кроку трасування (`span.data`): адреси без query, query-поля прибрано. */
function scrubSpanData(span: unknown): void {
  if (!isObject(span) || !isObject(span.data)) return;
  const data = span.data;
  for (const key of SPAN_URL_KEYS) {
    if (typeof data[key] === 'string') data[key] = stripQuery(data[key] as string);
  }
  for (const key of SPAN_QUERY_KEYS) delete data[key];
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

/** Ознаки збою реєстрації service worker: текст помилки браузера або кадр стеку `ServiceWorkerContainer.register`. */
const SW_REGISTER_TEXT = /Failed to register a ServiceWorker/i;
const SW_REGISTER_FRAME = /ServiceWorkerContainer\.register/;

/** Чи це збій реєстрації service worker (не вдалося завантажити `sw.js`: фільтр мережі, обрив зв'язку тощо). */
export function isServiceWorkerRegistrationFailure(event: unknown): boolean {
  if (!isObject(event) || !isObject(event.exception) || !Array.isArray(event.exception.values)) return false;
  return event.exception.values.some((ex: unknown) => {
    if (!isObject(ex)) return false;
    if (typeof ex.value === 'string' && SW_REGISTER_TEXT.test(ex.value)) return true;
    const frames = isObject(ex.stacktrace) && Array.isArray(ex.stacktrace.frames) ? ex.stacktrace.frames : [];
    return frames.some((f: unknown) => isObject(f) && typeof f.function === 'string' && SW_REGISTER_FRAME.test(f.function));
  });
}

/**
 * Збій реєстрації service worker — не помилка застосунку: навчання працює, лише без офлайну на цьому пристрої.
 * Надсилаємо як попередження (без листів-тривог), з позначкою `cause: sw_register` і одним спільним issue,
 * щоб бачити, скільки людей без офлайну. Інші події — без змін.
 */
export function markServiceWorkerFailure<T>(event: T): T {
  try {
    if (!isServiceWorkerRegistrationFailure(event)) return event;
    const e = event as Loose;
    e.level = 'warning';
    e.fingerprint = ['service-worker-registration-failed'];
    e.tags = { ...(isObject(e.tags) ? e.tags : {}), cause: 'sw_register' };
    return event;
  } catch {
    return event;
  }
}

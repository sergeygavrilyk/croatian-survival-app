/**
 * Заголовки безпеки сайту (next.config.ts → headers()), без залежностей — щоб тестувати через `npm test`.
 *
 * Два рівні CSP:
 * - `Content-Security-Policy` (діє): лише правила, які нічого не ламають, — сайт не можна вбудувати в чужу сторінку,
 *   не можна підмінити `<base>`, не можна вставити `<object>` / `<embed>`, форми відправляються лише на свій сайт;
 * - `Content-Security-Policy-Report-Only` (лише звіт): повний список дозволених джерел (скрипти, Supabase, Sentry,
 *   звук, шрифти). Браузер нічого не блокує, а порушення пише в консоль і, якщо задано Sentry, — у Sentry.
 *   Коли звітів-порушень не буде, повну політику можна зробити діючою (окремим рішенням).
 *
 * Звідки джерела: Supabase — NEXT_PUBLIC_SUPABASE_URL (https + wss для realtime), Sentry — хост із
 * NEXT_PUBLIC_SENTRY_DSN. Озвучення — `/api/tts` (свій сайт), шрифти next/font вбудовуються при збірці.
 */

export type SecurityHeader = { key: string; value: string };

export type SecurityHeaderOptions = {
  supabaseUrl?: string;
  sentryDsn?: string;
  /** `next dev`: React у режимі розробки використовує eval — лише для звіту, щоб не засмічувати консоль. */
  dev?: boolean;
};

/** Діюча CSP: лише правила, що не стосуються скриптів, стилів і запитів, — нічого не ламають. */
export const ENFORCED_CSP = "frame-ancestors 'none'; base-uri 'self'; object-src 'none'; form-action 'self'";

/**
 * Мікрофон — лише свій сайт (вправи на вимову, розпізнавання мовлення в браузері); решта можливостей вимкнена.
 */
export const PERMISSIONS_POLICY = [
  'camera=()',
  'microphone=(self)',
  'geolocation=()',
  'payment=()',
  'usb=()',
  'serial=()',
  'bluetooth=()',
  'midi=()',
  'magnetometer=()',
  'gyroscope=()',
  'accelerometer=()',
  'display-capture=()',
  'browsing-topics=()',
].join(', ');

/** `https://abc.supabase.co/rest` → `https://abc.supabase.co`; не адреса http(s) — null. */
export function originOf(url: string | undefined): string | null {
  if (!url) return null;
  try {
    const u = new URL(url.trim());
    if (u.protocol !== 'https:' && u.protocol !== 'http:') return null;
    return u.origin;
  } catch {
    return null;
  }
}

/** Адреса для WebSocket того самого хоста (Supabase Realtime): https → wss, http → ws. */
export function wsOriginOf(origin: string): string {
  return origin.replace(/^http/, 'ws');
}

/** DSN `https://<key>@<host>/<project>` → частини; інакше null. */
function parseSentryDsn(dsn: string | undefined): { origin: string; key: string; project: string } | null {
  if (!dsn) return null;
  try {
    const u = new URL(dsn.trim());
    const project = u.pathname.replace(/^\/+|\/+$/g, '');
    if (u.protocol !== 'https:' || !u.username || !/^\d+$/.test(project)) return null;
    return { origin: u.origin, key: u.username, project };
  } catch {
    return null;
  }
}

/** Куди браузер надсилає звіти CSP: «security endpoint» Sentry з того самого DSN; без DSN — null. */
export function sentryCspReportUri(dsn: string | undefined): string | null {
  const p = parseSentryDsn(dsn);
  return p ? `${p.origin}/api/${p.project}/security/?sentry_key=${encodeURIComponent(p.key)}` : null;
}

/** Повна політика для режиму «лише звіт». */
export function buildReportOnlyCsp(opts: SecurityHeaderOptions = {}): string {
  const supabase = originOf(opts.supabaseUrl);
  const sentry = parseSentryDsn(opts.sentryDsn);
  const reportUri = sentryCspReportUri(opts.sentryDsn);

  const connect = ["'self'"];
  if (supabase) connect.push(supabase, wsOriginOf(supabase));
  if (sentry) connect.push(sentry.origin);

  const fromSupabase = supabase ? [supabase] : [];
  const script = ["'self'", "'unsafe-inline'"]; // вбудовані скрипти Next.js (дані сторінки) — без nonce
  if (opts.dev) script.push("'unsafe-eval'");

  const directives: [string, string[]][] = [
    ['default-src', ["'self'"]],
    ['script-src', script],
    ['style-src', ["'self'", "'unsafe-inline'"]],
    ['img-src', ["'self'", 'data:', 'blob:', ...fromSupabase]],
    ['font-src', ["'self'", 'data:']],
    ['connect-src', connect],
    ['media-src', ["'self'", 'blob:', ...fromSupabase]],
    ['worker-src', ["'self'", 'blob:']],
    ['manifest-src', ["'self'"]],
    ['frame-src', ["'none'"]],
    ['object-src', ["'none'"]],
    ['base-uri', ["'self'"]],
    ['form-action', ["'self'"]],
    ['frame-ancestors', ["'none'"]],
  ];
  if (reportUri) directives.push(['report-uri', [reportUri]]);
  return directives.map(([name, values]) => `${name} ${values.join(' ')}`).join('; ');
}

/** Усі заголовки для кожної сторінки й файлу сайту. HSTS ставить хостинг (Vercel), тут не дублюємо. */
export function securityHeaders(opts: SecurityHeaderOptions = {}): SecurityHeader[] {
  return [
    { key: 'Content-Security-Policy', value: ENFORCED_CSP },
    { key: 'Content-Security-Policy-Report-Only', value: buildReportOnlyCsp(opts) },
    { key: 'X-Frame-Options', value: 'DENY' },
    { key: 'X-Content-Type-Options', value: 'nosniff' },
    { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
    { key: 'Permissions-Policy', value: PERMISSIONS_POLICY },
  ];
}

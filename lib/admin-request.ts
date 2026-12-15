/**
 * Запити службовим ключем Supabase (utils/supabase/admin.ts): як описати збій для журналу сервера й Sentry.
 * Без БД; тести — admin-request.test.ts.
 *
 * Що НЕ потрапляє в опис: query-рядок (там бувають id користувачів) і текст помилки fetch — для
 * некоректного заголовка він містить саме значення заголовка, тобто ключ.
 */

type RequestLike = string | URL | { url: string; method?: string };

/** «POST /rest/v1/ai_usage_events» — метод і шлях без query й без домену. */
export function adminRequestLabel(input: RequestLike, method?: string): string {
  const raw = typeof input === 'string' ? input : input instanceof URL ? input.href : input.url;
  const m = (method ?? (typeof input === 'object' && !(input instanceof URL) ? input.method : undefined) ?? 'GET').toUpperCase();
  let path: string;
  try {
    path = new URL(raw).pathname;
  } catch {
    path = raw.split('?')[0].split('#')[0];
  }
  return `${m} ${path}`;
}

/** Відповідь бази, яку варто показати в Sentry: будь-яка відмова чи помилка (4xx / 5xx). */
export function isAdminFailureStatus(status: number): boolean {
  return status >= 400;
}

/**
 * Збій ще до відповіді (мережа, заголовок): лише назва помилки й підказка, без її тексту.
 * Некоректний заголовок майже завжди означає пошкоджене значення SUPABASE_SERVICE_ROLE_KEY (пробіл, перенос рядка).
 */
export function adminFetchErrorText(err: unknown): string {
  const name = err instanceof Error ? err.name : 'Error';
  const text = err instanceof Error ? err.message : '';
  if (/header/i.test(text)) return `${name}: некоректне значення заголовка — перевірте SUPABASE_SERVICE_ROLE_KEY (пробіли, перенос рядка)`;
  return `${name}: запит не відправлено (мережа чи налаштування)`;
}

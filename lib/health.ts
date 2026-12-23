/**
 * Чи відповідає база — для монітора доступності (`GET /api/health`). Без залежностей; тести — health.test.ts.
 *
 * Один найлегший запит через REST Supabase відкритим ключем: перший опублікований модуль. Так видно і паузу проєкту,
 * і збій бази, і пошкоджений ключ у налаштуваннях хостингу. Порожня відповідь — теж збій: модулі є завжди.
 */
export const HEALTH_TIMEOUT_MS = 5000;

export type HealthStatus = 'ok' | 'error';

export async function checkDatabase(
  baseUrl: string | undefined,
  anonKey: string | undefined,
  fetchFn: typeof fetch = fetch,
  timeoutMs: number = HEALTH_TIMEOUT_MS,
): Promise<HealthStatus> {
  if (!baseUrl || !anonKey) return 'error';
  try {
    const res = await fetchFn(`${baseUrl.replace(/\/+$/, '')}/rest/v1/modules?select=id&status=eq.PUBLISHED&limit=1`, {
      headers: { apikey: anonKey },
      cache: 'no-store',
      signal: AbortSignal.timeout(timeoutMs),
    });
    if (!res.ok) return 'error';
    const rows: unknown = await res.json();
    return Array.isArray(rows) && rows.length > 0 ? 'ok' : 'error';
  } catch {
    return 'error';
  }
}

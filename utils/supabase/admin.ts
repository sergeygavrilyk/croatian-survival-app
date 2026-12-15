import { createClient as createSupabaseClient, type SupabaseClient } from '@supabase/supabase-js';
import * as Sentry from '@sentry/nextjs';
import { adminFetchErrorText, adminRequestLabel, isAdminFailureStatus } from '@/lib/admin-request';

/**
 * Supabase-клієнт зі службовим ключем (`SUPABASE_SERVICE_ROLE_KEY`): обходить RLS, без сесії користувача.
 * ЛИШЕ сервер. Імпортує тільки `utils/supabase/server-writes.ts` (перевіряє lib/server-writes-guard.test.ts).
 * Ключа немає (локальна розробка без нього) → null.
 *
 * Кожен збій запиту (відмова бази 4xx / 5xx або запит, що не відправився) — у журнал сервера і в Sentry
 * (тег area=server-writes): без цього пошкоджений ключ у Vercel тихо вимикає перевірки, рольову гру й облік AI.
 * В опис не йдуть query-рядок і текст помилки fetch (lib/admin-request.ts).
 */
function report(label: string, detail: string) {
  const message = `Supabase (службовий ключ): ${label} — ${detail}`;
  console.error(message);
  try {
    Sentry.captureMessage(message, { level: 'error', tags: { area: 'server-writes' } });
  } catch {
    /* Sentry не налаштовано — досить журналу сервера */
  }
}

const reportingFetch: typeof fetch = async (input, init) => {
  const label = adminRequestLabel(input as string | URL | Request, init?.method);
  try {
    const res = await fetch(input, init);
    if (isAdminFailureStatus(res.status)) report(label, `HTTP ${res.status}`);
    return res;
  } catch (err) {
    report(label, adminFetchErrorText(err));
    throw err;
  }
};

export function createAdminClient(): SupabaseClient | null {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) return null;
  return createSupabaseClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    global: { fetch: reportingFetch },
  });
}

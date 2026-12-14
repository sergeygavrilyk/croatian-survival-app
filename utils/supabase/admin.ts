import { createClient as createSupabaseClient, type SupabaseClient } from '@supabase/supabase-js';

/**
 * Supabase-клієнт зі службовим ключем (`SUPABASE_SERVICE_ROLE_KEY`): обходить RLS, без сесії користувача.
 * ЛИШЕ сервер. Імпортує тільки `utils/supabase/server-writes.ts` (перевіряє lib/server-writes-guard.test.ts).
 * Ключа немає (локальна розробка без нього) → null.
 */
export function createAdminClient(): SupabaseClient | null {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) return null;
  return createSupabaseClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  });
}

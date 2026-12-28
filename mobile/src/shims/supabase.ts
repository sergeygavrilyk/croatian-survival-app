/**
 * Замість utils/supabase/client.ts і server.ts: один клієнт на застосунок, від імені людини (RLS).
 * Сеанс — у localStorage (на сайті — cookies).
 */
import { Browser } from '@capacitor/browser';
import { createClient as createSupabaseClient, type Session, type SupabaseClient } from '@supabase/supabase-js';
import { googleReturnUrl } from '../deep-link';
import { savedAnswersFetch } from '../saved-answers';

const STORAGE_KEY = 'cs_session';
/** Скільки чекати на оновлення простроченого сеансу, коли мережа начебто є */
const REFRESH_WAIT_MS = 3000;

export function storedSession(): Session | null {
  try {
    const session = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? 'null') as Session | null;
    return session?.user && session.access_token ? session : null;
  } catch {
    return null;
  }
}

/** Без зв'язку supabase-js пробує оновити прострочений сеанс ~25 с, і стільки ж чекав би кожен екран. */
function preferStoredSessionOffline(client: SupabaseClient) {
  const refresh = client.auth.getSession.bind(client.auth);
  type Result = Awaited<ReturnType<typeof refresh>>;
  const stored = () => ({ data: { session: storedSession() }, error: null }) as Result;
  client.auth.getSession = () => {
    if (!navigator.onLine) return Promise.resolve(stored());
    return Promise.race([refresh(), new Promise<Result>((resolve) => setTimeout(() => resolve(stored()), REFRESH_WAIT_MS))]);
  };
}

/** Google не пускає вхід у вбудованому браузері застосунку — відкриваємо системний, назад — за посиланням застосунку. */
function openGoogleInSystemBrowser(client: SupabaseClient) {
  const signIn = client.auth.signInWithOAuth.bind(client.auth);
  client.auth.signInWithOAuth = async (credentials) => {
    const result = await signIn({
      ...credentials,
      options: { ...credentials.options, redirectTo: googleReturnUrl(), skipBrowserRedirect: true },
    });
    if (result.data.url) await Browser.open({ url: result.data.url });
    return result;
  };
}

let client: SupabaseClient | null = null;

export function createClient(): SupabaseClient {
  if (client) return client;
  client = createSupabaseClient(process.env.NEXT_PUBLIC_SUPABASE_URL!, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!, {
    auth: { flowType: 'pkce', detectSessionInUrl: false, persistSession: true, storageKey: STORAGE_KEY },
    global: { fetch: savedAnswersFetch },
  });
  preferStoredSessionOffline(client);
  openGoogleInSystemBrowser(client);
  return client;
}

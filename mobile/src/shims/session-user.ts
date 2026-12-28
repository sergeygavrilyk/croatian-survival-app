/**
 * Замість lib/session-user.ts: хто увійшов — зі збереженого на телефоні сеансу. На сайті підпис токена звіряє сервер
 * (потрібна мережа), а тут права однаково перевіряє база (RLS). Інакше без інтернету застосунок веде на вхід.
 */
import type { SessionUser } from '../../../lib/session-user';
import { storedSession } from './supabase';

/** Для знімків у публічному репозиторії: ім'я замість справжнього (задає збірка в CI) */
const SHOWN_NAME = process.env.MOBILE_SHOWN_NAME;

export async function getSessionUser(): Promise<SessionUser | null> {
  const user = storedSession()?.user;
  if (!user) return null;
  return { id: user.id, email: user.email, user_metadata: SHOWN_NAME ? { full_name: SHOWN_NAME } : user.user_metadata };
}

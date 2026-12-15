/**
 * Хто увійшов — без запиту до Supabase (§97). Лише для сервера: сторінки читання, proxy.ts, /api/tts.
 *
 * `auth.getUser()` щоразу питає сервер входу (~60–70 мс, і так двічі на сторінку). `auth.getClaims()` перевіряє
 * підпис і термін токена на місці: відкритий ключ (ES256) завантажується раз на 10 хвилин на екземпляр сервера.
 * Прострочений токен клієнт Supabase спершу оновлює, підроблений — відхиляє. Якби проєкт повернувся до спільного
 * секрету (HS256), getClaims() сам запитав би сервер, як getUser().
 *
 * Ціна: сеанс, закритий примусово, діє тут до кінця токена (≤ 1 год) — як і в RLS бази. Тому server actions, адмінка,
 * зміна пароля й «Почати з початку» і далі викликають `auth.getUser()`: перелік дозволених файлів —
 * lib/session-user-guard.test.ts.
 */
import type { SupabaseClient } from '@supabase/supabase-js';

export interface SessionUser {
  id: string;
  email: string | undefined;
  user_metadata: Record<string, unknown>;
}

/** Дані токена (підпис уже перевірено) → користувач; гість або чужий вид токена → null. */
export function userFromClaims(claims: Record<string, unknown> | null | undefined): SessionUser | null {
  if (!claims || typeof claims.sub !== 'string' || !claims.sub || claims.role !== 'authenticated') return null;
  const meta = claims.user_metadata;
  return {
    id: claims.sub,
    email: typeof claims.email === 'string' && claims.email ? claims.email : undefined,
    user_metadata: typeof meta === 'object' && meta !== null && !Array.isArray(meta) ? (meta as Record<string, unknown>) : {},
  };
}

export async function getSessionUser(supabase: SupabaseClient): Promise<SessionUser | null> {
  const { data } = await supabase.auth.getClaims();
  return userFromClaims(data?.claims as Record<string, unknown> | undefined);
}

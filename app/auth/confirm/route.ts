import { NextResponse, type NextRequest } from 'next/server';
import type { EmailOtpType } from '@supabase/supabase-js';
import { createClient } from '@/utils/supabase/server';
import { safeNextPath } from '@/lib/auth';

const OTP_TYPES: EmailOtpType[] = ['recovery', 'signup', 'invite', 'magiclink', 'email_change', 'email'];

/**
 * Посилання з листа Supabase (відновлення пароля, підтвердження пошти).
 * Підтримує обидва формати:
 *   ?token_hash=…&type=recovery — працює в будь-якому браузері (рекомендований шаблон листа);
 *   ?code=…                    — стандартний лист Supabase (PKCE), працює в тому ж браузері,
 *                                 де просили лист.
 * Сюди ж повертає вхід через Google (?via=google&code=…; скасовано — ?via=google&error=…).
 * Після успіху — сесія в cookies і перехід на `next` (для пароля — /reset-password).
 */
export async function GET(request: NextRequest) {
  const { searchParams, origin } = request.nextUrl;
  const tokenHash = searchParams.get('token_hash');
  const type = searchParams.get('type') as EmailOtpType | null;
  const code = searchParams.get('code');
  // Лише сторінка цього ж сайту (lib/auth.ts)
  const next = safeNextPath(searchParams.get('next') ?? (type === 'recovery' ? '/reset-password' : '/'), origin);

  const supabase = await createClient();

  if (tokenHash && type && OTP_TYPES.includes(type)) {
    const { error } = await supabase.auth.verifyOtp({ type, token_hash: tokenHash });
    if (!error) return NextResponse.redirect(new URL(next, origin));
    console.error('auth/confirm verifyOtp:', error.message);
  } else if (code) {
    const { error } = await supabase.auth.exchangeCodeForSession(code);
    if (!error) return NextResponse.redirect(new URL(next, origin));
    console.error('auth/confirm exchangeCode:', error.message);
  }

  // Посилання недійсне, застаріле або відкрите в іншому браузері; вхід через Google скасовано чи не вдався
  const fail = new URL('/login', origin);
  fail.searchParams.set('error', searchParams.get('via') === 'google' ? 'google' : 'link');
  return NextResponse.redirect(fail);
}

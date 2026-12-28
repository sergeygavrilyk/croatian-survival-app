'use client';

import { useEffect, useState, useSyncExternalStore } from 'react';
import { useRouter } from 'next/navigation';
import { createClient } from '@/utils/supabase/client';
import { MIN_PASSWORD_LENGTH, authErrorUk, googleRedirectUrl, loginErrorUk, newPasswordProblem } from '@/lib/auth';
import { forgetTodayCopy } from '@/lib/offline-prefetch-client';
import { cn } from '@/lib/ui';
import AuthShell, { AuthField, AuthMessage } from '@/components/AuthShell';
import Hr from '@/components/ui/Hr';
import Button, { buttonClasses } from '@/components/ui/Button';

const noSubscribe = () => () => {};

/** Вхід і реєстрація (DESIGN_SYSTEM §3.4, §8): тексти помилок — українською (lib/auth.ts). */
export default function LoginPage() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [isSignUp, setIsSignUp] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [notice, setNotice] = useState<string | null>(null);
  const router = useRouter();
  const [supabase] = useState(() => createClient());

  // Сеанс закінчився сам (без «Вийти»), а телефон спільний — чужу «Сьогодні» наступній людині не показуємо
  useEffect(() => void forgetTodayCopy(), []);

  // Повернення з недійсного посилання з листа чи незавершеного входу через Google (/auth/confirm → /login?error=…).
  // Адресу читаємо лише в браузері (на сервері — null), повідомлення ховаємо після першої дії користувача.
  const returnedWith = useSyncExternalStore(
    noSubscribe,
    () => new URLSearchParams(window.location.search).get('error'),
    () => null,
  );
  const [linkErrorSeen, setLinkErrorSeen] = useState(false);
  const shownError = error ?? (linkErrorSeen ? null : loginErrorUk(returnedWith));

  const switchMode = (signUp: boolean) => {
    setIsSignUp(signUp);
    setLinkErrorSeen(true);
    setError(null);
    setNotice(null);
  };

  const handleAuth = async (e: React.FormEvent) => {
    e.preventDefault();
    setLinkErrorSeen(true);
    setError(null);
    setNotice(null);
    if (isSignUp) {
      const problem = newPasswordProblem(password);
      if (problem) {
        setError(problem);
        return;
      }
    }
    setLoading(true);
    try {
      if (isSignUp) {
        const { data, error } = await supabase.auth.signUp({ email, password });
        if (error) throw error;
        // Якщо в Supabase увімкнено підтвердження пошти, сесії ще немає — спершу лист
        if (!data.session) {
          setNotice('Майже готово! Ми надіслали лист — відкрийте посилання з нього, щоб підтвердити пошту.');
          return;
        }
        router.push('/lessons');
      } else {
        const { error } = await supabase.auth.signInWithPassword({ email, password });
        if (error) throw error;
        router.push('/');
      }
    } catch (err) {
      setError(authErrorUk(err instanceof Error ? err.message : String(err)));
    } finally {
      setLoading(false);
    }
  };

  /** Google → Supabase → /auth/confirm?via=google. Новій людині акаунт створюється сам, тож кнопка одна для входу й реєстрації. */
  const handleGoogle = async () => {
    setLinkErrorSeen(true);
    setNotice(null);
    setError(navigator.onLine ? null : authErrorUk('network'));
    if (!navigator.onLine) return;
    const { error } = await supabase.auth.signInWithOAuth({
      provider: 'google',
      options: { redirectTo: googleRedirectUrl(window.location.origin), queryParams: { prompt: 'select_account' } },
    });
    if (error) setError(authErrorUk(error.message));
  };

  const handleResetPassword = async () => {
    setLinkErrorSeen(true);
    setNotice(null);
    if (!email) {
      setError('Введіть ваш email — надішлемо на нього лист для нового пароля.');
      return;
    }
    setError(null);
    const { error } = await supabase.auth.resetPasswordForEmail(email, {
      // Посилання з листа веде на /auth/confirm, а звідти — на сторінку нового пароля
      redirectTo: `${window.location.origin}/auth/confirm?next=/reset-password`,
    });
    if (error) setError(authErrorUk(error.message));
    else setNotice('Лист надіслано. Відкрийте посилання з нього на цьому ж пристрої.');
  };

  return (
    <AuthShell
      title={isSignUp ? 'Почнімо!' : 'Раді вас бачити!'}
      subtitle={
        <>
          Кава, робота, нові друзі – усе починається з «<Hr>Bok!</Hr>»
        </>
      }
    >
      <div role="group" aria-label="Вхід чи реєстрація" className="grid grid-cols-2 gap-1 rounded-control bg-surface-muted p-1">
        {([
          [false, 'Вхід'],
          [true, 'Реєстрація'],
        ] as const).map(([signUp, label]) => (
          <button
            key={label}
            type="button"
            aria-pressed={isSignUp === signUp}
            onClick={() => switchMode(signUp)}
            className={cn(
              'flex min-h-11 items-center justify-center rounded-control font-heading text-label transition-colors duration-150',
              isSignUp === signUp ? 'bg-surface text-primary-ink shadow-sm' : 'text-ink-muted hover:text-ink',
            )}
          >
            {label}
          </button>
        ))}
      </div>

      {/* Вигляд — з правил Google: біла (знак «G» — лише на білому, 20 px, без змін), рамка #747775, текст #1F1F1F.
          public/icons/google-g.png — з офіційного архіву signin-assets.zip */}
      <button
        type="button"
        onClick={() => void handleGoogle()}
        className="flex min-h-12 w-full items-center justify-center gap-2.5 rounded-control border border-[#747775] bg-white px-5 font-heading text-label text-[#1f1f1f] transition-shadow duration-150 hover:shadow-md active:scale-[0.98]"
      >
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src="/icons/google-g.png" width={20} height={20} alt="" className="size-5 shrink-0" />
        Продовжити з Google
      </button>
      <div className="flex items-center gap-3" aria-hidden="true">
        <span className="h-px flex-1 bg-line-strong" />
        <span className="text-label font-normal text-ink-muted">або з email</span>
        <span className="h-px flex-1 bg-line-strong" />
      </div>

      <form onSubmit={handleAuth} className="flex flex-col gap-4">
        <AuthField
          id="email"
          label="Email"
          type="email"
          autoComplete="email"
          inputMode="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          required
          placeholder="ваша@пошта.com"
        />

        <div className="flex flex-col gap-1">
          <AuthField
            id="password"
            label="Пароль"
            type="password"
            autoComplete={isSignUp ? 'new-password' : 'current-password'}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
            minLength={isSignUp ? MIN_PASSWORD_LENGTH : undefined}
            hint={isSignUp ? `Щонайменше ${MIN_PASSWORD_LENGTH} символів` : undefined}
          />
          {!isSignUp && (
            <button type="button" onClick={() => void handleResetPassword()} className={buttonClasses('tertiary', 'sm', 'self-end px-2')}>
              Забули пароль?
            </button>
          )}
        </div>

        {shownError && <AuthMessage kind="error">{shownError}</AuthMessage>}
        {notice && <AuthMessage kind="ok">{notice}</AuthMessage>}

        <Button type="submit" block loading={loading}>
          {loading ? 'Зачекайте…' : isSignUp ? 'Створити акаунт' : 'Увійти'}
        </Button>
      </form>
    </AuthShell>
  );
}

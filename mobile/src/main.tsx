/**
 * Застосунок для телефона (проба): ті самі сторінки й компоненти, що й на сайті, але без сервера Next.js.
 * Сторінка сайту — звичайна функція, що повертає екран; усе серверне підмінюють файли src/shims (vite.config.ts).
 */
import { App } from '@capacitor/app';
import { useEffect, useState, type ReactNode } from 'react';
import { createRoot } from 'react-dom/client';
import AnalyticsSession from '@/components/AnalyticsSession';
import AppShell from '@/components/AppShell';
import MotionProvider from '@/components/MotionProvider';
import OfflineSync from '@/components/OfflineSync';
import { UID_COOKIE } from '@/lib/offline-queue';
import { getSessionUser } from '@/lib/session-user';
import { signInCode } from './deep-link';
import './mobile.css';
import { Redirect, navigate, useNavigationVersion, usePathname } from './shims/router';
import { createClient } from './shims/supabase';

const SCREENS: { path: RegExp; open: (id: string) => Promise<ReactNode> }[] = [
  { path: /^\/$/, open: async () => (await import('@/app/page')).default() },
  {
    path: /^\/login$/,
    open: async () => {
      const { default: LoginPage } = await import('@/app/login/page');
      return <LoginPage />;
    },
  },
  {
    path: /^\/trainer$/,
    open: async () => {
      const { default: TrainerPage } = await import('@/app/trainer/page');
      return <TrainerPage />;
    },
  },
  {
    path: /^\/lesson\/([^/]+)$/,
    open: async (id) => (await import('@/app/(main)/lesson/[id]/page')).default({ params: Promise.resolve({ id }) }),
  },
];

/** Те, що на сайті робить proxy.ts: без входу — на /login; чия офлайн-черга на телефоні. */
async function checkAccess(path: string) {
  const user = await getSessionUser(createClient());
  document.cookie = user ? `${UID_COOKIE}=${user.id}; path=/; samesite=lax; max-age=34560000` : `${UID_COOKIE}=; path=/; max-age=0`;
  if (!user && path !== '/login') throw new Redirect('/login');
  if (user && path === '/login') throw new Redirect('/');
}

async function openScreen(path: string): Promise<ReactNode> {
  await checkAccess(path);
  for (const screen of SCREENS) {
    const match = screen.path.exec(path);
    if (match) return screen.open(match[1] ?? '');
  }
  return <Message>Цього екрана в пробі ще немає.</Message>;
}

function Message({ children }: { children: ReactNode }) {
  return (
    <div className="mx-auto flex min-h-screen max-w-md flex-col justify-center px-4 text-center text-body text-ink-muted" role="status">
      {children}
    </div>
  );
}

function Screen() {
  const path = usePathname();
  const version = useNavigationVersion();
  const [shown, setShown] = useState<{ path: string; node: ReactNode } | null>(null);

  useEffect(() => {
    let current = true;
    openScreen(path)
      .then((node) => {
        if (current) setShown({ path, node });
      })
      .catch((error: unknown) => {
        if (!current) return;
        if (error instanceof Redirect) return navigate(error.to, { replace: true });
        console.error('Екран не відкрився:', error);
        setShown({ path, node: <Message>Не вдалося відкрити екран. Перевірте інтернет і спробуйте ще раз.</Message> });
      });
    return () => {
      current = false;
    };
  }, [path, version]);

  if (!shown) return <Message>Завантаження…</Message>;
  return <div key={shown.path}>{shown.node}</div>;
}

async function openLink(link: string) {
  const code = signInCode(link);
  if (code === undefined) return;
  const failed = !code || (await createClient().auth.exchangeCodeForSession(code)).error;
  // Як і на сайті — сторінка з нуля: відкритий екран входу після натискання «Google» помилку вже не показує
  window.location.replace(failed ? '/login?error=google' : '/');
}

void App.addListener('appUrlOpen', ({ url }) => void openLink(url));
void App.getLaunchUrl().then((launch) => launch && openLink(launch.url));
void App.addListener('backButton', ({ canGoBack }) => {
  if (canGoBack) window.history.back();
  else void App.minimizeApp();
});

createRoot(document.getElementById('root')!).render(
  <>
    <AnalyticsSession />
    <MotionProvider>
      <AppShell>
        <Screen />
      </AppShell>
    </MotionProvider>
    <OfflineSync />
  </>,
);

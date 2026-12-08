'use client';

// Несподівана помилка на будь-якій сторінці під кореневим макетом: людська сторінка українською
// з повтором і шляхом на головну (docs/DESIGN_SYSTEM.md §11). Нижня навігація лишається.
// Помилку надсилаємо в Sentry (як app/global-error.tsx); збій Sentry не заважає показу.
import * as Sentry from '@sentry/nextjs';
import { Home } from 'lucide-react';
import { useRouter } from 'next/navigation';
import { startTransition, useEffect, useSyncExternalStore } from 'react';
import Button from '@/components/ui/Button';
import ErrorState from '@/components/ui/ErrorState';
import { errorPageCopy } from '@/lib/error-page';

function subscribeOnline(onChange: () => void): () => void {
  window.addEventListener('online', onChange);
  window.addEventListener('offline', onChange);
  return () => {
    window.removeEventListener('online', onChange);
    window.removeEventListener('offline', onChange);
  };
}

export default function ErrorPage({ error, reset }: { error: Error & { digest?: string }; reset: () => void }) {
  const router = useRouter();
  // На сервері вважаємо «є мережа» — без розбіжності під час гідрації; у браузері — справжній стан
  const online = useSyncExternalStore(subscribeOnline, () => navigator.onLine, () => true);

  useEffect(() => {
    try {
      Sentry.captureException(error);
    } catch {
      // моніторинг ніколи не ламає застосунок
    }
  }, [error]);

  // Повтор: оновити дані сервера й перемалювати сторінку (помилка могла статися в Server Component)
  const retry = () => {
    startTransition(() => {
      router.refresh();
      reset();
    });
  };

  const copy = errorPageCopy(online);

  return (
    <main className="flex min-h-[80dvh] flex-col items-center justify-center pb-28">
      <ErrorState headingAs="h1" title={copy.title} text={copy.text} onRetry={retry} className="pb-4" />
      <Button href="/" variant="tertiary">
        <Home className="size-4" aria-hidden="true" />
        На головну
      </Button>
    </main>
  );
}

'use client';

// Остання лінія захисту: помилка в кореневому макеті. Надсилаємо її в Sentry (рішення власника 2026-12-07)
// і показуємо людську сторінку з повтором (docs/DESIGN_SYSTEM.md §11). Збій Sentry не заважає показу.
import * as Sentry from '@sentry/nextjs';
import { useEffect } from 'react';
import ErrorState from '@/components/ui/ErrorState';
import './globals.css';

export default function GlobalError({ error }: { error: Error & { digest?: string } }) {
  useEffect(() => {
    try {
      Sentry.captureException(error);
    } catch {
      // моніторинг ніколи не ламає застосунок
    }
  }, [error]);

  return (
    <html lang="uk">
      <body className="font-sans bg-canvas text-ink antialiased">
        <main className="flex min-h-dvh items-center justify-center">
          <ErrorState
            title="Щось пішло не так"
            text="Ваш прогрес збережено. Спробуйте відкрити сторінку ще раз."
            onRetry={() => window.location.reload()}
          />
        </main>
      </body>
    </html>
  );
}

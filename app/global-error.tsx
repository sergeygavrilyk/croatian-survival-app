'use client';

// Остання лінія захисту: помилка в кореневому макеті. Надсилаємо її в Sentry (рішення власника 2026-12-07)
// і показуємо людську сторінку з повтором (docs/DESIGN_SYSTEM.md §11). Збій Sentry не заважає показу.
import { useEffect } from 'react';
import ErrorState from '@/components/ui/ErrorState';
import { GLOBAL_ERROR_COPY } from '@/lib/error-page';
import { reportError } from '@/lib/sentry-lazy';
import './globals.css';

export default function GlobalError({ error }: { error: Error & { digest?: string } }) {
  useEffect(() => {
    reportError(error);
  }, [error]);

  return (
    <html lang="uk">
      <body className="font-sans bg-canvas text-ink antialiased">
        <main className="flex min-h-dvh items-center justify-center">
          <ErrorState
            headingAs="h1"
            title={GLOBAL_ERROR_COPY.title}
            text={GLOBAL_ERROR_COPY.text}
            onRetry={() => window.location.reload()}
          />
        </main>
      </body>
    </html>
  );
}

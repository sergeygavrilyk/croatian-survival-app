// Sentry у браузері (рішення власника 2026-12-07). Завантажує лише lib/sentry-lazy.ts через import(): статичний імпорт
// повернув би ~70 КБ у кожну сторінку (перевіряє lib/sentry-lazy-guard.test.ts).
// Налаштування й очищення особистих даних — lib/sentry-options.ts; Session Replay не вмикаємо (приватність).
import { browserTracingIntegration, captureException, captureRouterTransitionStart, init } from '@sentry/nextjs';
import { markServiceWorkerFailure, scrubBreadcrumb, scrubEvent, sentryBaseOptions } from '@/lib/sentry-options';

export { captureException, captureRouterTransitionStart };

export function startSentry(): void {
  init({
    ...sentryBaseOptions({
      dsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
      nodeEnv: process.env.NODE_ENV,
      vercelEnv: process.env.NEXT_PUBLIC_VERCEL_ENV,
    }),
    // SDK стартує після відкриття сторінки, тож його замір цього відкриття був би хибним; переходи далі — міряє.
    // Швидкість відкриття у справжніх людей — подія web_vital (components/WebVitals.tsx)
    integrations: [browserTracingIntegration({ instrumentPageLoad: false })],
    // Збій реєстрації service worker — попередження (lib/sentry-options.ts)
    beforeSend: (event) => scrubEvent(markServiceWorkerFailure(event)),
    beforeSendTransaction: (event) => scrubEvent(event),
    beforeBreadcrumb: (crumb) => scrubBreadcrumb(crumb),
  });
}

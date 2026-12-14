// Sentry у браузері (рішення власника 2026-12-07). Без NEXT_PUBLIC_SENTRY_DSN — вимкнено.
// Налаштування й очищення особистих даних — lib/sentry-options.ts; Session Replay не вмикаємо (приватність).
import * as Sentry from '@sentry/nextjs';
import { markServiceWorkerFailure, scrubBreadcrumb, scrubEvent, sentryBaseOptions } from '@/lib/sentry-options';

Sentry.init({
  ...sentryBaseOptions({
    dsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
    nodeEnv: process.env.NODE_ENV,
    vercelEnv: process.env.NEXT_PUBLIC_VERCEL_ENV,
  }),
  // Збій реєстрації service worker — попередження (lib/sentry-options.ts)
  beforeSend: (event) => scrubEvent(markServiceWorkerFailure(event)),
  beforeSendTransaction: (event) => scrubEvent(event),
  beforeBreadcrumb: (crumb) => scrubBreadcrumb(crumb),
});

export const onRouterTransitionStart = Sentry.captureRouterTransitionStart;

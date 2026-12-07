// Sentry на сервері (Node.js) (рішення власника 2026-12-07). Без NEXT_PUBLIC_SENTRY_DSN — вимкнено.
// Підключає instrumentation.ts; налаштування й очищення особистих даних — lib/sentry-options.ts.
import * as Sentry from '@sentry/nextjs';
import { scrubBreadcrumb, scrubEvent, sentryBaseOptions } from '@/lib/sentry-options';

Sentry.init({
  ...sentryBaseOptions({
    dsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
    nodeEnv: process.env.NODE_ENV,
    vercelEnv: process.env.VERCEL_ENV,
  }),
  beforeSend: (event) => scrubEvent(event),
  beforeSendTransaction: (event) => scrubEvent(event),
  beforeBreadcrumb: (crumb) => scrubBreadcrumb(crumb),
});

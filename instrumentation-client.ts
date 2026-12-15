// Sentry у браузері (рішення власника 2026-12-07). Код SDK завантажується після відкриття сторінки, а помилки до того
// складаються в чергу (lib/sentry-lazy.ts). Без NEXT_PUBLIC_SENTRY_DSN — вимкнено.
import { startSentryLater, trackRouterTransition } from '@/lib/sentry-lazy';

startSentryLater();

export const onRouterTransitionStart = trackRouterTransition;

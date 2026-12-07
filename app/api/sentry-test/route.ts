// Перевірка Sentry (рішення власника 2026-12-07): лише локально (`npm run dev`), у продакшні — 404.
// Відкрийте http://localhost:3000/api/sentry-test — помилка «Sentry test error …» має з'явитися в Sentry → Issues.
import { sentryTestMessage } from '@/lib/sentry-options';

export const dynamic = 'force-dynamic';

export function GET() {
  if (process.env.NODE_ENV === 'production') {
    return new Response('Not found', { status: 404 });
  }
  throw new Error(sentryTestMessage(Date.now()));
}

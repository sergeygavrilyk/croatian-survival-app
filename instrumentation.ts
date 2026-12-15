// Next.js підключає Sentry для сервера й edge під час старту (рішення власника 2026-12-07).
// onRequestError — помилки Server Components, server actions і маршрутів API.
import * as Sentry from '@sentry/nextjs';

export async function register() {
  if (process.env.NEXT_RUNTIME === 'nodejs') {
    await import('./sentry.server.config');
    // Збірка без постійного ключа: після наступного оновлення відкриті сторінки не зможуть зберегти прогрес
    // (lib/server-action-key.ts). Збірку не зупиняємо, але мовчати не можна.
    if (process.env.VERCEL_ENV === 'production' && process.env.SERVER_ACTION_KEY !== 'fixed') {
      Sentry.captureMessage('Server action key is random: pages opened before the next deployment will fail to save', 'warning');
    }
  }
  if (process.env.NEXT_RUNTIME === 'edge') {
    await import('./sentry.edge.config');
  }
}

export const onRequestError = Sentry.captureRequestError;

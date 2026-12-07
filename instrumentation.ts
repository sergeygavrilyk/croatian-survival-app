// Next.js підключає Sentry для сервера й edge під час старту (рішення власника 2026-12-07).
// onRequestError — помилки Server Components, server actions і маршрутів API.
import * as Sentry from '@sentry/nextjs';

export async function register() {
  if (process.env.NEXT_RUNTIME === 'nodejs') {
    await import('./sentry.server.config');
  }
  if (process.env.NEXT_RUNTIME === 'edge') {
    await import('./sentry.edge.config');
  }
}

export const onRequestError = Sentry.captureRequestError;

import { lazy, type ComponentType } from 'react';
import { reportError } from '@/lib/sentry-lazy';

/**
 * Частина екрана окремим файлом (межа ваги сторінки, lib/js-budget.ts). Файл не завантажився — немає мережі або сайт
 * оновився й старого файлу вже немає — `Fallback` замість сторінки помилки. Лише так: `lazy()` напряму не викликаємо
 * (стереже lib/keep-answers-guard.test.ts).
 */
export function lazyOr<P>(load: () => Promise<{ default: ComponentType<P> }>, Fallback: ComponentType<P>) {
  return lazy(() =>
    load().catch((error: unknown) => {
      reportError(error);
      return { default: Fallback };
    }),
  );
}

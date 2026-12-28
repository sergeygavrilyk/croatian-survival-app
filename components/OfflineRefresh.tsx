'use client';

import { useEffect } from 'react';

/** Номер збірки (next.config.ts → env): інший, ніж запам'ятований, — застосунок оновився. */
const BUILD_ID = process.env.NEXT_PUBLIC_BUILD_ID ?? '';
/** Почекати, поки сторінка відкриється: оновлення не має гальмувати навчання. */
const START_DELAY_MS = 8000;

/**
 * Після оновлення застосунку тихо оновити збережені для офлайну сторінки (§76). Нічого не показує; у кореневому
 * layout. Сама робота — lib/offline-refresh-client.ts, завантажується лише тоді, коли потрібна.
 */
export default function OfflineRefresh() {
  useEffect(() => {
    let cancelled = false;
    const timer = window.setTimeout(() => {
      import('@/lib/offline-refresh-client')
        .then((m) => m.refreshAfterUpdate(BUILD_ID, () => cancelled))
        .catch(() => {}); // мережа пропала — спробуємо наступного разу
    }, START_DELAY_MS);
    return () => {
      cancelled = true;
      window.clearTimeout(timer);
    };
  }, []);

  return null;
}

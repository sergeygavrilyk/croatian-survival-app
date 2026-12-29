'use client';

import { useEffect } from 'react';

/**
 * Відправка офлайн-черги й друга копія прогресу — lib/offline-sync-client.ts. Нічого не малює; код — окремим файлом
 * одразу після відкриття сторінки. Файл не прийшов (немає мережі, а його ще не збережено) — ще раз, щойно мережа є.
 */
export default function OfflineSync() {
  useEffect(() => {
    let stop: (() => void) | undefined;
    let left = false;
    const load = () => {
      import('@/lib/offline-sync-client')
        .then((m) => {
          window.removeEventListener('online', load);
          if (!left) stop ??= m.startOfflineSync();
        })
        .catch(() => {});
    };
    window.addEventListener('online', load);
    load();
    return () => {
      left = true;
      window.removeEventListener('online', load);
      stop?.();
    };
  }, []);

  return null;
}

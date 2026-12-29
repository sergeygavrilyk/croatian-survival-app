'use client';

import { useSyncExternalStore } from 'react';
import { MASCOT_STORAGE_KEY, readStoredMascot, type MascotKind } from '@/lib/mascot-scenes';

// Сховище заблоковано в браузері → кидає вже саме звернення до window.localStorage, тож ловимо тут: вхід і 404 мають відкритися
const readHere = (): MascotKind | null => {
  try {
    return readStoredMascot(window.localStorage);
  } catch {
    return null;
  }
};

const subscribe = (onChange: () => void) => {
  const handler = (e: StorageEvent) => {
    if (e.key === MASCOT_STORAGE_KEY) onChange();
  };
  window.addEventListener('storage', handler);
  return () => window.removeEventListener('storage', handler);
};

/** Вибір талісмана, збережений у цьому браузері (для екранів, що працюють офлайн); на сервері — null. */
export function useStoredMascot(): MascotKind | null {
  return useSyncExternalStore(
    subscribe,
    readHere,
    () => null,
  );
}

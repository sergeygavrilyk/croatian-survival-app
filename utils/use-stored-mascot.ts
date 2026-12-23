'use client';

import { useSyncExternalStore } from 'react';
import { MASCOT_STORAGE_KEY, readStoredMascot, type MascotKind } from '@/lib/mascot';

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
    () => readStoredMascot(typeof window === 'undefined' ? null : window.localStorage),
    () => null,
  );
}

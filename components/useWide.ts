'use client';

import { useSyncExternalStore } from 'react';
import { WIDE_QUERY } from '@/lib/wide';

function subscribe(onChange: () => void): () => void {
  const media = window.matchMedia(WIDE_QUERY);
  media.addEventListener('change', onChange);
  return () => media.removeEventListener('change', onChange);
}

/**
 * Чи є місце на дві колонки (lib/wide.ts). На сервері — «ні», тож розкладку робимо класами `wide:`, а цей хук — лише для
 * того, чого CSS не вміє: відкрити перший рядок самому, картка поруч замість панелі поверх сторінки.
 */
export function useWide(): boolean {
  return useSyncExternalStore(subscribe, () => window.matchMedia(WIDE_QUERY).matches, () => false);
}

'use client';

import { useSyncExternalStore } from 'react';

/** Менше — це панелі браузера, а не клавіатура */
const KEYBOARD_MIN_PX = 120;

function subscribe(onChange: () => void): () => void {
  const vv = window.visualViewport;
  vv?.addEventListener('resize', onChange);
  vv?.addEventListener('scroll', onChange);
  return () => {
    vv?.removeEventListener('resize', onChange);
    vv?.removeEventListener('scroll', onChange);
  };
}

function inset(): number {
  const vv = window.visualViewport;
  if (!vv || vv.scale > 1.01) return 0; // сторінку збільшили пальцями — панель не чіпаємо
  const covered = Math.round(window.innerHeight - vv.height - vv.offsetTop);
  return covered >= KEYBOARD_MIN_PX ? covered : 0;
}

/** Скільки пікселів знизу закрила екранна клавіатура; 0 — її немає. */
export function useKeyboardInset(): number {
  return useSyncExternalStore(subscribe, inset, () => 0);
}

'use client';

import { useEffect, useRef } from 'react';
import { choiceKeyIndex } from '@/lib/choices';

/**
 * Відповідь клавіатурою: 1–9 — варіант, Enter — `onEnter` (якщо є). У полі введення й поверх відкритої панелі не діє;
 * Enter на кнопці чи посиланні лишаємо браузеру (крім уже вибраного варіанта — role="radio").
 */
export function useChoiceKeys({
  count,
  enabled = true,
  onPick,
  onEnter,
}: {
  count: number;
  enabled?: boolean;
  onPick: (index: number) => void;
  onEnter?: () => void;
}) {
  // завжди діє остання версія обробників — без повторного підписування
  const handlers = useRef({ onPick, onEnter });
  useEffect(() => {
    handlers.current = { onPick, onEnter };
  });
  useEffect(() => {
    if (!enabled) return;
    const onKeyDown = (e: KeyboardEvent) => {
      const el = e.target instanceof HTMLElement ? e.target : null;
      if (el?.closest('input, textarea, select, [contenteditable="true"]') || document.querySelector('[aria-modal="true"]')) return;
      const index = choiceKeyIndex(e, count);
      if (index !== null) {
        e.preventDefault();
        handlers.current.onPick(index);
      } else if (e.key === 'Enter' && !e.repeat && handlers.current.onEnter && !el?.closest('button:not([aria-checked="true"]), a[href], summary')) {
        e.preventDefault();
        handlers.current.onEnter();
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [count, enabled]);
}

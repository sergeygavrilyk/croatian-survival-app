'use client';

import { useEffect, useId, useRef } from 'react';
import { X } from 'lucide-react';
import IconButton from './IconButton';

const FOCUSABLE = 'button:not([disabled]), a[href], input:not([disabled]), select, textarea, [tabindex]:not([tabindex="-1"])';

/**
 * Панель знизу для вибору (рівень у тренажері, фільтри словника): затемнення, назва, «×».
 * Закривають «×», Escape і дотик повз панель. Фокус — у панелі, після закриття повертається туди, де був (§98).
 */
export default function Sheet({
  title,
  onClose,
  bottom = 0,
  children,
}: {
  title: string;
  onClose: () => void;
  /** Скільки пікселів знизу закрила клавіатура (utils/use-keyboard-inset.ts) — панель стоїть над нею */
  bottom?: number;
  children: React.ReactNode;
}) {
  const titleId = useId();
  const panelRef = useRef<HTMLDivElement>(null);
  const closeRef = useRef(onClose);
  useEffect(() => {
    closeRef.current = onClose;
  });

  useEffect(() => {
    const opener = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    const panel = panelRef.current;
    panel?.focus();
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') closeRef.current();
      if (e.key !== 'Tab' || !panel) return;
      const items = [...panel.querySelectorAll<HTMLElement>(FOCUSABLE)];
      const edge = e.shiftKey ? items[0] : items[items.length - 1];
      if (document.activeElement === edge || document.activeElement === panel) {
        e.preventDefault();
        (e.shiftKey ? items[items.length - 1] : items[0])?.focus();
      }
    };
    window.addEventListener('keydown', onKey);
    return () => {
      window.removeEventListener('keydown', onKey);
      opener?.focus();
    };
  }, []);

  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center" style={bottom > 0 ? { bottom } : undefined}>
      <div aria-hidden="true" onClick={onClose} className="absolute inset-0 bg-ink/40" />
      <div
        ref={panelRef}
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        tabIndex={-1}
        className="relative flex max-h-[min(85dvh,100%)] w-full max-w-2xl animate-fade-in-up flex-col gap-4 overflow-y-auto rounded-t-hero bg-surface p-5 pb-[calc(1.25rem+env(safe-area-inset-bottom))] shadow-md outline-none"
      >
        <div className="flex items-center justify-between gap-3">
          <h2 id={titleId} className="font-heading text-h2">
            {title}
          </h2>
          <IconButton label="Закрити" onClick={onClose} className="-mr-2">
            <X className="size-5" aria-hidden="true" />
          </IconButton>
        </div>
        {children}
      </div>
    </div>
  );
}

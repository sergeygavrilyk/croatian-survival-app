'use client';

import { createContext, useContext } from 'react';
import { createPortal } from 'react-dom';
import { useKeyboardInset } from '@/utils/use-keyboard-inset';
import { cn } from '@/lib/ui';

/** Місце для кнопок унизу екрана: елемент, null — ще не намальовано, undefined — такого місця на сторінці немає. */
export const ActionSlot = createContext<HTMLElement | null | undefined>(undefined);

/**
 * Кнопки вправи. В уроці — закріплена панель унизу, тож «Перевірити» і «Далі» завжди на тому самому місці;
 * там, де панелі немає, — просто під вправою. Головна кнопка — останньою.
 */
export default function ActionBar({ children }: { children: React.ReactNode }) {
  const slot = useContext(ActionSlot);
  if (slot === undefined) return <div className="flex flex-col gap-2">{children}</div>;
  return slot && createPortal(children, slot);
}

/** Сама панель. Порожня — її не видно (схована, доки немає кнопок: зворотне правило ламає iPhone — lib/css-has-guard.test.ts); клавіатура відкрита — стоїть над нею, без другорядних кнопок (`KEYBOARD_HIDDEN`). */
export function ActionFooter({ slotRef, fixed, className }: { slotRef: (el: HTMLElement | null) => void; fixed?: boolean; className: string }) {
  const keyboard = useKeyboardInset();
  return (
    <footer
      data-keyboard={keyboard > 0 || undefined}
      style={keyboard > 0 ? { bottom: keyboard } : undefined}
      className={cn(
        'group/bar z-10 border-t border-line bg-canvas pt-3 pb-[calc(0.75rem+env(safe-area-inset-bottom))] hidden has-[>div>*]:block data-keyboard:pb-3',
        fixed ? 'fixed inset-x-0 bottom-0' : 'sticky bottom-0',
      )}
    >
      <div ref={slotRef} className={cn('mx-auto flex flex-col gap-2', className)} />
    </footer>
  );
}

export const KEYBOARD_HIDDEN = 'group-data-keyboard/bar:hidden';

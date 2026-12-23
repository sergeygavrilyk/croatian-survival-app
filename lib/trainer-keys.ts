/**
 * Клавіші тренажера на комп'ютері (docs/DESIGN_SYSTEM.md §9.1): ← «Не знаю», → «Знаю», пробіл — переклад.
 * Логіка без браузера; тести — lib/trainer-keys.test.ts.
 */
export type TrainerKeyAction = 'unknown' | 'known' | 'flip';

export interface TrainerKeyEvent {
  key: string;
  /** Клавішу тримають: одне натискання — одна відповідь */
  repeat?: boolean;
  altKey?: boolean;
  ctrlKey?: boolean;
  metaKey?: boolean;
  shiftKey?: boolean;
  defaultPrevented?: boolean;
}

/**
 * `focus` — що у фокусі: у полі введення клавіші належать полю, а пробіл на кнопці чи посиланні — самій кнопці
 * (інакше 🔊 з клавіатури перевертала б картку). Alt + ← — «Назад» браузера, його не чіпаємо.
 */
export function trainerKeyAction(e: TrainerKeyEvent, focus: 'field' | 'control' | 'page'): TrainerKeyAction | null {
  if (e.repeat || e.defaultPrevented || e.altKey || e.ctrlKey || e.metaKey || e.shiftKey || focus === 'field') return null;
  if (e.key === 'ArrowLeft') return 'unknown';
  if (e.key === 'ArrowRight') return 'known';
  if (e.key === ' ' && focus === 'page') return 'flip';
  return null;
}

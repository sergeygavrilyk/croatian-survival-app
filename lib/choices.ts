/**
 * Варіанти відповіді на великому екрані (docs/DESIGN_SYSTEM.md §13): клавіші 1–9 і короткі варіанти у два стовпчики.
 * Чиста логіка; тести — lib/choices.test.ts. Вигляд — components/ui/ChoiceKeys.tsx, слухач — utils/use-choice-keys.ts.
 */

/** Довший варіант переноситься на другий рядок у половині колонки 632 px (номер, поля й іконка відповіді) */
export const COMPACT_CHOICE_CHARS = 20;

/** Чи ставити варіанти у два стовпчики: парна кількість (без порожнього місця) і всі короткі. */
export function compactChoices(labels: readonly string[]): boolean {
  return labels.length >= 2 && labels.length % 2 === 0 && labels.every((l) => l.length <= COMPACT_CHOICE_CHARS);
}

export interface ChoiceKeyEvent {
  key: string;
  ctrlKey?: boolean;
  altKey?: boolean;
  metaKey?: boolean;
  repeat?: boolean;
}

/** Клавіша «1» … «9» → номер варіанта з 0; інша, із Ctrl / Alt / ⌘, затиснута чи понад кількість варіантів — null. */
export function choiceKeyIndex(e: ChoiceKeyEvent, count: number): number | null {
  if (e.ctrlKey || e.altKey || e.metaKey || e.repeat || !/^[1-9]$/.test(e.key)) return null;
  const index = Number(e.key) - 1;
  return index < count ? index : null;
}

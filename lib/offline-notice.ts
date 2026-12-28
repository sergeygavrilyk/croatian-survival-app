/**
 * Коли попередити, що черга на телефоні (lib/offline-queue.ts) майже повна. Окремим файлом: черга — у спільному коді
 * всіх сторінок, а попередження показують лише «Сьогодні» й «Уроки» (components/OfflinePendingNote.tsx).
 */

/** Від скількох дій попереджаємо — до того, як черга почне відкидати найстаріші (рішення власника 2026-12-28). */
export const QUEUE_WARN_OPS = 150;

/** Черга майже повна: час попередити людину. */
export function queueNearlyFull(pending: number): boolean {
  return pending >= QUEUE_WARN_OPS;
}

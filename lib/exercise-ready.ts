/**
 * Чи можна показати вправу: завдання (`exercises.task`) розібралося. Стара офлайн-копія чи помилка в даних —
 * вправу пропускаємо, а не ламаємо урок. Тести — exercise-ready.test.ts.
 */
import { CHANGE_FORM_TYPE, parseFormTask } from './change-form.ts';
import { FIX_ERROR_TYPE, parseFixTask } from './fix-error.ts';
import { LETTER_TYPE, parseLetterTask } from './letter.ts';
import { LISTENING_TYPE, parseListeningTask } from './listening.ts';
import { isWritingType, parseWritingTask } from './writing.ts';

export function exerciseReady(e: { exercise_type: string; question_text: string; correct_answer: string; task?: unknown }): boolean {
  if (isWritingType(e.exercise_type)) return parseWritingTask(e.exercise_type, e.task) !== null;
  if (e.exercise_type === LISTENING_TYPE) return parseListeningTask(e.task) !== null;
  if (e.exercise_type === LETTER_TYPE) return parseLetterTask(e.task) !== null;
  if (e.exercise_type === FIX_ERROR_TYPE) return parseFixTask(e.question_text, e.correct_answer, e.task) !== null;
  if (e.exercise_type === CHANGE_FORM_TYPE) return parseFormTask(e.question_text, e.correct_answer, e.task) !== null;
  return true;
}

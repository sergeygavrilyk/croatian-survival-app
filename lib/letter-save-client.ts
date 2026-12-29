/**
 * Зберегти готовий «Лист по кроках» (§76): онлайн — одразу в базу; немає мережі чи сервер дав збій — у чергу на телефоні,
 * далі він піде сам. Номер один для обох шляхів і стає id рядка, тож лист не запишеться двічі, навіть коли сервер його
 * прийняв, а відповідь загубилась у дорозі.
 */
import { recordWritingAttempt } from '@/app/actions/writing';
import { isBrowserOffline, queueProgress } from './offline-client';
import { newOpId } from './offline-queue';

/** true — лист у базі або в черзі: чернетка більше не потрібна. */
export async function saveLetter(input: {
  exerciseId: string;
  lessonId: string;
  steps: string[];
  outcome: 'correct' | 'wrong' | 'skipped';
}): Promise<boolean> {
  const attemptId = newOpId();
  const at = new Date();
  const queue = () =>
    queueProgress('letter_written', { exercise_id: input.exerciseId, lesson_id: input.lessonId, steps: input.steps, outcome: input.outcome }, at, attemptId);
  if (isBrowserOffline() && queue()) return true;
  try {
    if (await recordWritingAttempt({ ...input, text: '', inputMode: 'typed', attemptId })) return true;
  } catch {
    // не дійшло — нижче в чергу
  }
  return queue();
}

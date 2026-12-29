/**
 * Зберегти письмо, переказ і «Лист по кроках» (§76): онлайн — одразу в базу; немає мережі чи сервер дав збій — у чергу на
 * телефоні, далі текст піде сам. Номер один для обох шляхів і стає id рядка, тож текст не запишеться двічі, навіть коли
 * сервер його прийняв, а відповідь загубилась у дорозі.
 */
import { recordWritingAttempt } from '@/app/actions/writing';
import { saveOrQueue } from './offline-client';

type Outcome = 'correct' | 'wrong' | 'skipped';

/** «Напишіть повідомлення», «Перекажіть другу». true — текст у базі або в черзі. */
export function saveWriting(input: { exerciseId: string; lessonId: string; text: string; outcome: Outcome; inputMode: 'typed' | 'voice' }): Promise<boolean> {
  return saveOrQueue(
    'writing_attempt',
    { exercise_id: input.exerciseId, lesson_id: input.lessonId, text: input.text, outcome: input.outcome, input_mode: input.inputMode },
    (attemptId) => recordWritingAttempt({ ...input, attemptId }),
  );
}

/** Лист по кроках. true — лист у базі або в черзі: чернетка більше не потрібна. */
export function saveLetter(input: { exerciseId: string; lessonId: string; steps: string[]; outcome: Outcome }): Promise<boolean> {
  return saveOrQueue(
    'letter_written',
    { exercise_id: input.exerciseId, lesson_id: input.lessonId, steps: input.steps, outcome: input.outcome },
    (attemptId) => recordWritingAttempt({ ...input, text: '', inputMode: 'typed', attemptId }),
  );
}

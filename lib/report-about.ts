/**
 * Про що повідомлення про помилку: збирають екрани, показує components/report/ReportSheet.tsx. Окремо від content-reports.ts,
 * щоб переліки, назви й перевірка не йшли в перше завантаження кожної сторінки (lib/js-budget.ts).
 */
import type { ReportContext, ReportReason, ReportTarget } from './content-reports.ts';

/** Про що повідомлення — беремо з екрана в мить натиску (components/report/ReportButton.tsx). */
export interface ReportAbout {
  target: ReportTarget;
  id?: string | null;
  lessonId?: string | null;
  context?: ReportContext;
  /** На екрані кілька слів чи реплік — людина обирає, про яку пише; context доповнює спільний */
  items?: ReadonlyArray<{ id?: string; label: string; context?: ReportContext }>;
  /** Уже обрана причина */
  reason?: ReportReason;
}

/** Повідомлення про вправу: завдання, правильна відповідь і те, що відповіла людина. */
export function aboutExercise(
  exercise: { id: string; question_text: string; correct_answer: string }, given: string | null | undefined, title?: string, lessonId?: string,
): ReportAbout {
  return {
    target: 'exercise',
    id: exercise.id,
    lessonId,
    context: { title, shown: exercise.question_text, answer: exercise.correct_answer, given: given ?? undefined },
  };
}

/** Слово в списку й у повідомленні: «kruh — хліб». */
export const wordLabel = (hr: string, ua: string): string => `${hr} — ${ua}`;

/** Репліки чи фрази для вибору «Про що саме?». */
export const lineItems = (lines: ReadonlyArray<{ id: string; hr_text: string }>) => lines.map((l) => ({ id: l.id, label: l.hr_text }));

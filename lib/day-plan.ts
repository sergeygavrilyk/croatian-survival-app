/**
 * «План на сьогодні»: повторення → урок → практика під мету, на обрані хвилини. Без бази — тести в day-plan.test.ts.
 * Хвилини — орієнтовні: скільки людина справді займалася, не міряємо.
 */
import { countUk } from './format.ts';

export const DEFAULT_DAILY_MINUTES = 15;

/** Скільки слів повторити за день: на 5, 15, 30 і 60 хвилин. Решта черги — наступними днями. */
export const REVIEW_CAP: Record<number, number> = { 5: 10, 15: 20, 30: 40, 60: 60 };
const MINUTES_PER_WORD = 0.25;

export interface PlanLesson {
  id: string;
  title: string;
  moduleOrder: number;
  minutes: number;
  /** Урок короткого модуля під мету, поза рівнем */
  forGoal?: boolean;
}

export interface PlanPractice {
  key: string;
  title: string;
  /** Хорватське запитання в назві («Čime se bavite?») */
  question: string | null;
  meta: string;
  minutes: number;
}

export type PlanStep =
  | { kind: 'review'; done: boolean; words: number; minutes: number }
  | {
      kind: 'lesson';
      done: boolean;
      lesson: PlanLesson;
      /** Урок за метою наперед, а не наступний за програмою */
      ahead: boolean;
      /** Урок довший за час, що лишився: сьогодні — частина */
      partial: boolean;
      minutes: number;
    }
  | { kind: 'practice'; done: boolean; practice: PlanPractice; minutes: number };

export interface DayPlanInput {
  dailyMinutes: number | null;
  /** Слів чекають повторення зараз і скільки вже повторено сьогодні */
  due: number;
  reviewedToday: number;
  /** Уроки, пройдені сьогодні, за часом */
  completedToday: readonly PlanLesson[];
  /** Наступні, по порядку: програма й уроки під мету (upcomingLessons) */
  upcoming: readonly PlanLesson[];
  /** Урок за метою наперед — лише коли практика за метою закінчилась */
  ahead: PlanLesson | null;
  /** Практика на сьогодні: вже зроблена або запропонована */
  practice: PlanPractice | null;
  practiceDone: boolean;
  practicedYesterday: boolean;
}

export function buildDayPlan(input: DayPlanInput): PlanStep[] {
  const daily = input.dailyMinutes && REVIEW_CAP[input.dailyMinutes] ? input.dailyMinutes : DEFAULT_DAILY_MINUTES;
  const steps: PlanStep[] = [];

  // 1. Повторення: норма дня рахується разом із уже повтореним — хвилини уроку протягом дня не стрибають
  const cap = REVIEW_CAP[daily];
  const target = Math.min(cap, input.due + input.reviewedToday);
  const reviewDone = input.reviewedToday > 0 && (input.due === 0 || input.reviewedToday >= cap);
  const reviewMinutes = target > 0 ? Math.max(1, Math.round(target * MINUTES_PER_WORD)) : 0;
  if (target > 0) {
    const words = reviewDone ? input.reviewedToday : Math.min(input.due, cap - input.reviewedToday);
    steps.push({ kind: 'review', done: reviewDone, words, minutes: Math.max(1, Math.round(words * MINUTES_PER_WORD)) });
  }

  // 2–3. На 5 хвилин — по черзі: день практика, день частина уроку
  const lessonAhead = input.practiceDone ? null : input.ahead;
  const hasLesson = input.completedToday.length > 0 || input.upcoming.length > 0 || lessonAhead !== null;
  let withLesson = hasLesson;
  let withPractice = input.practice !== null;
  if (daily === 5 && hasLesson && input.practice) {
    if (input.practiceDone) withLesson = input.completedToday.length > 0;
    else if (input.practicedYesterday || input.completedToday.length > 0) withPractice = false;
    else withLesson = false;
  }

  if (withLesson) {
    const slots = daily >= 60 ? 2 : 1;
    let left = daily - reviewMinutes - (withPractice ? input.practice!.minutes : 0);
    const done = input.completedToday.slice(0, slots);
    for (const lesson of done) {
      steps.push({ kind: 'lesson', done: true, lesson, ahead: false, partial: false, minutes: lesson.minutes });
      left -= lesson.minutes;
    }
    const open = lessonAhead ? [lessonAhead, ...input.upcoming] : [...input.upcoming];
    for (let i = done.length; i < slots && open.length > 0; i++) {
      const lesson = open.shift()!;
      const partial = lesson.minutes > left + 3;
      // другий урок — лише коли вміщується цілим
      if (i > 0 && partial) break;
      steps.push({ kind: 'lesson', done: false, lesson, ahead: lesson === lessonAhead, partial, minutes: partial ? Math.max(5, left) : lesson.minutes });
      left -= lesson.minutes;
    }
  }

  if (withPractice) steps.push({ kind: 'practice', done: input.practiceDone, practice: input.practice!, minutes: input.practice!.minutes });
  return steps;
}

// ---------------------------------------------------------------- частина уроку (лише на цьому телефоні)
/** Запис «першу частину зроблено»: урок і день у поясі людини. */
export interface PartRecord {
  lessonId: string;
  day: string;
}

/**
 * Урок на два дні: слова, діалоги й граматика — перша частина, вправи — друга. База знає лише пройдений урок,
 * тож дивимося на місце в уроці (lib/lesson-place.ts):
 * - `none` — урок ще не дійшов до вправ;
 * - `today` — до вправ дійшли сьогодні: частину на сьогодні зроблено;
 * - `earlier` — до вправ дійшли раніше: лишилися вправи.
 */
export function lessonPart(
  lessonId: string,
  place: { stage: string; day: string } | null,
  record: PartRecord | null,
  today: string,
): 'none' | 'today' | 'earlier' {
  if (!place || (place.stage !== 'practice' && place.stage !== 'summary')) return 'none';
  if (record?.lessonId === lessonId) return record.day === today ? 'today' : 'earlier';
  return place.day === today ? 'today' : 'earlier';
}

export function parsePartRecord(raw: string | null | undefined): PartRecord | null {
  try {
    const v = JSON.parse(raw ?? 'null') as Partial<PartRecord> | null;
    return v && typeof v.lessonId === 'string' && typeof v.day === 'string' ? { lessonId: v.lessonId, day: v.day } : null;
  } catch {
    return null;
  }
}

export const partKey = (userId: string): string => `cs_plan_part_${userId}`;

/** Щойно зроблена практика на цьому телефоні: { practice, at }. */
export const practiceDoneKey = (userId: string): string => `cs_plan_practice_${userId}`;

export function parsePracticeDone(raw: string | null | undefined): { practice: string; at: number } | null {
  try {
    const v = JSON.parse(raw ?? 'null') as { practice?: unknown; at?: unknown } | null;
    return v && typeof v.practice === 'string' && typeof v.at === 'number' ? { practice: v.practice, at: v.at } : null;
  } catch {
    return null;
  }
}

export const wordsText = (n: number): string => countUk(n, ['слово', 'слова', 'слів']);

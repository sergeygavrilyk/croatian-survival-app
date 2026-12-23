/**
 * Онбординг: варіанти відповідей і перевірка введених даних (§44–45, §116).
 * Значення збігаються з CHECK-обмеженнями в міграціях M7 і M21 (мета «Навчання», 2026-11-08).
 */
import { LEVEL_CODES } from './levels.ts';
import type { Cefr } from './placement.ts';

/** Мети навчання; emoji — знак, як у відповідних «Ситуаціях» (DESIGN_SYSTEM §3.4) */
export const LEARNING_GOALS = [
  { key: 'daily_life', label: 'Побут і повсякденне життя', hint: 'магазин, житло, транспорт, лікар', emoji: '🏠' },
  { key: 'work', label: 'Робота', hint: 'колеги, зустрічі, листування', emoji: '💼' },
  { key: 'documents', label: 'Документи й установи', hint: 'MUP, банк, податкова, обрт', emoji: '📄' },
  { key: 'social', label: 'Спілкування з людьми', hint: 'сусіди, друзі, знайомства', emoji: '💬' },
  { key: 'travel', label: 'Туризм і подорожі', hint: 'готель, ресторан, узбережжя Адріатики, острови, пором', emoji: '🧳' },
  { key: 'study', label: 'Навчання', hint: 'курси, університет, диплом, садок і школа дітей', emoji: '🎓' },
] as const;

export type LearningGoal = (typeof LEARNING_GOALS)[number]['key'];

/** Щоденна ціль і що входить у заняття (§45) */
export const DAILY_GOALS = [
  { minutes: 5, label: '5 хв', hint: 'повторення + одна коротка вправа' },
  { minutes: 15, label: '15 хв', hint: 'повторення, нове, аудіювання, практика' },
  { minutes: 30, label: '30 хв', hint: 'урок, аудіювання, говоріння, читання' },
  { minutes: 60, label: '60 хв', hint: 'повне заняття з розмовою' },
] as const;

/** Самооцінка рівня; test — чи пропонувати тест після неї */
export const SELF_LEVELS = [
  { key: 'zero', label: 'Починаю з нуля', level: 'A0', test: false },
  { key: 'basics', label: 'Знаю кілька слів і фраз', level: 'A0', test: true },
  { key: 'simple', label: 'Можу просту розмову', level: 'A1', test: true },
  { key: 'confident', label: 'Можу пояснити, що мені треба, у більшості ситуацій', level: 'A2', test: true },
  { key: 'fluent', label: 'Вільно спілкуюся, зокрема на роботі', level: 'B1', test: true },
] as const satisfies ReadonlyArray<{ key: string; label: string; level: Cefr; test: boolean }>;

export interface OnboardingInput {
  goals: unknown;
  dailyGoalMinutes: unknown;
  level: unknown;
  timezone?: unknown;
}

export interface OnboardingData {
  learning_goals: LearningGoal[];
  daily_goal_minutes: number;
  current_level: Cefr;
  timezone: string | null;
}

const TZ_RE = /^[A-Za-z_]+(\/[A-Za-z0-9_+-]+){0,2}$/;
const GOAL_KEYS = LEARNING_GOALS.map((g) => g.key) as readonly string[];

/** Цілі без повторів; порожньо чи є невідома — null. */
export function parseGoals(value: unknown): LearningGoal[] | null {
  if (!Array.isArray(value) || value.length === 0) return null;
  const goals = [...new Set(value)];
  return goals.every((g): g is LearningGoal => typeof g === 'string' && GOAL_KEYS.includes(g)) ? goals : null;
}

/** Хвилини — лише з DAILY_GOALS; інакше null. */
export function parseDailyGoal(value: unknown): number | null {
  return DAILY_GOALS.find((d) => d.minutes === value)?.minutes ?? null;
}

export function parseLevel(value: unknown): Cefr | null {
  return typeof value === 'string' && (LEVEL_CODES as readonly string[]).includes(value) ? (value as Cefr) : null;
}

/** Перевіряє відповіді онбордингу. Повертає дані для profiles або текст помилки. */
export function validateOnboarding(input: OnboardingInput): { ok: true; data: OnboardingData } | { ok: false; error: string } {
  if (!Array.isArray(input.goals) || input.goals.length === 0) return { ok: false, error: 'Оберіть хоча б одну мету.' };
  const goals = parseGoals(input.goals);
  if (!goals) return { ok: false, error: 'Невідома мета.' };
  const minutes = parseDailyGoal(input.dailyGoalMinutes);
  if (minutes === null) return { ok: false, error: 'Оберіть щоденну ціль.' };
  const level = parseLevel(input.level);
  if (!level) return { ok: false, error: 'Невідомий рівень.' };
  const tz = typeof input.timezone === 'string' && TZ_RE.test(input.timezone) ? input.timezone : null;
  return {
    ok: true,
    data: { learning_goals: goals, daily_goal_minutes: minutes, current_level: level, timezone: tz },
  };
}

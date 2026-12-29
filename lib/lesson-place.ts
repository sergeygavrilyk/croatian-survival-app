/**
 * Місце в уроці (§76): де людина зупинилася — етап, діалог, черга вправ. Телефон закрив сторінку, прийшов дзвінок,
 * випадково натиснули ✕ — урок продовжується з тієї самої вправи. Лише на цьому телефоні (localStorage і друга копія — lib/phone-backup.ts), окремо для
 * кожного користувача; у базу урок і далі записує підсумок. Текст, який саме набирали у вправі,
 * не зберігаємо, крім листа по кроках (lib/letter-draft.ts).
 *
 * Урок змінився (інші вправи чи менше діалогів) або запис зіпсовано — місця немає, урок починається зі вступу.
 */
import type { LessonStage, PracticeState } from './lesson-flow.ts';
import type { KeyValueStorage } from './offline-copy.ts';
import { clearRecord, clearRecords, readRecord, saveRecord } from './phone-records.ts';

export interface LessonPlace {
  stage: Exclude<LessonStage, 'intro'>;
  scene: number;
  practice: PracticeState;
  /** Правильних поспіль — «🔥 3 поспіль!» */
  streak: number;
}

export const PLACE_PREFIX = 'cs_lesson_places_';
export const PLACE_TTL_MS = 14 * 24 * 60 * 60 * 1000;
/** Скільки недокінчених уроків пам'ятаємо — найсвіжіші */
export const PLACE_KEEP = 20;

export const placeKey = (userId: string): string => `${PLACE_PREFIX}${userId}`;

const keyOf = (userId: string | null) => (userId ? placeKey(userId) : null);

/** Записати місце; старші за 14 днів і зайві (понад 20 уроків) — прибрати. */
export function saveLessonPlace(storage: KeyValueStorage | null, userId: string | null, lessonId: string, place: LessonPlace, now: number): void {
  saveRecord(storage, keyOf(userId), lessonId, place, now, { ttlMs: PLACE_TTL_MS, keep: PLACE_KEEP });
}

export function clearLessonPlace(storage: KeyValueStorage | null, userId: string | null, lessonId: string): void {
  clearRecord(storage, keyOf(userId), lessonId);
}

/** «Почати з початку» в «Профілі»: забути всі недокінчені уроки користувача. */
export function clearLessonPlaces(storage: KeyValueStorage | null, userId: string | null): void {
  clearRecords(storage, keyOf(userId));
}

const isIds = (v: unknown): v is string[] => Array.isArray(v) && v.every((x) => typeof x === 'string');

/** Черга вправ із запису підходить до вправ уроку: ті самі вправи, жодної зайвої чи нової. */
function validPractice(v: unknown, exerciseIds: readonly string[]): v is PracticeState {
  if (!v || typeof v !== 'object') return false;
  const p = v as Partial<Record<keyof PracticeState, unknown>>;
  if (!isIds(p.queue) || !isIds(p.retried) || !isIds(p.firstTry) || !isIds(p.solved) || !isIds(p.skipped)) return false;
  const known = new Set(exerciseIds);
  const seen = new Set([...p.queue, ...p.retried, ...p.solved, ...p.skipped]);
  const solved = new Set(p.solved);
  return (
    p.total === known.size &&
    seen.size === known.size &&
    [...seen].every((id) => known.has(id)) &&
    new Set(p.queue).size === p.queue.length &&
    p.firstTry.every((id) => solved.has(id))
  );
}

/** Запис сховища → місце в цьому уроці або null. */
export function readLessonPlace(
  raw: string | null | undefined,
  lessonId: string,
  lesson: { stages: readonly LessonStage[]; dialogues: number; /** Екранів історії (lib/story.ts) */ storyScreens?: number; /** Екранів слів (lib/word-portions.ts) */ wordScreens?: number; exerciseIds: readonly string[] },
  now: number,
): LessonPlace | null {
  const p = readRecord<LessonPlace>(raw, lessonId, PLACE_TTL_MS, now);
  if (!p) return null;
  const { stage, scene, practice, streak } = p;
  if (!stage || (stage as LessonStage) === 'intro' || !lesson.stages.includes(stage)) return null;
  const screens = stage === 'story' ? (lesson.storyScreens ?? 1) : stage === 'words' ? (lesson.wordScreens ?? 1) : lesson.dialogues;
  if (typeof scene !== 'number' || !Number.isInteger(scene) || scene < 0 || scene >= Math.max(screens, 1)) return null;
  if (!validPractice(practice, lesson.exerciseIds)) return null;
  if (stage === 'practice' && practice.queue.length === 0) return null;
  if (stage === 'summary' && practice.queue.length > 0) return null;
  return { stage, scene, practice, streak: typeof streak === 'number' && Number.isInteger(streak) && streak > 0 ? streak : 0 };
}

/** Етап і час останнього місця в уроці — для «Плану на сьогодні» (без перевірки вправ). */
export function peekLessonPlace(raw: string | null | undefined, lessonId: string, now: number): { stage: string; at: number } | null {
  const p = readRecord<LessonPlace>(raw, lessonId, PLACE_TTL_MS, now);
  return p && typeof p.stage === 'string' && typeof p.at === 'number' ? { stage: p.stage, at: p.at } : null;
}

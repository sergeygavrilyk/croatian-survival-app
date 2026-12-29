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
import { phoneSaved } from './phone-signal.ts';

export interface LessonPlace {
  stage: Exclude<LessonStage, 'intro'>;
  scene: number;
  practice: PracticeState;
  /** Правильних поспіль — «🔥 3 поспіль!» */
  streak: number;
}

interface StoredPlace extends LessonPlace {
  at: number;
}

export const PLACE_PREFIX = 'cs_lesson_places_';
export const PLACE_TTL_MS = 14 * 24 * 60 * 60 * 1000;
/** Скільки недокінчених уроків пам'ятаємо — найсвіжіші */
export const PLACE_KEEP = 20;

export const placeKey = (userId: string): string => `${PLACE_PREFIX}${userId}`;

function readAll(raw: string | null | undefined): Record<string, StoredPlace> {
  try {
    const data = JSON.parse(raw ?? 'null') as unknown;
    return data && typeof data === 'object' && !Array.isArray(data) ? (data as Record<string, StoredPlace>) : {};
  } catch {
    return {};
  }
}

/** Записати місце; старші за 14 днів і зайві (понад 20 уроків) — прибрати. */
export function saveLessonPlace(storage: KeyValueStorage | null, userId: string | null, lessonId: string, place: LessonPlace, now: number): void {
  if (!storage || !userId) return;
  try {
    const all = { ...readAll(storage.getItem(placeKey(userId))), [lessonId]: { ...place, at: now } };
    const fresh = Object.entries(all)
      .filter(([, p]) => typeof p?.at === 'number' && now - p.at <= PLACE_TTL_MS)
      .sort(([, a], [, b]) => b.at - a.at)
      .slice(0, PLACE_KEEP);
    storage.setItem(placeKey(userId), JSON.stringify(Object.fromEntries(fresh)));
    phoneSaved(placeKey(userId));
  } catch {
    // сховище заборонене чи переповнене — урок працює, лише без «Продовжити»
  }
}

export function clearLessonPlace(storage: KeyValueStorage | null, userId: string | null, lessonId: string): void {
  if (!storage || !userId) return;
  try {
    const all = readAll(storage.getItem(placeKey(userId)));
    if (!(lessonId in all)) return;
    delete all[lessonId];
    if (Object.keys(all).length) storage.setItem(placeKey(userId), JSON.stringify(all));
    else storage.removeItem(placeKey(userId));
    phoneSaved(placeKey(userId));
  } catch {
    // немає сховища — немає й місця
  }
}

/** «Почати з початку» в «Профілі»: забути всі недокінчені уроки користувача. */
export function clearLessonPlaces(storage: KeyValueStorage | null, userId: string | null): void {
  try {
    if (!storage || !userId) return;
    storage.removeItem(placeKey(userId));
    phoneSaved(placeKey(userId));
  } catch {
    // немає сховища — немає й місць
  }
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
  lesson: { stages: readonly LessonStage[]; dialogues: number; /** Екранів історії (lib/story.ts) */ storyScreens?: number; exerciseIds: readonly string[] },
  now: number,
): LessonPlace | null {
  const p: Partial<StoredPlace> | undefined = readAll(raw)[lessonId];
  if (!p || typeof p !== 'object' || typeof p.at !== 'number' || now - p.at > PLACE_TTL_MS) return null;
  const { stage, scene, practice, streak } = p;
  if (!stage || (stage as LessonStage) === 'intro' || !lesson.stages.includes(stage)) return null;
  if (typeof scene !== 'number' || !Number.isInteger(scene) || scene < 0 || scene >= Math.max(stage === 'story' ? (lesson.storyScreens ?? 1) : lesson.dialogues, 1)) return null;
  if (!validPractice(practice, lesson.exerciseIds)) return null;
  if (stage === 'practice' && practice.queue.length === 0) return null;
  if (stage === 'summary' && practice.queue.length > 0) return null;
  return { stage, scene, practice, streak: typeof streak === 'number' && Number.isInteger(streak) && streak > 0 ? streak : 0 };
}

/** Етап і час останнього місця в уроці — для «Плану на сьогодні» (без перевірки вправ). */
export function peekLessonPlace(raw: string | null | undefined, lessonId: string, now: number): { stage: string; at: number } | null {
  const p: Partial<StoredPlace> | undefined = readAll(raw)[lessonId];
  return p && typeof p.stage === 'string' && typeof p.at === 'number' && now - p.at <= PLACE_TTL_MS ? { stage: p.stage, at: p.at } : null;
}

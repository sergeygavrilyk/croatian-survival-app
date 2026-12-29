/**
 * Чернетка «Листа по кроках» (`letter`, §76): людина закрила сторінку, прийшов дзвінок, телефон вивантажив застосунок —
 * написане повертається на тому самому кроці. Лише на цьому пристрої (localStorage і друга копія — lib/phone-backup.ts),
 * окремо для кожного користувача. Чернетка зникає, коли лист у базі або в черзі.
 */
import type { KeyValueStorage } from './offline-copy.ts';
import { clearRecord, clearRecords, readRecord, saveRecord } from './phone-records.ts';

export interface LetterDraft {
  /** Текст кожного кроку */
  parts: string[];
  /** Крок на екрані; дорівнює кількості кроків — готовий лист */
  step: number;
  /** Скільки кроків уже пройдено */
  reached: number;
  /** Чи брали підказку або приклад (verdict «hint») */
  helped: boolean;
}

export const DRAFT_PREFIX = 'cs_letter_drafts_';
export const DRAFT_TTL_MS = 14 * 24 * 60 * 60 * 1000;
/** Скільки недописаних листів пам'ятаємо — найсвіжіші */
export const DRAFT_KEEP = 10;

export const draftKey = (userId: string): string => `${DRAFT_PREFIX}${userId}`;

const keyOf = (userId: string | null) => (userId ? draftKey(userId) : null);

const isEmpty = (d: LetterDraft): boolean => d.parts.every((p) => !p.trim());

/** Записати чернетку; порожню, старші за 14 днів і зайві (понад 10) — прибрати. */
export function saveLetterDraft(storage: KeyValueStorage | null, userId: string | null, exerciseId: string, draft: LetterDraft, now: number): void {
  if (isEmpty(draft)) {
    clearLetterDraft(storage, userId, exerciseId, now);
    return;
  }
  saveRecord(storage, keyOf(userId), exerciseId, draft, now, { ttlMs: DRAFT_TTL_MS, keep: DRAFT_KEEP });
}

/** Прибрати чернетку, записану не пізніше за `upTo`: новіша — це вже інший лист, поки зберігався попередній. */
export function clearLetterDraft(storage: KeyValueStorage | null, userId: string | null, exerciseId: string, upTo: number): void {
  clearRecord(storage, keyOf(userId), exerciseId, upTo);
}

/** «Почати з початку» в «Профілі»: забути всі недописані листи користувача. */
export function clearLetterDrafts(storage: KeyValueStorage | null, userId: string | null): void {
  clearRecords(storage, keyOf(userId));
}

const isStep = (v: unknown, max: number): v is number => typeof v === 'number' && Number.isInteger(v) && v >= 0 && v <= max;

/** Запис сховища → чернетка цього листа або null (немає, застаріла, зіпсована або в завданні інша кількість кроків). */
export function readLetterDraft(raw: string | null | undefined, exerciseId: string, steps: number, now: number): LetterDraft | null {
  const d = readRecord<LetterDraft>(raw, exerciseId, DRAFT_TTL_MS, now);
  if (!d) return null;
  const { parts, step, reached } = d;
  if (!Array.isArray(parts) || parts.length !== steps || parts.some((p) => typeof p !== 'string')) return null;
  if (!isStep(reached, steps) || !isStep(step, reached)) return null;
  const draft = { parts, step, reached, helped: d.helped === true };
  return isEmpty(draft) ? null : draft;
}

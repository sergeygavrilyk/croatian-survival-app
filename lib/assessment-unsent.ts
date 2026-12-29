/**
 * Відповіді перевірки рівня на пристрої (§60, §76).
 *
 * Недокінчена: сторінку закрили посередині — протягом доби можна продовжити з того самого завдання.
 * Закінчена, яку не вдалося перевірити: немає інтернету чи збій сервера. Оцінює лише сервер,
 * тож у чергу вона не йде — людина має побачити результат. Відповіді чекають на пристрої до 14 днів: сторінку закрили,
 * відкрили знову — можна перевірити їх, а не проходити тест спочатку.
 */
import type { ItemResponse } from './assessment.ts';
import type { KeyValueStorage } from './offline-copy.ts';
import { clearRecord, clearRecords, readRecord, saveRecord } from './phone-records.ts';

export const UNSENT_PREFIX = 'cs_assessment_unsent_';
/** Скільки можна продовжувати недокінчену перевірку (рішення власника 2026-12-29) */
export const RESUME_TTL_MS = 24 * 60 * 60 * 1000;
const LIMITS = { ttlMs: 14 * 24 * 60 * 60 * 1000, keep: 10 };

export const unsentKey = (userId: string): string => `${UNSENT_PREFIX}${userId}`;
const keyOf = (userId: string | null) => (userId ? unsentKey(userId) : null);

export interface SavedAnswers {
  /** За порядком завдань */
  responses: ItemResponse[];
  /** Скільки людина вже провела в перевірці: перерва в час не входить */
  spentMs: number;
}

/** Записати відповіді — після кожного завдання й перед відправленням. true — на пристрої, сторінку можна закрити. */
export function saveUnsent(storage: KeyValueStorage | null, userId: string | null, slug: string, answers: SavedAnswers, now: number): boolean {
  return saveRecord(storage, keyOf(userId), slug, answers, now, LIMITS);
}

export function clearUnsent(storage: KeyValueStorage | null, userId: string | null, slug: string): void {
  clearRecord(storage, keyOf(userId), slug);
}

export function clearAllUnsent(storage: KeyValueStorage | null, userId: string | null): void {
  clearRecords(storage, keyOf(userId));
}

/** Відповіді, якщо вони — на перші завдання нинішньої перевірки (завдання змінилися чи запис зіпсовано — null). */
function readAnswers(raw: string | null | undefined, slug: string, itemIds: readonly string[], ttlMs: number, now: number): SavedAnswers | null {
  const saved = readRecord<SavedAnswers>(raw, slug, ttlMs, now);
  const responses = saved?.responses;
  if (!Array.isArray(responses) || responses.length === 0 || responses.length > itemIds.length) return null;
  const answered = new Map(responses.map((r) => [r?.item_id, r]));
  const ordered = itemIds.slice(0, responses.length).flatMap((id) => answered.get(id) ?? []);
  if (ordered.length !== responses.length) return null;
  const spent = saved?.spentMs;
  return { responses: ordered, spentMs: typeof spent === 'number' && spent > 0 ? spent : 0 };
}

/** Закінчена перевірка: відповіді на всі завдання, 14 днів. */
export function readUnsent(raw: string | null | undefined, slug: string, itemIds: readonly string[], now: number): SavedAnswers | null {
  const saved = readAnswers(raw, slug, itemIds, LIMITS.ttlMs, now);
  return saved?.responses.length === itemIds.length ? saved : null;
}

/** Недокінчена перевірка: продовжити можна протягом доби після останньої відповіді. */
export function readUnfinished(raw: string | null | undefined, slug: string, itemIds: readonly string[], now: number): SavedAnswers | null {
  const saved = readAnswers(raw, slug, itemIds, RESUME_TTL_MS, now);
  return saved && saved.responses.length < itemIds.length ? saved : null;
}

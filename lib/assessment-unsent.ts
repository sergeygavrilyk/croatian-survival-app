/**
 * Закінчена перевірка рівня, яку не вдалося перевірити (§60, §76): немає інтернету чи збій сервера. Оцінює лише сервер,
 * тож у чергу вона не йде — людина має побачити результат. Відповіді чекають на пристрої до 14 днів: сторінку закрили,
 * відкрили знову — можна перевірити їх, а не проходити тест спочатку.
 */
import type { ItemResponse } from './assessment.ts';
import type { KeyValueStorage } from './offline-copy.ts';
import { clearRecord, clearRecords, readRecord, saveRecord } from './phone-records.ts';

export const UNSENT_PREFIX = 'cs_assessment_unsent_';
const LIMITS = { ttlMs: 14 * 24 * 60 * 60 * 1000, keep: 10 };

export const unsentKey = (userId: string): string => `${UNSENT_PREFIX}${userId}`;
const keyOf = (userId: string | null) => (userId ? unsentKey(userId) : null);

/** true — відповіді на пристрої, сторінку можна закрити. */
export function saveUnsent(storage: KeyValueStorage | null, userId: string | null, slug: string, responses: readonly ItemResponse[], now: number): boolean {
  return saveRecord(storage, keyOf(userId), slug, { responses }, now, LIMITS);
}

export function clearUnsent(storage: KeyValueStorage | null, userId: string | null, slug: string): void {
  clearRecord(storage, keyOf(userId), slug);
}

export function clearAllUnsent(storage: KeyValueStorage | null, userId: string | null): void {
  clearRecords(storage, keyOf(userId));
}

/** Відповіді на всі нинішні завдання перевірки або null (немає, застаріли чи завдання змінилися). */
export function readUnsent(raw: string | null | undefined, slug: string, itemIds: readonly string[], now: number): ItemResponse[] | null {
  const responses = readRecord<{ responses: ItemResponse[] }>(raw, slug, LIMITS.ttlMs, now)?.responses;
  if (!Array.isArray(responses) || itemIds.length === 0 || responses.length !== itemIds.length) return null;
  const answered = new Set(responses.map((r) => r?.item_id));
  return itemIds.every((id) => answered.has(id)) ? responses : null;
}

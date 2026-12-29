/**
 * Друга копія прогресу на телефоні (ARCHITECTURE §76): черга невідправленого, місце в уроці, чернетка листа,
 * закінчена, але не перевірена перевірка рівня.
 *
 * Навіщо: localStorage потрапляє на диск із затримкою. Застосунок аварійно зупинився (збій, нестача пам'яті, розрядився
 * телефон) — остання зміна губиться. IndexedDB записує одразу. Тому кожен запис має копію там, а під час відкриття
 * обидві зводяться докупи. Екрани й далі читають localStorage: він відповідає миттєво.
 *
 * Зайва дія з копії не шкодить: у кожної свій номер, сервер зараховує її один раз. Тому чергу об'єднуємо, а не вибираємо.
 * Логіка без браузера; IndexedDB — lib/phone-backup-client.ts.
 */
import type { KeyValueStorage } from './offline-copy.ts';
import { PLACE_PREFIX } from './lesson-place.ts';
import { DRAFT_PREFIX } from './letter-draft.ts';
import { UNSENT_PREFIX } from './assessment-unsent.ts';
import { capOps, isUuidValue, parseOps, QUEUE_PREFIX, stringifyOps } from './offline-queue.ts';

export interface BackupRecord {
  /** Значення localStorage; null — ключ прибрано */
  raw: string | null;
  savedAt: number;
}

export interface BackupStore {
  readAll(): Promise<Map<string, BackupRecord>>;
  write(key: string, record: BackupRecord): Promise<void>;
}

/** Чи має ключ другу копію: лише черга, місця в уроках, чернетки листів і невідправлені перевірки, кожні — окремо для користувача. */
export function isBackedUp(key: string): boolean {
  return [QUEUE_PREFIX, PLACE_PREFIX, DRAFT_PREFIX, UNSENT_PREFIX].some((prefix) => key.startsWith(prefix) && isUuidValue(key.slice(prefix.length)));
}

function mergeQueue(userId: string, raw: string | null, copy: string | null): string | null {
  const ops = parseOps(raw, userId).ops;
  const known = new Set(ops.map((op) => op.op_id));
  const missing = parseOps(copy, userId).ops.filter((op) => !known.has(op.op_id));
  if (missing.length === 0) return raw;
  return stringifyOps(capOps([...ops, ...missing]).ops);
}

type Places = Record<string, { at?: unknown }>;

function parsePlaces(raw: string | null): Places {
  try {
    const data = JSON.parse(raw ?? 'null') as unknown;
    return data && typeof data === 'object' && !Array.isArray(data) ? (data as Places) : {};
  } catch {
    return {};
  }
}

const timeOf = (place: Places[string] | undefined): number => (typeof place?.at === 'number' ? place.at : 0);

/** У кожному уроці — новіше місце (у кожному листі — новіша чернетка). Є лише в localStorage, а копія пізніша — урок уже завершено, місце зайве. */
function mergePlaces(raw: string | null, copy: BackupRecord): string | null {
  const here = parsePlaces(raw);
  const there = parsePlaces(copy.raw);
  const merged: Places = {};
  for (const [lessonId, place] of Object.entries(here)) {
    if (there[lessonId] || timeOf(place) > copy.savedAt) merged[lessonId] = place;
  }
  for (const [lessonId, place] of Object.entries(there)) {
    if (timeOf(place) > timeOf(merged[lessonId])) merged[lessonId] = place;
  }
  const same = Object.keys(here).length === Object.keys(merged).length && Object.entries(merged).every(([id, p]) => here[id] === p);
  if (same) return raw;
  return Object.keys(merged).length > 0 ? JSON.stringify(merged) : null;
}

/** Звести localStorage з копією. Повертає ключі, які змінилися в localStorage (екранам треба перечитати). */
export async function reconcile(storage: KeyValueStorage, store: BackupStore, now: number): Promise<string[]> {
  const copies = await store.readAll();
  const keys = new Set([...copies.keys()].filter(isBackedUp));
  for (let i = 0; i < storage.length; i++) {
    const key = storage.key(i);
    if (key && isBackedUp(key)) keys.add(key);
  }

  const restored: string[] = [];
  for (const key of keys) {
    const copy = copies.get(key);
    const raw = storage.getItem(key);
    let merged = raw;
    if (copy) merged = key.startsWith(QUEUE_PREFIX) ? mergeQueue(key.slice(QUEUE_PREFIX.length), raw, copy.raw) : mergePlaces(raw, copy);
    if (merged !== raw) {
      if (merged === null) storage.removeItem(key);
      else storage.setItem(key, merged);
      restored.push(key);
    }
    if (merged !== (copy?.raw ?? null)) await store.write(key, { raw: merged, savedAt: now });
  }
  return restored;
}

/**
 * Недокінчене на цьому пристрої (§76): місце в уроці, чернетка листа, невідправлені відповіді перевірки. Спільний запис —
 * `{ [id]: { …, at } }` в одному ключі localStorage на людину; другу копію (lib/phone-backup.ts) зводить за `at`.
 * Сховище заборонене, переповнене чи зіпсоване — «запису немає», застосунок працює далі.
 */
import type { KeyValueStorage } from './offline-copy.ts';
import { phoneSaved } from './phone-signal.ts';

export type Stored<T> = T & { at: number };

export function readRecords<T>(raw: string | null | undefined): Record<string, Stored<T>> {
  try {
    const data = JSON.parse(raw ?? 'null') as unknown;
    return data && typeof data === 'object' && !Array.isArray(data) ? (data as Record<string, Stored<T>>) : {};
  } catch {
    return {};
  }
}

/** Запис не старший за `ttlMs` або null; зміст перевіряє той, хто читає. */
export function readRecord<T>(raw: string | null | undefined, id: string, ttlMs: number, now: number): Partial<Stored<T>> | null {
  const r = readRecords<T>(raw)[id];
  return r && typeof r === 'object' && typeof r.at === 'number' && now - r.at <= ttlMs ? r : null;
}

/** Записати; старші за `ttlMs` і зайві понад `keep` (найстаріші) — прибрати. */
export function saveRecord<T extends object>(
  storage: KeyValueStorage | null, key: string | null, id: string, value: T, now: number, { ttlMs, keep }: { ttlMs: number; keep: number },
): boolean {
  if (!storage || !key) return false;
  try {
    const all = { ...readRecords<T>(storage.getItem(key)), [id]: { ...value, at: now } };
    const fresh = Object.entries(all)
      .filter(([, r]) => typeof r?.at === 'number' && now - r.at <= ttlMs)
      .sort(([, a], [, b]) => b.at - a.at)
      .slice(0, keep);
    storage.setItem(key, JSON.stringify(Object.fromEntries(fresh)));
    phoneSaved(key);
    return true;
  } catch {
    return false;
  }
}

/** Прибрати запис; `upTo` — лише записаний не пізніше (новіший — це вже інша робота). */
export function clearRecord(storage: KeyValueStorage | null, key: string | null, id: string, upTo = Infinity): void {
  if (!storage || !key) return;
  try {
    const all = readRecords<object>(storage.getItem(key));
    if (!(id in all) || all[id]?.at > upTo) return;
    delete all[id];
    if (Object.keys(all).length) storage.setItem(key, JSON.stringify(all));
    else storage.removeItem(key);
    phoneSaved(key);
  } catch {
    // немає сховища — немає й запису
  }
}

/** «Почати з початку» в «Профілі»: забути все під цим ключем. */
export function clearRecords(storage: KeyValueStorage | null, key: string | null): void {
  try {
    if (!storage || !key) return;
    storage.removeItem(key);
    phoneSaved(key);
  } catch {
    // немає сховища — немає й записів
  }
}

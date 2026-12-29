/**
 * Чернетка «Листа по кроках» (`letter`, §76): людина закрила сторінку, прийшов дзвінок, телефон вивантажив застосунок —
 * написане повертається на тому самому кроці. Лише на цьому пристрої (localStorage і друга копія — lib/phone-backup.ts),
 * окремо для кожного користувача. Чернетка зникає, коли сервер зберіг лист; не зберіг — лишається.
 *
 * Запис — як у «місця в уроці»: { [id вправи]: { …, at } }, тож друга копія зводить їх однаково (новіше — у кожній вправі).
 */
import type { KeyValueStorage } from './offline-copy.ts';
import { phoneSaved } from './phone-signal.ts';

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

interface StoredDraft extends LetterDraft {
  at: number;
}

export const DRAFT_PREFIX = 'cs_letter_drafts_';
export const DRAFT_TTL_MS = 14 * 24 * 60 * 60 * 1000;
/** Скільки недописаних листів пам'ятаємо — найсвіжіші */
export const DRAFT_KEEP = 10;

export const draftKey = (userId: string): string => `${DRAFT_PREFIX}${userId}`;

function readAll(raw: string | null | undefined): Record<string, StoredDraft> {
  try {
    const data = JSON.parse(raw ?? 'null') as unknown;
    return data && typeof data === 'object' && !Array.isArray(data) ? (data as Record<string, StoredDraft>) : {};
  } catch {
    return {};
  }
}

const isEmpty = (d: LetterDraft): boolean => d.parts.every((p) => !p.trim());

/** Записати чернетку; порожню, старші за 14 днів і зайві (понад 10) — прибрати. */
export function saveLetterDraft(storage: KeyValueStorage | null, userId: string | null, exerciseId: string, draft: LetterDraft, now: number): void {
  if (isEmpty(draft)) {
    clearLetterDraft(storage, userId, exerciseId, now);
    return;
  }
  if (!storage || !userId) return;
  try {
    const all = { ...readAll(storage.getItem(draftKey(userId))), [exerciseId]: { ...draft, at: now } };
    const fresh = Object.entries(all)
      .filter(([, d]) => typeof d?.at === 'number' && now - d.at <= DRAFT_TTL_MS)
      .sort(([, a], [, b]) => b.at - a.at)
      .slice(0, DRAFT_KEEP);
    storage.setItem(draftKey(userId), JSON.stringify(Object.fromEntries(fresh)));
    phoneSaved(draftKey(userId));
  } catch {
    // сховище заборонене чи переповнене — лист пишеться, лише без чернетки
  }
}

/** Прибрати чернетку, записану не пізніше за `upTo`: новіша — це вже інший лист, поки зберігався попередній. */
export function clearLetterDraft(storage: KeyValueStorage | null, userId: string | null, exerciseId: string, upTo: number): void {
  if (!storage || !userId) return;
  try {
    const all = readAll(storage.getItem(draftKey(userId)));
    if (!(exerciseId in all) || all[exerciseId]?.at > upTo) return;
    delete all[exerciseId];
    if (Object.keys(all).length) storage.setItem(draftKey(userId), JSON.stringify(all));
    else storage.removeItem(draftKey(userId));
    phoneSaved(draftKey(userId));
  } catch {
    // немає сховища — немає й чернетки
  }
}

/** «Почати з початку» в «Профілі»: забути всі недописані листи користувача. */
export function clearLetterDrafts(storage: KeyValueStorage | null, userId: string | null): void {
  try {
    if (!storage || !userId) return;
    storage.removeItem(draftKey(userId));
    phoneSaved(draftKey(userId));
  } catch {
    // немає сховища — немає й чернеток
  }
}

const isStep = (v: unknown, max: number): v is number => typeof v === 'number' && Number.isInteger(v) && v >= 0 && v <= max;

/** Запис сховища → чернетка цього листа або null (немає, застаріла, зіпсована або в завданні інша кількість кроків). */
export function readLetterDraft(raw: string | null | undefined, exerciseId: string, steps: number, now: number): LetterDraft | null {
  const d: Partial<StoredDraft> | undefined = readAll(raw)[exerciseId];
  if (!d || typeof d !== 'object' || typeof d.at !== 'number' || now - d.at > DRAFT_TTL_MS) return null;
  const { parts, step, reached } = d;
  if (!Array.isArray(parts) || parts.length !== steps || parts.some((p) => typeof p !== 'string')) return null;
  if (!isStep(reached, steps) || !isStep(step, reached)) return null;
  const draft = { parts, step, reached, helped: d.helped === true };
  return isEmpty(draft) ? null : draft;
}

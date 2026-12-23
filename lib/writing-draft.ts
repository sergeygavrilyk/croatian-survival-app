/**
 * Чернетка довгого тексту (§57): 100–150 слів — це 20 хвилин, тож закрита сторінка чи дзвінок не мають їх забрати.
 * Лише на цьому телефоні (localStorage), окремо для кожного користувача; на сервер іде тільки готова спроба.
 * Прибираємо, коли текст завершено («Далі»), після «Почати з початку» і через 30 днів.
 */
import type { KeyValueStorage } from './offline-copy.ts';

interface StoredDraft {
  text: string;
  at: number;
}

export const DRAFT_PREFIX = 'cs_writing_drafts_';
export const DRAFT_TTL_MS = 30 * 24 * 60 * 60 * 1000;
/** Скільки чернеток пам'ятаємо — найсвіжіші */
export const DRAFT_KEEP = 20;

export const draftKey = (userId: string): string => `${DRAFT_PREFIX}${userId}`;

function readAll(raw: string | null | undefined): Record<string, StoredDraft> {
  try {
    const data = JSON.parse(raw ?? 'null') as unknown;
    if (!data || typeof data !== 'object' || Array.isArray(data)) return {};
    return Object.fromEntries(
      Object.entries(data as Record<string, Partial<StoredDraft> | null>).filter(
        (e): e is [string, StoredDraft] => typeof e[1]?.text === 'string' && typeof e[1]?.at === 'number',
      ),
    );
  } catch {
    return {};
  }
}

export function readDraft(storage: KeyValueStorage | null, userId: string | null, exerciseId: string, now: number): string {
  if (!storage || !userId) return '';
  try {
    const d = readAll(storage.getItem(draftKey(userId)))[exerciseId];
    return d && now - d.at <= DRAFT_TTL_MS ? d.text : '';
  } catch {
    return '';
  }
}

/** Записати чернетку; порожній текст — прибрати її. */
export function saveDraft(storage: KeyValueStorage | null, userId: string | null, exerciseId: string, text: string, now: number): void {
  if (!storage || !userId) return;
  try {
    const all = readAll(storage.getItem(draftKey(userId)));
    delete all[exerciseId];
    if (text.trim()) all[exerciseId] = { text, at: now };
    const fresh = Object.entries(all)
      .filter(([, d]) => now - d.at <= DRAFT_TTL_MS)
      .sort(([, a], [, b]) => b.at - a.at)
      .slice(0, DRAFT_KEEP);
    if (fresh.length) storage.setItem(draftKey(userId), JSON.stringify(Object.fromEntries(fresh)));
    else storage.removeItem(draftKey(userId));
  } catch {
    // сховище заборонене чи переповнене — писати можна, лише без чернетки
  }
}

/** «Почати з початку» в «Профілі»: забути всі чернетки користувача. */
export function clearDrafts(storage: KeyValueStorage | null, userId: string | null): void {
  try {
    if (userId) storage?.removeItem(draftKey(userId));
  } catch {
    // немає сховища — немає й чернеток
  }
}

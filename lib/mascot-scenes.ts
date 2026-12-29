/**
 * Найлегша частина талісмана (lib/mascot.ts): хто обраний і сцени для порожніх сторінок. Окремим файлом, бо сторінки 404 і
 * помилки входять у код кожної сторінки (lib/js-budget.ts); імена й описи талісманів їм не потрібні.
 */

export const MASCOT_KINDS = ['pjegica', 'sime', 'tocka'] as const;
export type MascotKind = (typeof MASCOT_KINDS)[number];

/** Коли користувач ще не обрав — показуємо Pjegica. */
export const DEFAULT_MASCOT: MascotKind = 'pjegica';

/** Перші макети (2026-10-20) зберігали female / male — у браузері таке значення ще могло лишитися. */
const LEGACY: Record<string, MascotKind> = { female: 'pjegica', male: 'sime' };

/** Значення з бази чи браузера → відомий талісман або null (не обрано / невідоме). */
export function parseMascot(value: unknown): MascotKind | null {
  if (typeof value !== 'string') return null;
  if ((MASCOT_KINDS as readonly string[]).includes(value)) return value as MascotKind;
  return LEGACY[value] ?? null;
}

/** Сцени для порожніх сторінок, «немає мережі» й повернення після перерви (UI-010, UI-014): малюнок `public/mascot/scenes/<сцена>-<талісман>.svg` і репліка хорватською. */
export const MASCOT_SCENES = {
  '404': { hr: 'Izgubili smo se!', ua: 'Ми заблукали!' },
  'no-mistakes': { hr: 'Svaka čast!', ua: 'Молодець!' },
  'all-done': { hr: 'Vidimo se sutra!', ua: 'До завтра!' },
  'no-word': { hr: 'Nema te riječi!', ua: 'Такого слова немає!' },
  offline: { hr: 'Nema signala!', ua: 'Немає зв’язку!' },
  'welcome-back': { hr: 'Jeste li za kavu?', ua: 'Вип’ємо кави?' },
} as const;
export type MascotSceneName = keyof typeof MASCOT_SCENES;

/** Малюнок сцени з обраним (або типовим) талісманом. */
export function sceneSrc(scene: MascotSceneName, value: unknown): string {
  return `/mascot/scenes/${scene}-${parseMascot(value) ?? DEFAULT_MASCOT}.svg`;
}

/** Ключ копії вибору в браузері (localStorage). */
export const MASCOT_STORAGE_KEY = 'croatia.mascot';

/** Прочитати вибір у браузері; недоступне сховище (приватне вікно тощо) — null. */
export function readStoredMascot(storage: Pick<Storage, 'getItem'> | null | undefined): MascotKind | null {
  try {
    return parseMascot(storage?.getItem(MASCOT_STORAGE_KEY));
  } catch {
    return null;
  }
}

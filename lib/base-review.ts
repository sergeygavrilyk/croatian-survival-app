/**
 * Що після уроку йде в повторення саме. Чиста логіка, без БД; тести — lib/base-review.test.ts.
 *
 * Проба: у модулях зі списку нижче — лише слова бази (`lexemes.base_level`), решту слів уроку людина додає сама
 * на підсумку (components/lesson/OptionalWords.tsx). В інших модулях — як досі, усі слова уроку.
 * Вимкнути пробу — прибрати модуль зі списку: прогрес людей від цього не змінюється.
 */
import { isLevelAtMost, isLevelCode } from './levels.ts';

export const BASE_REVIEW_MODULES: readonly string[] = ['A0.7'];

/** Чи діє в модулі правило «лише база» (рівень уроку + номер модуля). */
export function reviewsBaseOnly(level: string | null | undefined, moduleOrder: number | null | undefined): boolean {
  return Boolean(level) && typeof moduleOrder === 'number' && BASE_REVIEW_MODULES.includes(`${level}.${moduleOrder}`);
}

/** Слово бази цього рівня або нижчого. Слово вищої бази повернеться у своєму рівні, без бази — слово за темою. */
export function isBaseWord(baseLevel: string | null | undefined, lessonLevel: string | null | undefined): boolean {
  return isLevelCode(lessonLevel) && isLevelAtMost(baseLevel, lessonLevel);
}

/** Слова уроку, які самі в повторення не йдуть; поза пробою — порожньо. */
export function optionalWordIds(
  words: ReadonlyArray<{ id: string; base_level?: string | null }>,
  level: string | null | undefined,
  moduleOrder: number | null | undefined,
): string[] {
  if (!reviewsBaseOnly(level, moduleOrder)) return [];
  return words.filter((w) => !isBaseWord(w.base_level, level)).map((w) => w.id);
}

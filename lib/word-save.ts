/**
 * Слово → у повторення (тренажер): спільна логіка для словника і читання. Без БД.
 * Нове слово стає в чергу «на сьогодні» (interval 0); уже збережене не скидаємо (ignoreDuplicates).
 */

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Чи схоже значення на id запису (uuid). */
export function isUuid(value: unknown): value is string {
  return typeof value === 'string' && UUID_RE.test(value);
}

export interface NewWordProgress {
  user_id: string;
  lexeme_id: string;
  /** 0 — на сьогодні; 1 — на завтра (слово з підсумку уроку) */
  interval_days: 0 | 1;
  repetition_count: 0;
  next_review_date: string;
}

/** Рядок user_progress для нового слова: повторити сьогодні. */
export function newWordProgress(userId: string, lexemeId: string, now: Date): NewWordProgress {
  return {
    user_id: userId,
    lexeme_id: lexemeId,
    interval_days: 0,
    repetition_count: 0,
    next_review_date: now.toISOString(),
  };
}

/** Слово уроку, яке людина вибрала на підсумку: перший повтор — завтра, як у слів, що додались самі. */
export function lessonWordProgress(userId: string, lexemeId: string, tomorrow: Date): NewWordProgress {
  return { ...newWordProgress(userId, lexemeId, tomorrow), interval_days: 1 };
}

/** Значення перекладу окремо: «у (кого), біля; при» → у · біля · при. */
const meanings = (ua: string | null | undefined): string[] =>
  (ua ?? '').toLowerCase().replace(/\([^)]*\)/g, ' ').split(/[;,/]/).map((m) => m.trim()).filter(Boolean);

/**
 * Одна лема — кілька слів (kod «код» і kod «у, біля»): беремо те, чий переклад має найбільше спільних значень із `ua`.
 * Немає перекладу чи спільних значень — перше зі списку. Порожній список — null.
 */
export function pickByTranslation<T extends { ukrainian_translation?: string | null }>(rows: readonly T[], ua?: string): T | null {
  const wanted = new Set(meanings(ua));
  let best: T | null = null;
  let bestScore = -1;
  for (const row of rows) {
    const score = meanings(row.ukrainian_translation).filter((m) => wanted.has(m)).length;
    if (score > bestScore) [best, bestScore] = [row, score];
  }
  return best;
}

/** До `max` прикладів слова з поля lexemes.examples (jsonb): лише непорожні рядки, без повторів. */
export function wordExamples(raw: unknown, max = 2): string[] {
  if (!Array.isArray(raw)) return [];
  const out: string[] = [];
  for (const item of raw) {
    if (typeof item !== 'string') continue;
    const text = item.replace(/\s+/g, ' ').trim();
    if (text && !out.includes(text)) out.push(text);
    if (out.length >= max) break;
  }
  return out;
}

/**
 * «Складіть речення»: плитки без підказок і кілька правильних порядків слів. Чиста логіка; тести — sentence.test.ts.
 *
 * Велика літера й крапка на плитках видавали перше й останнє слово. Тому в `exercises.task` вправи лежить
 *   { tiles: слова з малої літери й без розділових знаків (власні назви — з великої), orders: інші правильні порядки }.
 * Без цих даних (стара копія уроку на телефоні, новий ще не доповнений урок) — плитки з `options` і один порядок, як раніше:
 * прибрати підказку, не знаючи інших порядків, означало б карати за правильну відповідь.
 */
import { checkSentence, normalizeSentence, type SentenceVerdict } from './mistakes.ts';

/** Ті самі слова (плитки), що й у головній відповіді, — порядок не важить. */
export function sameTiles(a: string, b: string): boolean {
  const words = (s: string) => normalizeSentence(s).split(' ').filter(Boolean).sort().join(' ');
  return words(a) !== '' && words(a) === words(b);
}

/** Головна відповідь + інші порядки; порядок з іншими словами чи повтор відкидаємо (захист від помилки в даних). */
export function sentenceOrders(answer: string, orders: unknown): string[] {
  const main = answer.trim();
  if (!main) return [];
  const out = [main];
  for (const alt of Array.isArray(orders) ? orders : []) {
    if (typeof alt !== 'string' || !alt.trim() || !sameTiles(alt, main)) continue;
    if (out.some((x) => normalizeSentence(x) === normalizeSentence(alt))) continue;
    out.push(alt.trim());
  }
  return out;
}

/** Найкращий збіг складеного речення з правильними: котрий порядок і наскільки точно (exact → diacritics → wrong). */
export function matchSentence(text: string, answers: ReadonlyArray<string>): { verdict: SentenceVerdict; answer: string | null } {
  let best: { verdict: SentenceVerdict; answer: string | null } = { verdict: 'wrong', answer: null };
  for (const answer of answers) {
    const verdict = checkSentence(text, answer);
    if (verdict === 'exact') return { verdict, answer };
    if (verdict === 'diacritics' && best.answer === null) best = { verdict, answer };
  }
  return best;
}

export interface SentenceTask {
  /** Слова для плиток (сирі — їх ще перемішають) */
  tiles: unknown;
  /** Правильні речення, головне — першим */
  answers: string[];
}

/** Плитки й правильні порядки вправи. */
export function parseSentenceTask(exercise: { correct_answer: string; options: unknown; task?: unknown }): SentenceTask {
  const { correct_answer: answer, options, task } = exercise;
  const raw = task && typeof task === 'object' ? (task as { tiles?: unknown; orders?: unknown }) : null;
  const tiles = Array.isArray(raw?.tiles) ? raw.tiles.filter((t): t is string => typeof t === 'string' && t.trim() !== '') : [];
  if (!sameTiles(tiles.join(' '), answer)) return { tiles: options, answers: [answer] };
  return { tiles, answers: sentenceOrders(answer, raw?.orders) };
}

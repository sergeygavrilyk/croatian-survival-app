/**
 * «Виправте помилку» (`fix_error`, B1): у хорватському реченні одне слово неправильне — натиснути його й написати правильно.
 * `question_text` — речення з помилкою, `correct_answer` — правильне; яке слово хибне, видно з різниці, тож у даних
 * його не повторюємо. Перевірка без AI. Чиста логіка без БД і браузера; тести — fix-error.test.ts.
 */
import { normalizeAnswer } from './answer.ts';
import { normalizeCroatian } from './srs.ts';

export const FIX_ERROR_TYPE = 'fix_error';
/** Після стількох хибних виборів слово з помилкою показуємо самі. */
export const FIX_MAX_MISSES = 2;

export interface FixWord {
  before: string;
  word: string;
  after: string;
}

export interface FixTask {
  /** Слова речення з помилкою; розділові знаки — окремо (на кнопці — лише слово) */
  words: FixWord[];
  /** Котре слово хибне */
  index: number;
  wrong: string;
  right: string;
  accept: string[];
  sentence: string;
  /** Чому так — українською; хорватське в «лапках» */
  why_ua: string;
}

const CYRILLIC = /[Ѐ-ӿ]/;

function split(sentence: string): FixWord[] {
  return sentence.trim().split(/\s+/).filter(Boolean).map((t) => {
    const m = t.match(/^([^\p{L}\p{N}]*)(.*?)([^\p{L}\p{N}]*)$/u)!;
    return { before: m[1], word: m[2], after: m[3] };
  });
}

/** Завдання вправи; некоректне (різниця — не одне слово, немає пояснення) — null, вправу пропускаємо. */
export function parseFixTask(question: unknown, answer: unknown, raw: unknown): FixTask | null {
  if (typeof question !== 'string' || typeof answer !== 'string' || !raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  const why = typeof r.why_ua === 'string' ? r.why_ua.trim() : '';
  if (!why || CYRILLIC.test(question) || CYRILLIC.test(answer)) return null;
  const words = split(question);
  const good = split(answer).map((w) => w.word);
  const bad = words.map((w) => w.word);
  let from = 0;
  while (from < bad.length && from < good.length && bad[from] === good[from]) from += 1;
  let tail = 0;
  while (tail < bad.length - from && tail < good.length - from && bad[bad.length - 1 - tail] === good[good.length - 1 - tail]) tail += 1;
  const right = good.slice(from, good.length - tail);
  if (bad.length - tail - from !== 1 || right.length < 1 || right.length > 2 || !bad[from]) return null;
  const accept = Array.isArray(r.accept) ? r.accept.filter((a): a is string => typeof a === 'string' && a.trim() !== '').map((a) => a.trim()) : [];
  return { words, index: from, wrong: bad[from], right: right.join(' '), accept, sentence: answer.trim(), why_ua: why };
}

export type FixVerdict = 'exact' | 'diacritics' | 'wrong' | 'empty';

/**
 * Перевірка написаного слова. Одруківок не пробачаємо: різниця в одну літеру (te / ti) — це і є помилка.
 * Без діакритик — зараховуємо, крім випадку, коли помилка саме в них. Можна написати й ціле речення.
 */
export function checkFix(task: Pick<FixTask, 'wrong' | 'right' | 'accept' | 'sentence'>, input: string): FixVerdict {
  const given = normalizeAnswer(input);
  if (!given) return 'empty';
  const variants = [task.right, ...task.accept, task.sentence].map(normalizeAnswer);
  if (variants.includes(given)) return 'exact';
  const plain = normalizeCroatian(given);
  const marksMatter = normalizeCroatian(normalizeAnswer(task.wrong)) === normalizeCroatian(normalizeAnswer(task.right));
  return !marksMatter && variants.some((v) => normalizeCroatian(v) === plain) ? 'diacritics' : 'wrong';
}

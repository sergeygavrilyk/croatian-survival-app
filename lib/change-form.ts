/**
 * «Змініть форму слова» (`change_form`): у реченні — слово в словниковій формі, людина пише потрібну: «Trebam [karta] za Zadar.» → kartu.
 * `question_text` — речення з пропуском «___», `correct_answer` — форма; `task`: {base, ua, rule_ua, accept?}.
 * Перевірка без AI. Чиста логіка без БД і браузера; тести — change-form.test.ts.
 */
import { normalizeAnswer } from './answer.ts';
import { normalizeCroatian } from './srs.ts';

export const CHANGE_FORM_TYPE = 'change_form';

export interface FormTask {
  /** Речення до й після пропуску */
  before: string;
  after: string;
  /** Словникова форма */
  base: string;
  right: string;
  accept: string[];
  /** Ціле правильне речення */
  sentence: string;
  /** Переклад речення: за ним видно особу, число й час */
  ua: string;
  /** Правило одним-двома реченнями; хорватське — в «лапках». Його ж показує «Підказка», тож самої відповіді тут немає */
  rule_ua: string;
}

const CYRILLIC = /[Ѐ-ӿ]/;
const text = (v: unknown): string => (typeof v === 'string' ? v.trim() : '');

/** Завдання вправи; некоректне — null, вправу пропускаємо. */
export function parseFormTask(question: unknown, answer: unknown, raw: unknown): FormTask | null {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  const [base, ua, rule, right] = [text(r.base), text(r.ua), text(r.rule_ua), text(answer)];
  const parts = text(question).split(/_{2,}/);
  if (!base || !ua || !rule || !right || parts.length !== 2) return null;
  if (CYRILLIC.test(`${parts.join('')}${base}${right}`) || normalizeAnswer(base) === normalizeAnswer(right)) return null;
  const accept = Array.isArray(r.accept) ? r.accept.map(text).filter(Boolean) : [];
  return { before: parts[0], after: parts[1], base, right, accept, sentence: `${parts[0]}${right}${parts[1]}`, ua, rule_ua: rule };
}

export type FormVerdict = 'exact' | 'diacritics' | 'wrong' | 'empty';

/**
 * Перевірка форми. Одруківок не пробачаємо, на відміну від «Напишіть»: одна літера (karte / kartu) — це і є помилка.
 * Без діакритик — зараховуємо, крім випадку, коли форми відрізняються лише ними. Можна написати й ціле речення.
 */
export function checkForm(task: Pick<FormTask, 'base' | 'right' | 'accept' | 'before' | 'after'>, input: string): FormVerdict {
  const given = normalizeAnswer(input);
  if (!given) return 'empty';
  const forms = [task.right, ...task.accept];
  const variants = [...forms, ...forms.map((f) => `${task.before}${f}${task.after}`)].map(normalizeAnswer);
  if (variants.includes(given)) return 'exact';
  const plain = normalizeCroatian(given);
  const marksMatter = normalizeCroatian(normalizeAnswer(task.base)) === normalizeCroatian(normalizeAnswer(task.right));
  return !marksMatter && variants.some((v) => normalizeCroatian(v) === plain) ? 'diacritics' : 'wrong';
}

/** Що змінилося: спільний початок і нова частина — «kart» + «u». Спільного менше двох літер (ići → idem) — змінилося все слово. */
export function changedPart(base: string, right: string): { same: string; changed: string } {
  let n = 0;
  while (n < base.length && n < right.length && base[n] === right[n]) n += 1;
  if (n === right.length) n -= 1;
  return n < 2 ? { same: '', changed: right } : { same: right.slice(0, n), changed: right.slice(n) };
}

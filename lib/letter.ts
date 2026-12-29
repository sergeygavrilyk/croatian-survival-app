/**
 * «Лист по кроках» (`letter`, B1): людина пише по 1–2 речення за підказкою, застосунок складає з них лист.
 * Перевірка БЕЗ AI, як у письмі (lib/writing.ts): чи є головне в кожному кроці й діакритики; граматику повністю
 * не перевіряємо — так і написано на екрані. Чиста логіка без БД і браузера; тести — letter.test.ts.
 */
import { diacriticHints, MAX_ANSWER, parsePoints, pointDone, strings, wordsOf, type DiacriticHint, type WritingPoint } from './writing.ts';

export const LETTER_TYPE = 'letter';
export const LETTER_STEPS = { min: 3, max: 8 } as const;
/** Увесь лист — в одному рядку writing_attempts (text ≤ 1000). */
export const MAX_LETTER = MAX_ANSWER;

export interface LetterPoint extends WritingPoint {
  /** Що підказати, коли пункту бракує: «Додайте слово «jer» (бо)» */
  tip_ua?: string;
  /** Правильно, але зазвичай пишуть інакше («Dobar dan» подрузі): пункт зараховано, `ua` — порада поруч */
  advice?: LetterAdvice;
}

export interface LetterAdvice {
  keys: string[][];
  ua: string;
}

export interface LetterStep {
  /** Рядок плану: «Де ви були» */
  title_ua: string;
  /** Запитання кроку: «Що ви там робили?» */
  q_ua: string;
  /** «1–2 речення в минулому часі» */
  note_ua?: string;
  /** Початки речення — вставляються натисканням */
  starters: string[];
  /** Слова уроку */
  hints: string[];
  points: LetterPoint[];
  /** Зразок саме цього кроку */
  example: string;
}

export interface LetterTask {
  intro_ua?: string;
  /** Що перевірити самому, коли лист готовий: «чи всюди минулий час?» */
  reread_ua?: string;
  steps: LetterStep[];
}

const CYRILLIC = /[Ѐ-ӿ]/;
const text = (v: unknown): string => (typeof v === 'string' ? v.trim() : '');

/** Порада пункту: немає — undefined; без тексту чи ключів — null (завдання некоректне). */
function parseAdvice(point: unknown): LetterAdvice | null | undefined {
  const raw = (point as Record<string, unknown> | null)?.advice;
  if (raw === undefined || raw === null) return undefined;
  const [advice] = parsePoints([raw]);
  return advice ?? null;
}

function parseStep(raw: unknown): LetterStep | null {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  const [title, question, note, example] = [text(r.title_ua), text(r.q_ua), text(r.note_ua), text(r.example)];
  const tips = Array.isArray(r.points) ? r.points.map((p) => text((p as Record<string, unknown> | null)?.tip_ua)) : [];
  const advice = Array.isArray(r.points) ? r.points.map(parseAdvice) : [];
  const parsed = parsePoints(r.points);
  if (!title || !question || !example || CYRILLIC.test(example) || !parsed.length || parsed.length !== tips.length) return null;
  if (advice.some((a) => a === null)) return null;
  return {
    title_ua: title,
    q_ua: question,
    ...(note ? { note_ua: note } : {}),
    starters: strings(r.starters),
    hints: strings(r.hints),
    points: parsed.map((p, i) => ({ ...p, ...(tips[i] ? { tip_ua: tips[i] } : {}), ...(advice[i] ? { advice: advice[i] } : {}) })),
    example,
  };
}

/** Завдання з колонки exercises.task; некоректне — null (вправу тоді пропускаємо, урок не ламається). */
export function parseLetterTask(raw: unknown): LetterTask | null {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  if (!Array.isArray(r.steps) || r.steps.length < LETTER_STEPS.min || r.steps.length > LETTER_STEPS.max) return null;
  const steps = r.steps.map(parseStep);
  if (steps.some((s) => s === null)) return null;
  const [intro, reread] = [text(r.intro_ua), text(r.reread_ua)];
  return { ...(intro ? { intro_ua: intro } : {}), ...(reread ? { reread_ua: reread } : {}), steps: steps as LetterStep[] };
}

export interface StepCheck {
  /** advice_ua — пункт є, але зазвичай пишуть інакше */
  points: Array<{ ua: string; done: boolean; tip_ua?: string; advice_ua?: string }>;
  correct: boolean;
  diacritics: DiacriticHint[];
  tooShort: boolean;
}

export function checkStep(step: LetterStep, input: string): StepCheck {
  const words = wordsOf(input, 'hr');
  const tooShort = words.length < 2;
  const points = step.points.map((p) => {
    const usual = !tooShort && pointDone(words, p, 'hr');
    const advised = !tooShort && !usual && p.advice !== undefined && pointDone(words, p.advice, 'hr');
    return {
      ua: p.ua,
      done: usual || advised,
      ...(p.tip_ua ? { tip_ua: p.tip_ua } : {}),
      ...(advised && p.advice ? { advice_ua: p.advice.ua } : {}),
    };
  });
  return {
    points,
    correct: points.every((p) => p.done),
    diacritics: diacriticHints(input, [...step.starters, ...step.hints, step.example]),
    tooShort,
  };
}

export interface LetterCheck {
  /** Чи є головне в кожному кроці */
  steps: boolean[];
  done: number;
  total: number;
  correct: boolean;
  diacritics: DiacriticHint[];
}

/** Увесь лист: `parts` — текст кожного кроку по черзі; кроку без тексту бракує. */
export function checkLetter(task: LetterTask, parts: readonly string[]): LetterCheck {
  const checks = task.steps.map((s, i) => checkStep(s, parts[i] ?? ''));
  const steps = checks.map((c) => c.correct);
  const done = steps.filter(Boolean).length;
  const seen = new Set<string>();
  return {
    steps,
    done,
    total: steps.length,
    correct: done === steps.length,
    diacritics: checks.flatMap((c) => c.diacritics).filter((d) => !seen.has(d.correct) && seen.add(d.correct)),
  };
}

/** Лист одним текстом: крок — абзац. */
export function letterText(parts: readonly string[]): string {
  return parts.map((p) => p.trim()).filter(Boolean).join('\n');
}

/** Скільки знаків ще можна написати в кроці `i`, щоб увесь лист умістився в MAX_LETTER. */
export function roomForStep(parts: readonly string[], i: number): number {
  const others = letterText(parts.filter((_, j) => j !== i)).length;
  return Math.max(0, MAX_LETTER - others - 1);
}

export function letterWords(parts: readonly string[]): number {
  return wordsOf(parts.join(' '), 'hr').length;
}

/** Шматки листа для озвучення: по реченнях, кожен — один запит (≤ `max` знаків). */
export function letterSentences(parts: readonly string[], max = 180): string[] {
  return parts
    .flatMap((p) => p.split(/(?<=[.!?…])\s+|\n+/))
    .flatMap((s) => {
      const out: string[] = [];
      let rest = s.trim();
      while (rest.length > max) {
        const cut = rest.lastIndexOf(' ', max);
        out.push(rest.slice(0, cut > 0 ? cut : max));
        rest = rest.slice(cut > 0 ? cut + 1 : max).trim();
      }
      return rest ? [...out, rest] : out;
    });
}

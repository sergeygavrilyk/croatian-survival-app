/**
 * Вправа «Прослухайте діалог чи оголошення» (`listening_dialogue`, рішення власника 2026-11-12,
 * docs/proposals/2026-11-12_listening_dialogue.md). Чиста логіка без БД і браузера; тести — listening.test.ts.
 *
 * Людина слухає запис (репліка за реплікою, тексту не видно), до 3 разів, можна «Повільніше»,
 * і відповідає на 2–3 запитання українською: вибір із варіантів або коротка відповідь (цифра / слово, з A2.8).
 * Після відповіді відкривається текст запису з перекладом. Перевірка — без AI.
 *
 * Довге слухання (`task.long`, B1): 8–12 реплік однієї людини, 1–2 хв, рівно 4 запитання; спершу запитання, потім запис.
 * Коротка відповідь своїми словами — за ключами-основами, як у письмі (lib/writing.ts).
 */
import { shuffled } from './random.ts';
import { normalizeCroatian } from './srs.ts';
import { pointDone, strings, wordsOf } from './writing.ts';

export const LISTENING_TYPE = 'listening_dialogue';
export const LISTENING_KINDS = ['dialogue', 'announcement', 'voicemail', 'forecast', 'news', 'story', 'report', 'advice'] as const;
export type ListeningKind = (typeof LISTENING_KINDS)[number];

/** Найдовша репліка: один запит озвучення (як шматки текстів для читання, lib/reading.ts). */
export const LISTENING_MAX_LINE = 180;
export const DEFAULT_MAX_PLAYS = 3;
/** Довге слухання: скільки реплік і запитань. */
export const LONG_LISTENING = { minLines: 8, maxLines: 12, questions: 4 } as const;
/** Пауза між репліками: звичайно / «Повільніше». */
export const PAUSE_MS = { normal: 450, slow: 1400 } as const;

export interface ListeningLine {
  /** Хто говорить (діалог); в оголошенні — немає */
  speaker?: string;
  hr: string;
  ua: string;
}

export interface ChoiceQuestion {
  kind: 'choice';
  q_ua: string;
  options: string[];
  correct: number;
  /** Репліка, де є відповідь (підсвічуємо в тексті після відповіді) */
  answer_turn?: number;
  /** Саме ці слова репліки підсвітити; немає — всю репліку */
  answer_hr?: string;
}

export interface ShortQuestion {
  kind: 'short';
  q_ua: string;
  /** Правильна відповідь, як її показати («11.30», «Supetar») */
  answer_text: string;
  /** Інші правильні написання («11:30», «пів на дванадцяту») */
  accept: string[];
  /** Відповідь своїми словами: основи слів, які всі мають бути (хорватською чи українською) */
  keys?: string[][];
  answer_turn?: number;
  answer_hr?: string;
}

export type ListeningQuestion = ChoiceQuestion | ShortQuestion;

export interface ListeningTask {
  kind: ListeningKind;
  situation_ua: string;
  script: ListeningLine[];
  questions: ListeningQuestion[];
  max_plays: number;
  /** Довге слухання — власний екран (LongListeningExercise) */
  long: boolean;
}

const text = (v: unknown): string => (typeof v === 'string' ? v.replace(/\s+/g, ' ').trim() : '');
const CYRILLIC = /[Ѐ-ӿ]/;

function parseQuestion(raw: unknown, script: readonly ListeningLine[]): ListeningQuestion | null {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  const q = text(r.q_ua);
  if (!q) return null;
  const turn = Number.isInteger(r.answer_turn) && (r.answer_turn as number) >= 0 && (r.answer_turn as number) < script.length
    ? (r.answer_turn as number)
    : undefined;
  const mark = text(r.answer_hr);
  const place = {
    ...(turn !== undefined ? { answer_turn: turn } : {}),
    ...(turn !== undefined && mark && script[turn].hr.includes(mark) ? { answer_hr: mark } : {}),
  };
  if (Array.isArray(r.options)) {
    const options = r.options.map(text);
    if (options.length < 2 || options.length > 4 || options.some((o) => !o) || new Set(options).size !== options.length) return null;
    const correct = r.correct;
    if (!Number.isInteger(correct) || (correct as number) < 0 || (correct as number) >= options.length) return null;
    return { kind: 'choice', q_ua: q, options, correct: correct as number, ...place };
  }
  const answer = text(r.answer_text);
  if (!answer) return null;
  const accept = Array.isArray(r.accept) ? r.accept.map(text).filter(Boolean) : [];
  const keys = Array.isArray(r.keys) ? r.keys.map(strings).filter((k) => k.length > 0) : [];
  return { kind: 'short', q_ua: q, answer_text: answer, accept, ...(keys.length ? { keys } : {}), ...place };
}

/** Завдання з колонки exercises.task; некоректне — null (вправу тоді пропускаємо, урок не ламається). */
export function parseListeningTask(raw: unknown): ListeningTask | null {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  const kind = (LISTENING_KINDS as readonly string[]).includes(r.kind as string) ? (r.kind as ListeningKind) : null;
  const situation = text(r.situation_ua);
  if (!kind || !situation || !Array.isArray(r.script)) return null;
  const script: ListeningLine[] = [];
  for (const line of r.script) {
    if (!line || typeof line !== 'object' || Array.isArray(line)) return null;
    const l = line as Record<string, unknown>;
    const hr = text(l.hr);
    const ua = text(l.ua);
    if (!hr || !ua || hr.length > LISTENING_MAX_LINE || CYRILLIC.test(hr)) return null;
    const speaker = text(l.speaker);
    script.push({ ...(speaker ? { speaker } : {}), hr, ua });
  }
  if (script.length < 1 || script.length > 12) return null;
  if (!Array.isArray(r.questions)) return null;
  const questions = r.questions.map((q) => parseQuestion(q, script));
  if (questions.length < 1 || questions.length > 4 || questions.some((q) => q === null)) return null;
  const long = r.long === true;
  if (long && (script.length < LONG_LISTENING.minLines || questions.length !== LONG_LISTENING.questions)) return null;
  const plays = Number.isInteger(r.max_plays) ? Math.min(5, Math.max(1, r.max_plays as number)) : DEFAULT_MAX_PLAYS;
  return { kind, situation_ua: situation, script, questions: questions as ListeningQuestion[], max_plays: plays, long };
}

/**
 * Коротка відповідь для порівняння: без регістру, діакритик, крапки в кінці й зайвих пробілів;
 * час — до вигляду «11:30» (11.30, 11:30, 11 i 30, 11 h 30, 11,30).
 */
export function normalizeShortAnswer(input: string): string {
  return normalizeCroatian(input)
    .replace(/(\d{1,2})\s*(?:[:.,h]|\s+i\s+)\s*(\d{2})\b/g, '$1:$2')
    .replace(/[«»"„“”!?;]/g, ' ')
    .replace(/[.,]+$/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

/** Чи правильна коротка відповідь: збіг цілком або (своїми словами) є всі основи хоч одного ключа. Порожня — ні. */
export function checkShortAnswer(input: string, q: Pick<ShortQuestion, 'answer_text' | 'accept' | 'keys'>): boolean {
  const got = normalizeShortAnswer(input);
  if (!got) return false;
  if ([q.answer_text, ...q.accept].some((a) => normalizeShortAnswer(a) === got)) return true;
  if (!q.keys) return false;
  const point = { ua: '', keys: q.keys };
  return pointDone(wordsOf(input, 'hr'), point, 'hr');
}

export type ListeningAnswer = number | string | null;

export interface ListeningScore {
  /** По одному на запитання */
  results: boolean[];
  correct: number;
  total: number;
  /** Усі правильні — вправа правильна */
  outcome: 'correct' | 'wrong';
}

/** Оцінка відповідей: вибір — за індексом, коротка — checkShortAnswer. */
export function scoreListening(task: Pick<ListeningTask, 'questions'>, answers: readonly ListeningAnswer[]): ListeningScore {
  const results = task.questions.map((q, i) => {
    const a = answers[i];
    if (q.kind === 'choice') return a === q.correct;
    return typeof a === 'string' && checkShortAnswer(a, q);
  });
  const correct = results.filter(Boolean).length;
  return { results, correct, total: results.length, outcome: correct === results.length ? 'correct' : 'wrong' };
}

/** Чи всі запитання мають відповідь (кнопка «Перевірити»). */
export function allAnswered(task: Pick<ListeningTask, 'questions'>, answers: readonly ListeningAnswer[]): boolean {
  return task.questions.every((q, i) => {
    const a = answers[i];
    return q.kind === 'choice' ? typeof a === 'number' : typeof a === 'string' && a.trim() !== '';
  });
}

/** Скільки прослуховувань лишилось. */
export function playsLeft(plays: number, maxPlays: number): number {
  return Math.max(0, maxPlays - plays);
}

/** Репліки, де є відповіді (для підсвічування в тексті). */
export function answerTurns(task: Pick<ListeningTask, 'questions'>): Set<number> {
  return new Set(task.questions.flatMap((q) => (q.answer_turn !== undefined ? [q.answer_turn] : [])));
}

/** Варіанти в питаннях — у новому порядку; номер правильного переходить разом з ним. */
export function withShuffledOptions(task: ListeningTask, random: () => number): ListeningTask {
  return {
    ...task,
    questions: task.questions.map((q) => {
      if (q.kind !== 'choice') return q;
      const order = shuffled(q.options.map((_, i) => i), random);
      return { ...q, options: order.map((i) => q.options[i]), correct: order.indexOf(q.correct) };
    }),
  };
}

/** Приблизна тривалість запису, с: озвучення ≈ 13 знаків за секунду + паузи між репліками. */
export function estimateSeconds(script: ReadonlyArray<Pick<ListeningLine, 'hr'>>): number {
  const chars = script.reduce((n, l) => n + l.hr.length, 0);
  return Math.round(chars / 13 + ((script.length - 1) * PAUSE_MS.normal) / 1000);
}

/** «приблизно хвилина» — точний час звуку наперед не відомий, тож не обіцяємо секунд. */
export function durationLabel(seconds: number): string {
  if (seconds < 50) return 'менше хвилини';
  if (seconds <= 70) return 'приблизно хвилина';
  if (seconds < 100) return 'трохи більше хвилини';
  return 'приблизно 2 хвилини';
}

/** Частини репліки для підсвічування: лише слова-відповіді, якщо їх названо, інакше вся репліка. */
export function markedLine(task: Pick<ListeningTask, 'script' | 'questions'>, i: number): Array<{ text: string; mark: boolean }> {
  const line = task.script[i].hr;
  const own = task.questions.filter((q) => q.answer_turn === i);
  if (own.length === 0) return [{ text: line, mark: false }];
  if (own.some((q) => !q.answer_hr)) return [{ text: line, mark: true }];
  const parts: Array<{ text: string; mark: boolean }> = [];
  let at = 0;
  const spots = own
    .map((q) => ({ from: line.indexOf(q.answer_hr!), length: q.answer_hr!.length }))
    .sort((a, b) => a.from - b.from);
  for (const s of spots) {
    if (s.from < at) continue;
    if (s.from > at) parts.push({ text: line.slice(at, s.from), mark: false });
    parts.push({ text: line.slice(s.from, s.from + s.length), mark: true });
    at = s.from + s.length;
  }
  if (at < line.length) parts.push({ text: line.slice(at), mark: false });
  return parts;
}

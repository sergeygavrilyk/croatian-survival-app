/**
 * Сценарій уроку (екран components/LessonPlayer.tsx). Чиста логіка без БД; тести — lesson-flow.test.ts.
 *
 * Урок іде етапами: вступ → слова → діалоги → граматика (якщо є) → вправи → підсумок.
 * Вправи — від упізнавання до власного мовлення (вибір → вставити → написати → скласти →
 * аудіювання → прослухайте діалог чи оголошення → сказати вголос → написати повідомлення → перекажіть другу).
 * Неправильну вправу повторюємо один раз у кінці черги; письмо, переказ і «прослухайте діалог» — ні (людина вже бачила
 * зразок / текст запису, lib/writing.ts, lib/listening.ts).
 */

import { shuffled } from './random.ts';

export type LessonStage = 'intro' | 'words' | 'dialogue' | 'grammar' | 'practice' | 'summary';

export const EXERCISE_TYPES = [
  'multiple_choice',
  'fill_in_the_blank',
  'type_answer',
  'sentence_builder',
  'listening',
  'listening_dialogue',
  'speaking',
  'write_message',
  'mediation',
] as const;
export type ExerciseType = (typeof EXERCISE_TYPES)[number];

export function isExerciseType(t: string): t is ExerciseType {
  return (EXERCISE_TYPES as readonly string[]).includes(t);
}

/** Етапи уроку: порожні пропускаємо (немає граматики — немає етапу «граматика»). */
export function lessonStages(c: { words: number; dialogues: number; grammar: number; exercises: number }): LessonStage[] {
  const stages: LessonStage[] = ['intro'];
  if (c.words > 0) stages.push('words');
  if (c.dialogues > 0) stages.push('dialogue');
  if (c.grammar > 0) stages.push('grammar');
  if (c.exercises > 0) stages.push('practice');
  stages.push('summary');
  return stages;
}

/**
 * Порядок вправ: за типом (див. EXERCISE_TYPES), у межах типу — як в уроці.
 * Невідомі типи (старий застосунок / нові дані) пропускаємо, щоб урок не «зависав».
 */
export function orderExercises<T extends { exercise_type: string }>(exercises: readonly T[]): T[] {
  return exercises
    .map((ex, i) => ({ ex, i }))
    .filter(({ ex }) => isExerciseType(ex.exercise_type))
    .sort((a, b) => {
      const ra = EXERCISE_TYPES.indexOf(a.ex.exercise_type as ExerciseType);
      const rb = EXERCISE_TYPES.indexOf(b.ex.exercise_type as ExerciseType);
      return ra - rb || a.i - b.i;
    })
    .map(({ ex }) => ex);
}

/** Порядок вправ на одне проходження: типи — від простого до складного, у межах типу — щоразу по-новому. */
export function practiceOrder<T extends { exercise_type: string }>(exercises: readonly T[], random: () => number): T[] {
  return orderExercises(shuffled(exercises, random));
}

// ---------------------------------------------------------------- черга вправ
export interface PracticeState {
  /** id вправ, що лишилися (перша — поточна) */
  queue: string[];
  /** вправи, які вже раз поверталися в кінець черги */
  retried: string[];
  /** правильно з першої спроби */
  firstTry: string[];
  /** зрештою правильно (з першої або другої спроби) */
  solved: string[];
  /** пропущені (напр. «скажіть уголос», коли мікрофон недоступний) */
  skipped: string[];
  /** скільки всього різних вправ */
  total: number;
}

export function startPractice(ids: readonly string[]): PracticeState {
  const unique = [...new Set(ids)];
  return { queue: unique, retried: [], firstTry: [], solved: [], skipped: [], total: unique.length };
}

export type PracticeOutcome = 'correct' | 'wrong' | 'skipped';

/** Типи, які після помилки не повертаємо в чергу: людина вже бачила пункти й зразок. */
export const NO_RETRY_TYPES: ReadonlySet<string> = new Set(['write_message', 'mediation', 'listening_dialogue']);

/**
 * Відповідь на поточну вправу. Неправильна вперше — повториться в кінці черги; вдруге — ідемо далі.
 * allowRetry = false (письмо, переказ) — неправильну не повертаємо.
 */
export function answerCurrent(state: PracticeState, outcome: PracticeOutcome, allowRetry = true): PracticeState {
  const [current, ...rest] = state.queue;
  if (current === undefined) return state;
  const retried = state.retried.includes(current);
  if (outcome === 'correct') {
    return {
      ...state,
      queue: rest,
      solved: [...state.solved, current],
      firstTry: retried ? state.firstTry : [...state.firstTry, current],
    };
  }
  if (outcome === 'skipped') {
    return { ...state, queue: rest, skipped: [...state.skipped, current] };
  }
  if (!retried && allowRetry) {
    return { ...state, queue: [...rest, current], retried: [...state.retried, current] };
  }
  return { ...state, queue: rest };
}

/** Скільки різних вправ уже закрито (для смуги прогресу). */
export function practiceDone(state: PracticeState): number {
  return state.total - new Set(state.queue).size;
}

/** Чи поточна вправа — повтор після помилки. */
export function isRetry(state: PracticeState): boolean {
  return state.queue.length > 0 && state.retried.includes(state.queue[0]);
}

// ---------------------------------------------------------------- дрібниці для екрана
const CYRILLIC = /[Ѐ-ӿ]/;

/** Варіант відповіді українською (а не хорватською) — щоб не позначати його lang="hr". */
export function isUkrainian(text: string): boolean {
  return CYRILLIC.test(text);
}

/** Плитки для «склади речення» / «аудіювання»: ключ — позиція, тож однакові слова теж працюють. */
export function tilesFrom(options: unknown): Array<{ key: string; text: string }> {
  if (!Array.isArray(options)) return [];
  return options.filter((o): o is string => typeof o === 'string' && o.trim() !== '').map((text, i) => ({ key: `${i}:${text}`, text }));
}

/** Варіанти вибору: лише рядки, без повторів. */
export function choicesFrom(options: unknown): string[] {
  if (!Array.isArray(options)) return [];
  return [...new Set(options.filter((o): o is string => typeof o === 'string' && o.trim() !== ''))];
}

/** Варіанти вибору в новому порядку — щоб запам'ятовувалась відповідь, а не її місце. */
export function shuffledChoices(options: unknown, random: () => number): string[] {
  return shuffled(choicesFrom(options), random);
}

/** Плитки в новому порядку, але ніколи не готовою відповіддю (якщо переставити взагалі можливо). */
export function shuffledTiles(options: unknown, answer: string, random: () => number): Array<{ key: string; text: string }> {
  const tiles = tilesFrom(options);
  const solved = (list: typeof tiles) => list.map((t) => t.text).join(' ') === answer.trim().replace(/\s+/g, ' ');
  let out = shuffled(tiles, random);
  for (let i = 0; i < 10 && solved(out); i++) out = shuffled(tiles, random);
  return solved(out) ? [...out.slice(1), ...out.slice(0, 1)] : out;
}

/**
 * Підпис варіанта відповіді: лише перше значення, без пояснення в дужках
 * («як ви?; як справи? (ввічливо)» → «як ви?»). Значення через «; » — службовий формат перекладу.
 * Якщо два варіанти отримали б однаковий підпис — обидва лишаються повними.
 * Перевірка відповіді — як і була, за повним текстом варіанта.
 */
export function choiceLabels(options: readonly string[]): string[] {
  const short = options.map((o) => {
    if (!isUkrainian(o)) return o;
    const first = o.split(/\s*;\s+/)[0].trim();
    const bare = first.replace(/\s*\([^()]*\)$/, '').trim();
    return bare || first || o;
  });
  return short.map((label, i) => (short.indexOf(label) !== short.lastIndexOf(label) ? options[i] : label));
}

/**
 * Питання, що закінчується одним хорватським словом чи фразою в «лапках» («Що означає «hvala lijepa»?»),
 * ділимо на українську частину («Що означає?») і хорватське, щоб показати його окремим рядком з 🔊.
 * Інші питання (лапки всередині речення, кілька хорватських фрагментів, хорватське речення) — null.
 */
export function splitQuestion(text: string): { prompt: string; hr: string } | null {
  const m = text.trim().match(/^(.*?)\s*«([^«»]+)»\s*([?!.:]?)$/);
  if (!m) return null;
  const [, head, quoted, mark] = m;
  const hr = quoted.trim();
  if (isUkrainian(hr) || /[«»]/.test(head) || !isUkrainian(head)) return null;
  return { prompt: `${head.replace(/[\s:—–-]+$/, '')}${mark || ':'}`, hr };
}

/** Стільки мс після переходу на новий крок другий дотик по тому самому місцю вважаємо випадковим. */
export const DOUBLE_TAP_MS = 350;

/** Другий дотик подвійного натиску: крок щойно змінився (`steppedAt` = 0 — ще не змінювався). */
export function isDoubleTap(steppedAt: number, now: number): boolean {
  return steppedAt > 0 && now >= steppedAt && now - steppedAt < DOUBLE_TAP_MS;
}

/** Орієнтовна тривалість, якщо в уроці її не вказано: ~1 хв на 2 слова, діалог, вправу. */
export function estimateMinutes(c: { words: number; turns: number; exercises: number }): number {
  return Math.max(5, Math.round(c.words * 0.25 + c.turns * 0.2 + c.exercises * 0.5));
}

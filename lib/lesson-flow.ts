/**
 * Сценарій уроку (екран components/LessonPlayer.tsx). Чиста логіка без БД; тести — lesson-flow.test.ts.
 *
 * Урок іде етапами: вступ → історія (лише в уроках з історією, lib/story.ts) → слова → діалоги → граматика (якщо є) → вправи → підсумок.
 * Вправи — від упізнавання до власного мовлення (вибір → вставити → написати → змінити форму → скласти →
 * виправити помилку → аудіювання → прослухайте діалог чи оголошення → сказати вголос → написати повідомлення →
 * перекажіть другу → лист по кроках).
 * Неправильну вправу повторюємо один раз у кінці черги; письмо, переказ, лист і «прослухайте діалог» — ні (людина вже
 * бачила зразок / текст запису, lib/writing.ts, lib/letter.ts, lib/listening.ts).
 */

import { normalizeSentence } from './mistakes.ts';
import { shuffled } from './random.ts';

export type LessonStage = 'intro' | 'story' | 'words' | 'dialogue' | 'grammar' | 'practice' | 'summary';

export const EXERCISE_TYPES = [
  'multiple_choice',
  'fill_in_the_blank',
  'type_answer',
  'change_form',
  'sentence_builder',
  'fix_error',
  'listening',
  'listening_dialogue',
  'speaking',
  'write_message',
  'mediation',
  'letter',
] as const;
export type ExerciseType = (typeof EXERCISE_TYPES)[number];

export function isExerciseType(t: string): t is ExerciseType {
  return (EXERCISE_TYPES as readonly string[]).includes(t);
}

/** Етапи уроку: порожні пропускаємо (немає граматики — немає етапу «граматика», немає історії — урок починається зі слів). */
export function lessonStages(c: { story?: boolean; words: number; dialogues: number; grammar: number; exercises: number }): LessonStage[] {
  const stages: LessonStage[] = ['intro'];
  if (c.story) stages.push('story');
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
export const NO_RETRY_TYPES: ReadonlySet<string> = new Set(['write_message', 'mediation', 'listening_dialogue', 'letter']);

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

/** Скільки різних вправ уже закрито. */
export function practiceDone(state: PracticeState): number {
  return state.total - new Set(state.queue).size;
}

/** Чи поточна вправа — повтор після помилки. */
export function isRetry(state: PracticeState): boolean {
  return state.queue.length > 0 && state.retried.includes(state.queue[0]);
}

/**
 * Лічильник над вправою. Після помилки теж рухається: вправа вже була, а повтор рахуємо окремо —
 * «Вправа 5 з 17», потім «Повтор 1 з 3».
 */
export function practiceStep(state: PracticeState): { retry: boolean; number: number; of: number } {
  if (isRetry(state)) {
    const of = state.retried.length;
    return { retry: true, number: of - state.queue.length + 1, of };
  }
  const ahead = state.queue.filter((id) => !state.retried.includes(id)).length;
  return { retry: false, number: Math.min(state.total - ahead + 1, state.total), of: state.total };
}

/** Яку частину вправ пройдено, 0–1: відповіді / (вправи + повтори). Кожна відповідь, навіть неправильна, додає. */
export function practiceShare(state: PracticeState): number {
  const answersNeeded = state.total + state.retried.length;
  return answersNeeded > 0 ? (answersNeeded - state.queue.length) / answersNeeded : 1;
}

// ---------------------------------------------------------------- час і смуга прогресу
/** Орієнтовні хвилини на одиницю матеріалу. */
const MINUTES = { intro: 0.5, storyWord: 0.02, word: 0.25, turn: 0.2, rule: 0.5, exercise: 0.5 } as const;

export interface LessonSize {
  /** Слів в історії уроку; немає історії — 0 чи без поля */
  story?: number;
  words: number;
  /** Екранів на етапі «Слова»: порції й запитання до них (lib/word-portions.ts); одним списком — 1 чи без поля */
  wordScreens?: number;
  /** Реплік у кожному діалозі */
  turns: readonly number[];
  /** Правил граматики */
  rules: number;
  exercises: number;
}

/**
 * Смуга прогресу уроку, 0–100: етап займає стільки, скільки приблизно триває (не «кожен етап порівну»),
 * тож на першій вправі видно, що попереду ще близько половини уроку.
 */
export function lessonProgress(size: LessonSize, at: { stage: LessonStage; scene: number; practice: PracticeState }): number {
  if (at.stage === 'summary') return 100;
  const sum = (list: readonly number[]) => list.reduce((n, v) => n + v, 0);
  const parts: Array<[LessonStage, number]> = [
    ['intro', MINUTES.intro],
    ['story', (size.story ?? 0) * MINUTES.storyWord],
    ['words', size.words * MINUTES.word],
    ['dialogue', sum(size.turns) * MINUTES.turn],
    ['grammar', size.rules * MINUTES.rule],
    ['practice', size.exercises * MINUTES.exercise],
  ];
  const index = parts.findIndex(([stage]) => stage === at.stage);
  const before = sum(parts.slice(0, index).map(([, minutes]) => minutes));
  const inside =
    at.stage === 'dialogue'
      ? sum(size.turns.slice(0, at.scene)) * MINUTES.turn
      : at.stage === 'practice'
        ? parts[index][1] * practiceShare(at.practice)
        : at.stage === 'words'
          ? parts[index][1] * (at.scene / Math.max(size.wordScreens ?? 1, 1))
          : 0;
  return Math.round(((before + inside) / sum(parts.map(([, minutes]) => minutes))) * 100);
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

/** Плитки в новому порядку, але ніколи не готовою відповіддю — жодною з правильних (якщо переставити взагалі можливо). */
export function shuffledTiles(options: unknown, answer: string | readonly string[], random: () => number): Array<{ key: string; text: string }> {
  const tiles = tilesFrom(options);
  const text = (list: typeof tiles) => list.map((t) => t.text).join(' ');
  const answers = [answer].flat();
  const same = new Set(answers.map(normalizeSentence));
  const solved = (list: typeof tiles) => same.has(normalizeSentence(text(list)));
  const written = (list: typeof tiles) => answers.some((a) => text(list) === a.trim().replace(/\s+/g, ' '));
  let out = shuffled(tiles, random);
  for (let i = 0; i < 10 && solved(out); i++) out = shuffled(tiles, random);
  const tries = [out, [...out.slice(1), ...out.slice(0, 1)]];
  // Однакові слова («da, da, da») інакше не переставиш — тоді хоч не з тими самими розділовими знаками
  return tries.find((t) => !solved(t)) ?? tries.find((t) => !written(t)) ?? out;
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
    // «; » усередині дужок — частина пояснення («у нас (удома; у нашій країні)»), а не нове значення
    const first = o.split(/\s*;\s+(?![^()]*\))/)[0].trim();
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

export interface ExerciseHeading {
  /** Що зробити: «Що означає?», «Напишіть хорватською» */
  prompt: string;
  /** Саме слово чи речення; null — завдання без тексту (аудіювання) */
  main: string | null;
}

/**
 * Заголовок вправи — два рядки: що зробити й саме слово чи речення, без повторів
 * («Напишіть хорватською: «погано»» → «Напишіть хорватською» і «погано»). `title` — назва виду вправи.
 */
export function exerciseHeading(type: string, title: string, question: string): ExerciseHeading {
  if (type === 'listening') return { prompt: title, main: null };
  const m = question.trim().match(/^([^«»]*?)\s*«([^«»]+)»\s*([?!.:]?)$/);
  if (!m || !m[1] || !isUkrainian(m[1])) return { prompt: title, main: question };
  if (type === 'sentence_builder') return { prompt: title, main: m[2].trim() };
  if (type !== 'multiple_choice' && type !== 'type_answer') return { prompt: title, main: question };
  return { prompt: `${m[1].replace(/[\s:—–-]+$/, '')}${m[3] === '?' || m[3] === '!' ? m[3] : ''}`, main: m[2].trim() };
}

/** Слово уроку з перекладом — щоб пояснити помилку. */
export interface GlossaryWord {
  hr_text: string;
  ua_translation: string;
}

export interface ExplainedAnswer {
  /** Правильна відповідь хорватською (або та, що є, коли хорватського немає) */
  right: string;
  /** Її пара іншою мовою: «nema na čemu» — «нема за що» */
  pair: string | null;
  /** Що насправді означає вибране чи написане: { from: 'мені шкода', to: 'žao mi je' } */
  mistake: { from: string; to: string } | null;
}

const shortMeaning = (ua: string): string => choiceLabels([ua])[0];
const sameText = (a: string, b: string): boolean => a.trim().toLowerCase() === b.trim().toLowerCase();

/**
 * Відгук під відповіддю: правильна пара слів, а після помилки — що означає вибране, коли це слово є в уроці.
 * Речення з пропуском показуємо цілим.
 */
export function explainAnswer(
  exercise: { exercise_type: string; question_text: string; correct_answer: string },
  given: string | null,
  glossary: readonly GlossaryWord[],
): ExplainedAnswer {
  const { exercise_type: type, question_text: question, correct_answer: answer } = exercise;
  const { main } = exerciseHeading(type, '', question);
  let right = answer;
  let pair: string | null = null;
  if (type === 'fill_in_the_blank') {
    if (/_{2,}/.test(question)) right = question.replace(/_{2,}/, answer);
  } else if ((type === 'multiple_choice' || type === 'type_answer') && main && main !== question && isUkrainian(main) !== isUkrainian(answer)) {
    right = isUkrainian(answer) ? main : answer;
    pair = shortMeaning(isUkrainian(answer) ? answer : main);
  }
  let mistake: ExplainedAnswer['mistake'] = null;
  if (pair && given && !sameText(given, answer)) {
    const ua = isUkrainian(given);
    const word = glossary.find((w) => sameText(ua ? w.ua_translation : w.hr_text, given));
    if (word && !sameText(word.hr_text, right)) {
      mistake = ua ? { from: shortMeaning(given), to: word.hr_text } : { from: word.hr_text, to: shortMeaning(word.ua_translation) };
    }
  }
  return { right, pair, mistake };
}

/** Стільки мс після переходу на новий крок другий дотик по тому самому місцю вважаємо випадковим. */
export const DOUBLE_TAP_MS = 350;

/** Другий дотик подвійного натиску: крок щойно змінився (`steppedAt` = 0 — ще не змінювався). */
export function isDoubleTap(steppedAt: number, now: number): boolean {
  return steppedAt > 0 && now >= steppedAt && now - steppedAt < DOUBLE_TAP_MS;
}

/** Орієнтовна тривалість, якщо в уроці її не вказано. */
export function estimateMinutes(c: { words: number; turns: number; exercises: number }): number {
  return Math.max(5, Math.round(c.words * MINUTES.word + c.turns * MINUTES.turn + c.exercises * MINUTES.exercise));
}

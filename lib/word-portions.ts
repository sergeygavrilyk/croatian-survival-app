/**
 * Слова уроку порціями: до 7 слів на екрані → 4 запитання «Що означає?». Чиста логіка; тести — word-portions.test.ts.
 *
 * Навіщо: у списку на 20–25 слів людина нічого не пригадує, а вправи прямо питають лише частину слів. Тому спершу
 * питаємо слова, яких у вправах немає, а з другої порції одне запитання — про слово з попередніх (пауза між
 * показом і пригадуванням допомагає більше, ніж сам розмір порції).
 *
 * Екрани етапу «Слова» (LessonPlace.scene): парний — список порції, непарний — запитання до неї.
 */
import type { LessonWord } from './lesson-content.ts';
import { shuffled } from './random.ts';

export const PORTION_SIZE = 7;
export const PORTION_QUESTIONS = 4;
const PORTION_OPTIONS = 4;

/** Рівні, де слова йдуть порціями; решта — одним списком. */
const PORTION_LEVELS: ReadonlySet<string> = new Set(['A0']);

type Word = Pick<LessonWord, 'id' | 'hr_text' | 'ua_translation'>;

/** Порції майже однакові: 25 → 7, 6, 6, 6 (а не 7, 7, 7, 4). Порядок слів — як в уроці. */
export function splitPortions<T>(words: readonly T[], size = PORTION_SIZE): T[][] {
  const count = Math.ceil(words.length / size);
  const out: T[][] = [];
  let from = 0;
  for (let i = 0; i < count; i++) {
    const length = Math.ceil((words.length - from) / (count - i));
    out.push(words.slice(from, from + length));
    from += length;
  }
  return out;
}

/** Порції уроку; порожньо — слова одним списком (інший рівень або слів небагато). */
export function lessonPortions<T>(level: string | null | undefined, words: readonly T[]): T[][] {
  return level && PORTION_LEVELS.has(level) && words.length > PORTION_SIZE ? splitPortions(words) : [];
}

/** Скільки екранів на етапі «Слова». */
export const wordScreens = (portions: readonly unknown[]): number => Math.max(portions.length * 2, 1);
export const portionOf = (scene: number): number => Math.floor(scene / 2);
export const isPortionCheck = (scene: number): boolean => scene % 2 === 1;

// ---------------------------------------------------------------- схожі слова
/** Слова, які нічого не кажуть про значення: через них різні переклади здавалися б схожими */
const STOP = new Set(['але', 'або', 'для', 'від', 'під', 'над', 'при', 'про', 'без', 'його', 'мені', 'мене', 'тебе', 'вас', 'вам', 'ваш', 'ваша', 'мій', 'моя', 'щось', 'хтось', 'кому', 'чого', 'бути']);

/** Синоніми з уроків A0, яких не видно за коренем (перші 5 літер): обидва варіанти були б правильними */
const SYNONYMS: ReadonlyArray<readonly string[]> = [
  ['мати', 'мама'],
  ['батьк', 'тато'],
  ['поруч', 'біля', 'близь'],
  ['знижк', 'зниже'],
  ['гарни', 'краси'],
  ['будів', 'будин'],
  ['знерв', 'схвил', 'знепо', 'стурб'],
];
const SYNONYM = new Map(SYNONYMS.flatMap((group) => group.map((root) => [root, group[0]] as const)));

const roots = (text: string): Set<string> =>
  new Set(
    text
      .toLowerCase()
      .replace(/\([^()]*\)/g, ' ')
      .replace(/[’']/g, '')
      .split(/[^\p{L}]+/u)
      .filter((w) => w.length >= 3 && !STOP.has(w))
      .map((w) => SYNONYM.get(w.slice(0, 5)) ?? w.slice(0, 5)),
  );

const overlap = (a: Set<string>, b: Set<string>): boolean => [...a].some((x) => b.has(x));

const bare = (text: string): string => text.toLowerCase().replace(/\([^()]*\)/g, ' ').replace(/[^\p{L}]+/gu, ' ').trim();

/** Переклади схожі («щиро дякую» і «дуже дякую»): поруч у варіантах обидва були б правильними. */
export function similarMeaning(a: Word, b: Word): boolean {
  return bare(a.ua_translation) === bare(b.ua_translation) || overlap(roots(a.ua_translation), roots(b.ua_translation));
}

const similarForm = (a: Word, b: Word): boolean => overlap(roots(a.hr_text), roots(b.hr_text));

// ---------------------------------------------------------------- запитання
export interface PortionHistory {
  /** Слова, про які вправи уроку питають самі (exercises.lexeme_id) */
  inExercises: ReadonlySet<string>;
  /** Слова, про які вже питали після порцій */
  asked: ReadonlySet<string>;
  /** …і людина помилилася */
  missed: ReadonlySet<string>;
}

/** Запитання — звичайна вправа «Оберіть» (LessonExercise): той самий вигляд, клавіші й відгук. */
export interface PortionQuestion {
  id: string;
  exercise_type: 'multiple_choice';
  question_text: string;
  correct_answer: string;
  options: string[];
  lexeme_id: string;
}

function questionFor(word: Word, seen: readonly Word[], later: readonly Word[], random: () => number): PortionQuestion | null {
  if (!word.hr_text.trim() || !word.ua_translation.trim() || /[«»]/.test(word.hr_text)) return null;
  const wrong: Word[] = [];
  const take = (pool: readonly Word[], fits: (w: Word) => boolean) => {
    for (const w of shuffled(pool, random)) {
      if (wrong.length === PORTION_OPTIONS - 1) return;
      if (w.id === word.id || !w.ua_translation.trim() || !fits(w) || similarMeaning(w, word) || wrong.some((x) => similarMeaning(x, w))) continue;
      wrong.push(w);
    }
  };
  take(seen, (w) => !similarForm(w, word));
  take(seen, () => true);
  take(later, () => true); // у порції самі схожі слова — беремо з наступних
  if (wrong.length < 2) return null;
  return {
    id: `word-${word.id}`,
    exercise_type: 'multiple_choice',
    question_text: `Що означає «${word.hr_text}»?`,
    correct_answer: word.ua_translation,
    options: shuffled([word, ...wrong], random).map((w) => w.ua_translation),
    lexeme_id: word.id,
  };
}

/**
 * 4 запитання після порції `index`: слова цієї порції, спершу ті, яких немає у вправах уроку; з другої порції одне —
 * про попередні: спершу там, де людина помилилася, далі — про яке ще не питали.
 */
export function portionQuestions(portions: readonly (readonly Word[])[], index: number, history: PortionHistory, random: () => number): PortionQuestion[] {
  const current = portions[index] ?? [];
  const before = portions.slice(0, index).flat();
  const later = portions.slice(index + 1).flat();
  const seen = [...before, ...current];
  const { inExercises, asked, missed } = history;
  const rank = (w: Word) => (missed.has(w.id) ? 0 : asked.has(w.id) ? 3 : inExercises.has(w.id) ? 2 : 1);
  const pick = (pool: readonly Word[], count: number): PortionQuestion[] => {
    const out: PortionQuestion[] = [];
    for (const w of shuffled(pool, random).sort((a, b) => rank(a) - rank(b))) {
      if (out.length === count) break;
      const q = questionFor(w, seen, later, random);
      if (q) out.push(q);
    }
    return out;
  };
  const old = pick(before, 1);
  return shuffled([...pick(current, PORTION_QUESTIONS - old.length), ...old], random);
}

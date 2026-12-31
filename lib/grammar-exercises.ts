/**
 * Вправи на тему граматики: «Потренувати тему» і «Підсумок граматики» (тести — lib/grammar.test.ts).
 * Окремо від lib/grammar.ts, щоб списки тем не вантажили логіку вправ.
 */
import { orderExercises } from './lesson-flow.ts';
import { seededRandom } from './random.ts';
import { shuffle } from './ui.ts';

/** Вправи, що тренують саме речення (граматику), а не окремі слова. */
export const GRAMMAR_EXERCISE_TYPES = ['fill_in_the_blank', 'change_form', 'sentence_builder'] as const;

/** Коли є «Змініть форму слова», готові варіанти — не більше цієї частки серії. */
export const MAX_CHOICE_SHARE = 0.4;

export interface PracticeExercise {
  id: string;
  exercise_type: string;
  question_text: string;
  correct_answer: string;
  options: unknown;
  /** «Складіть»: плитки без підказок та інші порядки слів (lib/sentence.ts) */
  task?: unknown;
}

function grammarOnly<T extends PracticeExercise>(rows: readonly T[]): T[] {
  const seen = new Set<string>();
  return rows.filter((r) => {
    if (!(GRAMMAR_EXERCISE_TYPES as readonly string[]).includes(r.exercise_type) || seen.has(r.id)) return false;
    seen.add(r.id);
    return true;
  });
}

/**
 * «Потренувати тему»: до `limit` вправ на речення, перемішано з seed, «вставити» → «змінити форму» → «скласти».
 * Є вправи, де форму пишуть самі, — вибору з готових варіантів не більше MAX_CHOICE_SHARE (якщо решти вистачає).
 */
export function pickTopicExercises<T extends PracticeExercise>(rows: readonly T[], seed: string, limit = 10): T[] {
  const all = shuffle(grammarOnly(rows), seededRandom(seed));
  const isChoice = (r: T) => r.exercise_type === 'fill_in_the_blank';
  if (!all.some((r) => r.exercise_type === 'change_form')) return orderExercises(all.slice(0, limit));
  const own = all.filter((r) => !isChoice(r));
  const choice = all.filter(isChoice).slice(0, Math.max(Math.floor(limit * MAX_CHOICE_SHARE), limit - own.length));
  return orderExercises([...choice, ...own].slice(0, limit));
}

/** Вправи теми: позначені цією темою (exercises.grammar_topic_id), а доки позначених немає — усі з її уроків. */
export function topicPool<T>(tagged: readonly T[] | undefined, fromLessons: readonly T[]): readonly T[] {
  return tagged && tagged.length > 0 ? tagged : fromLessons;
}

/**
 * «Підсумок граматики», крок 2: вправи на вибрані теми — по черзі з кожної теми (щоб усі теми потрапили),
 * до `limit` разом. Вправа, що є в кількох темах, береться один раз.
 */
export function pickReviewExercises<T extends PracticeExercise>(
  byTopic: Readonly<Record<string, readonly T[]>>,
  topicIds: readonly string[],
  seed: string,
  limit = 15,
): T[] {
  const random = seededRandom(seed);
  const pools = topicIds.map((id) => shuffle(grammarOnly(byTopic[id] ?? []), random));
  const out: T[] = [];
  const used = new Set<string>();
  for (let round = 0; out.length < limit && pools.some((p) => p.length > round); round++) {
    for (const pool of pools) {
      const ex = pool[round];
      if (!ex || used.has(ex.id)) continue;
      used.add(ex.id);
      out.push(ex);
      if (out.length >= limit) break;
    }
  }
  return orderExercises(out);
}

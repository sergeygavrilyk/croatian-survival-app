/**
 * Вправи на тему граматики: «Потренувати тему» і «Підсумок граматики» (тести — lib/grammar.test.ts).
 * Окремо від lib/grammar.ts, щоб списки тем не вантажили логіку вправ.
 */
import { orderExercises } from './lesson-flow.ts';
import { seededRandom } from './random.ts';
import { shuffle } from './ui.ts';

/** Вправи з уроків теми, що тренують саме речення (граматику), а не окремі слова. */
export const GRAMMAR_EXERCISE_TYPES = ['fill_in_the_blank', 'sentence_builder'] as const;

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

/** «Потренувати тему»: до `limit` вправ на речення з уроків теми, перемішано з seed, «вставити» перед «скласти». */
export function pickTopicExercises<T extends PracticeExercise>(rows: readonly T[], seed: string, limit = 10): T[] {
  return orderExercises(shuffle(grammarOnly(rows), seededRandom(seed)).slice(0, limit));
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

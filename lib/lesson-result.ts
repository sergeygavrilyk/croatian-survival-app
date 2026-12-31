/**
 * «Що ви тренували в уроці» — підсумок саме цього проходження: скільки вправ кожного виду вдалося з першої спроби.
 * Це не рівень навички: рівень підтверджують лише перевірки (docs/ASSESSMENT.md). Тести — lib/lesson-result.test.ts.
 */
import type { ExerciseType, PracticeState } from './lesson-flow.ts';

const GROUPS: ReadonlyArray<{ key: string; emoji: string; label: string; types: readonly ExerciseType[] }> = [
  { key: 'words', emoji: '📚', label: 'Слова', types: ['multiple_choice', 'fill_in_the_blank', 'type_answer'] },
  { key: 'listening', emoji: '🎧', label: 'Слухання', types: ['listening', 'listening_dialogue'] },
  { key: 'sentences', emoji: '🧱', label: 'Речення', types: ['change_form', 'sentence_builder', 'fix_error'] },
  { key: 'speaking', emoji: '🎙️', label: 'Говоріння', types: ['speaking'] },
  { key: 'writing', emoji: '✍️', label: 'Письмо й переказ', types: ['write_message', 'mediation', 'letter'] },
];

export interface TrainedRow {
  key: string;
  emoji: string;
  label: string;
  /** З першої спроби — як у рядку «З першої спроби: 15 з 17» */
  correct: number;
  total: number;
  /** Усі вправи цього виду пропустили (немає мікрофона чи звуку) — «пропущено», а не «0 з 2» */
  skipped: boolean;
}

export function trainedInLesson(
  exercises: ReadonlyArray<{ id: string; exercise_type: string }>,
  practice: Pick<PracticeState, 'firstTry' | 'skipped'>,
): TrainedRow[] {
  const firstTry = new Set(practice.firstTry);
  const skipped = new Set(practice.skipped);
  return GROUPS.flatMap(({ key, emoji, label, types }) => {
    const own = exercises.filter((e) => (types as readonly string[]).includes(e.exercise_type));
    if (own.length === 0) return [];
    return [{ key, emoji, label, correct: own.filter((e) => firstTry.has(e.id)).length, total: own.length, skipped: own.every((e) => skipped.has(e.id)) }];
  });
}

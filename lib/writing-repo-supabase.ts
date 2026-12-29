/**
 * Запис письма, переказу й листа (writing_attempts / mediation_attempts, лише текст) — спільне для онлайн-дії
 * (app/actions/writing.ts) і прийому офлайн-черги (app/actions/offline-sync.ts). Працює від імені користувача (діють RLS).
 *
 * Пункти перераховує сервер тією самою lib/writing.ts чи lib/letter.ts за завданням із бази. Діакритики в хорватській
 * відповіді («doci → doći») → «Мої помилки» (user_errors, source = writing).
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { checkLetter, LETTER_STEPS, LETTER_TYPE, letterText, parseLetterTask } from './letter.ts';
import { isUuidValue } from './offline-queue.ts';
import type { WriteResult } from './progress-write-supabase.ts';
import { checkWriting, MAX_ANSWER, parseWritingTask, type DiacriticHint } from './writing.ts';

export type WritingOutcome = 'correct' | 'wrong' | 'skipped';
export const isWritingOutcome = (o: unknown): o is WritingOutcome => o === 'correct' || o === 'wrong' || o === 'skipped';

export interface WritingInput {
  exerciseId: string;
  lessonId: string | null;
  text: string;
  outcome: WritingOutcome;
  inputMode: 'typed' | 'voice';
  /** Лист по кроках: текст кожного кроку (перевірка — за кроками) */
  steps?: string[];
  /** Номер спроби з телефону = id рядка: той самий лист удруге не записується */
  attemptId?: string;
}

const refuse = (error: string): WriteResult => ({ ok: false, error, permanent: true });
const later = (error: string): WriteResult => ({ ok: false, error, permanent: false });

/** `at` — коли людина закінчила (з черги); без нього — час бази. */
export async function writeWritingAttempt(supabase: SupabaseClient, userId: string, input: WritingInput, at?: Date): Promise<WriteResult> {
  if (!isUuidValue(input.exerciseId) || !isWritingOutcome(input.outcome) || typeof input.text !== 'string') return refuse('bad_input');
  const steps = Array.isArray(input.steps) ? input.steps.slice(0, LETTER_STEPS.max).map((s) => (typeof s === 'string' ? s.slice(0, MAX_ANSWER) : '')) : null;
  const text = (steps ? letterText(steps) : input.text.trim()).slice(0, MAX_ANSWER);
  if (!text) return refuse('empty');

  const { data: ex, error: exError } = await supabase
    .from('exercises')
    .select('id, exercise_type, task')
    .eq('id', input.exerciseId)
    .eq('status', 'PUBLISHED')
    .maybeSingle();
  if (exError) return later('exercise_read');
  if (!ex) return refuse('not_found');
  const letter = ex.exercise_type === LETTER_TYPE ? parseLetterTask(ex.task) : null;
  const task = parseWritingTask(ex.exercise_type as string, ex.task);
  const check = letter && steps ? checkLetter(letter, steps) : task ? checkWriting(task, text) : null;
  if (!check) return refuse('bad_task');
  // «правильно» лише якщо сервер теж бачить усі пункти
  const outcome: WritingOutcome = input.outcome === 'correct' && !check.correct ? 'wrong' : input.outcome;
  const row = {
    ...(isUuidValue(input.attemptId) ? { id: input.attemptId } : {}),
    ...(at ? { created_at: at.toISOString() } : {}),
    user_id: userId,
    exercise_id: ex.id as string,
    lesson_id: isUuidValue(input.lessonId) ? input.lessonId : null,
    text,
    points_total: check.total,
    points_ok: check.done,
    outcome,
    input_mode: input.inputMode === 'voice' ? 'voice' : 'typed',
  };
  const { error } = task?.type === 'mediation'
    ? await supabase.from('mediation_attempts').insert({ ...row, direction: task.direction })
    : await supabase.from('writing_attempts').insert(row);
  // цей номер уже записано: перша відповідь сервера загубилась у дорозі
  if (error?.code === '23505' && row.id) return { ok: true };
  if (error) {
    console.error('writing attempt:', error.message);
    return later('write');
  }

  if (check.diacritics.length > 0 && outcome !== 'skipped') {
    // Текст уже в базі: збій тут не має повертати його в чергу
    try {
      await addSpellingMistakes(supabase, userId, check.diacritics);
    } catch (err) {
      console.error('writing user_errors:', err instanceof Error ? err.message : err);
    }
  }
  return { ok: true };
}

/** Слова без діакритики → «Мої помилки»; уже відкриті не повторюємо. */
async function addSpellingMistakes(supabase: SupabaseClient, userId: string, hints: readonly DiacriticHint[]): Promise<void> {
  const { data: open } = await supabase
    .from('user_errors')
    .select('corrected_text')
    .eq('user_id', userId)
    .is('resolved_at', null)
    .in('corrected_text', hints.map((d) => d.correct))
    .limit(20);
  const already = new Set((open ?? []).map((r: { corrected_text: string }) => r.corrected_text));
  const fresh = hints.filter((d) => !already.has(d.correct));
  if (fresh.length === 0) return;
  const { error } = await supabase.from('user_errors').insert(
    fresh.map((d) => ({
      user_id: userId,
      source: 'writing',
      original_text: d.written.slice(0, 300),
      corrected_text: d.correct.slice(0, 300),
      explanation_ua: `Діакритика: пишемо «${d.correct}», а не «${d.written}».`.slice(0, 300),
      error_type: 'spelling',
    })),
  );
  if (error) console.error('writing user_errors:', error.message);
}

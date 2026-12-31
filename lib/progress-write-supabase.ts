/**
 * Запис прогресу читання, слів у повторення й відповідей у «Помилках» — спільне для онлайн-дій (app/actions/reading.ts,
 * app/actions/dictionary.ts, app/actions/mistakes.ts, app/actions/interference.ts) і прийому офлайн-черги (app/actions/offline-sync.ts). Лише сервер;
 * працює від імені користувача (діють RLS). Час дії `now` — онлайн «зараз», з черги — коли людина вчилася.
 *
 * `permanent: true` — дію не застосувати ніколи (тексту чи слова немає): з черги її прибираємо;
 * без нього — збій бази, з черги спробуємо пізніше.
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { lessonWordProgress, newWordProgress, pickByTranslation } from './word-save.ts';
import { startOfTomorrow } from './learning.ts';
import { canPractiseAsSentence, errorTypeFor, shortExplanation } from './interference.ts';
import { scheduleMistake } from './mistakes.ts';

export type WriteResult<T = object> = ({ ok: true } & T) | { ok: false; error: string; permanent: boolean };

/** Опубліковане слово словника за лемою зі словничка тексту; однакових лем кілька — за перекладом `ua`. */
async function findLexemeByLemma(supabase: SupabaseClient, lemma: string, ua?: string): Promise<{ id: string; cefr: string | null } | null> {
  const { data } = await supabase
    .from('lexemes')
    .select('id, cefr, ukrainian_translation')
    .ilike('lemma', lemma.replace(/[%_\\]/g, (c) => `\\${c}`))
    .eq('status', 'PUBLISHED')
    .order('created_at', { ascending: true })
    .limit(5);
  const found = pickByTranslation((data ?? []) as { id: string; cefr: string | null; ukrainian_translation: string | null }[], ua);
  return found && { id: found.id, cefr: found.cefr ?? null };
}

/** Слово → у повторення «на сьогодні» (від `now`), з підсумку уроку — на завтра; уже збережене не скидаємо. */
async function addWord(supabase: SupabaseClient, userId: string, lexemeId: string, now: Date, label: string, fromLesson = false): Promise<WriteResult> {
  const { error } = await supabase
    .from('user_progress')
    .upsert(fromLesson ? lessonWordProgress(userId, lexemeId, startOfTomorrow(now)) : newWordProgress(userId, lexemeId, now), { onConflict: 'user_id,lexeme_id', ignoreDuplicates: true });
  if (error) {
    console.error(`${label}:`, error.message);
    return { ok: false, error: 'Не вдалося зберегти слово. Перевірте інтернет.', permanent: false };
  }
  return { ok: true };
}

/** Слово з тексту (за лемою; `ua` — переклад зі словничка) → у повторення. */
export async function writeReadingWord(
  supabase: SupabaseClient,
  userId: string,
  lemma: string,
  now: Date,
  ua?: string,
): Promise<WriteResult<{ lexemeId: string }>> {
  const clean = lemma.trim();
  if (!clean || clean.length > 80) return { ok: false, error: 'Слово не знайдено.', permanent: true };
  const lexeme = await findLexemeByLemma(supabase, clean, ua);
  if (!lexeme) return { ok: false, error: 'Цього слова ще немає у словнику застосунку.', permanent: true };
  const res = await addWord(supabase, userId, lexeme.id, now, 'saveReadingWord');
  return res.ok ? { ok: true, lexemeId: lexeme.id } : res;
}

/** Слово зі словника чи з підсумку уроку (`from`), за id → у повторення. */
export async function writeDictionaryWord(
  supabase: SupabaseClient,
  userId: string,
  lexemeId: string,
  now: Date,
  from?: 'lesson',
): Promise<WriteResult<{ cefr: string | null }>> {
  const { data: lexeme, error } = await supabase
    .from('lexemes')
    .select('id, cefr')
    .eq('id', lexemeId)
    .eq('status', 'PUBLISHED')
    .maybeSingle();
  if (error) return { ok: false, error: 'Не вдалося додати слово. Перевірте інтернет.', permanent: false };
  if (!lexeme) return { ok: false, error: 'Цього слова вже немає у словнику.', permanent: true };
  const res = await addWord(supabase, userId, lexemeId, now, 'saveDictionaryWord', from === 'lesson');
  if (!res.ok) return { ...res, error: 'Не вдалося додати слово. Перевірте інтернет.' };
  return { ok: true, cefr: (lexeme.cefr as string | null) ?? null };
}

/**
 * Текст прочитано → reading_progress (один рядок на текст; повторне читання оновлює результат і лічильник).
 * Дата — пізніша з наявної й нової (дія з черги, старша за останнє читання, дату не відкочує).
 * `repeated` — цей самий результат уже записано (телефон надіслав двічі): нічого не змінюємо.
 */
export async function writeReadingCompleted(
  supabase: SupabaseClient,
  userId: string,
  input: { textId: string; correct: number; total: number },
  now: Date,
): Promise<WriteResult<{ cefr: string | null; repeated: boolean }>> {
  const { data: text, error: textError } = await supabase
    .from('reading_texts')
    .select('id, cefr')
    .eq('id', input.textId)
    .eq('status', 'PUBLISHED')
    .maybeSingle();
  if (textError) return { ok: false, error: 'Не вдалося зберегти прогрес. Перевірте інтернет.', permanent: false };
  if (!text) return { ok: false, error: 'Текст не знайдено.', permanent: true };

  const { data: existing, error: readError } = await supabase
    .from('reading_progress')
    .select('id, read_count, completed_at')
    .eq('user_id', userId)
    .eq('text_id', input.textId)
    .maybeSingle();
  if (readError) return { ok: false, error: 'Не вдалося зберегти прогрес. Перевірте інтернет.', permanent: false };

  const at = now.toISOString();
  const prevAt = existing?.completed_at ? Date.parse(existing.completed_at as string) : NaN;
  if (prevAt === now.getTime()) return { ok: true, cefr: (text.cefr as string | null) ?? null, repeated: true };
  const { error } = existing
    ? await supabase
        .from('reading_progress')
        .update({
          correct_count: input.correct,
          question_count: input.total,
          read_count: ((existing.read_count as number) ?? 1) + 1,
          completed_at: Number.isFinite(prevAt) && prevAt > now.getTime() ? (existing.completed_at as string) : at,
        })
        .eq('id', existing.id as string)
    : await supabase
        .from('reading_progress')
        .insert({ user_id: userId, text_id: input.textId, correct_count: input.correct, question_count: input.total, completed_at: at });
  if (error) {
    console.error('completeReading:', error.message);
    return { ok: false, error: 'Не вдалося зберегти прогрес. Перевірте інтернет.', permanent: false };
  }
  return { ok: true, cefr: (text.cefr as string | null) ?? null, repeated: false };
}

/**
 * Відповідь у «Помилках» → новий розклад повторення помилки (lib/mistakes.ts). Права — RLS (лише своя).
 * `keepNewer` (з офлайн-черги): помилку вже повторили пізніше або саме цю відповідь уже записано — розклад не чіпаємо.
 * Уже засвоєну не змінюємо.
 */
export async function writeMistakeRating(
  supabase: SupabaseClient,
  userId: string,
  errorId: string,
  correct: boolean,
  now: Date,
  { keepNewer = false }: { keepNewer?: boolean } = {},
): Promise<WriteResult<{ resolved: boolean; attempt: number; changed: boolean }>> {
  const { data: row, error: readError } = await supabase
    .from('user_errors')
    .select('id, correct_streak, review_count, resolved_at, last_reviewed_at')
    .eq('id', errorId)
    .eq('user_id', userId)
    .maybeSingle();
  if (readError) return { ok: false, error: 'Не вдалося зберегти відповідь. Перевірте інтернет.', permanent: false };
  if (!row) return { ok: false, error: 'Помилку не знайдено.', permanent: true };
  const reviewCount = (row.review_count as number | null) ?? 0;
  if (row.resolved_at) return { ok: true, resolved: true, attempt: reviewCount, changed: false };
  const reviewedMs = row.last_reviewed_at ? Date.parse(row.last_reviewed_at as string) : NaN;
  if (keepNewer && Number.isFinite(reviewedMs) && reviewedMs >= now.getTime()) {
    return { ok: true, resolved: false, attempt: reviewCount, changed: false };
  }

  const next = scheduleMistake({ correctStreak: (row.correct_streak as number | null) ?? 0, reviewCount }, correct, now);
  const { error } = await supabase
    .from('user_errors')
    .update({
      correct_streak: next.correctStreak,
      review_count: next.reviewCount,
      next_review_at: next.nextReviewAt.toISOString(),
      last_reviewed_at: now.toISOString(),
      resolved_at: next.resolvedAt ? next.resolvedAt.toISOString() : null,
    })
    .eq('id', errorId);
  if (error) {
    console.error('writeMistakeRating:', error.message);
    return { ok: false, error: 'Не вдалося зберегти відповідь. Перевірте інтернет.', permanent: false };
  }
  return { ok: true, resolved: Boolean(next.resolvedAt), attempt: next.reviewCount, changed: true };
}

/**
 * Відповідь у «Типових помилках». Неправильна додає помилку в «Мої помилки» (user_errors, source = 'exercise') або знову
 * відкриває наявну. `keepNewer` (з офлайн-черги): помилку вже повторили пізніше — її розклад не чіпаємо.
 */
export async function writeTypicalAnswer(
  supabase: SupabaseClient,
  userId: string,
  errorId: string,
  correct: boolean,
  now: Date,
  { keepNewer = false }: { keepNewer?: boolean } = {},
): Promise<WriteResult<{ savedToMistakes: boolean; category: string }>> {
  const failed: WriteResult<never> = { ok: false, error: 'Не вдалося зберегти помилку для повторення. Перевірте інтернет.', permanent: false };
  const { data: typical, error: typicalError } = await supabase
    .from('linguistic_errors')
    .select('id, category, title_ua, incorrect_text, correct_text, explanation_ua')
    .eq('id', errorId)
    .eq('status', 'PUBLISHED')
    .maybeSingle();
  if (typicalError) return failed;
  if (!typical) return { ok: false, error: 'Помилку не знайдено.', permanent: true };
  const category = typical.category as string;
  if (correct || !canPractiseAsSentence({ category, correct_text: typical.correct_text as string })) return { ok: true, savedToMistakes: false, category };

  const { data: existing, error: readError } = await supabase
    .from('user_errors')
    .select('id, last_reviewed_at')
    .eq('user_id', userId)
    .eq('linguistic_error_id', errorId)
    .maybeSingle();
  if (readError) return failed;
  const reviewedMs = existing?.last_reviewed_at ? Date.parse(existing.last_reviewed_at as string) : NaN;
  if (keepNewer && reviewedMs >= now.getTime()) return { ok: true, savedToMistakes: true, category };

  const { error } = existing
    ? await supabase
        .from('user_errors')
        .update({ resolved_at: null, correct_streak: 0, next_review_at: null })
        .eq('id', existing.id as string)
    : await supabase.from('user_errors').insert({
        user_id: userId,
        source: 'exercise',
        original_text: typical.incorrect_text,
        corrected_text: typical.correct_text,
        explanation_ua: shortExplanation({ title_ua: typical.title_ua as string, explanation_ua: typical.explanation_ua as string }),
        error_type: errorTypeFor(category),
        linguistic_error_id: errorId,
      });
  if (error) {
    console.error('writeTypicalAnswer:', error.message);
    return failed;
  }
  return { ok: true, savedToMistakes: true, category };
}

/** Властивості exercise_completed для «Типових помилок» — однакові онлайн і з черги. */
export const typicalAnswerProps = ({ category, correct, durationMs }: { category: string; correct: boolean; durationMs?: number }) => ({
  exercise_type: 'typical_error',
  source: 'interference',
  skill: category,
  success: correct,
  duration_ms: typeof durationMs === 'number' && durationMs >= 0 ? Math.round(durationMs) : undefined,
});

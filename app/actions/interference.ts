'use server';

import { createClient } from '@/utils/supabase/server';
import { trackEvent } from '@/app/actions/analytics';
import { isUuidValue } from '@/lib/offline-queue';
import { typicalAnswerProps, writeTypicalAnswer } from '@/lib/progress-write-supabase';

/**
 * Відповідь у вправі «Типові помилки» (§19): запис у «Мої помилки» — writeTypicalAnswer (те саме приймає офлайн-черга),
 * права — RLS. Аналітика — exercise_completed. `retry` — збій бази: телефон покладе відповідь у чергу.
 */
export async function answerTypicalError(
  errorId: string,
  correct: boolean,
  durationMs?: number,
): Promise<{ ok: true; savedToMistakes: boolean } | { ok: false; error: string; retry?: boolean }> {
  if (!isUuidValue(errorId)) return { ok: false, error: 'Помилку не знайдено.' };
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { ok: false, error: 'Увійдіть, щоб зберегти прогрес.' };

  const res = await writeTypicalAnswer(supabase, user.id, errorId, Boolean(correct), new Date());
  if (!res.ok) return { ok: false, error: res.error, retry: !res.permanent };
  await trackEvent('exercise_completed', typicalAnswerProps({ category: res.category, correct: Boolean(correct), durationMs }));
  return { ok: true, savedToMistakes: res.savedToMistakes };
}

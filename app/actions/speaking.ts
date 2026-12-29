'use server';

import { createClient } from '@/utils/supabase/server';
import { trackEvent } from '@/app/actions/analytics';
import { isUuidValue } from '@/lib/offline-queue';
import { speakingSource, type SpeechEvaluation } from '@/lib/speaking';
import {
  endSpeakingSession, insertSpeakingSession, isSpeakingMode, providerOf, writeSpeakingAttempt, type SpeakingAttemptInput, type SpeakingMode,
} from '@/lib/speaking-repo-supabase';
import { isSituationCode } from '@/lib/situations';

/**
 * Починає заняття говорінням (speaking_sessions). Повертає id або null — тоді спроби зберігаємо без заняття.
 * lessonId — «Скажіть уголос» в уроці (source = 'lesson', 2026-10-21).
 */
export async function startSpeakingSession(input: {
  situation?: string;
  lessonId?: string;
  mode: SpeakingMode;
  provider?: string;
}): Promise<string | null> {
  try {
    if (!isSpeakingMode(input.mode)) return null;
    const supabase = await createClient();
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return null;
    const situation = input.situation && isSituationCode(input.situation) ? input.situation : null;
    const lessonId = isUuidValue(input.lessonId) ? input.lessonId : null;
    const source = speakingSource({ lessonId, situation });
    const id = await insertSpeakingSession(supabase, { user_id: user.id, source, situation, lesson_id: lessonId, mode: input.mode, provider: providerOf(input.provider) });
    if (!id) return null;
    await trackEvent('speaking_started', {
      source,
      situation: situation ?? undefined,
      lesson_id: lessonId ?? undefined,
      exercise_type: input.mode,
    });
    return id;
  } catch (err) {
    console.error('startSpeakingSession:', err);
    return null;
  }
}

/** Зберігає спробу (lib/speaking-repo-supabase.ts). null — не збережено: телефон покладе її в чергу. */
export async function recordSpeakingAttempt(input: SpeakingAttemptInput): Promise<SpeechEvaluation | null> {
  try {
    const supabase = await createClient();
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return null;
    const res = await writeSpeakingAttempt(supabase, user.id, input);
    return res.ok ? res.evaluation : null;
  } catch (err) {
    console.error('recordSpeakingAttempt:', err);
    return null;
  }
}

/** Завершує заняття: час, кількість спроб, подія speaking_completed. */
export async function finishSpeakingSession(input: {
  sessionId: string | null;
  situation?: string;
  lessonId?: string;
  mode: SpeakingMode;
  phrases: number;
  understood: number;
  attempts: number;
  durationMs: number;
}): Promise<void> {
  try {
    const supabase = await createClient();
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return;
    const attempts = Math.min(Math.max(Math.trunc(input.attempts) || 0, 0), 10000);
    if (isUuidValue(input.sessionId)) await endSpeakingSession(supabase, user.id, input.sessionId, attempts);
    const situation = input.situation && isSituationCode(input.situation) ? input.situation : undefined;
    const lessonId = isUuidValue(input.lessonId) ? input.lessonId : undefined;
    await trackEvent('speaking_completed', {
      source: speakingSource({ lessonId, situation }),
      situation,
      lesson_id: lessonId,
      exercise_type: isSpeakingMode(input.mode) ? input.mode : undefined,
      count: Math.max(0, Math.trunc(input.phrases) || 0),
      correct_count: Math.max(0, Math.trunc(input.understood) || 0),
      attempt: attempts,
      duration_ms: input.durationMs,
      success: input.understood > 0,
    });
  } catch (err) {
    console.error('finishSpeakingSession:', err);
  }
}

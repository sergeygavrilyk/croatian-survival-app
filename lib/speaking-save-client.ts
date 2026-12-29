/**
 * Заняття говорінням із телефону (урок і «Ситуації»): спроби — у базу або в чергу (§76), як письмо
 * (lib/writing-save-client.ts). Саме заняття (speaking_sessions) — другорядне: не створилося — спроби зберігаються без
 * нього, а події початку й кінця йдуть через чергу. Нічого не кидає: збереження не заважає вправі.
 */
import { finishSpeakingSession, recordSpeakingAttempt, startSpeakingSession } from '@/app/actions/speaking';
import { queueEvent, saveOrQueue } from './offline-client';
import { speakingSource } from './speaking';

type Place = { situation?: string; lessonId?: string; mode: 'repeat' | 'produce' };
const eventProps = (p: Place) => ({ source: speakingSource(p), situation: p.situation, lesson_id: p.lessonId, exercise_type: p.mode });

/** id заняття або null. */
export async function startSpeaking(input: Place & { provider?: string }): Promise<string | null> {
  try {
    return await startSpeakingSession(input);
  } catch {
    queueEvent('speaking_started', eventProps(input));
    return null;
  }
}

/** true — спроба в базі або в черзі. */
export function saveSpeakingAttempt(input: Omit<Parameters<typeof recordSpeakingAttempt>[0], 'attemptId'>): Promise<boolean> {
  return saveOrQueue(
    'speaking_attempt',
    {
      session_id: input.sessionId, phrase_id: input.phraseId, target_text: input.targetText, mode: input.mode, transcripts: input.transcripts,
      retry_number: input.retryNumber, duration_ms: input.durationMs, provider: input.provider,
    },
    async (attemptId) => (await recordSpeakingAttempt({ ...input, attemptId })) !== null,
  );
}

export async function finishSpeaking(input: Place & { sessionId: string | null; phrases: number; understood: number; attempts: number; durationMs: number }): Promise<void> {
  try {
    await finishSpeakingSession(input);
  } catch {
    queueEvent('speaking_completed', {
      ...eventProps(input), count: input.phrases, correct_count: input.understood, attempt: input.attempts, duration_ms: input.durationMs, success: input.understood > 0,
    });
  }
}

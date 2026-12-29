/**
 * Запис говоріння (speaking_sessions / speaking_attempts) — спільний для онлайн-дій (app/actions/speaking.ts) і прийому
 * офлайн-черги (app/actions/offline-sync.ts). Працює від імені користувача (діють RLS). Оцінку рахує сервер тією ж
 * функцією, що й браузер: клієнтському вердикту не довіряємо. Аудіо не приймаємо й не зберігаємо (§97).
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { isUuidValue } from './offline-queue.ts';
import type { WriteResult } from './progress-write-supabase.ts';
import { evaluateSpeech, type SpeakingSource, type SpeechEvaluation } from './speaking.ts';

export type SpeakingMode = 'repeat' | 'produce';
export const isSpeakingMode = (m: unknown): m is SpeakingMode => m === 'repeat' || m === 'produce';
const PROVIDER_RE = /^[a-z0-9_.-]{2,40}$/;
export const providerOf = (p: unknown): string => (typeof p === 'string' && PROVIDER_RE.test(p) ? p : 'web_speech');
const uuidOrNull = (v: unknown): string | null => (isUuidValue(v) ? v : null);

export async function insertSpeakingSession(
  supabase: SupabaseClient,
  row: { user_id: string; source: SpeakingSource; situation: string | null; lesson_id: string | null; mode: SpeakingMode; provider: string },
): Promise<string | null> {
  const { data, error } = await supabase.from('speaking_sessions').insert(row).select('id').single();
  if (error) {
    console.error('speaking_sessions:', error.message);
    return null;
  }
  return data.id as string;
}

export async function endSpeakingSession(supabase: SupabaseClient, userId: string, sessionId: string, attempts: number): Promise<void> {
  await supabase
    .from('speaking_sessions')
    .update({ ended_at: new Date().toISOString(), attempts_count: attempts })
    .eq('id', sessionId)
    .eq('user_id', userId);
}

export interface SpeakingAttemptInput {
  sessionId: string | null;
  phraseId: string | null;
  targetText: string;
  mode: SpeakingMode;
  transcripts: string[];
  retryNumber: number;
  durationMs: number;
  provider?: string;
  /** Номер спроби з телефону = id рядка: та сама спроба вдруге не записується */
  attemptId?: string;
}

/** `at` — коли людина говорила (з черги); без нього — час бази. */
export async function writeSpeakingAttempt(
  supabase: SupabaseClient, userId: string, input: SpeakingAttemptInput, at?: Date,
): Promise<WriteResult<{ evaluation: SpeechEvaluation }>> {
  const target = typeof input.targetText === 'string' ? input.targetText.trim().slice(0, 300) : '';
  if (!isSpeakingMode(input.mode) || !target) return { ok: false, error: 'bad_input', permanent: true };
  const transcripts = (Array.isArray(input.transcripts) ? input.transcripts : [])
    .filter((t): t is string => typeof t === 'string')
    .slice(0, 5)
    .map((t) => t.slice(0, 500));
  const evaluation = evaluateSpeech(target, transcripts);
  const row = {
    ...(isUuidValue(input.attemptId) ? { id: input.attemptId } : {}),
    ...(at ? { created_at: at.toISOString() } : {}),
    user_id: userId,
    session_id: uuidOrNull(input.sessionId),
    phrase_id: uuidOrNull(input.phraseId),
    target_text: target,
    mode: input.mode,
    transcript: evaluation.transcript ? evaluation.transcript.slice(0, 500) : null,
    verdict: evaluation.verdict,
    match_score: evaluation.score,
    missed_words: evaluation.practiceWords,
    retry_number: Math.min(Math.max(Math.trunc(input.retryNumber) || 0, 0), 50),
    duration_ms: Number.isFinite(input.durationMs) ? Math.min(Math.max(Math.round(input.durationMs), 0), 120000) : null,
    provider: providerOf(input.provider),
  };
  let { error } = await supabase.from('speaking_attempts').insert(row);
  // заняття чи фрази вже немає (23503 — ключ, 42501 — правило «сесія теж своя»): сама спроба важливіша за посилання
  if (error && (error.code === '23503' || error.code === '42501') && (row.session_id || row.phrase_id)) {
    ({ error } = await supabase.from('speaking_attempts').insert({ ...row, session_id: null, phrase_id: null }));
  }
  if (error && !(error.code === '23505' && row.id)) {
    console.error('speaking_attempts:', error.message);
    return { ok: false, error: 'write', permanent: false };
  }
  return { ok: true, evaluation };
}

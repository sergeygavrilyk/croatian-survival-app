'use server';

import { createClient } from '@/utils/supabase/server';
import { createSupabaseLearningRepo } from '@/lib/learning-repo-supabase';
import { completeLesson as completeLessonCore, rateCard } from '@/lib/learning';
import { buildAnalyticsRow } from '@/lib/analytics';
import { isWordCategory } from '@/lib/lexeme-labels';
import { readingCompletedProps } from '@/lib/reading';
import { typicalAnswerProps, writeDictionaryWord, writeMistakeRating, writeReadingCompleted, writeReadingWord, writeTypicalAnswer } from '@/lib/progress-write-supabase';
import { writeSpeakingAttempt } from '@/lib/speaking-repo-supabase';
import { writeWritingAttempt } from '@/lib/writing-repo-supabase';
import { writeReport } from '@/lib/content-reports-repo-supabase';
import { alertNewReport } from '@/utils/supabase/server-writes';
import { syncOps, syncSummary, type ApplyOutcome, type SyncResult, type ValidOp } from '@/lib/offline-sync';
import { droppedByRestart, isMissingInDb } from '@/lib/restart';
import { withRequestMeta } from '@/lib/server-context';

/**
 * Офлайн без втрат (рішення власника 2026-11-16): приймає пакет дій з черги на телефоні
 * (lib/offline-sync-client.ts) і застосовує кожну тією самою логікою, що й онлайн, з часом дії.
 * Перевірки, повтор номера й порядок — lib/offline-sync.ts; журнал номерів — public.client_ops (M28).
 * Не увійшов — нічого не приймаємо, черга чекає входу.
 */
export async function syncOfflineOps(ops: unknown): Promise<{ ok: true; results: SyncResult[] } | { ok: false; reason: 'unauthenticated' }> {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { ok: false, reason: 'unauthenticated' };
  const userId = user.id;
  const repo = createSupabaseLearningRepo(supabase);
  const now = new Date();

  const logRow = async (name: Parameters<typeof buildAnalyticsRow>[0], props: Parameters<typeof buildAnalyticsRow>[1], at: Date) => {
    const row = buildAnalyticsRow(name, await withRequestMeta(props, typeof name === 'string' ? name : undefined), at);
    if (!row) return false;
    await repo.logEvent(userId, row);
    return true;
  };
  // Подія після прийнятої дії — другорядна: збій не повертає дію в чергу
  const softLog = async (...args: Parameters<typeof logRow>) => {
    try {
      await logRow(...args);
    } catch (error) {
      console.error('syncOfflineOps: подія не записалась:', error);
    }
  };

  // Останнє «Почати з початку» — читаємо раз на пакет і лише коли є що перевірити; збій читання → дія чекає (retry)
  let restart: Promise<{ scope: string; created_at: string } | null> | undefined;
  const lastRestart = () =>
    (restart ??= (async () => {
      const { data, error } = await supabase
        .from('progress_restarts')
        .select('scope, created_at')
        .eq('user_id', userId)
        .is('restored_at', null)
        .order('created_at', { ascending: false })
        .limit(1)
        .maybeSingle();
      if (error && !isMissingInDb(error)) throw new Error(error.message);
      return error ? null : data;
    })());

  const apply = async (op: ValidOp, at: Date, opId: string): Promise<ApplyOutcome> => {
    if (op.kind !== 'event') {
      const level = 'level' in op ? op.level : undefined;
      if (droppedByRestart({ kind: op.kind, level }, at, await lastRestart())) return { status: 'rejected', reason: 'before_restart' };
    }
    switch (op.kind) {
      case 'lesson_completed': {
        const { data: lesson, error } = await supabase.from('lessons').select('id').eq('id', op.lessonId).eq('status', 'PUBLISHED').maybeSingle();
        if (error) return { status: 'retry', reason: 'lesson_read' };
        if (!lesson) return { status: 'rejected', reason: 'not_found' };
        await completeLessonCore(repo, {
          userId,
          lessonId: op.lessonId,
          now: at,
          context: await withRequestMeta({ session_id: op.sessionId, duration_ms: op.durationMs, level: op.level, source: 'offline' }),
        });
        return { status: 'ok' };
      }
      case 'reading_completed': {
        const res = await writeReadingCompleted(supabase, userId, op, at);
        if (!res.ok) return res.permanent ? { status: 'rejected', reason: 'not_found' } : { status: 'retry', reason: 'write' };
        if (!res.repeated) await softLog('reading_completed', readingCompletedProps({ cefr: res.cefr, level: op.level, correct: op.correct, total: op.total, durationMs: op.durationMs }), at);
        return { status: 'ok' };
      }
      case 'word_saved': {
        if (op.source === 'reading') {
          const res = await writeReadingWord(supabase, userId, op.lemma, at, op.ua);
          if (!res.ok) return res.permanent ? { status: 'rejected', reason: 'not_found' } : { status: 'retry', reason: 'write' };
          await softLog('word_saved', { lexeme_id: res.lexemeId, source: 'reading' }, at);
          return { status: 'ok' };
        }
        const res = await writeDictionaryWord(supabase, userId, op.lexemeId, at, op.from);
        if (!res.ok) return res.permanent ? { status: 'rejected', reason: 'not_found' } : { status: 'retry', reason: 'write' };
        await softLog('word_saved', {
          lexeme_id: op.lexemeId,
          source: op.from ?? 'dictionary',
          level: res.cefr ?? undefined,
          category: isWordCategory(op.category) ? op.category : undefined,
        }, at);
        return { status: 'ok' };
      }
      case 'srs_rating': {
        if (op.target === 'lexeme') {
          // Картка тренажера: той самий розклад, що й онлайн (rateCard), з часом відповіді; новішого не відкочуємо
          const { data: lexeme, error } = await supabase.from('lexemes').select('id').eq('id', op.lexemeId).maybeSingle();
          if (error) return { status: 'retry', reason: 'lexeme_read' };
          if (!lexeme) return { status: 'rejected', reason: 'not_found' };
          await rateCard(repo, { userId, lexemeId: op.lexemeId, rating: op.rating, responseTimeMs: op.responseTimeMs, now: at, keepNewer: true });
          return { status: 'ok' };
        }
        if (op.target === 'typical') {
          const res = await writeTypicalAnswer(supabase, userId, op.errorId, op.correct, at, { keepNewer: true });
          if (!res.ok) return res.permanent ? { status: 'rejected', reason: 'not_found' } : { status: 'retry', reason: 'write' };
          await softLog('exercise_completed', typicalAnswerProps({ category: res.category, correct: op.correct, durationMs: op.durationMs }), at);
          return { status: 'ok' };
        }
        const res = await writeMistakeRating(supabase, userId, op.errorId, op.correct, at, { keepNewer: true });
        if (!res.ok) return res.permanent ? { status: 'rejected', reason: 'not_found' } : { status: 'retry', reason: 'write' };
        if (res.changed) {
          await softLog('exercise_completed', {
            exercise_type: 'fix_mistake',
            source: 'mistakes',
            success: op.correct,
            attempt: res.attempt,
            duration_ms: op.durationMs,
          }, at);
        }
        return { status: 'ok' };
      }
      case 'writing_attempt':
      case 'letter_written':
      case 'speaking_attempt': {
        const res =
          op.kind === 'speaking_attempt' ? await writeSpeakingAttempt(supabase, userId, { ...op, attemptId: opId }, at)
          : op.kind === 'writing_attempt' ? await writeWritingAttempt(supabase, userId, { ...op, attemptId: opId }, at)
          : await writeWritingAttempt(supabase, userId, { ...op, text: '', inputMode: 'typed', attemptId: opId }, at);
        if (res.ok) return { status: 'ok' };
        return res.permanent ? { status: 'rejected', reason: res.error } : { status: 'retry', reason: res.error };
      }
      case 'content_report': {
        const res = await writeReport(supabase, userId, op.report, opId);
        if (!res.ok) return res.permanent ? { status: 'rejected', reason: res.error } : { status: 'retry', reason: res.error };
        if (res.notify) alertNewReport(op.report.target, op.report.reason);
        return { status: 'ok' };
      }
      case 'event': {
        // збій запису події — кидає, і подія лишається в черзі (retry)
        return (await logRow(op.name, op.props, at)) ? { status: 'ok' } : { status: 'rejected', reason: 'bad_event' };
      }
    }
  };

  const results = await syncOps(ops, {
    userId,
    now,
    async knownOpIds(ids) {
      const { data, error } = await supabase.from('client_ops').select('op_id').in('op_id', ids);
      if (error && isMissingInDb(error)) {
        // код уже на сервері, а міграцію M28 ще не запущено (Approve власника після мержу): приймаємо без
        // журналу — урок і слова однаково не дублюються, повтор може лише двічі записати подію
        console.warn('syncOfflineOps: таблиці client_ops ще немає (M28) — приймаємо без журналу');
        return new Set<string>();
      }
      if (error) throw new Error(error.message);
      return new Set((data ?? []).map((r: { op_id: string }) => r.op_id));
    },
    apply,
    async record(opId, kind, at) {
      const { error } = await supabase.from('client_ops').insert({ op_id: opId, user_id: userId, kind, occurred_at: at.toISOString() });
      // повтор номера (дві вкладки водночас) і ще не запущена M28 — не помилка
      if (error && error.code !== '23505' && !isMissingInDb(error)) throw new Error(error.message);
    },
  });

  const summary = syncSummary(results, ops, now);
  if (summary.count > 0 || summary.failed > 0) await softLog('offline_synced', summary, now);
  return { ok: true, results };
}

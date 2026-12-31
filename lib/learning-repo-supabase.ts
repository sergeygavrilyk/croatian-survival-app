/**
 * Реалізація LearningRepo поверх Supabase (працює від імені користувача — діють RLS).
 * Використовується лише на сервері (server actions).
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { earlierCompletion, type LearningRepo } from './learning.ts';
import { readLearningDays } from './learning-days.ts';
import { DEFAULT_EASE } from './srs.ts';
import { optionalWordIds, reviewsBaseOnly } from './base-review.ts';
import { moduleTrack } from './module-track.ts';

export function createSupabaseLearningRepo(supabase: SupabaseClient): LearningRepo {
  return {
    async getCardState(userId, lexemeId) {
      const { data, error } = await supabase
        .from('user_progress')
        .select('ease_factor, interval_days, repetition_count, lapses, last_reviewed_at')
        .eq('user_id', userId)
        .eq('lexeme_id', lexemeId)
        .maybeSingle();
      if (error) throw new Error(`Не вдалося прочитати прогрес: ${error.message}`);
      if (!data) return null;
      return {
        easeFactor: data.ease_factor ?? DEFAULT_EASE,
        intervalDays: data.interval_days ?? 0,
        repetitionCount: data.repetition_count ?? 0,
        lapses: data.lapses ?? 0,
        lastReviewedAt: (data.last_reviewed_at as string | null) ?? null,
      };
    },

    async saveCardState(userId, lexemeId, next, now) {
      const { error } = await supabase.from('user_progress').upsert(
        {
          user_id: userId,
          lexeme_id: lexemeId,
          ease_factor: next.easeFactor,
          interval_days: next.intervalDays,
          repetition_count: next.repetitionCount,
          lapses: next.lapses,
          next_review_date: next.nextReviewDate.toISOString(),
          last_reviewed_at: now.toISOString(),
          updated_at: now.toISOString(),
        },
        { onConflict: 'user_id,lexeme_id' }
      );
      if (error) throw new Error(`Не вдалося зберегти прогрес: ${error.message}`);
    },

    async addReviewHistory(entry) {
      const { error } = await supabase.from('srs_reviews').insert({
        user_id: entry.userId,
        lexeme_id: entry.lexemeId,
        result: entry.result,
        response_time_ms: entry.responseTimeMs,
        old_interval: entry.prev.intervalDays,
        new_interval: entry.next.intervalDays,
        old_ease: entry.prev.easeFactor,
        new_ease: entry.next.easeFactor,
        // час відповіді (з офлайн-черги — коли людина вчилася), а не прийому: серія днів 🔥
        created_at: entry.at.toISOString(),
      });
      if (error) throw new Error(error.message);
    },

    async markLessonCompleted(userId, lessonId, now) {
      // Лишається раніша дата проходження (урок на двох пристроях, відправлений з офлайн-черги пізніше)
      const { data: existing, error: readError } = await supabase
        .from('lesson_progress')
        .select('completed_at')
        .eq('user_id', userId)
        .eq('lesson_id', lessonId)
        .maybeSingle();
      if (readError) throw new Error(`Не вдалося прочитати прогрес уроку: ${readError.message}`);
      const { error } = await supabase.from('lesson_progress').upsert(
        {
          user_id: userId,
          lesson_id: lessonId,
          status: 'completed',
          completed_at: earlierCompletion((existing as { completed_at?: string | null } | null)?.completed_at, now),
          updated_at: new Date().toISOString(),
        },
        { onConflict: 'user_id,lesson_id' }
      );
      if (error) throw new Error(`Не вдалося зберегти прогрес уроку: ${error.message}`);
    },

    async getLessonLexemeIds(lessonId) {
      const { data, error } = await supabase
        .from('lesson_items')
        .select('item_id')
        .eq('lesson_id', lessonId)
        .eq('item_type', 'lexeme');
      if (error) throw new Error(error.message);
      return (data ?? []).map((row: { item_id: string }) => row.item_id);
    },

    async getOptionalLexemeIds(lessonId) {
      const { data: lesson, error } = await supabase
        .from('lessons')
        .select('level_code, units(modules(order_index, track))')
        .eq('id', lessonId)
        .maybeSingle();
      if (error) throw new Error(error.message);
      const row = lesson as unknown as { level_code: string | null; units: { modules: { order_index: number | null; track: string | null } | null } | null } | null;
      const lessonModule = row?.units?.modules;
      const order = lessonModule?.order_index;
      if (moduleTrack(lessonModule?.track) !== 'core' || !reviewsBaseOnly(row?.level_code, order)) return [];
      const ids = await this.getLessonLexemeIds(lessonId);
      const { data: words, error: wordsError } = await supabase.from('lexemes').select('id, base_level').in('id', ids);
      if (wordsError) throw new Error(wordsError.message);
      return optionalWordIds((words ?? []) as { id: string; base_level: string | null }[], row?.level_code, order);
    },

    async getInReview(userId, lexemeIds) {
      const { data, error } = await supabase.from('user_progress').select('lexeme_id').eq('user_id', userId).in('lexeme_id', lexemeIds);
      if (error) throw new Error(error.message);
      return (data ?? []).map((row: { lexeme_id: string }) => row.lexeme_id);
    },

    async addToReviewIfAbsent(userId, lexemeIds, dueAt) {
      // ignoreDuplicates + select повертає лише реально вставлені рядки
      const { data, error } = await supabase
        .from('user_progress')
        .upsert(
          lexemeIds.map((lexemeId) => ({
            user_id: userId,
            lexeme_id: lexemeId,
            interval_days: 1,
            repetition_count: 0,
            next_review_date: dueAt.toISOString(),
          })),
          { onConflict: 'user_id,lexeme_id', ignoreDuplicates: true }
        )
        .select('id');
      if (error) throw new Error(error.message);
      return data?.length ?? 0;
    },

    async logEvent(userId, row) {
      const { error } = await supabase.from('analytics_events').insert({ user_id: userId, ...row });
      if (error) throw new Error(error.message);
    },

    async getLearningActivity(userId, since) {
      // Те саме джерело, що й 🔥 на «Сьогодні» (app/page.tsx)
      const [days, profile] = await Promise.all([
        readLearningDays(supabase, userId, since),
        supabase.from('profiles').select('timezone').eq('id', userId).maybeSingle(),
      ]);
      if (days.error) throw new Error(days.error.message);
      return {
        timestamps: days.moments.map((m) => m.at),
        timeZone: profile.error ? null : ((profile.data as { timezone?: string | null } | null)?.timezone ?? null),
      };
    },
  };
}

/**
 * Дні навчання для серії 🔥, графіка «Останні 7 днів» і картки «З поверненням» — одне джерело для «Сьогодні»
 * і святкового екрана після уроку.
 *
 * Підсумки по днях рахує база (learning_days, M34): API Supabase віддає не більше 1 000 рядків за запит,
 * тож із сирих подій довга серія обрізалася б. Поки міграцію не запущено — сирі події, як раніше.
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { LEARNING_EVENTS, type LearningMoment } from './progress.ts';
import { isMissingInDb } from './restart.ts';

export interface LearningDays {
  /** Час останньої дії дня і скільки їх було (або окремі дії, якщо функції в базі ще немає) */
  moments: LearningMoment[];
  error: { code?: string; message: string } | null;
}

/** Рядки learning_days() → моменти; некоректні рядки пропускаємо. */
export function parseLearningDays(data: unknown): LearningMoment[] {
  if (!Array.isArray(data)) return [];
  return data.flatMap((row: { last_at?: unknown; actions?: unknown } | null) =>
    typeof row?.last_at === 'string' && !Number.isNaN(Date.parse(row.last_at)) && typeof row.actions === 'number' && row.actions > 0
      ? [{ at: row.last_at, actions: row.actions }]
      : [],
  );
}

/** Навчання користувача з `since`. Клієнт — від імені користувача: база віддає лише його рядки. */
export async function readLearningDays(supabase: SupabaseClient, userId: string, since: Date): Promise<LearningDays> {
  const { data, error } = await supabase.rpc('learning_days', { p_since: since.toISOString(), p_events: [...LEARNING_EVENTS] });
  if (!error) return { moments: parseLearningDays(data), error: null };
  if (!isMissingInDb(error)) return { moments: [], error };

  const [events, reviews] = await Promise.all([
    supabase
      .from('analytics_events')
      .select('occurred_at')
      .eq('user_id', userId)
      .in('event_name', [...LEARNING_EVENTS])
      .gte('occurred_at', since.toISOString())
      .order('occurred_at', { ascending: false })
      .limit(1000),
    supabase
      .from('srs_reviews')
      .select('created_at')
      .eq('user_id', userId)
      .gte('created_at', since.toISOString())
      .order('created_at', { ascending: false })
      .limit(1000),
  ]);
  return {
    moments: [
      ...((events.data ?? []) as Array<{ occurred_at: string }>).map((r) => ({ at: r.occurred_at, actions: 1 })),
      ...((reviews.data ?? []) as Array<{ created_at: string }>).map((r) => ({ at: r.created_at, actions: 1 })),
    ],
    error: events.error ?? reviews.error,
  };
}

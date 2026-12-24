import type { SupabaseClient } from '@supabase/supabase-js';
import { daysAgoIso } from './clock.ts';
import { readLearningDays } from './learning-days.ts';
import { adultContentFrom } from './lexeme-labels.ts';
import { summarizeProgress, type ProgressCard, type ProgressSummary } from './progress.ts';
import { visibleProgress } from './trainer-deck.ts';

/** Прогрес для «Профілю» й «Мого прогресу» — одні й ті самі числа на обох сторінках. Лише сервер. */
export async function readProfileProgress(
  supabase: SupabaseClient,
  userId: string,
): Promise<{ summary: ProgressSummary; error: boolean; timeZone: string; /** null — колонки `adult_content` ще немає */ adultContent: boolean | null }> {
  const [zoneRes, cardsRes, learning, lessonsRes, adultRes] = await Promise.all([
    supabase.from('profiles').select('timezone').eq('id', userId).maybeSingle(),
    supabase.from('user_progress').select('interval_days, next_review_date, lexemes!inner(cefr, register, status)').eq('user_id', userId).eq('lexemes.status', 'PUBLISHED'),
    // Активність — те саме джерело, що й на «Сьогодні»: сирі події API віддає не більше 1 000 за запит
    readLearningDays(supabase, userId, new Date(daysAgoIso(8))),
    supabase.from('lesson_progress').select('id', { count: 'exact', head: true }).eq('user_id', userId).eq('status', 'completed'),
    // Контент 18+ — окремим запитом (міграція M26): без колонки решта прогресу працює
    supabase.from('profiles').select('adult_content').eq('id', userId).maybeSingle(),
  ]);

  const timeZone = (zoneRes.data as { timezone?: string | null } | null)?.timezone ?? 'Europe/Zagreb';
  const adultContent = adultRes.error ? null : adultContentFrom(adultRes.data);
  const cards: ProgressCard[] = visibleProgress(cardsRes.data ?? [], adultContent === true).map((row) => {
    const lexeme = row.lexemes as { cefr?: string | null } | { cefr?: string | null }[] | null;
    const cefr = Array.isArray(lexeme) ? lexeme[0]?.cefr : lexeme?.cefr;
    return { interval_days: row.interval_days, next_review_date: row.next_review_date, cefr: cefr ?? null };
  });

  return {
    summary: summarizeProgress({
      now: new Date(),
      timeZone,
      cards,
      reviews: learning.moments.map((m) => ({ created_at: m.at, actions: m.actions })),
      lessonsCompleted: lessonsRes.count ?? 0,
    }),
    error: Boolean(cardsRes.error || learning.error || lessonsRes.error),
    timeZone,
    adultContent,
  };
}

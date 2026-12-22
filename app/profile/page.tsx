import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import { serverWriter } from '@/utils/supabase/server-writes';
import { LEARNING_EVENTS, summarizeProgress, type ProgressCard } from '@/lib/progress';
import ProfileView from '@/components/ProfileView';
import { displayName } from '@/lib/today';
import { parseMascot } from '@/lib/mascot';
import { adultContentFrom } from '@/lib/lexeme-labels';
import { visibleProgress } from '@/lib/trainer-deck';
import { daysAgoIso } from '@/lib/clock';
import { LEVEL_CODES } from '@/lib/levels';
import { parseRestorable, restartOptions } from '@/lib/restart';
import { getSessionUser } from '@/lib/session-user';

export const metadata = { title: 'Профіль · Croatian Survival App' };

type LevelRef = { level_code: string | null };

/** Профіль: прогрес (§10, §42 — без XP і загального «рівня у %»), рівень і цілі, акаунт. */
export default async function ProfilePage({ searchParams }: { searchParams: Promise<{ restart?: string | string[] }> }) {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');

  const since = daysAgoIso(8);
  const [profileRes, cardsRes, reviewsRes, lessonsRes, attemptRes, eventsRes, mascotRes, adultRes, restartRes, levelsRes] = await Promise.all([
    supabase
      .from('profiles')
      .select('learning_goals, daily_goal_minutes, current_level, timezone')
      .eq('id', user.id)
      .maybeSingle(),
    supabase.from('user_progress').select('interval_days, next_review_date, lexemes(cefr, register)').eq('user_id', user.id),
    supabase.from('srs_reviews').select('created_at').eq('user_id', user.id).gte('created_at', since),
    supabase
      .from('lesson_progress')
      .select('id', { count: 'exact', head: true })
      .eq('user_id', user.id)
      .eq('status', 'completed'),
    supabase
      .from('assessment_attempts')
      .select('estimated_cefr, confidence, recommended_start, completed_at')
      .eq('user_id', user.id)
      .order('completed_at', { ascending: false })
      .limit(1)
      .maybeSingle(),
    // Активність — усе навчання, як на «Сьогодні» (уроки, вправи, читання, говоріння), а не лише картки
    supabase
      .from('analytics_events')
      .select('occurred_at')
      .eq('user_id', user.id)
      .in('event_name', [...LEARNING_EVENTS])
      .gte('occurred_at', since)
      .limit(5000),
    // Талісман — окремим запитом (міграція M18): якщо колонки ще немає, решта профілю показується
    supabase.from('profiles').select('mascot').eq('id', user.id).maybeSingle(),
    // Контент 18+ — окремим запитом (міграція M26): без колонки перемикач не показуємо, решта профілю працює
    supabase.from('profiles').select('adult_content').eq('id', user.id).maybeSingle(),
    // «Почати з початку» (міграція M33): без функцій у базі розділ не показуємо, решта профілю працює
    serverWriter(supabase).rpc('progress_restart_info', { p_user: user.id }),
    supabase.from('lesson_progress').select('lessons(level_code)').eq('user_id', user.id).limit(1000),
  ]);

  // Якщо міграцію M7 ще не застосовано, полів профілю немає — показуємо прогрес без них
  const profile = profileRes.error ? null : profileRes.data;
  const cards: ProgressCard[] = visibleProgress(cardsRes.data ?? [], !adultRes.error && adultContentFrom(adultRes.data)).map((row) => {
    const lexeme = row.lexemes as { cefr?: string | null } | { cefr?: string | null }[] | null;
    const cefr = Array.isArray(lexeme) ? lexeme[0]?.cefr : lexeme?.cefr;
    return { interval_days: row.interval_days, next_review_date: row.next_review_date, cefr: cefr ?? null };
  });

  const summary = summarizeProgress({
    now: new Date(),
    timeZone: profile?.timezone ?? 'Europe/Zagreb',
    cards,
    reviews: [
      ...(reviewsRes.data ?? []),
      ...((eventsRes.data ?? []) as Array<{ occurred_at: string }>).map((e) => ({ created_at: e.occurred_at })),
    ],
    lessonsCompleted: lessonsRes.count ?? 0,
  });

  const progressLevels = ((levelsRes.data ?? []) as Array<{ lessons: LevelRef | LevelRef[] | null }>).map((r) =>
    Array.isArray(r.lessons) ? r.lessons[0]?.level_code : r.lessons?.level_code,
  );

  return (
    <ProfileView
      email={user.email ?? ''}
      name={displayName(user.user_metadata?.full_name as string | undefined, user.email)}
      summary={summary}
      progressError={Boolean(cardsRes.error || reviewsRes.error || lessonsRes.error)}
      profile={
        profile
          ? {
              goals: profile.learning_goals ?? [],
              dailyGoalMinutes: profile.daily_goal_minutes,
              currentLevel: profile.current_level,
            }
          : null
      }
      placement={attemptRes.error || !attemptRes.data ? null : attemptRes.data}
      mascot={mascotRes.error ? null : parseMascot((mascotRes.data as { mascot?: string | null } | null)?.mascot)}
      mascotAvailable={!mascotRes.error}
      adultContent={adultRes.error ? null : adultContentFrom(adultRes.data)}
      restart={
        restartRes.error
          ? null
          : {
              options: restartOptions(progressLevels, LEVEL_CODES[0]),
              canRestart: summary.inLearning > 0 || progressLevels.length > 0 || Boolean(attemptRes.data),
              restorable: parseRestorable(restartRes.data),
              initiallyOpen: (await searchParams).restart === '1',
            }
      }
    />
  );
}

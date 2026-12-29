import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import { serverWriter } from '@/utils/supabase/server-writes';
import { readProfileProgress } from '@/lib/profile-progress-repo-supabase';
import { countNewReports } from '@/lib/content-reports-repo-supabase';
import ProfileView from '@/components/ProfileView';
import { displayName } from '@/lib/today';
import { parseMascot } from '@/lib/mascot';
import { LEVEL_CODES, levelsPresent } from '@/lib/levels';
import { parseRestorable, restartOptions } from '@/lib/restart';
import { getSessionUser } from '@/lib/session-user';

export const metadata = { title: 'Профіль · Croatia survival' };

type LevelRef = { level_code: string | null };

/** Профіль: коротко про прогрес (§10, §42 — без XP і загального «рівня у %»), навчання, налаштування, акаунт. */
export default async function ProfilePage({ searchParams }: { searchParams: Promise<{ restart?: string | string[] }> }) {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');

  const [profileRes, progress, placementRes, attemptsRes, mascotRes, restartRes, levelsRes, modulesRes, newReports] = await Promise.all([
    supabase
      .from('profiles')
      .select('learning_goals, daily_goal_minutes, current_level')
      .eq('id', user.id)
      .maybeSingle(),
    readProfileProgress(supabase, user.id),
    // Лише тест рівня: спроби перевірок модулів лежать у тій самій таблиці
    supabase
      .from('assessment_attempts')
      .select('estimated_cefr, confidence, recommended_start, completed_at, assessments!inner(kind)')
      .eq('user_id', user.id)
      .eq('assessments.kind', 'placement')
      .order('completed_at', { ascending: false })
      .limit(1)
      .maybeSingle(),
    // Чи є взагалі якісь перевірки — для «Почати з початку»
    supabase.from('assessment_attempts').select('id', { count: 'exact', head: true }).eq('user_id', user.id),
    // Талісман — окремим запитом (міграція M18): якщо колонки ще немає, решта профілю показується
    supabase.from('profiles').select('mascot').eq('id', user.id).maybeSingle(),
    // «Почати з початку» (міграція M33): без функцій у базі розділ не показуємо, решта профілю працює
    serverWriter(supabase).rpc('progress_restart_info', { p_user: user.id }),
    supabase.from('lesson_progress').select('lessons(level_code)').eq('user_id', user.id).limit(1000),
    // Рівні, для яких уже є уроки, — лише їх можна обрати
    supabase.from('modules').select('level_code').eq('status', 'PUBLISHED').neq('track', 'adult').limit(500),
    // Повідомлення про помилки — лише адміністраторові
    countNewReports(supabase),
  ]);

  // Якщо міграцію M7 ще не застосовано, полів профілю немає — показуємо прогрес без них
  const profile = profileRes.error ? null : profileRes.data;
  const { summary } = progress;
  // Запит рівнів не вдався — у панелі лишається теперішній, а не порожній вибір
  const levels: string[] = levelsPresent((modulesRes.data ?? []).map((m) => m.level_code as string | null));

  const progressLevels = ((levelsRes.data ?? []) as Array<{ lessons: LevelRef | LevelRef[] | null }>).map((r) =>
    Array.isArray(r.lessons) ? r.lessons[0]?.level_code : r.lessons?.level_code,
  );

  return (
    <ProfileView
      email={user.email ?? ''}
      name={displayName(user.user_metadata?.full_name as string | undefined, user.email)}
      summary={summary}
      progressError={progress.error}
      profile={
        profile
          ? {
              goals: profile.learning_goals ?? [],
              dailyGoalMinutes: profile.daily_goal_minutes,
              currentLevel: profile.current_level,
            }
          : null
      }
      placement={placementRes.error || !placementRes.data ? null : placementRes.data}
      levels={levels.length > 0 ? levels : [profile?.current_level ?? LEVEL_CODES[0]]}
      mascot={mascotRes.error ? null : parseMascot((mascotRes.data as { mascot?: string | null } | null)?.mascot)}
      mascotAvailable={!mascotRes.error}
      adultContent={progress.adultContent}
      newReports={newReports}
      restart={
        restartRes.error
          ? null
          : {
              options: restartOptions(progressLevels, LEVEL_CODES[0]),
              canRestart: summary.inLearning > 0 || progressLevels.length > 0 || (attemptsRes.count ?? 0) > 0,
              restorable: parseRestorable(restartRes.data),
              initiallyOpen: (await searchParams).restart === '1',
            }
      }
    />
  );
}

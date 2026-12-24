import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import OnboardingFlow from '@/components/OnboardingFlow';
import { getSessionUser } from '@/lib/session-user';

export const metadata = { title: 'Налаштування навчання · Croatia survival' };

/** Онбординг (§90, §116): мета, щоденна ціль, рівень, тест рівня (§59). Повноекранний, без нижньої панелі. */
export default async function OnboardingPage({ searchParams }: { searchParams: Promise<{ test?: string | string[] }> }) {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');

  const { data: profile } = await supabase
    .from('profiles')
    .select('learning_goals, daily_goal_minutes, current_level, onboarding_completed')
    .eq('id', user.id)
    .maybeSingle();

  // ?test=1 — лише тест рівня; без цілей і хвилин (онбординг не пройдено) — повний шлях
  const testOnly =
    (await searchParams).test === '1' &&
    Boolean(profile?.onboarding_completed && profile.daily_goal_minutes && (profile.learning_goals as string[] | null)?.length);

  return (
    <OnboardingFlow
      initialGoals={profile?.learning_goals ?? []}
      initialDailyGoal={profile?.daily_goal_minutes ?? null}
      isRepeat={Boolean(profile?.onboarding_completed)}
      testOnly={testOnly}
    />
  );
}

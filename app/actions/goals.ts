'use server';

import { createClient } from '@/utils/supabase/server';
import { trackEvent } from '@/app/actions/analytics';
import { isGoal, withMainGoal } from '@/lib/goal-practice';

/** Головна мета — перша в `profiles.learning_goals`; решта цілей лишається. RLS: лише свій профіль. */
export async function setMainGoal(goal: string): Promise<{ ok: true } | { ok: false; error: string }> {
  if (!isGoal(goal)) return { ok: false, error: 'Невідома мета.' };

  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { ok: false, error: 'Увійдіть, щоб зберегти вибір.' };

  const failed = { ok: false, error: 'Не вдалося зберегти. Перевірте інтернет і спробуйте ще раз.' } as const;
  const { data, error: readError } = await supabase.from('profiles').select('learning_goals').eq('id', user.id).maybeSingle();
  if (readError || !data) {
    console.error('profiles main goal (read):', readError?.message ?? 'немає профілю');
    return failed;
  }
  const goals = withMainGoal((data.learning_goals as string[] | null) ?? [], goal);
  const { error } = await supabase.from('profiles').update({ learning_goals: goals, updated_at: new Date().toISOString() }).eq('id', user.id);
  if (error) {
    console.error('profiles main goal:', error.message);
    return failed;
  }
  // За цією подією «Сьогодні» знає, що про головну мету вже питали
  await trackEvent('main_goal_chosen', { goal, goals: goals.join(','), source: 'today' });
  return { ok: true };
}

'use server';

import { createClient } from '@/utils/supabase/server';
import { trackEvent } from '@/app/actions/analytics';
import { withMainGoal } from '@/lib/goal-practice';
import { parseDailyGoal, parseGoals, parseLevel } from '@/lib/onboarding';

type Saved = { ok: true } | { ok: false; error: string };

/** Одне поле профілю, решта не змінюється. RLS: лише свій профіль. */
async function saveProfile(patch: Record<string, unknown>): Promise<Saved> {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { ok: false, error: 'Увійдіть, щоб зберегти вибір.' };
  const { error } = await supabase.from('profiles').update({ ...patch, updated_at: new Date().toISOString() }).eq('id', user.id);
  if (error) {
    console.error('profiles learning settings:', error.message);
    return { ok: false, error: 'Не вдалося зберегти. Перевірте інтернет і спробуйте ще раз.' };
  }
  return { ok: true };
}

/** «Профіль» → «Мета»: цілі й головна з них (вона перша в переліку). */
export async function setGoals(goals: string[], main: string): Promise<Saved> {
  const list = parseGoals(goals);
  if (!list) return { ok: false, error: 'Оберіть хоча б одну мету.' };
  const mainGoal = list.find((g) => g === main);
  if (!mainGoal) return { ok: false, error: 'Оберіть головну мету.' };
  const ordered = withMainGoal(list, mainGoal);
  const res = await saveProfile({ learning_goals: ordered });
  // За цією подією «Сьогодні» знає, що про головну мету вже питали
  if (res.ok) await trackEvent('main_goal_chosen', { goal: mainGoal, goals: ordered.join(','), source: 'profile' });
  return res;
}

/** «Профіль» → «Щоденна ціль». */
export async function setDailyGoal(minutes: number): Promise<Saved> {
  const value = parseDailyGoal(minutes);
  return value === null ? { ok: false, error: 'Оберіть щоденну ціль.' } : saveProfile({ daily_goal_minutes: value });
}

/** «Профіль» → «Рівень»: з якого рівня пропонувати уроки. Пройдене не змінюється. */
export async function setLevel(level: string): Promise<Saved> {
  const value = parseLevel(level);
  return value === null ? { ok: false, error: 'Невідомий рівень.' } : saveProfile({ current_level: value });
}

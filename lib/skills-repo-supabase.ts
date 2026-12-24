import type { SupabaseClient } from '@supabase/supabase-js';
import { skillsOverview, type SkillsOverview } from './skill-progress.ts';

/** Навички для «Мого прогресу»: стан після перевірок рівня + останній тест рівня. Лише сервер; збій — null, сторінка працює. */
export async function readSkills(supabase: SupabaseClient, userId: string): Promise<SkillsOverview | null> {
  const [rows, test] = await Promise.all([
    supabase.from('skill_progress').select('skill, level_estimate, xp_or_score, updated_at').eq('user_id', userId),
    supabase
      .from('assessment_attempts')
      .select('completed_at, skill_profile, assessments!inner(kind)')
      .eq('user_id', userId)
      .eq('assessments.kind', 'placement')
      .not('completed_at', 'is', null)
      .order('completed_at', { ascending: false })
      .limit(1)
      .maybeSingle(),
  ]);
  if (rows.error || test.error) {
    console.error('skills:', rows.error?.message ?? test.error?.message);
    return null;
  }
  return skillsOverview(rows.data ?? [], test.data);
}

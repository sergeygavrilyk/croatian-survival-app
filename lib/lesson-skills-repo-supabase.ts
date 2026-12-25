import type { SupabaseClient } from '@supabase/supabase-js';
import { moduleTrack } from './module-track.ts';
import { learnedSkills, skillsOf, type LearnedSkills } from './lesson-skills.ts';

/**
 * Дані для «Ви вже вмієте» (lib/lesson-skills.ts). Лише сервер; збій — null, «Сьогодні» обходиться без картки.
 * Уміння з уроків 18+ не показуємо нікому, навіть з увімкненим перемикачем: «Сьогодні» — перше, що видно на екрані.
 */
type ModuleRef = { track?: string | null };
type UnitRef = { modules: ModuleRef | ModuleRef[] | null };
type LessonRef = { objectives: unknown; units: UnitRef | UnitRef[] | null };
type Row = { completed_at: string | null; lessons: LessonRef | LessonRef[] | null };

const one = <T>(v: T | T[] | null | undefined): T | null => (Array.isArray(v) ? v[0] ?? null : v ?? null);

/** Уміння з усіх пройдених уроків, будь-якого рівня. */
export async function readLearnedSkills(supabase: SupabaseClient, userId: string): Promise<LearnedSkills | null> {
  const { data, error } = await supabase
    .from('lesson_progress')
    .select('completed_at, lessons!inner(objectives, status, units!inner(modules!inner(track)))')
    .eq('user_id', userId)
    .eq('status', 'completed')
    .eq('lessons.status', 'PUBLISHED')
    .limit(1000);
  if (error) return null;
  return learnedSkills(
    ((data ?? []) as unknown as Row[]).flatMap((row) => {
      const lesson = one(row.lessons);
      const track = one(one(lesson?.units)?.modules)?.track;
      return lesson && moduleTrack(track) !== 'adult' ? [{ completed_at: row.completed_at, objectives: lesson.objectives }] : [];
    }),
  );
}

/** Чого навчить урок — для того, хто ще не пройшов жодного. */
export async function readLessonSkills(supabase: SupabaseClient, lessonId: string): Promise<string[]> {
  const { data } = await supabase.from('lessons').select('objectives').eq('id', lessonId).eq('status', 'PUBLISHED').maybeSingle();
  return skillsOf(data?.objectives);
}

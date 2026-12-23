import type { SupabaseClient } from '@supabase/supabase-js';
import { levelsPresent, type LevelCode } from './levels.ts';

/**
 * Рівні, у яких уже є опубліковані модулі, — для перемикача на «Уроках» і в «Граматиці рівня» (ARCH-03):
 * новий рівень з'являється сам, щойно його модулі опубліковано. Збій — порожній список: сторінка працює без перемикача.
 */
export async function loadLessonLevels(supabase: SupabaseClient): Promise<LevelCode[]> {
  try {
    const { data, error } = await supabase
      .from('modules')
      .select('level_code')
      .eq('status', 'PUBLISHED')
      .eq('track', 'core')
      .limit(500);
    if (error) throw error;
    return levelsPresent((data ?? []).map((m) => m.level_code as string | null));
  } catch (err) {
    console.error('Помилка завантаження рівнів:', err instanceof Error ? err.message : err);
    return [];
  }
}

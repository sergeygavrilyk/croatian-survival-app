import type { SupabaseClient } from '@supabase/supabase-js';
import { isGoal, isGoalTrack, mainGoal, upcomingLessons } from './goal-practice.ts';
import { levelsPresent } from './levels.ts';
import { isCoreTrack } from './module-track.ts';
import { todayLevel, type TodayLesson } from './today.ts';

type ModuleRef = { id: string; order_index: number | null; title_ua: string | null; track?: string | null };
type UnitRef = { order_index: number | null; modules: ModuleRef | ModuleRef[] | null };
type LessonRow = { id: string; title_ua: string; order_index: number | null; units: UnitRef | UnitRef[] | null };

const one = <T>(v: T | T[] | null | undefined): T | null => (Array.isArray(v) ? v[0] ?? null : v ?? null);

/**
 * Наступний урок людини — той самий, що першим у «Плані на сьогодні» (app/page.tsx): за рівнем і головною метою.
 * null — рівень пройдено, немає мережі чи збій: тоді ведемо на «Уроки».
 */
export async function loadNextLessonId(supabase: SupabaseClient): Promise<string | null> {
  const { data: { session } } = await supabase.auth.getSession();
  const userId = session?.user.id;
  if (!userId) return null;
  const [profileRes, levelsRes, doneRes] = await Promise.all([
    supabase.from('profiles').select('current_level, learning_goals').eq('id', userId).maybeSingle(),
    supabase.from('modules').select('level_code').eq('status', 'PUBLISHED').limit(500),
    supabase.from('lesson_progress').select('lesson_id, completed_at').eq('user_id', userId).eq('status', 'completed'),
  ]);
  if (profileRes.error || levelsRes.error || doneRes.error) return null;

  const profile = profileRes.data as { current_level: string | null; learning_goals: string[] | null } | null;
  const level = todayLevel(profile?.current_level, levelsPresent((levelsRes.data as { level_code: string | null }[]).map((m) => m.level_code)));
  const goal = mainGoal((profile?.learning_goals ?? []).filter(isGoal));
  const lessonsRes = await supabase
    .from('lessons')
    .select('id, title_ua, order_index, units!inner(order_index, modules!inner(id, order_index, title_ua, track))')
    .eq('level_code', level)
    .eq('status', 'PUBLISHED');
  if (lessonsRes.error) return null;

  const lessons: TodayLesson[] = [];
  const goalLessons: TodayLesson[] = [];
  for (const row of lessonsRes.data as unknown as LessonRow[]) {
    const unit = one(row.units);
    const mod = one(unit?.modules);
    const order = mod?.order_index ?? 0;
    const list = isCoreTrack(mod?.track) ? lessons : isGoalTrack(goal, level, mod?.track, order) ? goalLessons : null;
    list?.push({
      id: row.id,
      title_ua: row.title_ua,
      order_index: row.order_index ?? 0,
      unit_order: unit?.order_index ?? 0,
      module_order: order,
      module_id: mod?.id ?? null,
      module_title: mod?.title_ua ?? null,
    });
  }
  const known = new Set([...lessons, ...goalLessons].map((l) => l.id));
  const done = doneRes.data as { lesson_id: string; completed_at: string | null }[];
  const last = done
    .filter((r) => r.completed_at && known.has(r.lesson_id))
    .reduce<(typeof done)[number] | null>((a, r) => (a && a.completed_at! >= r.completed_at! ? a : r), null);
  const completed = new Set(done.map((r) => r.lesson_id));
  return upcomingLessons({ goal, level, lessons, goalLessons, completed, last: last?.lesson_id ?? null, count: 1 })[0]?.id ?? null;
}

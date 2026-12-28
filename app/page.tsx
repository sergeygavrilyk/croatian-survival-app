import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import { DEFAULT_TIME_ZONE, dayKey, learningStreak } from '@/lib/progress';
import { buildDayPlan, type PlanLesson } from '@/lib/day-plan';
import { aheadLesson, isGoal, isGoalTrack, mainGoal, upcomingLessons } from '@/lib/goal-practice';
import { pickTodayPractice, practiceHistory, readGoalContent } from '@/lib/goal-practice-repo-supabase';
import { displayName, greetingFor, nextLesson, suggestAssessment, todayLevel, type TodayAssessment, type TodayLesson } from '@/lib/today';
import { midLastModule } from '@/lib/assessment';
import { parseMascot } from '@/lib/mascot';
import { levelsPresent } from '@/lib/levels';
import { readLearningDays } from '@/lib/learning-days';
import { readLearnedSkills, readLessonSkills } from '@/lib/lesson-skills-repo-supabase';
import { comebackDays, isMissingInDb } from '@/lib/restart';
import TodayView from '@/components/TodayView';
import { getSessionUser } from '@/lib/session-user';
import { readAdultContent } from '@/lib/adult-content';
import { isCoreTrack } from '@/lib/module-track';
import { isFirstRequest } from '@/lib/server-start';

export const metadata = { title: 'Сьогодні · Croatia survival' };

type ModuleRef = { id: string; order_index: number | null; title_ua: string | null; track?: string | null };
type UnitRef = { order_index: number | null; modules: ModuleRef | ModuleRef[] | null };
type LessonRow = {
  id: string;
  title_ua: string;
  order_index: number | null;
  estimated_minutes: number | null;
  units: UnitRef | UnitRef[] | null;
};

/** За скільки днів беремо заняття: серія 🔥 і перерва */
const ACTIVITY_WINDOW_DAYS = 120;
/** «Сьогодні» в будь-якому поясі вміщується в останні 48 годин */
const TODAY_WINDOW_MS = 48 * 60 * 60 * 1000;
const DEFAULT_LESSON_MINUTES = 15;

const one = <T,>(v: T | T[] | null | undefined): T | null => (Array.isArray(v) ? v[0] ?? null : v ?? null);

/** Скільки слів 18+ чекають повторення, поки перемикач вимкнено: «Тренажер» їх не покаже, тож і не рахуємо. Збій — 0. */
async function hiddenDueCount(supabase: Awaited<ReturnType<typeof createClient>>, userId: string, now: Date): Promise<number> {
  if (await readAdultContent(supabase, userId)) return 0;
  const { count } = await supabase
    .from('user_progress')
    .select('id, lexemes!inner(register, status)', { count: 'exact', head: true })
    .eq('user_id', userId)
    .eq('lexemes.status', 'PUBLISHED')
    .eq('lexemes.register', 'vulgar')
    .lte('next_review_date', now.toISOString());
  return count ?? 0;
}

/**
 * «Сьогодні» (docs/DESIGN_SYSTEM.md §7.1): одна головна дія «Продовжити» (наступний урок), повторення на сьогодні,
 * «Мені потрібно сказати…», останні вміння. Сервер бере дані (§75), TodayView — інтерактив.
 * Привітання, дні й серія рахуються тут, у часовому поясі профілю, — сервер і браузер показують однаковий текст.
 */
export default async function TodayPage() {
  const cold = isFirstRequest();
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');

  const now = new Date();
  const since = new Date(now.getTime() - ACTIVITY_WINDOW_DAYS * 24 * 60 * 60 * 1000);

  // Своє, що не залежить від рівня, — одразу, разом із профілем; уроки й перевірки рівня — щойно відомо рівень
  const ownData = Promise.all([
    supabase
      .from('user_progress')
      // Лише чинні слова: приховані зі словника «Тренажер» не показує, тож і тут не рахуємо
      .select('id, lexemes!inner(status)', { count: 'exact', head: true })
      .eq('user_id', user.id)
      .eq('lexemes.status', 'PUBLISHED')
      .lte('next_review_date', now.toISOString()),
    supabase.from('lesson_progress').select('lesson_id, completed_at').eq('user_id', user.id).eq('status', 'completed'),
    // 🔥 і перерва — усе навчання, підсумки по днях (lib/learning-days.ts)
    readLearningDays(supabase, user.id, since),
    // Талісман — окремим запитом: якщо міграції M18 ще немає, решта профілю не страждає
    supabase.from('profiles').select('mascot').eq('id', user.id).maybeSingle(),
    supabase.from('assessment_attempts').select('assessment_id').eq('user_id', user.id).limit(1000),
    // Щойно почали з початку — картку «З поверненням» не показуємо (таблиці M33 ще немає — просто без цього)
    supabase
      .from('progress_restarts')
      .select('created_at')
      .eq('user_id', user.id)
      .order('created_at', { ascending: false })
      .limit(1),
    hiddenDueCount(supabase, user.id, now),
    // «План на сьогодні»: скільки слів уже повторено, що практикували під мету, чи питали про головну мету
    supabase
      .from('srs_reviews')
      .select('created_at')
      .eq('user_id', user.id)
      .gte('created_at', new Date(now.getTime() - TODAY_WINDOW_MS).toISOString())
      .order('created_at', { ascending: false })
      .limit(500),
    supabase
      .from('analytics_events')
      .select('occurred_at, properties')
      .eq('user_id', user.id)
      .eq('event_name', 'review_completed')
      .eq('properties->>source', 'goal')
      .gte('occurred_at', since.toISOString())
      .order('occurred_at', { ascending: false })
      .limit(300),
    supabase.from('reading_progress').select('text_id, completed_at').eq('user_id', user.id).limit(1000),
    supabase.from('analytics_events').select('id').eq('user_id', user.id).eq('event_name', 'main_goal_chosen').limit(1),
    // «Ви вже вмієте» — уроки всіх рівнів, не лише поточного
    readLearnedSkills(supabase, user.id),
  ]);

  // Профіль і рівні з уроками — паралельно. Рівні — з опублікованих модулів, а не з переліку в коді (ARCH-03)
  const [{ data: profile, error: profileError }, levelsRes] = await Promise.all([
    supabase.from('profiles').select('onboarding_completed, current_level, timezone, learning_goals, daily_goal_minutes').eq('id', user.id).maybeSingle(),
    supabase.from('modules').select('level_code').eq('status', 'PUBLISHED').limit(500),
  ]);
  // Новий користувач → онбординг (M7). Якщо полів ще немає в БД — не заважаємо.
  if (!profileError && profile && profile.onboarding_completed === false) redirect('/onboarding');

  const timeZone = (!profileError && profile?.timezone) || DEFAULT_TIME_ZONE;
  const lessonLevels = levelsPresent(((levelsRes.data ?? []) as Array<{ level_code: string | null }>).map((m) => m.level_code));
  const level = todayLevel(!profileError ? profile?.current_level : null, lessonLevels);

  const goals = ((!profileError && (profile?.learning_goals as string[] | null)) || []).filter(isGoal);
  const goal = mainGoal(goals);

  const [[lessonsRes, testsRes, goalContent], [dueRes, doneRes, learning, mascotRes, attemptsRes, restartRes, hiddenDue, reviewsRes, practicesRes, readingsRes, goalAskedRes, learned]] = await Promise.all([
    Promise.all([
      supabase
        .from('lessons')
        .select('id, title_ua, order_index, estimated_minutes, units!inner(order_index, modules!inner(id, order_index, title_ua, track))')
        .eq('level_code', level)
        .eq('status', 'PUBLISHED'),
      // Перевірки рівня (§60) — щоб запропонувати перевірку щойно пройденого модуля
      supabase
        .from('assessments')
        .select('id, slug, kind, module_id, estimated_minutes')
        .eq('cefr', level)
        .in('kind', ['module', 'mid', 'final'])
        .eq('status', 'PUBLISHED')
        .limit(50),
      goal ? readGoalContent(supabase, goal, level) : null,
    ]),
    ownData,
  ]);

  // Лише модулі рівня: «Поза рівнем» не пропонуємо, не рахуємо, і фінал на них не чекає (lib/module-track.ts)
  // Виняток — модуль під головну мету: його уроки йдуть у план, але не в прогрес рівня
  const lessons: TodayLesson[] = [];
  const goalLessons: TodayLesson[] = [];
  for (const row of (lessonsRes.data ?? []) as LessonRow[]) {
    const unit = one(row.units);
    const mod = one(unit?.modules ?? null);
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
  const minutesOf = new Map(((lessonsRes.data ?? []) as LessonRow[]).map((r) => [r.id, r.estimated_minutes ?? DEFAULT_LESSON_MINUTES]));
  const completed = new Set(((doneRes.data ?? []) as Array<{ lesson_id: string }>).map((r) => r.lesson_id));
  const next = nextLesson(lessons, completed);
  // Збій запиту перевірок не ламає «Сьогодні» — просто без пропозиції
  const suggestion =
    testsRes.error || attemptsRes.error
      ? null
      : suggestAssessment(
          lessons,
          completed,
          (testsRes.data ?? []) as TodayAssessment[],
          new Set(((attemptsRes.data ?? []) as Array<{ assessment_id: string }>).map((r) => r.assessment_id)),
          midLastModule(level),
        );

  // ---------------------------------------------------------------- план на сьогодні
  const today = dayKey(now, timeZone);
  const isToday = (at: string | null) => at !== null && dayKey(new Date(at), timeZone) === today;
  const doneRows = (doneRes.data ?? []) as Array<{ lesson_id: string; completed_at: string | null }>;
  const completedBefore = new Set(doneRows.filter((r) => !isToday(r.completed_at)).map((r) => r.lesson_id));
  const history = practiceHistory(
    (practicesRes.data ?? []) as Array<{ occurred_at: string; properties: Record<string, unknown> | null }>,
    (readingsRes.data ?? []) as Array<{ text_id: string; completed_at: string | null }>,
    timeZone,
  );
  const planned = [...lessons, ...goalLessons];
  const openModules = new Set(planned.filter((l) => !completedBefore.has(l.id)).map((l) => l.module_order));
  const practice = goal
    ? await pickTodayPractice(supabase, goalContent, {
        goal,
        level,
        completedLessons: completedBefore,
        completedModules: new Set(planned.map((l) => l.module_order).filter((m) => !openModules.has(m))),
        history,
        today,
      })
    : null;

  const goalIds = new Set(goalLessons.map((l) => l.id));
  const planLesson = (l: TodayLesson): PlanLesson => ({
    id: l.id,
    title: l.title_ua,
    moduleOrder: l.module_order,
    minutes: minutesOf.get(l.id) ?? DEFAULT_LESSON_MINUTES,
    forGoal: goalIds.has(l.id),
  });
  const byId = new Map(planned.map((l) => [l.id, l]));
  const last = doneRows
    .filter((r) => r.completed_at && byId.has(r.lesson_id))
    .reduce<(typeof doneRows)[number] | null>((a, r) => (a && a.completed_at! >= r.completed_at! ? a : r), null);
  const upcoming = upcomingLessons({ goal, level, lessons, goalLessons, completed, last: last?.lesson_id ?? null, count: 2 });
  // Наперед — лише коли практики справді немає, а не коли її не вдалося прочитати
  const goalLessonNext = upcoming.length > 0 && goalIds.has(upcoming[0].id);
  const ahead =
    goal && practice && !practice.failed && !practice.practice && !goalLessonNext
      ? aheadLesson(goal, level, lessons, completed, next.lesson)
      : null;
  const yesterday = dayKey(new Date(now.getTime() - 24 * 60 * 60 * 1000), timeZone);
  const dueCount = Math.max(0, (dueRes.count ?? 0) - hiddenDue);
  const plan = buildDayPlan({
    dailyMinutes: (!profileError && (profile?.daily_goal_minutes as number | null)) || null,
    due: dueCount,
    reviewedToday: ((reviewsRes.data ?? []) as Array<{ created_at: string }>).filter((r) => isToday(r.created_at)).length,
    completedToday: doneRows
      .filter((r) => isToday(r.completed_at) && byId.has(r.lesson_id))
      .sort((a, b) => (a.completed_at ?? '').localeCompare(b.completed_at ?? ''))
      .map((r) => planLesson(byId.get(r.lesson_id)!)),
    upcoming: upcoming.map(planLesson),
    ahead: ahead && planLesson(ahead),
    practice: practice?.practice ?? null,
    practiceDone: practice?.done ?? false,
    practicedYesterday: history.some((r) => r.day === yesterday && !r.key.startsWith('txt_')),
  });

  const learnedAt = learning.moments.map((m) => m.at);

  // Ще жодного уроку — чого навчить перший. Пройдені не прочиталися — картки немає
  const firstLessonId = !doneRes.error && completed.size === 0 ? upcoming[0]?.id ?? next.lesson?.id ?? null : null;
  const firstSkills = firstLessonId ? await readLessonSkills(supabase, firstLessonId) : [];

  // Не знаємо, коли людина вчилася востаннє, — про перерву не говоримо
  const comeback =
    learning.error
      ? null
      : comebackDays(
          [...learnedAt, ...((restartRes.data ?? []) as Array<{ created_at: string }>).map((r) => r.created_at)],
          now,
          completed.size > 0,
          ACTIVITY_WINDOW_DAYS,
        );

  return (
    <TodayView
      render={{ renderedAt: now.getTime(), serverMs: new Date().getTime() - now.getTime(), cold }}
      name={displayName(user.user_metadata?.full_name as string | undefined, user.email)}
      greeting={greetingFor(now, timeZone)}
      level={level}
      next={next.lesson ? { id: next.lesson.id, title: next.lesson.title_ua, moduleOrder: next.lesson.module_order } : null}
      lessonsDone={next.done}
      lessonsTotal={next.total}
      dueCount={dueCount}
      plan={plan}
      goals={goals}
      dailyMinutes={(!profileError && (profile?.daily_goal_minutes as number | null)) || null}
      // Цілей кілька, а головної людина ще не обирала (профілі до появи плану). Збій — не питаємо
      askMainGoal={goals.length > 1 && !goalAskedRes.error && (goalAskedRes.data ?? []).length === 0}
      today={today}
      timeZone={timeZone}
      learned={learned}
      firstSkills={firstSkills}
      streak={learningStreak(learnedAt, now, timeZone)}
      loadFailed={Boolean(lessonsRes.error || dueRes.error)}
      assessment={suggestion}
      comeback={comeback}
      canRestart={!isMissingInDb(restartRes.error)}
      mascot={mascotRes.error ? null : parseMascot((mascotRes.data as { mascot?: string | null } | null)?.mascot)}
    />
  );
}

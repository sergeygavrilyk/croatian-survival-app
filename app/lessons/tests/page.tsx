import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import PageHeader from '@/components/ui/PageHeader';
import SegmentedLinks from '@/components/ui/SegmentedLinks';
import ErrorState from '@/components/ui/ErrorState';
import AssessmentListView, { type AssessmentListItem } from '@/components/AssessmentListView';
import { lessonsHref } from '@/lib/curriculum';
import { levelTabs } from '@/lib/level-tabs';
import { levelsPresent } from '@/lib/levels';
import {
  displayOrder, kindTitle, levelStatus, levelTestSubtitle, midLastModule, moduleTestTitle, pickAssessmentLevel, summarizeAttempts,
  type AttemptRow,
} from '@/lib/assessment';
import { readAdultContent } from '@/lib/adult-content';
import { isCoreTrack, isVisibleTrack } from '@/lib/module-track';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';

export const metadata = { title: 'Перевірки рівня · Croatia survival' };
export const dynamic = 'force-dynamic';

/**
 * «Уроки» → «Перевірки» (§60): тести модулів, середини й кінця рівня, найкращий результат і чи підтверджено рівень.
 * Рівень — з адреси (?level=A1) або з профілю. Сторінка бере дані, AssessmentListView — малює.
 */
export default async function AssessmentsPage({ searchParams }: { searchParams: Promise<{ level?: string }> }) {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect('/login');
  const { level: requested } = await searchParams;

  const [testsRes, profileRes, attemptsRes, adult] = await Promise.all([
    supabase
      .from('assessments')
      .select('id, slug, kind, cefr, order_index, estimated_minutes, module_id')
      .in('kind', ['module', 'mid', 'final'])
      .eq('status', 'PUBLISHED')
      .limit(200),
    supabase.from('profiles').select('current_level').eq('id', user.id).maybeSingle(),
    supabase
      .from('assessment_attempts')
      .select('assessment_id, score, passed, completed_at')
      .eq('user_id', user.id)
      .order('completed_at', { ascending: false })
      .limit(1000),
    readAdultContent(supabase, user.id),
  ]);

  const all = testsRes.data ?? [];
  // Рівні — з опублікованих перевірок, а не з переліку в коді (ARCH-03): новий рівень з'являється сам
  const available = levelsPresent(all.map((t) => t.cefr as string | null));
  const level = pickAssessmentLevel(requested, profileRes.data?.current_level, available);
  const levelTests = all.filter((t) => t.cefr === level);
  const moduleIds = levelTests.map((t) => t.module_id as string | null).filter((id): id is string => Boolean(id));
  const modulesRes = moduleIds.length
    ? await supabase.from('modules').select('id, order_index, title_ua, track').in('id', moduleIds)
    : { data: [] as ModuleRow[] };
  type ModuleRow = { id: string; order_index: number; title_ua: string; track: string };
  const modules = new Map<string, ModuleRow>(((modulesRes.data ?? []) as ModuleRow[]).map((m) => [m.id, m]));
  const trackOf = (t: { module_id: unknown }) => modules.get(t.module_id as string)?.track;

  // Скільки модулів у рівні — за перевірками модулів рівня (A0 — 10, A1 v3 — 13); середина — після 5 / 6 модулів
  const coreTests = levelTests.filter((t) => isCoreTrack(trackOf(t)));
  const moduleCount = coreTests.filter((t) => t.kind === 'module').length;
  const midAfter = midLastModule(level, moduleCount);
  const byOrder = (a: (typeof all)[number], b: (typeof all)[number]) =>
    displayOrder(a.kind as string, a.order_index as number, midAfter) - displayOrder(b.kind as string, b.order_index as number, midAfter);
  // «Поза рівнем» — після фіналу, у підсумок рівня не входить; 18+ — лише з перемикачем
  const beyondTests = levelTests.filter((t) => !isCoreTrack(trackOf(t)) && isVisibleTrack(trackOf(t), adult));
  const tests = [...coreTests.sort(byOrder), ...beyondTests.sort(byOrder)];

  const summaries = summarizeAttempts((attemptsRes.data ?? []) as AttemptRow[]);
  const items: AssessmentListItem[] = tests.map((t) => {
    const mod = t.module_id ? modules.get(t.module_id as string) : undefined;
    const s = summaries.get(t.id as string);
    return {
      slug: t.slug as string,
      kind: t.kind as string,
      title: t.kind === 'module' ? moduleTestTitle(t.cefr as string, mod?.order_index, mod?.title_ua) : kindTitle(t.kind as string, t.cefr as string),
      moduleOrder: mod?.order_index ?? null,
      subtitle: levelTestSubtitle(t.kind as string, level, moduleCount),
      minutes: (t.estimated_minutes as number | null) ?? null,
      attempts: s?.attempts ?? 0,
      bestScore: s?.bestScore ?? null,
      passed: s?.passed ?? false,
      beyond: !isCoreTrack(mod?.track),
    };
  });
  const status = levelStatus(coreTests.map((t) => ({ id: t.id as string, kind: t.kind as string })), summaries);
  // Вибраний рівень — залитий своїм кольором, як на «Уроках» (DESIGN_SYSTEM §3.4)
  const testsHref = (l: string) => `/lessons/tests?level=${l}`;
  const levelSwitch =
    available.length > 1 && level ? <SegmentedLinks items={levelTabs(available, testsHref)} activeHref={testsHref(level)} label="Рівень" /> : null;

  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <PageHeader title="Перевірки рівня" backHref={lessonsHref(level)} wide>
        {/* Комп'ютер: рівень — праворуч, над підсумком */}
        {levelSwitch && <div className="wide:hidden">{levelSwitch}</div>}
      </PageHeader>
      <main className={cn('mx-auto max-w-md px-4 py-4 md:max-w-2xl md:px-5 wide:py-6', WIDE_CONTAINER)}>
        {testsRes.error ? (
          <ErrorState text="Не вдалося завантажити перевірки. Перевірте інтернет і оновіть сторінку." />
        ) : (
          <AssessmentListView level={level} items={items} status={status} levels={levelSwitch} />
        )}
      </main>
    </div>
  );
}

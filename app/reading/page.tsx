import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import PracticeTabs from '@/components/ui/PracticeTabs';
import SegmentedLinks from '@/components/ui/SegmentedLinks';
import ErrorState from '@/components/ui/ErrorState';
import ReadingListView, { type ReadingListItem, type ReadingModule } from '@/components/ReadingListView';
import { pickReadingLevel, type ReadingLevel } from '@/lib/reading';
import { levelTabs } from '@/lib/level-tabs';
import { LEVEL_CODES, levelsPresent } from '@/lib/levels';
import { getSessionUser } from '@/lib/session-user';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';

export const metadata = { title: 'Читання · Croatia survival' };
export const dynamic = 'force-dynamic';

/**
 * «Практика» → «Читання» (§6 ТЗ «Extensive Reading»): перемикач рівнів, для яких є опубліковані тексти,
 * тексти рівня за модулями й що вже прочитано. Рівень — з адреси (?level=A2) або з профілю.
 * Сторінка бере дані, ReadingListView — малює.
 */
export default async function ReadingPage({ searchParams }: { searchParams: Promise<{ level?: string }> }) {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');
  const { level: requested } = await searchParams;

  const [textsRes, profileRes, progressRes] = await Promise.all([
    supabase
      .from('reading_texts')
      .select('id, code, cefr, text_type, module_order, title_ua, title_hr, word_count, known_ratio')
      .eq('status', 'PUBLISHED')
      .order('cefr', { ascending: true })
      .order('order_index', { ascending: true })
      .limit(500),
    supabase.from('profiles').select('current_level').eq('id', user.id).maybeSingle(),
    supabase.from('reading_progress').select('text_id, correct_count, question_count').eq('user_id', user.id).limit(1000),
  ]);

  const all = (textsRes.data ?? []) as Array<Omit<ReadingListItem, 'known_ratio'> & { cefr: string; known_ratio: number | string | null }>;
  // Рівні — з опублікованих текстів, а не з переліку в коді (ARCH-03)
  const available = levelsPresent(all.map((t) => t.cefr));
  const level: ReadingLevel = pickReadingLevel(requested, profileRes.data?.current_level, available);

  const modulesRes = await supabase
    .from('modules')
    .select('order_index, title_ua')
    .eq('level_code', level)
    .neq('track', 'adult') // текстів у модулях 18+ немає; назву не показуємо
    .eq('status', 'PUBLISHED');

  const items: ReadingListItem[] = all
    .filter((t) => t.cefr === level)
    .map((t) => ({ ...t, known_ratio: t.known_ratio === null ? null : Number(t.known_ratio) }));
  const modules: ReadingModule[] = (modulesRes.data ?? []).map((m) => ({ order: m.order_index as number, title_ua: m.title_ua as string }));
  const progress: Record<string, { correct: number; total: number }> = {};
  for (const p of progressRes.data ?? []) {
    progress[p.text_id as string] = { correct: p.correct_count as number, total: p.question_count as number };
  }
  // Рівень прочитано весь — куди далі: найближчий вищий, де ще є непрочитане
  const higher = available.filter((l) => LEVEL_CODES.indexOf(l) > LEVEL_CODES.indexOf(level));
  const nextLevel =
    higher
      .map((code) => ({ code, left: all.filter((t) => t.cefr === code && !progress[t.id]).length }))
      .find((l) => l.left > 0) ?? null;
  const readingHref = (l: string) => `/reading?level=${l}`;

  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <header className={cn('mx-auto max-w-2xl px-5 pt-[calc(2.5rem+env(safe-area-inset-top))] pb-4 lg:pt-6', WIDE_CONTAINER)}>
        <h1 className="font-heading text-h1">Практика</h1>
        <PracticeTabs className="mt-2" />
      </header>
      <main className="mx-auto max-w-2xl px-5">
        {textsRes.error ? (
          <ErrorState text="Не вдалося завантажити тексти. Перевірте інтернет і оновіть сторінку." />
        ) : (
          <>
            {available.length > 1 && (
              <SegmentedLinks items={levelTabs(available, readingHref)} activeHref={readingHref(level)} label="Рівень текстів" className="mb-4" />
            )}
            <ReadingListView level={level} items={items} modules={modules} progress={progress} nextLevel={nextLevel} />
          </>
        )}
      </main>
    </div>
  );
}

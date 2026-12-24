import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import PracticeTabs from '@/components/ui/PracticeTabs';
import SegmentedLinks from '@/components/ui/SegmentedLinks';
import { MISTAKES_SEGMENTS } from '@/lib/navigation';
import ErrorState from '@/components/ui/ErrorState';
import MistakesPractice, { type MistakeItem } from '@/components/MistakesPractice';
import { newSeed } from '@/lib/random';
import { isDue, SESSION_SIZE } from '@/lib/mistakes';
import { getSessionUser } from '@/lib/session-user';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';

export const metadata = { title: 'Мої помилки · Croatia survival' };
export const dynamic = 'force-dynamic';

/**
 * «Практика» → «Помилки»: повторення особистих помилок — з письма в уроках, перевірок рівня, рольової гри й вправи «Типові помилки» (user_errors).
 * Сторінка бере дані, MistakesPractice — інтерактивна вправа.
 */
export default async function MistakesPage() {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');

  const [openRes, resolvedRes] = await Promise.all([
    supabase
      .from('user_errors')
      .select('id, source, original_text, corrected_text, explanation_ua, error_type, situation, next_review_at, resolved_at')
      .eq('user_id', user.id)
      .is('resolved_at', null)
      .order('created_at', { ascending: true })
      .limit(300),
    supabase
      .from('user_errors')
      .select('id', { count: 'exact', head: true })
      .eq('user_id', user.id)
      .not('resolved_at', 'is', null),
  ]);

  const failed = Boolean(openRes.error);
  const open = openRes.data ?? [];
  const now = new Date();
  const due = open.filter((row) => isDue(row as { resolved_at: string | null; next_review_at: string | null }, now));
  const items: MistakeItem[] = due.slice(0, SESSION_SIZE).map((row) => ({
    id: row.id as string,
    original: row.original_text as string,
    corrected: row.corrected_text as string,
    explanation: (row.explanation_ua as string | null) ?? null,
    source: (row.source as string | null) ?? null,
  }));

  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <header className={cn('mx-auto max-w-2xl px-5 pt-[calc(2.5rem+env(safe-area-inset-top))] pb-4 lg:pt-6', WIDE_CONTAINER)}>
        <h1 className="font-heading text-h1">Практика</h1>
        <PracticeTabs className="mt-2" />
        <SegmentedLinks items={MISTAKES_SEGMENTS} label="Які помилки" className="mt-4 wide:mx-auto wide:w-158" />
      </header>
      <main className="mx-auto max-w-2xl px-5">
        {failed ? (
          <ErrorState text="Не вдалося завантажити помилки. Перевірте інтернет і оновіть сторінку." />
        ) : (
          <MistakesPractice
            items={items}
            waitingCount={open.length - due.length}
            resolvedCount={resolvedRes.count ?? 0}
            seed={newSeed()}
            renderedAt={now.getTime()}
          />
        )}
      </main>
    </div>
  );
}

import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import PracticeHeader from '@/components/PracticeHeader';
import SegmentedLinks from '@/components/ui/SegmentedLinks';
import ErrorState from '@/components/ui/ErrorState';
import TypicalErrorsList from '@/components/TypicalErrorsList';
import { categoryWithItems, type TypicalError } from '@/lib/interference';
import { readTypicalErrors } from '@/lib/interference-repo-supabase';
import { MISTAKES_SEGMENTS } from '@/lib/navigation';
import { getSessionUser } from '@/lib/session-user';

export const metadata = { title: 'Типові помилки · Croatia survival' };
export const dynamic = 'force-dynamic';

/**
 * «Практика» → «Помилки» → «Типові помилки українців» (§19 ТЗ, M14 linguistic_errors): список з поясненнями.
 * Вправа — окрема сторінка /mistakes/typical/quiz. `?category=` — вибрана категорія (після повернення з вправи).
 */
export default async function TypicalErrorsPage({ searchParams }: { searchParams: Promise<{ category?: string | string[] }> }) {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');

  let items: TypicalError[] | null = null;
  try {
    items = await readTypicalErrors(supabase, user.id);
  } catch (error) {
    console.error('Типові помилки:', error instanceof Error ? error.message : error);
  }
  const { category } = await searchParams;

  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <PracticeHeader>
        <SegmentedLinks items={MISTAKES_SEGMENTS} label="Які помилки" />
      </PracticeHeader>
      <main className="mx-auto max-w-2xl px-5">
        {items ? (
          <TypicalErrorsList items={items} initialCategory={categoryWithItems(items, category)} />
        ) : (
          <ErrorState text="Не вдалося завантажити типові помилки. Перевірте інтернет і оновіть сторінку." />
        )}
      </main>
    </div>
  );
}

import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import ErrorState from '@/components/ui/ErrorState';
import PageHeader from '@/components/ui/PageHeader';
import TypicalErrorsQuiz from '@/components/TypicalErrorsQuiz';
import { categoryWithItems, typicalHref, type TypicalError } from '@/lib/interference';
import { readSavedTypicalIds, readTypicalErrors } from '@/lib/interference-repo-supabase';
import { newSeed } from '@/lib/random';
import { getSessionUser } from '@/lib/session-user';

export const metadata = { title: 'Перевірити себе · Croatia survival' };
export const dynamic = 'force-dynamic';

/** Вправа «Яке речення правильне?» з типових помилок (§19). Повноекранна, без нижньої панелі; `?category=` — лише одна категорія. */
export default async function TypicalErrorsQuizPage({ searchParams }: { searchParams: Promise<{ category?: string | string[] }> }) {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');

  let items: TypicalError[] | null = null;
  let savedIds: string[] = [];
  try {
    [items, savedIds] = await Promise.all([readTypicalErrors(supabase, user.id), readSavedTypicalIds(supabase, user.id)]);
  } catch (error) {
    console.error('Вправа «Типові помилки»:', error instanceof Error ? error.message : error);
  }
  if (items?.length === 0) redirect('/mistakes/typical');
  const category = categoryWithItems(items ?? [], (await searchParams).category);

  return (
    <div className="min-h-screen pb-10">
      <PageHeader title="Перевірити себе" backHref={typicalHref('list', category)} />
      <main className="mx-auto max-w-2xl px-5 pt-4">
        {items ? (
          <TypicalErrorsQuiz items={items} category={category} savedIds={savedIds} seed={newSeed()} />
        ) : (
          <ErrorState text="Не вдалося завантажити вправу. Перевірте інтернет і оновіть сторінку." />
        )}
      </main>
    </div>
  );
}

import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import GoalPracticeView, { type GoalPracticeContent } from '@/components/GoalPracticeView';
import Button from '@/components/ui/Button';
import EmptyState from '@/components/ui/EmptyState';
import ErrorState from '@/components/ui/ErrorState';
import PageHeader from '@/components/ui/PageHeader';
import { parsePracticeKey, practiceHref } from '@/lib/goal-practice';
import { readPracticeDialogue, readPracticePhrases } from '@/lib/goal-practice-repo-supabase';
import { getSessionUser } from '@/lib/session-user';

export const metadata = { title: 'Практика · Croatian Survival App' };
export const dynamic = 'force-dynamic';

/** Практика під мету з «Плану на сьогодні»: діалог у «вашій ролі» або набір фраз. Повноекранна, без нижньої панелі. */
export default async function GoalPracticePage({ searchParams }: { searchParams: Promise<{ item?: string | string[] }> }) {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');

  const { item } = await searchParams;
  const key = typeof item === 'string' ? item : '';
  const ref = parsePracticeKey(key);
  if (ref?.kind === 'text') redirect(practiceHref(key));

  let content: GoalPracticeContent | null = null;
  let failed = false;
  try {
    if (ref?.kind === 'dialogue') {
      const dialogue = await readPracticeDialogue(supabase, ref.id);
      if (dialogue) content = { kind: 'dialogue', ...dialogue };
    } else if (ref?.kind === 'phrases') {
      const phrases = await readPracticePhrases(supabase, ref.goal, ref.level, ref.part);
      if (phrases.length > 0) content = { kind: 'phrases', level: ref.level, phrases };
    }
  } catch (error) {
    failed = true;
    console.error('Сторінка практики:', error instanceof Error ? error.message : error);
  }

  if (content) return <GoalPracticeView practiceKey={key} content={content} />;
  return (
    <div className="min-h-screen pb-10">
      <PageHeader title="Практика" backHref="/" closeMode />
      {failed ? (
        <ErrorState text="Перевірте інтернет і оновіть сторінку. Ваш прогрес збережено." />
      ) : (
        <EmptyState title="Практику не знайдено" text="Відкрийте план на сьогодні — там є нова." action={<Button href="/">До плану</Button>} />
      )}
    </div>
  );
}

import type { Metadata } from 'next';
import { notFound, redirect } from 'next/navigation';
import ExerciseSamplesView from '@/components/ExerciseSamplesView';
import { canSeeSamples } from '@/lib/samples-access-repo-supabase';
import { createClient } from '@/utils/supabase/server';

export const dynamic = 'force-dynamic';
export const metadata: Metadata = { title: 'Зразки вправ', robots: { index: false } };

/** Перегляд нових видів вправ до того, як вони з'являться в уроках. Не для учнів: інші отримують 404. */
export default async function SamplesPage() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect('/login');
  if (!(await canSeeSamples(supabase, user.id))) notFound();
  return <ExerciseSamplesView />;
}

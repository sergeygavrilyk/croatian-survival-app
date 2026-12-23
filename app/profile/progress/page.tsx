import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import ProgressView from '@/components/ProgressView';
import { readProfileProgress } from '@/lib/profile-progress-repo-supabase';
import { getSessionUser } from '@/lib/session-user';

export const metadata = { title: 'Мій прогрес · Croatia survival' };
export const dynamic = 'force-dynamic';

/** «Профіль» → «Мій прогрес»: слова, уроки, навчання за тиждень, слова за рівнями (§10, §42 — без XP і «рівня у %»). */
export default async function ProgressPage() {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');
  const { summary, error } = await readProfileProgress(supabase, user.id);
  return <ProgressView summary={summary} progressError={error} />;
}

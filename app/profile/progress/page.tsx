import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import ProgressView from '@/components/ProgressView';
import { readProfileProgress } from '@/lib/profile-progress-repo-supabase';
import { getSessionUser } from '@/lib/session-user';
import { readSkills } from '@/lib/skills-repo-supabase';

export const metadata = { title: 'Мій прогрес · Croatia survival' };
export const dynamic = 'force-dynamic';

/** «Профіль» → «Мій прогрес»: слова, уроки, навички, навчання за тиждень, слова за рівнями (§10, §42 — без XP і «рівня у %»). */
export default async function ProgressPage() {
  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');
  const [{ summary, error, timeZone }, skills] = await Promise.all([readProfileProgress(supabase, user.id), readSkills(supabase, user.id)]);
  return <ProgressView summary={summary} skills={skills} timeZone={timeZone} progressError={error || !skills} />;
}

import ReportsView from '@/components/admin/ReportsView';
import { loadReports } from '@/lib/content-reports-repo-supabase';
import { createClient } from '@/utils/supabase/server';

export const metadata = { title: 'Повідомлення · Croatia survival' };
export const dynamic = 'force-dynamic';

/** Повідомлення людей про помилки (M40). Хто адміністратор, перевіряє app/admin/layout.tsx, а рядки віддає база (RLS). */
export default async function AdminReportsPage({ searchParams }: { searchParams: Promise<{ closed?: string | string[] }> }) {
  const closed = (await searchParams).closed === '1';
  const reports = await loadReports(await createClient(), !closed);
  return <ReportsView key={String(closed)} reports={reports} closed={closed} />;
}

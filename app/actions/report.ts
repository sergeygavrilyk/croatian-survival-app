'use server';

import { createClient } from '@/utils/supabase/server';
import { alertNewReport } from '@/utils/supabase/server-writes';
import { isReportStatus, parseReport } from '@/lib/content-reports';
import { REPORT_LIMIT, setReportsStatus, writeReport } from '@/lib/content-reports-repo-supabase';

/** «Повідомити про помилку»: записати повідомлення людини. limit — на сьогодні досить; failed — телефон покладе в чергу. */
export async function sendReport(input: unknown, reportId?: string): Promise<'ok' | 'limit' | 'failed'> {
  try {
    const report = parseReport(input);
    const supabase = await createClient();
    const { data: { user } } = await supabase.auth.getUser();
    if (!report || !user) return 'failed';
    const res = await writeReport(supabase, user.id, report, reportId);
    if (!res.ok) return res.error === REPORT_LIMIT ? 'limit' : 'failed';
    if (res.notify) alertNewReport(report.target, report.reason);
    return 'ok';
  } catch (err) {
    console.error('sendReport:', err instanceof Error ? err.message : err);
    return 'failed';
  }
}

/** Адміністратор закрив повідомлення («Виправлено», «Відхилити») чи повернув у нові. Право перевіряє база (RLS). */
export async function setReportStatus(ids: string[], status: string): Promise<boolean> {
  try {
    if (!Array.isArray(ids) || !isReportStatus(status)) return false;
    const supabase = await createClient();
    const { data: { user } } = await supabase.auth.getUser();
    return user ? await setReportsStatus(supabase, ids, status, new Date()) : false;
  } catch (err) {
    console.error('setReportStatus:', err instanceof Error ? err.message : err);
    return false;
  }
}

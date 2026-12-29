/**
 * Надіслати повідомлення про помилку (§76): онлайн — одразу в базу; немає мережі чи сервер дав збій — у чергу на телефоні,
 * далі піде саме. Номер один для обох шляхів і стає id рядка.
 */
import { sendReport } from '@/app/actions/report';
import type { ContentReport } from './content-reports';
import { isBrowserOffline, saveOrQueue } from './offline-client';

export type ReportOutcome = 'sent' | 'queued' | 'limit' | 'failed';

export async function saveReport(report: ContentReport): Promise<ReportOutcome> {
  const offline = isBrowserOffline();
  let limited = false;
  const saved = await saveOrQueue('content_report', { report }, async (reportId) => {
    const outcome = await sendReport(report, reportId);
    limited = outcome === 'limit';
    return outcome !== 'failed';
  });
  if (limited) return 'limit';
  return !saved ? 'failed' : offline ? 'queued' : 'sent';
}

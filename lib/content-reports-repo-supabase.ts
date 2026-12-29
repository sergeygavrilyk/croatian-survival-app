/**
 * «Повідомити про помилку» — запис і читання (public.content_reports, M40). Працює від імені користувача: хто що бачить
 * і скільки може надіслати за добу, вирішує база. Клієнта Supabase отримує параметром.
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { eventAppVersion } from './app-version.ts';
import { reportContext, type ContentReport, type ReportRow, type ReportStatus } from './content-reports.ts';
import { isUuidValue } from './offline-queue.ts';
import type { WriteResult } from './progress-write-supabase.ts';

/** Код бази «на сьогодні досить» (тригер M40). */
const LIMIT_CODE = 'PT429';
export const REPORT_LIMIT = 'limit';

/**
 * `reportId` — номер з телефону = id рядка, тож те саме повідомлення двічі не запишеться.
 * notify — чи сповістити адміністратора (повтор і автотести — ні).
 */
export async function writeReport(
  supabase: SupabaseClient, userId: string, report: ContentReport, reportId?: string,
): Promise<WriteResult<{ notify: boolean }>> {
  const { data, error } = await supabase
    .from('content_reports')
    .insert({
      ...(isUuidValue(reportId) ? { id: reportId } : {}),
      user_id: userId,
      target: report.target,
      target_id: report.targetId,
      lesson_id: report.lessonId,
      reason: report.reason,
      comment: report.comment,
      context: report.context,
      app_version: eventAppVersion(report.appVersion),
    })
    .select('is_test')
    .single();
  if (!error) return { ok: true, notify: (data as { is_test: boolean }).is_test !== true };
  if (error.code === '23505' && reportId) return { ok: true, notify: false };
  if (error.code === LIMIT_CODE) return { ok: false, error: REPORT_LIMIT, permanent: true };
  console.error('content report:', error.message);
  // Порушено перевірку бази — повтор не допоможе; решта (мережа, таблиці ще немає) — спробуємо пізніше
  return { ok: false, error: 'write', permanent: error.code === '23514' };
}

/** Скільки нових повідомлень; null — людина не адміністратор (або таблиці ще немає). */
export async function countNewReports(supabase: SupabaseClient): Promise<number | null> {
  const [admin, reports] = await Promise.all([
    supabase.rpc('is_admin'),
    supabase.from('content_reports').select('id', { count: 'exact', head: true }).eq('status', 'new').eq('is_test', false),
  ]);
  return admin.data === true && !reports.error ? (reports.count ?? 0) : null;
}

/** Повідомлення для адміністратора: нові або вже закриті, найновіші — першими. */
export async function loadReports(supabase: SupabaseClient, open: boolean, limit = 200): Promise<ReportRow[] | null> {
  const query = supabase
    .from('content_reports')
    .select('id, target, target_id, lesson_id, reason, comment, context, app_version, status, created_at')
    .eq('is_test', false);
  const { data, error } = await (open ? query.eq('status', 'new') : query.neq('status', 'new')).order('created_at', { ascending: false }).limit(limit);
  if (error) {
    console.error('content reports:', error.message);
    return null;
  }
  // Переліки target, reason і status стереже CHECK у базі; context людина могла записати й повз застосунок
  return (data ?? []).map((r) => ({
    id: r.id as string,
    target: r.target as ReportRow['target'],
    targetId: r.target_id as string | null,
    lessonId: r.lesson_id as string | null,
    reason: r.reason as ReportRow['reason'],
    comment: r.comment as string | null,
    context: reportContext(r.context),
    appVersion: r.app_version as string | null,
    status: r.status as ReportStatus,
    createdAt: r.created_at as string,
  }));
}

/** Закрити чи повернути повідомлення; не адміністраторові база не змінить жодного рядка. */
export async function setReportsStatus(supabase: SupabaseClient, ids: readonly string[], status: ReportStatus, now: Date): Promise<boolean> {
  const valid = ids.filter(isUuidValue).slice(0, 200);
  if (valid.length === 0) return false;
  const { data, error } = await supabase
    .from('content_reports')
    .update({ status, resolved_at: status === 'new' ? null : now.toISOString() })
    .in('id', valid)
    .select('id');
  if (error) console.error('content reports status:', error.message);
  return !error && (data?.length ?? 0) > 0;
}

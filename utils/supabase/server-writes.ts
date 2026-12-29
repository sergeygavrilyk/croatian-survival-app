import type { SupabaseClient } from '@supabase/supabase-js';
import * as Sentry from '@sentry/nextjs';
import { after } from 'next/server';
import { createAdminClient } from '@/utils/supabase/admin';

/**
 * Дії, які робить лише сервер службовим ключем (єдиний модуль, якому дозволено admin-клієнт —
 * lib/server-writes-guard.test.ts):
 *   * записи (M31: anon / authenticated не можуть їх вставляти чи змінювати):
 *     ai_conversations, ai_messages, ai_usage_events, assessment_attempts — `serverWriter()`;
 *   * «Почати з початку» (M33): restart_progress, undo_progress_restart, progress_restart_info — `serverWriter().rpc()`;
 *   * читання відповідей перевірок (M32: anon / authenticated не бачать correct_index, answer_text,
 *     answer_alternatives, explanation_ua, passage_ua) — лише для оцінки, `readGradingItems()`.
 *
 * Правила для того, хто викликає:
 *   * user_id — лише з сесії (`supabase.auth.getUser()`; сторінки — `getSessionUser()`), ніколи з аргументів клієнта;
 *   * що розмова належить користувачу — спершу перевірити читанням через клієнт користувача (RLS),
 *     а оновлення ще й обмежувати `.eq('user_id', user.id)`;
 *   * відповіді перевірок — лише після входу і лише тому, хто цю перевірку здає; у браузер — тільки розбір
 *     після здачі, ніколи до неї.
 *
 * Без службового ключа — клієнт користувача (так працювало до M31 / M32) і попередження в журнал сервера й Sentry:
 * після запуску M31 / M32 такі записи й читання не пройдуть, тож ключ має бути у Vercel до Approve.
 * Не 'use server': це не дія для браузера, а модуль для server actions.
 */
let warned = false;

function privilegedClient(userClient: SupabaseClient): SupabaseClient {
  const admin = createAdminClient();
  if (admin) return admin;
  if (!warned) {
    warned = true;
    const message = 'server-writes: SUPABASE_SERVICE_ROLE_KEY не задано — запит від імені користувача';
    console.warn(message);
    try {
      Sentry.captureMessage(message, 'warning');
    } catch {
      /* Sentry не налаштовано — досить журналу сервера */
    }
  }
  return userClient;
}

export function serverWriter(userClient: SupabaseClient): SupabaseClient {
  return privilegedClient(userClient);
}

/**
 * Опубліковані завдання перевірки разом із відповідями — для оцінки на сервері (submitAssessment, submitPlacement).
 * `columns` — як у `.select()`; порядок — order_index.
 */
export async function readGradingItems<T = Record<string, unknown>>(
  userClient: SupabaseClient,
  assessmentId: string,
  columns = '*',
): Promise<{ data: T[] | null; error: { message: string } | null }> {
  const { data, error } = await privilegedClient(userClient)
    .from('assessment_items')
    .select(columns)
    .eq('assessment_id', assessmentId)
    .eq('status', 'PUBLISHED')
    .order('order_index', { ascending: true });
  if (error) console.error('assessment_items (grading):', error.message);
  return { data: (data as unknown as T[] | null) ?? null, error };
}

/**
 * Сповістити адміністратора про нове повідомлення людини (content_reports): подія в Sentry, а він надсилає лист. Відбиток — за днем,
 * тож лист — не більше одного на день; рівень error — бо лист іде лише про важливі події. Тексту людини не надсилаємо: він лише
 * в базі (/admin/reports). Збій сповіщення не заважає: повідомлення вже записано.
 */
export function alertNewReport(target: string, reason: string): void {
  try {
    const day = new Date().toISOString().slice(0, 10);
    Sentry.captureMessage(`Нове повідомлення про помилку (${day}): відкрийте /admin/reports`, {
      level: 'error',
      fingerprint: ['content-report', day],
      tags: { cause: 'content_report', report_target: target, report_reason: reason },
    });
    after(() => Sentry.flush(2000));
  } catch (err) {
    console.error('alertNewReport:', err instanceof Error ? err.message : err);
  }
}

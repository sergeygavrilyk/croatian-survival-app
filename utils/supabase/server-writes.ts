import type { SupabaseClient } from '@supabase/supabase-js';
import { createAdminClient } from '@/utils/supabase/admin';

/**
 * Записи, які робить лише сервер (міграція M31: anon / authenticated не можуть їх вставляти чи змінювати):
 * ai_conversations, ai_messages, ai_usage_events, assessment_attempts.
 *
 * Правила для того, хто викликає:
 *   * user_id — лише з сесії (`supabase.auth.getUser()`), ніколи з аргументів клієнта;
 *   * що розмова належить користувачу — спершу перевірити читанням через клієнт користувача (RLS),
 *     а оновлення ще й обмежувати `.eq('user_id', user.id)`.
 *
 * Без службового ключа — клієнт користувача (так працювало до M31) і попередження в журнал сервера:
 * після запуску M31 такі записи не пройдуть, тож ключ має бути у Vercel до Approve.
 * Не 'use server': це не дія для браузера, а модуль для server actions.
 */
let warned = false;

export function serverWriter(userClient: SupabaseClient): SupabaseClient {
  const admin = createAdminClient();
  if (admin) return admin;
  if (!warned) {
    warned = true;
    console.warn('server-writes: SUPABASE_SERVICE_ROLE_KEY не задано — запис від імені користувача');
  }
  return userClient;
}

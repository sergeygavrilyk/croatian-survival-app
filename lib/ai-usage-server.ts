/**
 * Запис події в ai_usage_events для поточного користувача. Лише для сервера: пише службовим ключем (M31),
 * user_id — з сесії.
 * Облік ніколи не ламає основну дію: усі помилки тут ковтаються.
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { createClient } from '@/utils/supabase/server';
import { serverWriter } from '@/utils/supabase/server-writes';
import { toAiUsageRow, type AiUsageInput } from '@/lib/ai-usage';

export async function recordAiUsage(input: AiUsageInput): Promise<void> {
  try {
    const supabase = await createClient();
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return;
    await writeAiUsage(supabase, user.id, input);
  } catch (err) {
    console.warn('ai_usage_events: збій обліку', err);
  }
}

/**
 * Те саме, коли користувача вже перевірено в цьому запиті (userId — з його сесії, ніколи з параметрів запиту).
 * Можна викликати в `after()`: сесії не торкається.
 */
export async function writeAiUsage(supabase: SupabaseClient, userId: string, input: AiUsageInput): Promise<void> {
  try {
    const row = toAiUsageRow(input);
    if (!row) return;
    const { error } = await serverWriter(supabase).from('ai_usage_events').insert({ ...row, user_id: userId });
    if (error) console.warn('ai_usage_events: не вдалося записати подію', error.message);
  } catch (err) {
    console.warn('ai_usage_events: збій обліку', err);
  }
}

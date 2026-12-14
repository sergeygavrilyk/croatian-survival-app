'use server'

import { createClient } from '@/utils/supabase/server';
import { serverWriter } from '@/utils/supabase/server-writes';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const ROLES = ['user', 'assistant', 'system'] as const;
const MAX_CONTENT = 2000; // як CHECK у ai_messages (M9)

/**
 * Створює нову сесію розмови (журнал рольової гри з репліками уроку).
 * Розмови пише лише сервер (M31); user_id — з сесії.
 */
export async function startConversation(mode: string = 'roleplay', scenarioId?: string) {
  const supabase = await createClient();

  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) throw new Error('Не авторизовано');

  const { data, error } = await serverWriter(supabase)
    .from('ai_conversations')
    .insert({
      user_id: user.id,
      mode: mode,
      scenario_id: scenarioId || null,
      status: 'active'
    })
    .select('id')
    .single();

  if (error) {
    console.error('Помилка створення сесії чату:', error);
    throw new Error('Не вдалося створити сесію');
  }

  return data.id as string;
}

/**
 * Зберігає окреме повідомлення в журнал розмови (репліки уроку — не AI).
 * Лише у власну розмову без ситуації: розмови з AI (є situation) поповнює тільки app/actions/roleplay.ts.
 */
export async function saveChatMessage(conversationId: string, role: 'user' | 'assistant' | 'system', content: string) {
  const text = String(content ?? '').trim().slice(0, MAX_CONTENT);
  if (!UUID_RE.test(String(conversationId)) || !(ROLES as readonly string[]).includes(role) || !text) return;

  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return;

  // Чия розмова — перевіряє RLS (клієнт користувача)
  const { data: conv } = await supabase
    .from('ai_conversations')
    .select('id, situation')
    .eq('id', conversationId)
    .maybeSingle();
  if (!conv || conv.situation) return;

  const { error } = await serverWriter(supabase)
    .from('ai_messages')
    .insert({
      conversation_id: conversationId,
      role: role,
      content: text
    });

  if (error) {
    console.error('Помилка збереження повідомлення:', error);
  }
}

/** Репліки одного опублікованого діалогу з бази. Лише сервер. */
import type { SupabaseClient } from '@supabase/supabase-js';
import { completeTurns, type DialogueTurn } from './dialogue-lines.ts';

/**
 * null — такого діалогу немає; збій бази чи неповна відповідь — виняток. Кількість рахує сама база (`count: 'exact'`),
 * тож межа API на кількість рядків не може непомітно обрізати діалог.
 */
export async function readDialogueTurns(supabase: SupabaseClient, conversationId: string): Promise<DialogueTurn[] | null> {
  const { data, error, count } = await supabase
    .from('conversation_turns')
    .select('id, speaker_name, hr_text, ua_translation, conversations!inner(status)', { count: 'exact' })
    .eq('conversation_id', conversationId)
    .eq('conversations.status', 'PUBLISHED')
    .order('order_index', { ascending: true });
  if (error) throw error;
  if (count === 0) return null;
  const turns = completeTurns({
    total: count,
    turns: (data ?? []).map((t) => ({ id: t.id, speaker_name: t.speaker_name, hr_text: t.hr_text, ua_translation: t.ua_translation })),
  });
  if (!turns) throw new Error(`Діалог ${conversationId}: ${data?.length ?? 0} реплік із ${count ?? '?'}`);
  return turns;
}

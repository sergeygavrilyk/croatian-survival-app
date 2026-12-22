/**
 * Перемикач «Показувати контент 18+» людини (`profiles.adult_content`, M26). Гість, збій чи немає колонки — вимкнено.
 * Рішення, що ховати: модулі — lib/module-track.ts, слова — isVisibleWord() у lib/lexeme-labels.ts.
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { adultContentFrom } from './lexeme-labels.ts';

export async function readAdultContent(supabase: SupabaseClient, userId: string | null | undefined): Promise<boolean> {
  if (!userId) return false;
  try {
    const { data, error } = await supabase.from('profiles').select('adult_content').eq('id', userId).maybeSingle();
    return error ? false : adultContentFrom(data);
  } catch {
    return false;
  }
}

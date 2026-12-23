/**
 * Каталог типових помилок (linguistic_errors) до рівня користувача — для списку й вправи (§19). Лише сервер.
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { examplesFrom, upToLevel, type TypicalError } from './interference.ts';

/** Помилка читання каталогу — виняток; невідомий рівень — A1 (upToLevel). */
export async function readTypicalErrors(supabase: SupabaseClient, userId: string): Promise<TypicalError[]> {
  const [catalogRes, profileRes] = await Promise.all([
    supabase
      .from('linguistic_errors')
      .select('id, code, category, cefr, title_ua, incorrect_text, correct_text, explanation_ua, examples')
      .eq('status', 'PUBLISHED')
      .order('code', { ascending: true })
      .limit(500),
    supabase.from('profiles').select('current_level').eq('id', userId).maybeSingle(),
  ]);
  if (catalogRes.error) throw new Error(catalogRes.error.message);
  const catalog: TypicalError[] = (catalogRes.data ?? []).map((r) => ({ ...(r as Omit<TypicalError, 'examples'>), examples: examplesFrom(r.examples) }));
  return upToLevel(catalog, (profileRes.data?.current_level as string | null | undefined) ?? null);
}

/** Які типові помилки вже є в «Моїх помилках»: у вправі вони йдуть після нових. Збій — порожньо. */
export async function readSavedTypicalIds(supabase: SupabaseClient, userId: string): Promise<string[]> {
  const { data } = await supabase
    .from('user_errors')
    .select('linguistic_error_id')
    .eq('user_id', userId)
    .not('linguistic_error_id', 'is', null)
    .limit(500);
  return (data ?? []).map((r) => r.linguistic_error_id as string);
}

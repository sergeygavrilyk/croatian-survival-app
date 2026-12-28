import type { SupabaseClient } from '@supabase/supabase-js';

/** Зразки вправ (/samples) бачать адміністратор і тестовий акаунт автотестів; збій запиту — «ні». */
export async function canSeeSamples(supabase: SupabaseClient, userId: string): Promise<boolean> {
  const [admin, profile] = await Promise.all([
    supabase.rpc('is_admin'),
    supabase.from('profiles').select('is_test').eq('id', userId).maybeSingle(),
  ]);
  return admin.data === true || profile.data?.is_test === true;
}

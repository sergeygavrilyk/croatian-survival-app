'use server';

import { createClient } from '@/utils/supabase/server';
import { writeWritingAttempt } from '@/lib/writing-repo-supabase';

/**
 * Спроба «Напишіть повідомлення» / «Перекажіть другу» (§57, §58): зберігає ЛИШЕ ТЕКСТ (рішення власника 2026-11-05)
 * у writing_attempts / mediation_attempts. Лист по кроках (`letter`) — теж у writing_attempts: текст листа, а «пункти» —
 * кроки, у яких є головне. Перевірка й запис — lib/writing-repo-supabase.ts. Збій не заважає уроку: повертає false.
 */
export async function recordWritingAttempt(input: {
  exerciseId: string;
  lessonId: string | null;
  text: string;
  outcome: 'correct' | 'wrong' | 'skipped';
  inputMode: 'typed' | 'voice';
  /** Лист по кроках: текст кожного кроку (перевірка — за кроками) */
  steps?: string[];
  /** Номер спроби з телефону: той самий лист удруге не записується (lib/letter-save-client.ts) */
  attemptId?: string;
}): Promise<boolean> {
  try {
    const supabase = await createClient();
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return false;
    return (await writeWritingAttempt(supabase, user.id, input)).ok;
  } catch (err) {
    console.error('recordWritingAttempt:', err instanceof Error ? err.message : err);
    return false;
  }
}

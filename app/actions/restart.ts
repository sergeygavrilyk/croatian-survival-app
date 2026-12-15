'use server';

import { revalidatePath } from 'next/cache';
import { trackEvent } from '@/app/actions/analytics';
import { isRestartScope, type RestartScope } from '@/lib/restart';
import { createClient } from '@/utils/supabase/server';
import { serverWriter } from '@/utils/supabase/server-writes';

type RestartResult = { ok: true; lessons: number; words: number } | { ok: false; error: string };

const FAILED = 'Не вдалося змінити прогрес — нічого не зачеплено. Перевірте інтернет і спробуйте ще раз.';

const SIGN_IN = 'Увійдіть, щоб змінити прогрес.';

const countsOf = (data: unknown) => {
  const d = (data ?? {}) as { changed?: boolean; lessons?: number; words?: number };
  return { changed: d.changed === true, lessons: d.lessons ?? 0, words: d.words ?? 0 };
};

/** «Почати з початку»: увесь курс або один рівень. Чий прогрес — лише з сесії; функції M33 запускає тільки сервер. */
export async function restartProgress(scope: RestartScope): Promise<RestartResult> {
  if (!isRestartScope(scope)) return { ok: false, error: FAILED };
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { ok: false, error: SIGN_IN };
  const { data, error } = await serverWriter(supabase).rpc('restart_progress', { p_user: user.id, p_scope: scope });
  if (error) {
    console.error('restart_progress:', error.message);
    return { ok: false, error: FAILED };
  }
  const { changed, lessons, words } = countsOf(data);
  if (changed) {
    await trackEvent('progress_restarted', { kind: scope === 'ALL' ? 'all' : 'level', level: scope === 'ALL' ? undefined : scope, count: lessons });
    revalidatePath('/', 'layout');
  }
  return { ok: true, lessons, words };
}

/** Повернути прогрес, прибраний останнім «Почати з початку» (до 30 днів). */
export async function undoProgressRestart(): Promise<RestartResult> {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { ok: false, error: SIGN_IN };
  const { data, error } = await serverWriter(supabase).rpc('undo_progress_restart', { p_user: user.id });
  if (error) {
    console.error('undo_progress_restart:', error.message);
    return { ok: false, error: FAILED };
  }
  const { changed, lessons, words } = countsOf(data);
  if (!changed) return { ok: false, error: 'Попередній прогрес уже повернуто або минуло 30 днів.' };
  await trackEvent('progress_restored', { count: lessons });
  revalidatePath('/', 'layout');
  return { ok: true, lessons, words };
}

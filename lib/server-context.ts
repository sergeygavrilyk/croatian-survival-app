/**
 * Спільний контекст для server actions: користувач, сховище, пристрій, версія застосунку.
 * Лише для сервера.
 */
import { headers } from 'next/headers';
import { createClient } from '@/utils/supabase/server';
import { createSupabaseLearningRepo } from '@/lib/learning-repo-supabase';
import { deviceFromUserAgent, type EventProps } from '@/lib/analytics';
import { deviceBrowser, deviceOs } from '@/lib/device-details';
import { eventAppVersion } from '@/lib/app-version';

/** Повертає користувача і сховище; кидає помилку, якщо користувач не увійшов. */
export async function requireLearningContext() {
  const supabase = await createClient();
  const { data: { user }, error } = await supabase.auth.getUser();
  if (error || !user) throw new Error('Не авторизовано');
  return { userId: user.id, repo: createSupabaseLearningRepo(supabase) };
}

/** Те саме, але без помилки: для аналітики, яка не повинна заважати гостям. */
export async function optionalLearningContext() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  return user ? { userId: user.id, repo: createSupabaseLearningRepo(supabase) } : null;
}

/**
 * Додає до властивостей події пристрій і версію застосунку (§72): версію з телефона, без неї — `server:…`.
 * `app_open` (раз на сесію) — ще система й браузер.
 */
export async function withRequestMeta({ touch_points, ...props }: EventProps = {}, eventName?: string): Promise<EventProps> {
  const ua = (await headers()).get('user-agent');
  if (eventName === 'app_open') props = { ...props, os: deviceOs(ua, touch_points), browser: deviceBrowser(ua) };
  return { ...props, device: deviceFromUserAgent(ua), app_version: eventAppVersion(props.app_version) };
}

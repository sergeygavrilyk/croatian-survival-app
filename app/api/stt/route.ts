import { NextResponse, after } from 'next/server';
import type { SupabaseClient } from '@supabase/supabase-js';
import { createClient } from '@/utils/supabase/server';
import { writeAiUsage } from '@/lib/ai-usage-server';
import { utcDayStartIso } from '@/lib/ai-usage';
import { STT_CONSENT_HEADER, STT_DAILY_LIMIT, checkSttRequest, checkSttSize, sttAllowed, wavDurationMs } from '@/lib/stt';
import { transcribeWithGemini } from '@/lib/stt-gemini';

/** Дві моделі по черзі: 8 + 10 с */
export const maxDuration = 30;

const NO_STORE = { 'Cache-Control': 'no-store' };
const fail = (status: number, error: string) => NextResponse.json({ error }, { status, headers: NO_STORE });

/** Функція на перевірці: доступ — адміністраторам і людям з STT_USER_IDS (lib/stt.ts). Вхід — повна перевірка (`getUser`). */
async function allowedUser(supabase: SupabaseClient): Promise<{ id: string; allowed: boolean } | null> {
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return null;
  const { data: isAdmin } = await supabase.rpc('is_admin');
  const allowed = sttAllowed({
    userId: user.id,
    isAdmin: isAdmin === true,
    mode: process.env.STT_MODE,
    userIds: process.env.STT_USER_IDS,
    hasKey: Boolean(process.env.GEMINI_API_KEY),
  });
  return { id: user.id, allowed };
}

/** Чи ввімкнено розпізнавання на сервері для цієї людини */
export async function GET() {
  const user = await allowedUser(await createClient());
  if (!user) return fail(401, 'login_required');
  return NextResponse.json({ enabled: user.allowed }, { headers: NO_STORE });
}

/**
 * Запис фрази → текст. Аудіо живе лише в пам'яті цього запиту: не зберігаємо й не пишемо в журнали.
 * Кожна спроба моделі — подія `stt` в ai_usage_events; за ними ж рахуємо денний ліміт.
 */
export async function POST(request: Request) {
  const supabase = await createClient();
  const user = await allowedUser(supabase);
  if (!user) return fail(401, 'login_required');
  if (!user.allowed) return fail(403, 'not_enabled');

  const check = checkSttRequest({
    lang: new URL(request.url).searchParams.get('lang'),
    contentType: request.headers.get('content-type'),
    contentLength: request.headers.get('content-length'),
    consent: request.headers.get(STT_CONSENT_HEADER),
  });
  if (!check.ok) return fail(check.status, check.error);

  const { count, error: countError } = await supabase
    .from('ai_usage_events')
    .select('id', { count: 'exact', head: true })
    .eq('user_id', user.id)
    .eq('feature', 'stt')
    .gte('occurred_at', utcDayStartIso());
  if (countError) console.warn('stt: не вдалося перевірити ліміт', countError.message);
  if ((count ?? 0) >= STT_DAILY_LIMIT) return fail(429, 'daily_limit');

  const audio = await request.arrayBuffer();
  const size = checkSttSize(audio.byteLength);
  if (!size.ok) return fail(size.status, size.error);

  const { text, attempts } = await transcribeWithGemini(audio, check.mime, check.lang);
  const audioMs = wavDurationMs(new Uint8Array(audio));
  after(async () => {
    for (const a of attempts) {
      await writeAiUsage(supabase, user.id, {
        feature: 'stt', provider: 'gemini', ...a, audioMs, characters: a.success ? text?.length : null,
        properties: { lang: check.lang, type: check.mime, bytes: audio.byteLength },
      });
    }
  });
  if (text === null) return fail(502, 'unavailable');
  return NextResponse.json({ text }, { headers: NO_STORE });
}

/**
 * Розпізнавання мовлення на сервері (§79): спільні правила браузера й /api/stt, без БД і мережі — тести в stt.test.ts.
 *
 * Навіщо: на iPhone розпізнавання, вбудоване в браузер, часто не чує (lib/speech-listen.ts). Тому там застосунок записує
 * фразу сам, а сервер повертає текст. Аудіо ніде не зберігаємо: ні в базі, ні в журналах.
 */
export const STT_URL = '/api/stt';

/** Браузер підтверджує, що людина погодилася; нова редакція тексту згоди — нове число, і питаємо знову */
export const STT_CONSENT_HEADER = 'x-stt-consent';
export const STT_CONSENT_VERSION = '1';

/** Розпізнавань на добу (UTC) на людину */
export const STT_DAILY_LIMIT = 100;
/** Запис ≤ 15 с: WAV 16 кГц ≈ 480 КБ; із запасом на 48 кГц */
export const STT_MAX_BYTES = 2_000_000;
/** Менше — у файлі немає звуку, лише заголовок */
export const STT_MIN_BYTES = 200;
const MAX_TEXT = 500;

export const STT_LANGS = ['hr-HR', 'uk-UA'] as const;
export type SttLang = (typeof STT_LANGS)[number];

/** Що пише браузер → як це називає розпізнавач. Звичайний шлях — WAV; решта — якщо телефон не зміг перекодувати */
const AUDIO_TYPES: Record<string, string> = {
  'audio/wav': 'audio/wav',
  'audio/mp4': 'audio/m4a',
  'audio/webm': 'audio/webm',
};

export function sttAudioType(contentType: string | null | undefined): string | null {
  const base = (contentType ?? '').split(';')[0].trim().toLowerCase();
  return AUDIO_TYPES[base] ?? null;
}

export interface SttAccessInput {
  userId: string;
  isAdmin: boolean;
  /** STT_MODE=off вимикає функцію без нового коду */
  mode?: string | null;
  /** STT_USER_IDS — через кому: кому ще, крім адміністраторів, дозволено */
  userIds?: string | null;
  hasKey: boolean;
}

/** Функція на перевірці: лише адміністратори й люди зі списку. Типово для всіх інших — закрито. */
export function sttAllowed({ userId, isAdmin, mode, userIds, hasKey }: SttAccessInput): boolean {
  if (!hasKey || !userId || (mode ?? '').trim().toLowerCase() === 'off') return false;
  if (isAdmin) return true;
  return (userIds ?? '').split(',').map((s) => s.trim()).filter(Boolean).includes(userId);
}

export type SttCheck = { ok: true; lang: SttLang; mime: string } | { ok: false; status: number; error: string };

/** Перевірка запиту до того, як читати тіло */
export function checkSttRequest(input: { lang: string | null; contentType: string | null; contentLength: string | null; consent: string | null }): SttCheck {
  if (input.consent !== STT_CONSENT_VERSION) return { ok: false, status: 403, error: 'consent_required' };
  const lang = STT_LANGS.find((l) => l === input.lang);
  if (!lang) return { ok: false, status: 400, error: 'bad_lang' };
  const mime = sttAudioType(input.contentType);
  if (!mime) return { ok: false, status: 415, error: 'bad_type' };
  if (Number(input.contentLength ?? 0) > STT_MAX_BYTES) return { ok: false, status: 413, error: 'too_large' };
  return { ok: true, lang, mime };
}

/** Розмір уже прочитаного тіла: content-length міг бути відсутній або неправдивий */
export function checkSttSize(bytes: number): { ok: true } | { ok: false; status: number; error: string } {
  if (bytes > STT_MAX_BYTES) return { ok: false, status: 413, error: 'too_large' };
  if (bytes < STT_MIN_BYTES) return { ok: false, status: 400, error: 'empty' };
  return { ok: true };
}

/**
 * Текст розпізнавача → те, що показуємо: один рядок, без лапок довкола, до 500 знаків.
 * Хорватською кирилиці не буває: такий текст — не хорватська фраза, тож вважаємо, що її не почули.
 */
export function cleanTranscript(raw: unknown, lang: SttLang): string {
  if (typeof raw !== 'string') return '';
  const text = raw.replace(/\s+/g, ' ').trim().replace(/^["«„“]+|["»”“]+$/g, '').trim().slice(0, MAX_TEXT);
  if (!/\p{L}|\p{N}/u.test(text)) return '';
  if (lang === 'hr-HR' && /\p{Script=Cyrillic}/u.test(text)) return '';
  return text;
}

/** Відповідь Gemini Interactions API → текст; null — відповідь не тієї форми (це збій, а не тиша) */
export function parseInteraction(body: unknown): string | null {
  if (typeof body !== 'object' || body === null) return null;
  const { steps, status } = body as { steps?: unknown; status?: unknown };
  if (typeof status === 'string' && status !== 'completed') return null;
  // тиша: розпізнавач завершив роботу, але тексту немає
  if (!Array.isArray(steps)) return status === 'completed' ? '' : null;
  const parts: string[] = [];
  for (const step of steps as Array<{ type?: unknown; content?: unknown }>) {
    if (step?.type !== 'model_output' || !Array.isArray(step.content)) continue;
    for (const c of step.content as Array<{ type?: unknown; text?: unknown }>) {
      if (c?.type === 'text' && typeof c.text === 'string') parts.push(c.text);
    }
  }
  return parts.join(' ').trim();
}

/** Відповідь запасної моделі: {"text": "…"} */
export function parseFallback(raw: string): string | null {
  try {
    const v = JSON.parse(raw) as { text?: unknown } | null;
    return v && typeof v.text === 'string' ? v.text : null;
  } catch {
    return null;
  }
}

/** Перевантажена модель часто відповідає вже наступної миті: одна швидка повторна спроба, перш ніж перейти до запасної */
export const STT_RETRY_AFTER_MS = 400;
const RETRY_IF_FASTER_MS = 2000;

export function retrySameModel(errorCode: string, latencyMs: number): boolean {
  return /^http_(500|502|503|504)$/.test(errorCode) && latencyMs < RETRY_IF_FASTER_MS;
}

/** Тривалість WAV (PCM 16 біт, моно) з його заголовка, мс — для обліку */
export function wavDurationMs(bytes: Uint8Array): number | null {
  if (bytes.byteLength < 44) return null;
  const v = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  if (v.getUint32(0) !== 0x52494646 || v.getUint32(8) !== 0x57415645) return null; // RIFF … WAVE
  const bytesPerSecond = v.getUint32(28, true);
  return bytesPerSecond > 0 ? Math.round(((bytes.byteLength - 44) / bytesPerSecond) * 1000) : null;
}

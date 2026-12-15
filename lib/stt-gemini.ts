/**
 * Розпізнавання мовлення на Gemini (лише сервер). Модель для розпізнавання → запасна звичайна модель.
 *
 * Приватність: store: false — Gemini не зберігає запит у своїй історії запитів; запис і текст не пишемо в журнали.
 * Очікуваної фрази моделі не передаємо: інакше вона «почує» правильну відповідь замість сказаної.
 * Розпізнавач викликаємо через REST: поточний SDK не знає Interactions API, а нова залежність заради одного запиту зайва.
 */
import { GoogleGenerativeAI } from '@google/generative-ai';
import { cleanTranscript, parseFallback, parseInteraction, retrySameModel, STT_RETRY_AFTER_MS, type SttLang } from '@/lib/stt';

const INTERACTIONS_URL = 'https://generativelanguage.googleapis.com/v1beta/interactions';
const PRIMARY_MODEL = 'gemini-transcribe-1';
const FALLBACK_MODEL = 'gemini-3.5-flash-lite';
const PRIMARY_TIMEOUT_MS = 8_000;
const FALLBACK_TIMEOUT_MS = 10_000;

export interface SttAttempt {
  model: string;
  success: boolean;
  latencyMs: number;
  errorCode?: string;
  inputTokens?: number;
  outputTokens?: number;
}

export interface SttResult {
  /** null — не відповіла жодна модель */
  text: string | null;
  attempts: SttAttempt[];
}

export function sttModels(): string[] {
  const primary = process.env.STT_MODEL?.trim() || PRIMARY_MODEL;
  const fallback = process.env.STT_FALLBACK_MODEL?.trim() || FALLBACK_MODEL;
  return [...new Set([primary, fallback])];
}

async function viaInteractions(key: string, model: string, data: string, mime: string, lang: SttLang): Promise<string> {
  const res = await fetch(INTERACTIONS_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'x-goog-api-key': key },
    body: JSON.stringify({
      model,
      store: false,
      input: [{ type: 'audio', data, mime_type: mime }],
      generation_config: { transcription_config: { language_codes: [lang], mode: { type: 'verbatim' } } },
    }),
    signal: AbortSignal.timeout(PRIMARY_TIMEOUT_MS),
  });
  if (!res.ok) {
    // текст помилки Google — лише в журнал сервера: запису й сказаного в ньому немає
    console.warn(`stt: ${model} — ${res.status}: ${(await res.text()).slice(0, 300)}`);
    throw new Error(`http_${res.status}`);
  }
  const text = parseInteraction(await res.json());
  if (text === null) throw new Error('bad_shape');
  return text;
}

async function viaGenerate(key: string, model: string, data: string, mime: string, lang: SttLang) {
  const language = lang === 'hr-HR' ? 'Croatian' : 'Ukrainian';
  const res = await new GoogleGenerativeAI(key)
    .getGenerativeModel(
      {
        model,
        systemInstruction:
          `You transcribe short audio clips of a language learner speaking ${language}. Write exactly the words you hear, with their mistakes. ` +
          'Never correct, complete, translate or answer. If there is no speech, return an empty string. Reply with JSON only: {"text": "..."}',
        generationConfig: { temperature: 0, maxOutputTokens: 1400, responseMimeType: 'application/json' },
      },
      { timeout: FALLBACK_TIMEOUT_MS },
    )
    .generateContent([{ inlineData: { data, mimeType: mime } }, { text: 'Transcribe this clip.' }]);
  const text = parseFallback(res.response.text());
  if (text === null) throw new Error('bad_shape');
  return { text, usage: res.response.usageMetadata };
}

/** Короткий код збою для обліку: http_429, timeout, bad_shape… Без тексту помилки. */
function failureCode(err: unknown): string {
  const { name = '', message = '' } = (err ?? {}) as { name?: string; message?: string };
  if (/^(http_\d+|bad_shape)$/.test(message)) return message;
  if (name === 'TimeoutError' || name === 'AbortError' || /aborted|timed? ?out/i.test(message)) return 'timeout';
  const status = message.match(/\[(\d{3})\b/)?.[1];
  return status ? `http_${status}` : 'failed';
}

export async function transcribeWithGemini(audio: ArrayBuffer, mime: string, lang: SttLang): Promise<SttResult> {
  const key = process.env.GEMINI_API_KEY;
  const attempts: SttAttempt[] = [];
  if (!key) return { text: null, attempts };
  const data = Buffer.from(audio).toString('base64');

  const attempt = async (model: string): Promise<string | null> => {
    const startedAt = Date.now();
    try {
      const { text, usage } = model.includes('transcribe')
        ? { text: await viaInteractions(key, model, data, mime, lang), usage: undefined }
        : await viaGenerate(key, model, data, mime, lang);
      attempts.push({
        model, success: true, latencyMs: Date.now() - startedAt,
        inputTokens: usage?.promptTokenCount, outputTokens: usage?.candidatesTokenCount,
      });
      return cleanTranscript(text, lang);
    } catch (err) {
      attempts.push({ model, success: false, latencyMs: Date.now() - startedAt, errorCode: failureCode(err) });
      return null;
    }
  };

  for (const model of sttModels()) {
    let text = await attempt(model);
    const failed = attempts[attempts.length - 1];
    if (text === null && retrySameModel(failed.errorCode ?? '', failed.latencyMs)) {
      await new Promise((done) => setTimeout(done, STT_RETRY_AFTER_MS));
      text = await attempt(model);
    }
    if (text !== null) return { text, attempts };
  }
  return { text: null, attempts };
}

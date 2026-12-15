/**
 * Запис фрази мікрофоном телефона → /api/stt → текст. Лише для клієнта; завантажується, коли знадобився (utils/speech-input.ts).
 * Перебіг сеансу — lib/voice-clip.ts (з тестами); тут лише зв'язок з браузером. Запис живе в пам'яті сторінки до відповіді.
 */
import { track } from '@/lib/analytics-client';
import { SpeechError, type ListeningSession, type TranscribeOptions } from '@/lib/speech-provider';
import { micPlatform } from '@/lib/speech-session';
import { STT_CONSENT_HEADER, STT_CONSENT_VERSION, STT_MIN_BYTES, STT_URL } from '@/lib/stt';
import { CLIP_RATE, encodeWav, peakOf, recordPhrase, sttStatusCode, type Clip, type OpenMic } from '@/lib/voice-clip';
import { hasPlayedAudio, stopCroatianAudio } from '@/utils/speech';

const LEVEL_EVERY_MS = 100;
const SEND_TIMEOUT_MS = 25_000;

let active: ListeningSession | null = null;
let hideBound = false;

export function canRecord(): boolean {
  return typeof MediaRecorder !== 'undefined' && Boolean(navigator.mediaDevices?.getUserMedia);
}

/** Гучність мікрофона. Не вийшло (телефон не дав звукового контексту) — без автозупинки: є кнопка й межа часу. */
function watchLevel(stream: MediaStream, cb: (level: number) => void): () => void {
  try {
    const ctx = new AudioContext();
    const analyser = ctx.createAnalyser();
    analyser.fftSize = 2048;
    ctx.createMediaStreamSource(stream).connect(analyser);
    void ctx.resume().catch(() => {});
    const buf = new Float32Array(analyser.fftSize);
    const timer = setInterval(() => {
      if (ctx.state !== 'running') return;
      analyser.getFloatTimeDomainData(buf);
      let sum = 0;
      for (const s of buf) sum += s * s;
      cb(Math.sqrt(sum / buf.length));
    }, LEVEL_EVERY_MS);
    return () => {
      clearInterval(timer);
      void ctx.close().catch(() => {});
    };
  } catch {
    return () => {};
  }
}

/** Запис телефона (MP4 / WebM) → WAV 16 кГц: такий формат розпізнавач розуміє напевно, і видно, чи є в записі звук */
async function toClip(blob: Blob): Promise<Clip> {
  // телефон «записав» порожній файл — мікрофон не дав звуку взагалі
  if (blob.size < STT_MIN_BYTES) return { body: blob, type: 'audio/mp4', peak: 0 };
  try {
    const audio = await new OfflineAudioContext(1, 1, CLIP_RATE).decodeAudioData(await blob.arrayBuffer());
    const samples = audio.getChannelData(0);
    return { body: encodeWav(samples, audio.sampleRate), type: 'audio/wav', peak: peakOf(samples) };
  } catch {
    return { body: blob, type: blob.type.split(';')[0] || 'audio/mp4', peak: null };
  }
}

async function open(): Promise<OpenMic> {
  const stream = await navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: true, noiseSuppression: true, autoGainControl: true } });
  let stopLevel = () => {};
  const release = () => {
    stopLevel();
    stopLevel = () => {};
    stream.getTracks().forEach((t) => t.stop());
  };
  try {
    const recorder = new MediaRecorder(stream);
    const parts: Blob[] = [];
    recorder.ondataavailable = (e) => { if (e.data.size > 0) parts.push(e.data); };
    const stopped = new Promise<void>((done) => { recorder.onstop = () => done(); });
    recorder.start();
    return {
      finish: async () => {
        if (recorder.state !== 'inactive') recorder.stop();
        await stopped;
        return toClip(new Blob(parts, { type: recorder.mimeType || parts[0]?.type || 'audio/mp4' }));
      },
      release,
      onLevel: (cb) => { stopLevel = watchLevel(stream, cb); },
    };
  } catch (err) {
    release(); // інакше мікрофон лишився б увімкненим
    throw err;
  }
}

async function send(clip: Clip, lang: string, signal: AbortSignal): Promise<string> {
  const timeout = new AbortController();
  const timer = setTimeout(() => timeout.abort(), SEND_TIMEOUT_MS);
  signal.addEventListener('abort', () => timeout.abort());
  let res: Response;
  try {
    res = await fetch(`${STT_URL}?lang=${encodeURIComponent(lang)}`, {
      method: 'POST',
      headers: { 'Content-Type': clip.type, [STT_CONSENT_HEADER]: STT_CONSENT_VERSION },
      body: clip.body,
      signal: timeout.signal,
    });
  } catch {
    clearTimeout(timer);
    if (signal.aborted) throw new SpeechError('aborted');
    throw new SpeechError(timeout.signal.aborted ? 'other' : 'network');
  }
  try {
    if (!res.ok) throw new SpeechError(sttStatusCode(res.status), `http_${res.status}`);
    const { text } = (await res.json()) as { text?: unknown };
    return typeof text === 'string' ? text : '';
  } catch (err) {
    throw err instanceof SpeechError ? err : new SpeechError('other');
  } finally {
    clearTimeout(timer);
  }
}

export function recordAndTranscribe(options: TranscribeOptions, standalone: boolean, onRawError: (name: string) => void): ListeningSession {
  const wasPlaying = stopCroatianAudio();
  active?.abort(); // мікрофон один
  if (!hideBound) {
    hideBound = true;
    // застосунок згорнули — мікрофон не тримаємо
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'hidden') active?.abort();
    });
  }
  const session = recordPhrase(
    {
      open,
      send,
      provider: 'gemini',
      tags: ['rec', wasPlaying ? 'tts-on' : hasPlayedAudio() ? 'tts-was' : 'tts-no', standalone ? 'pwa' : 'tab'],
      onRawError,
      // лише етапи, час і гучність — без тексту й аудіо
      report: ({ outcome, heard, durationMs, trace }) =>
        track('speech_diagnostic', {
          success: heard > 0,
          verdict: outcome,
          count: heard,
          duration_ms: durationMs,
          speech_platform: micPlatform(navigator.userAgent, navigator.maxTouchPoints),
          speech_trace: trace.slice(0, 200),
        }),
    },
    options,
  );
  active = session;
  const clear = () => { if (active === session) active = null; };
  session.result.then(clear, clear);
  return session;
}

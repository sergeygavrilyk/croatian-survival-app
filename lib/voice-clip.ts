/**
 * Запис фрази на телефоні (без браузера — тести в voice-clip.test.ts): звук → WAV, кінець фрази, перебіг сеансу.
 * Зв'язок з мікрофоном — utils/speech-recorder.ts.
 */
import { SpeechError, type ListeningSession, type SpeechErrorCode, type TranscribeOptions, type TranscribeResult } from './speech-provider.ts';

export const CLIP_RATE = 16_000;
/** Тихіше — мікрофон віддав тишу (телефон «не чує»), а не тиху людину */
export const SILENT_PEAK = 0.004;
/** Коротший запис — випадковий дотик */
export const MIN_CLIP_MS = 400;
/** Довше слухали й у записі тиша — це збій телефона, а не «людина передумала» */
export const DEAF_CLIP_MS = 2500;
/** Пауза після слів, що означає кінець фрази (людина, яка вчиться, робить паузи між словами) */
export const END_SILENCE_MS = 1800;
/** Стільки мають звучати слова, щоб пауза після них рахувалася */
const MIN_SPEECH_MS = 250;
/** Скільки чекаємо відповіді на запит доступу до мікрофона */
export const OPEN_TIMEOUT_MS = 30_000;
/** Скільки чекаємо, доки телефон віддасть запис */
export const CLOSE_TIMEOUT_MS = 3000;

/** Семпли −1…1 → WAV, PCM 16 біт, моно */
export function encodeWav(samples: Float32Array, rate: number): ArrayBuffer {
  const out = new ArrayBuffer(44 + samples.length * 2);
  const v = new DataView(out);
  const ascii = (at: number, s: string) => { for (let i = 0; i < s.length; i++) v.setUint8(at + i, s.charCodeAt(i)); };
  ascii(0, 'RIFF');
  v.setUint32(4, 36 + samples.length * 2, true);
  ascii(8, 'WAVEfmt ');
  v.setUint32(16, 16, true);
  v.setUint16(20, 1, true);
  v.setUint16(22, 1, true);
  v.setUint32(24, rate, true);
  v.setUint32(28, rate * 2, true);
  v.setUint16(32, 2, true);
  v.setUint16(34, 16, true);
  ascii(36, 'data');
  v.setUint32(40, samples.length * 2, true);
  for (let i = 0; i < samples.length; i++) {
    const s = Math.max(-1, Math.min(1, samples[i]));
    v.setInt16(44 + i * 2, s < 0 ? s * 0x8000 : s * 0x7fff, true);
  }
  return out;
}

export function peakOf(samples: Float32Array): number {
  let max = 0;
  for (let i = 0; i < samples.length; i++) {
    const a = Math.abs(samples[i]);
    if (a > max) max = a;
  }
  return max;
}

/** Чи договорила людина: гучність кожні ~100 мс → true, коли після слів настала пауза. Поріг — від шуму навколо. */
export class PhraseEnd {
  private floor = Infinity;
  private speechMs = 0;
  private quietMs = 0;
  private last: number | null = null;

  push(level: number, now: number): boolean {
    const dt = this.last === null ? 0 : Math.max(0, now - this.last);
    this.last = now;
    // шум — найтихіше з почутого, але поволі росте: увімкнувся вентилятор — поріг піднімається
    this.floor = Math.min(level, this.floor * (1 + dt / 10_000));
    if (level > Math.max(0.012, this.floor * 3)) {
      this.speechMs += dt;
      this.quietMs = 0;
      return false;
    }
    if (this.speechMs < MIN_SPEECH_MS) return false;
    this.quietMs += dt;
    return this.quietMs >= END_SILENCE_MS;
  }
}

/** Помилка getUserMedia / MediaRecorder → наш код */
export function micErrorCode(name: string): SpeechErrorCode {
  if (name === 'NotAllowedError' || name === 'SecurityError') return 'not-allowed';
  if (name === 'NotFoundError' || name === 'NotReadableError' || name === 'OverconstrainedError') return 'audio-capture';
  if (name === 'NotSupportedError') return 'unsupported';
  return 'other';
}

/** Відповідь /api/stt → наш код */
export function sttStatusCode(status: number): SpeechErrorCode {
  if (status === 429) return 'limit';
  return status >= 502 && status <= 504 ? 'busy' : 'other';
}

export interface Clip {
  body: Blob | ArrayBuffer;
  type: string;
  /** Найгучніше місце запису; null — телефон не зміг розібрати власний запис */
  peak: number | null;
}

export interface OpenMic {
  /** Завершити запис і віддати його */
  finish(): Promise<Clip>;
  /** Вимкнути мікрофон; можна викликати кілька разів */
  release(): void;
  /** Гучність ~10 разів на секунду; якщо телефон її не дає — просто не викликається */
  onLevel(cb: (level: number) => void): void;
}

export interface ClipReport {
  outcome: string;
  heard: number;
  durationMs: number;
  trace: string;
}

export interface ClipEnv {
  open(): Promise<OpenMic>;
  /** Надіслати запис і отримати текст; помилки — SpeechError */
  send(clip: Clip, lang: string, signal: AbortSignal): Promise<string>;
  provider: string;
  tags?: string[];
  report?(r: ClipReport): void;
  /** Назва помилки телефона як є — для підказки */
  onRawError?(name: string): void;
}

function within<T>(p: Promise<T>, ms: number, onLate?: (v: T) => void): Promise<T> {
  return new Promise<T>((resolve, reject) => {
    let late = false;
    const timer = setTimeout(() => { late = true; reject(new SpeechError('other', 'timeout')); }, ms);
    p.then(
      (v) => { if (late) onLate?.(v); else { clearTimeout(timer); resolve(v); } },
      (e) => { clearTimeout(timer); reject(e); },
    );
  });
}

/** Один сеанс: мікрофон → запис → текст. Мікрофон вимикається за будь-якого кінця. */
export function recordPhrase(env: ClipEnv, { lang, onReady, onProcessing, timeoutMs = 12_000 }: TranscribeOptions): ListeningSession {
  const t0 = Date.now();
  const trace = [...(env.tags ?? [])];
  const mark = (s: string) => trace.push(`${s}@${Date.now() - t0}`);
  const network = new AbortController();

  let mic: OpenMic | null = null;
  let settled = false;
  let finishing = false;
  let openedAt = 0;
  let timer: ReturnType<typeof setTimeout> | undefined;
  let resolve!: (r: TranscribeResult) => void;
  let reject!: (e: SpeechError) => void;
  const result = new Promise<TranscribeResult>((res, rej) => { resolve = res; reject = rej; });

  const settle = (outcome: string, heard: number, fn: () => void) => {
    if (settled) return;
    settled = true;
    clearTimeout(timer);
    mic?.release();
    mark('done');
    env.report?.({ outcome, heard, durationMs: Date.now() - t0, trace: trace.join(' ') });
    fn();
  };
  const fail = (err: unknown) => {
    let error: SpeechError;
    if (err instanceof SpeechError) error = err;
    else {
      const name = String((err as { name?: unknown })?.name ?? 'other').slice(0, 40);
      if (!settled) env.onRawError?.(name);
      mark(`err:${name}`);
      error = new SpeechError(micErrorCode(name), name);
    }
    settle(error.code === 'aborted' ? 'aborted' : `error:${error.code}`, 0, () => reject(error));
  };

  const finish = async (why: string) => {
    if (settled || finishing) return;
    if (!mic) { // «Стоп» ще до початку запису — людина передумала
      fail(new SpeechError('aborted'));
      return;
    }
    finishing = true;
    mark(why);
    clearTimeout(timer);
    const durationMs = Date.now() - openedAt;
    try {
      onProcessing?.();
      const clip = await within(mic.finish(), CLOSE_TIMEOUT_MS);
      mic.release(); // мікрофон вимикаємо до відправки: значок запису не має горіти, поки чекаємо на текст
      mark(`clip:${clip.type.replace('audio/', '')}:${clip.peak === null ? '?' : clip.peak.toFixed(3)}`);
      if (settled) return;
      if (durationMs < MIN_CLIP_MS) throw new SpeechError('no-speech');
      if (clip.peak !== null && clip.peak < SILENT_PEAK) throw new SpeechError(durationMs >= DEAF_CLIP_MS ? 'deaf' : 'no-speech');
      const text = await env.send(clip, lang, network.signal);
      mark('text');
      settle(text ? 'ok' : 'empty', text ? 1 : 0, () => resolve({ transcripts: text ? [text] : [], durationMs, provider: env.provider }));
    } catch (err) {
      fail(err);
    }
  };

  within(env.open(), OPEN_TIMEOUT_MS, (late) => late.release()).then(
    (opened) => {
      if (settled) { // поки телефон питав дозвіл, людина пішла з екрана
        opened.release();
        return;
      }
      mic = opened;
      openedAt = Date.now();
      mark('open');
      timer = setTimeout(() => void finish('time'), timeoutMs);
      const phrase = new PhraseEnd();
      opened.onLevel((level) => { if (phrase.push(level, Date.now())) void finish('quiet'); });
      onReady?.();
    },
    fail,
  );

  return {
    result,
    stop: () => void finish('stop'),
    abort: () => {
      network.abort();
      fail(new SpeechError('aborted'));
    },
  };
}

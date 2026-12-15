/**
 * Сеанс слухання поверх Web Speech API (без прямого звернення до браузера — тести в speech-listen.test.ts).
 *
 * iPhone / iPad (2026-12-15, WebKit 321436): перша спроба працює, а кожна наступна поспіль «глуха» — браузер надсилає
 * start і audiostart, але жодного тексту, а після stop() — помилку aborted. Раніше ми її ховали, і людина бачила,
 * що мікрофон просто нічого не робить. Що робимо на iOS:
 *   * розпізнавач не обриваємо: «Стоп» одразу віддає почуте, а сам розпізнавач завершується природно (DRAIN_MS);
 *   * перед повторним сеансом телефон каже коротку фразу (speakCue) — після неї мікрофон знову чує;
 *   * якщо звук усе одно не дійшов — код 'deaf' з поясненням, а не тиша.
 */
import { SpeechError, type ListeningSession, type SpeechErrorCode, type TranscribeOptions, type TranscribeResult } from './speech-provider.ts';
import { pickTranscripts } from './speech-session.ts';

/* eslint-disable @typescript-eslint/no-explicit-any */
export type AnyRecognition = any;

const ERROR_MAP: Record<string, SpeechErrorCode> = {
  'not-allowed': 'not-allowed',
  'service-not-allowed': 'not-allowed',
  'audio-capture': 'audio-capture',
  network: 'network',
  'no-speech': 'no-speech',
  aborted: 'aborted',
  'language-not-supported': 'unsupported',
};

/** Скільки чекаємо onend після stop(): Safari іноді його не надсилає, і кнопка «висіла» б у стані «Слухаю…» */
export const STOP_GRACE_MS = 1500;
/** iOS: скільки даємо розпізнавачу завершитися самому після «Стоп», перш ніж обірвати */
export const DRAIN_MS = 10_000;
/** iOS: скільки нова спроба чекає, доки завершиться попередній розпізнавач */
export const DRAIN_WAIT_MS = 4000;
/** iOS: стільки після сеансу мікрофон може бути «глухим» (за спостереженнями — до 1–2 хв) */
export const CUE_WINDOW_MS = 180_000;
/** iOS: пауза між фразою і стартом розпізнавання */
export const AFTER_CUE_MS = 400;
/** Коротше слухання без звуку — людина просто передумала, а не збій */
export const DEAF_MIN_MS = 2500;

export interface ListenReport {
  outcome: string;
  heard: number;
  resultEvents: number;
  durationMs: number;
  trace: string;
}

export interface ListenEnv {
  create(): AnyRecognition;
  ios: boolean;
  /** Сказати коротку фразу; done — рівно один раз, навіть якщо озвучення не спрацювало */
  speakCue(done: () => void): void;
  /** Позначки для діагностики на початку сліду */
  tags?: string[];
  report?(r: ListenReport): void;
  /** Код помилки браузера як є (not-allowed / service-not-allowed…) */
  onRawError?(code: string): void;
}

interface Draining {
  ended: Promise<void>;
  kill(): void;
}

/** Один на сторінку: пам'ятає попередній сеанс, бо на iOS від нього залежить наступний. */
export class SpeechListener {
  private lastIosSessionAt: number | null = null;
  private draining: Draining | null = null;

  /** Обірвати розпізнавач, що завершується у фоні (сторінку сховали) */
  kill(): void {
    this.draining?.kill();
  }

  listen(env: ListenEnv, { lang, maxAlternatives = 3, onInterim, onReady, timeoutMs = 12000 }: TranscribeOptions): ListeningSession {
    const t0 = Date.now();
    const trace: string[] = [...(env.tags ?? [])];
    const mark = (s: string) => {
      if (trace.length < 40) trace.push(`${s}@${Date.now() - t0}`);
    };

    let rec: AnyRecognition = null;
    let listeningSince: number | null = null;
    let resultEvents = 0;
    let speechStarted = false;
    // Остаточні фрагменти за індексом результату: Safari надсилає той самий результат повторно
    const finals = new Map<number, string[]>();
    // Останній проміжний текст: Safari часто так і не позначає результат остаточним (isFinal)
    let interim = '';
    let settled = false;
    let recEnded = false;
    let timer: ReturnType<typeof setTimeout> | undefined;
    let graceTimer: ReturnType<typeof setTimeout> | undefined;
    let outcome: { name: string; heard: number } | null = null;
    let reported = false;

    let resolve!: (r: TranscribeResult) => void;
    let reject!: (e: SpeechError) => void;
    const result = new Promise<TranscribeResult>((res, rej) => {
      resolve = res;
      reject = rej;
    });

    const report = () => {
      if (reported || !outcome) return;
      reported = true;
      env.report?.({ outcome: outcome.name, heard: outcome.heard, resultEvents, durationMs: Date.now() - t0, trace: trace.join(' ') });
    };

    const settle = (name: string, heard: number, fn: () => void) => {
      if (settled) return;
      settled = true;
      mark('done');
      clearTimeout(timer);
      clearTimeout(graceTimer);
      outcome = { name, heard };
      // на iOS слід дописуємо, доки розпізнавач не завершиться: видно, чи він зробив це сам
      if (!env.ios || !rec || recEnded) report();
      fn();
    };

    const heardTexts = () => {
      const ordered = [...finals.entries()].sort((a, b) => a[0] - b[0]).map(([, alts]) => alts);
      return pickTranscripts(ordered, interim);
    };

    /** Завершити з тим, що почули */
    const finish = () => {
      if (settled) return;
      const transcripts = heardTexts();
      const durationMs = listeningSince === null ? 0 : Date.now() - listeningSince;
      if (transcripts.length === 0 && env.ios && !speechStarted && durationMs >= DEAF_MIN_MS) {
        settle('deaf', 0, () => reject(new SpeechError('deaf')));
        return;
      }
      settle(transcripts.length > 0 ? 'ok' : 'empty', transcripts.length, () => resolve({ transcripts, durationMs }));
    };

    const cut = () => {
      try {
        rec?.abort();
      } catch {
        /* уже зупинено */
      }
    };

    let markEnded: () => void = () => {};

    const start = () => {
      if (settled) return;
      rec = env.create();
      rec.lang = lang;
      rec.interimResults = true;
      rec.continuous = false;
      rec.maxAlternatives = maxAlternatives;

      if (env.ios) {
        let drainTimer: ReturnType<typeof setTimeout> | undefined;
        const entry: Draining = {
          ended: new Promise<void>((done) => {
            markEnded = () => {
              if (recEnded) return;
              recEnded = true;
              clearTimeout(drainTimer);
              this.lastIosSessionAt = Date.now();
              if (this.draining === entry) this.draining = null;
              report();
              done();
            };
          }),
          kill: () => {
            mark('cut');
            cut();
            finish();
            markEnded();
          },
        };
        this.draining = entry;
        this.lastIosSessionAt = Date.now();
        // розпізнавач, що так і не завершився сам, обриваємо: мікрофон не має лишатися ввімкненим
        void result.catch(() => {}).then(() => {
          if (!recEnded) drainTimer = setTimeout(entry.kill, DRAIN_MS);
        });
      }

      for (const [ev, short] of [
        ['start', 'st'], ['audiostart', 'au'], ['soundstart', 'so'], ['speechstart', 'sp'],
        ['speechend', 'spE'], ['soundend', 'soE'], ['audioend', 'auE'], ['nomatch', 'nm'],
      ] as const) {
        rec[`on${ev}`] = () => {
          if (ev === 'speechstart') speechStarted = true;
          mark(short);
        };
      }

      rec.onresult = (event: any) => {
        resultEvents += 1;
        if (resultEvents <= 3) mark(event.results?.[event.results.length - 1]?.isFinal ? 'rF' : 'r');
        if (settled) return;
        let current = '';
        for (let i = event.resultIndex; i < event.results.length; i++) {
          const res = event.results[i];
          if (res.isFinal) {
            const alts: string[] = [];
            for (let k = 0; k < res.length; k++) alts.push(String(res[k].transcript ?? '').trim());
            finals.set(i, alts.filter(Boolean));
          } else {
            current += res[0]?.transcript ?? '';
          }
        }
        interim = current;
        if (onInterim) {
          const ordered = [...finals.entries()].sort((a, b) => a[0] - b[0]).map(([, alts]) => alts[0] ?? '');
          onInterim([...ordered, interim].join(' ').replace(/\s+/g, ' ').trim());
        }
      };

      rec.onerror = (event: any) => {
        const raw = String(event?.error ?? 'other').slice(0, 40);
        mark(`err:${raw.slice(0, 24)}`);
        if (!settled) env.onRawError?.(raw);
        const code = ERROR_MAP[raw] ?? 'other';
        if (code === 'no-speech') return; // завершиться через onend з тим, що встигли почути
        // Обірвав сам браузер, а не людина: не мовчимо, а віддаємо почуте або пояснюємо
        if (code === 'aborted') finish();
        else settle(`error:${raw}`, 0, () => reject(new SpeechError(code, event?.message)));
        markEnded(); // після помилки Safari не завжди надсилає onend
      };
      rec.onend = () => {
        mark('end');
        finish();
        markEnded();
      };

      listeningSince = Date.now();
      try {
        rec.start();
      } catch (err) {
        mark(`throw:${String((err as { name?: string })?.name ?? err).slice(0, 24)}`);
        settle('start-failed', 0, () => reject(new SpeechError('other', String(err))));
        markEnded();
        return;
      }
      timer = setTimeout(stop, timeoutMs);
      onReady?.();
    };

    const stop = () => {
      if (settled) return;
      mark('stop');
      if (!rec) {
        // «Стоп» ще до початку слухання — людина передумала
        settle('aborted', 0, () => reject(new SpeechError('aborted')));
        return;
      }
      if (!env.ios) {
        try {
          rec.stop();
        } catch {
          /* уже зупинено */
        }
      } else if (heardTexts().length > 0) {
        finish(); // текст уже є — розпізнавач завершиться сам
        return;
      }
      clearTimeout(graceTimer);
      graceTimer = setTimeout(() => {
        mark('grace');
        finish();
      }, STOP_GRACE_MS);
    };

    const abort = () => {
      settle('aborted', 0, () => reject(new SpeechError('aborted')));
      if (!env.ios) cut(); // на iOS обрив робить наступний сеанс «глухим»
    };

    const cueAndStart = () => {
      if (settled) return;
      mark('cue');
      env.speakCue(() => {
        mark('cueE');
        setTimeout(start, AFTER_CUE_MS);
      });
    };

    const previous = this.draining;
    const recent = this.lastIosSessionAt !== null && Date.now() - this.lastIosSessionAt < CUE_WINDOW_MS;
    if (env.ios && previous) {
      const waitTimer = setTimeout(previous.kill, DRAIN_WAIT_MS);
      void previous.ended.then(() => {
        clearTimeout(waitTimer);
        cueAndStart();
      });
    } else if (env.ios && recent) {
      cueAndStart();
    } else {
      start();
    }

    return { result, stop, abort };
  }
}

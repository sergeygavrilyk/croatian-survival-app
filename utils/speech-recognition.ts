/**
 * Реалізація SpeechProvider у браузері: розпізнавання — Web Speech API (hr-HR),
 * озвучення — наш /api/tts. Лише для клієнта.
 *
 * Важливо (приватність): у Chrome / Edge розпізнавання виконують сервери Google,
 * у Safari — Apple. Ми не записуємо і не зберігаємо аудіо — лише розпізнаний текст.
 *
 * Перебіг сеансу й обхід збоїв Safari — lib/speech-listen.ts (з тестами); тут лише зв'язок з браузером.
 */
import { hasPlayedAudio, speakCroatian, stopCroatianAudio } from '@/utils/speech';
import { track } from '@/lib/analytics-client';
import { SpeechListener } from '@/lib/speech-listen';
import { SpeechError, type ListeningSession, type SpeechProvider, type TranscribeOptions } from '@/lib/speech-provider';
import { micAccessHelp, micPlatform, type MicPlatform } from '@/lib/speech-session';

/* eslint-disable @typescript-eslint/no-explicit-any */
type AnyRecognition = any;

function recognitionCtor(): (new () => AnyRecognition) | null {
  if (typeof window === 'undefined') return null;
  const w = window as any;
  return w.SpeechRecognition ?? w.webkitSpeechRecognition ?? null;
}

/** Справжній код останньої помилки браузера (not-allowed / service-not-allowed …) — для точної підказки */
let lastRawError = '';

/** Один на сторінку: на iPhone наступний сеанс залежить від попереднього (lib/speech-listen.ts) */
const listener = new SpeechListener();
let hideBound = false;

function platformHere(): MicPlatform {
  return typeof navigator === 'undefined' ? 'other' : micPlatform(navigator.userAgent, navigator.maxTouchPoints);
}

/** Фраза перед повторним слуханням на iPhone: «Слухаю». */
const CUE_TEXT = 'Slušam';
/** Озвучення телефона інколи не повідомляє про кінець — далі не чекаємо */
const CUE_MAX_MS = 3000;

function speakCue(done: () => void): void {
  let finished = false;
  const finish = () => {
    if (finished) return;
    finished = true;
    clearTimeout(timer);
    done();
  };
  const synth = window.speechSynthesis;
  const timer = setTimeout(() => {
    synth?.cancel(); // інакше черга озвучення лишається заблокованою
    finish();
  }, CUE_MAX_MS);
  if (!synth || typeof SpeechSynthesisUtterance === 'undefined') {
    finish();
    return;
  }
  const phrase = new SpeechSynthesisUtterance(CUE_TEXT);
  phrase.lang = 'hr-HR';
  phrase.volume = 0.5; // тихо, але не беззвучно: без звуку обхід не діє
  phrase.onend = finish;
  phrase.onerror = finish;
  synth.speak(phrase);
}

function transcribe(options: TranscribeOptions): ListeningSession {
  const Ctor = recognitionCtor();
  if (!Ctor) {
    return { result: Promise.reject(new SpeechError('unsupported')), stop() {}, abort() {} };
  }

  // Safari: якщо в цей момент грає озвучення, розпізнавання не отримує мікрофон — спершу зупиняємо звук
  const wasPlaying = stopCroatianAudio();
  lastRawError = '';
  const platform = platformHere();

  // Застосунок згорнули — мікрофон не тримаємо
  if (!hideBound) {
    hideBound = true;
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'hidden') listener.kill();
    });
  }

  return listener.listen(
    {
      create: () => new Ctor(),
      ios: platform === 'ios_safari' || platform === 'ios_chrome',
      speakCue,
      tags: [wasPlaying ? 'tts-on' : hasPlayedAudio() ? 'tts-was' : 'tts-no', isStandalone() ? 'pwa' : 'tab'],
      onRawError: (code) => {
        lastRawError = code;
      },
      // Діагностика (2026-10-21): які події надіслав браузер → analytics_events, speech_diagnostic.
      // Лише назви подій і час, без тексту й аудіо.
      report: ({ outcome, heard, resultEvents, durationMs, trace }) => {
        // звичайні успішні спроби в Chrome не пишемо — лише Apple і всі невдалі
        if (platform === 'other' && heard > 0) return;
        track('speech_diagnostic', {
          success: heard > 0,
          verdict: outcome,
          count: resultEvents,
          duration_ms: durationMs,
          speech_platform: platform,
          speech_trace: trace.slice(0, 200),
        });
      },
    },
    options,
  );
}

/** Сторінку відкрито як застосунок з іконки (PWA), а не у вкладці браузера */
export function isStandalone(): boolean {
  if (typeof window === 'undefined') return false;
  const nav = navigator as Navigator & { standalone?: boolean };
  return nav.standalone === true || window.matchMedia?.('(display-mode: standalone)').matches === true;
}

/** Підказка «немає доступу до мікрофона» для цього пристрою і браузера */
export function micHelpHere(tail = ''): string {
  if (typeof navigator === 'undefined') return micAccessHelp('', tail);
  return micAccessHelp(navigator.userAgent, tail, isStandalone(), lastRawError);
}

export const browserSpeech: SpeechProvider = {
  id: 'web_speech',
  isSupported: () => recognitionCtor() !== null,
  transcribe,
  synthesize: (text: string) => speakCroatian(text),
};

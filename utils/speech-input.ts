/**
 * Мікрофон для вправ: єдина точка, де вирішується, хто розпізнає мовлення (§79). Лише для клієнта.
 *
 * iPhone / iPad — запис і розпізнавання на сервері, якщо функцію для людини ввімкнено (GET /api/stt) і вона погодилася;
 * в усіх інших випадках і на всіх інших пристроях — розпізнавання браузера, як і раніше.
 */
import { SpeechError, type ListeningSession, type SpeechProvider, type TranscribeOptions } from '@/lib/speech-provider';
import { micPlatform, recorderAccessHelp } from '@/lib/speech-session';
import { browserSpeech, isStandalone, micHelpHere as browserMicHelp } from '@/utils/speech-recognition';
import { askSttConsent, fetchSttAccess, getSttConsent, knownSttAccess, loadConsentDialog } from '@/utils/stt-consent';

/** Помилка власного запису (для підказки); null — останнім слухав браузер */
let recorderError: string | null = null;

/** iPhone / iPad: усі браузери там мають той самий рушій і той самий збій розпізнавання */
export function isIosHere(): boolean {
  if (typeof navigator === 'undefined') return false;
  const platform = micPlatform(navigator.userAgent, navigator.maxTouchPoints);
  return platform === 'ios_safari' || platform === 'ios_chrome';
}

async function chooseRecorder(signal: AbortSignal) {
  if (!(await fetchSttAccess()) || signal.aborted) return null;
  const recorder = await import('@/utils/speech-recorder');
  if (!recorder.canRecord() || signal.aborted) return null;
  const consent = getSttConsent() ?? (await askSttConsent(signal));
  if (consent === null) throw new SpeechError('aborted');
  return consent === 'yes' ? recorder : null;
}

/**
 * Код запису — наперед, поки сторінка свіжа: сайт може оновитися до першого дотику, і старих файлів на сервері вже
 * не буде. Заодно перший дотик швидший. Не вийшло — спробуємо під час дотику.
 */
function prepare(): void {
  if (!isIosHere() || getSttConsent() === 'no') return;
  void fetchSttAccess()
    .then((enabled) => (enabled ? Promise.all([import('@/utils/speech-recorder'), getSttConsent() === null ? loadConsentDialog() : null]) : null))
    .catch(() => {});
}

function transcribe(options: TranscribeOptions): ListeningSession {
  recorderError = null;
  // відомо, що запис не потрібен, — браузерне розпізнавання одразу в дотику, без очікування
  if (!isIosHere() || knownSttAccess() === false || getSttConsent() === 'no') return browserSpeech.transcribe(options);

  const cancel = new AbortController();
  let inner: ListeningSession | null = null;
  const result = (async () => {
    const recorder = await chooseRecorder(cancel.signal);
    if (cancel.signal.aborted) throw new SpeechError('aborted');
    inner = recorder
      ? recorder.recordAndTranscribe(options, isStandalone(), (name) => { recorderError = name; })
      : browserSpeech.transcribe(options);
    return inner.result;
  })().catch((err: unknown) => {
    throw err instanceof SpeechError ? err : new SpeechError('other', String(err));
  });
  return {
    result,
    stop: () => (inner ? inner.stop() : cancel.abort()),
    abort: () => {
      cancel.abort();
      inner?.abort();
    },
  };
}

/** Підказка «немає доступу до мікрофона» для цього пристрою і браузера */
export function micHelpHere(tail = ''): string {
  return recorderError === null ? browserMicHelp(tail) : recorderAccessHelp(navigator.userAgent, tail, isStandalone(), recorderError);
}

/** Хто чує запис — підпис біля мікрофона */
export function speechPrivacyNote(): string {
  return isIosHere() && knownSttAccess() !== false && getSttConsent() === 'yes'
    ? 'Мовлення розпізнає AI (Google Gemini): запис фрази надсилаємо на розпізнавання й не зберігаємо, лишається тільки текст. Вимкнути — у «Профілі».'
    : 'Мовлення розпізнає ваш браузер (у Chrome — сервіс Google, у Safari — Apple). Ми не записуємо аудіо, зберігаємо лише розпізнаний текст.';
}

export const speechInput: SpeechProvider = { ...browserSpeech, prepare, transcribe };

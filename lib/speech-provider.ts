/**
 * Абстракція мовлення (§79). Компоненти працюють з інтерфейсом, а не з конкретним сервісом:
 * розпізнавання — у браузері (Web Speech API, utils/speech-recognition.ts) або на сервері (запис фрази → /api/stt,
 * utils/speech-recorder.ts); що саме — вирішує utils/speech-input.ts. Озвучення — /api/tts.
 */
export type SpeechErrorCode =
  | 'unsupported'   // браузер не вміє розпізнавати мовлення
  | 'not-allowed'   // немає дозволу на мікрофон
  | 'audio-capture' // мікрофон не знайдено / зайнятий
  | 'network'       // розпізнавач потребує інтернету
  | 'no-speech'     // нічого не почули
  | 'deaf'          // iPhone слухає, але звук з мікрофона не доходить (збій iPhone)
  | 'busy'          // сервіс розпізнавання перевантажений: фразу не оцінювали
  | 'limit'         // денний ліміт розпізнавань на сервері
  | 'aborted'
  | 'other';

export class SpeechError extends Error {
  readonly code: SpeechErrorCode;

  constructor(code: SpeechErrorCode, message?: string) {
    super(message ?? code);
    this.code = code;
    this.name = 'SpeechError';
  }
}

export interface TranscribeOptions {
  /** BCP-47, для хорватської — hr-HR */
  lang: string;
  /** Скільки варіантів розпізнавання повертати (n-best) */
  maxAlternatives?: number;
  /** Проміжний текст під час мовлення */
  onInterim?: (text: string) => void;
  /** Мікрофон увімкнено — можна говорити (на iPhone перед повторною спробою є коротка пауза) */
  onReady?: () => void;
  /** Слухати закінчили, чекаємо на текст від сервера (у браузерному розпізнаванні не викликається) */
  onProcessing?: () => void;
  /** Зупинити слухання через стільки мс (запобіжник) */
  timeoutMs?: number;
}

export interface TranscribeResult {
  /** Варіанти розпізнавання, найімовірніший — перший */
  transcripts: string[];
  durationMs: number;
  /** Хто розпізнав, якщо не сам SpeechProvider.id */
  provider?: string;
}

export interface ListeningSession {
  result: Promise<TranscribeResult>;
  /** Завершити слухання і отримати результат */
  stop(): void;
  /** Скасувати без результату */
  abort(): void;
}

export interface SpeechProvider {
  /** Ідентифікатор для журналів (speaking_attempts.provider, ai_usage_events.provider) */
  readonly id: string;
  isSupported(): boolean;
  /** Вправу з мікрофоном відкрито: завантажити потрібне до першого дотику */
  prepare?(): void;
  transcribe(options: TranscribeOptions): ListeningSession;
  synthesize(text: string): void;
  // detect_language() і pronunciation_analysis() (§79) — з'являться з платним сервісом
}

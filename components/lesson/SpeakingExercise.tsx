'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import { CircleAlert, CircleCheck, Lightbulb, Mic, Square } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import AudioButton from '@/components/ui/AudioButton';
import { speechInput, micHelpHere } from '@/utils/speech-input';
import { SpeechError, type ListeningSession, type SpeechErrorCode } from '@/lib/speech-provider';
import { BUSY_HELP, DEAF_HELP, LIMIT_HELP, MIC_PHASE_TEXT, type MicPhase } from '@/lib/speech-session';
import { evaluateSpeech, type SpeechEvaluation, type SpeechVerdict } from '@/lib/speaking';
import type { PracticeOutcome } from '@/lib/lesson-flow';
import ActionBar from './ActionBar';
import { cn } from '@/lib/ui';

/** Спроба «Скажіть уголос» — LessonPlayer зберігає її в speaking_attempts (до 2026-10-21 не зберігалася). */
export interface LessonSpeechAttempt {
  targetText: string;
  transcripts: string[];
  /** repeat — фразу було видно (підказка або після спроби), produce — говорили з пам'яті */
  mode: 'repeat' | 'produce';
  retryNumber: number;
  durationMs: number;
  /** Хто розпізнав, якщо не браузер */
  provider?: string;
}

export interface SpeakingResult {
  outcome: PracticeOutcome;
  verdict?: string;
}

const SPEECH_UI: Record<SpeechVerdict, { ok: boolean; title: string; text?: string }> = {
  great: { ok: true, title: 'Чудово! Вас зрозуміють.' },
  understandable: { ok: true, title: 'Зрозуміло.', text: 'Фразу зрозуміють. Можна відшліфувати кілька слів.' },
  almost: { ok: false, title: 'Майже.', text: 'Частину слів не розпізнано — послухайте зразок і спробуйте ще раз.' },
  retry: { ok: false, title: 'Почули іншу фразу.', text: 'Порівняйте, що почули, з потрібною фразою. Потім послухайте зразок і спробуйте ще раз.' },
  no_speech: { ok: false, title: 'Нічого не почули.', text: 'Натисніть мікрофон і говоріть ближче до нього.' },
};

const SPEECH_ERROR: Record<SpeechErrorCode, string> = {
  unsupported: 'Цей браузер не розпізнає мовлення. Спробуйте Chrome чи Edge (Android, комп’ютер) або Safari на iPhone. Вправу можна пропустити.',
  'not-allowed': 'Немає доступу до мікрофона. Дозвольте його в налаштуваннях браузера (значок біля адреси сторінки) або пропустіть вправу.',
  'audio-capture': 'Мікрофон не знайдено або він зайнятий іншою програмою.',
  network: 'Розпізнавання мовлення потребує інтернету. Перевірте з’єднання або пропустіть вправу.',
  'no-speech': 'Нічого не почули. Спробуйте ще раз.',
  deaf: DEAF_HELP,
  limit: LIMIT_HELP,
  busy: BUSY_HELP,
  aborted: 'Розпізнавання зупинено.',
  other: 'Не вдалося розпізнати мовлення. Спробуйте ще раз.',
};

/** «Скажіть уголос» — окремим файлом: разом із розпізнаванням мовлення (utils/speech-input.ts) це помітна вага сторінки. */
export default function SpeakingExercise({
  answer,
  onAnswer,
  onAttempt,
}: {
  answer: string;
  onAnswer: (r: SpeakingResult) => void;
  onAttempt?: (attempt: LessonSpeechAttempt) => void;
}) {
  const supported = useMemo(() => speechInput.isSupported(), []);
  const [hint, setHint] = useState(false);
  const [listening, setListening] = useState(false);
  const [phase, setPhase] = useState<MicPhase>('wait');
  const [interim, setInterim] = useState('');
  const [evaluation, setEvaluation] = useState<SpeechEvaluation | null>(null);
  const [error, setError] = useState<SpeechErrorCode | null>(supported ? null : 'unsupported');
  const [done, setDone] = useState(false);
  const sessionRef = useRef<ListeningSession | null>(null);
  const triesRef = useRef(0);

  useEffect(() => speechInput.prepare?.(), []);
  useEffect(() => () => sessionRef.current?.abort(), []);

  const listen = async () => {
    if (typeof navigator !== 'undefined' && navigator.onLine === false) {
      setError('network');
      return;
    }
    // фразу видно (підказка або після першої спроби) — це повторення, інакше — з пам'яті
    const mode: LessonSpeechAttempt['mode'] = hint || evaluation !== null ? 'repeat' : 'produce';
    setError(null);
    setEvaluation(null);
    setInterim('');
    setPhase('wait');
    setListening(true);
    const session = speechInput.transcribe({ lang: 'hr-HR', maxAlternatives: 3, onInterim: setInterim, onReady: () => setPhase('listen'), onProcessing: () => setPhase('process') });
    sessionRef.current = session;
    try {
      const { transcripts, durationMs, provider } = await session.result;
      const ev = evaluateSpeech(answer, transcripts);
      setEvaluation(ev);
      onAttempt?.({ targetText: answer, transcripts, mode, retryNumber: triesRef.current, durationMs, provider });
      triesRef.current += 1;
      if (SPEECH_UI[ev.verdict].ok) {
        setDone(true);
        onAnswer({ outcome: 'correct', verdict: ev.verdict });
      }
    } catch (err) {
      const code = err instanceof SpeechError ? err.code : 'other';
      if (code !== 'aborted') setError(code);
    } finally {
      setListening(false);
      sessionRef.current = null;
    }
  };

  const skip = (verdict: string) => {
    sessionRef.current?.abort();
    setDone(true);
    onAnswer({ outcome: 'skipped', verdict });
  };

  const ui = evaluation ? SPEECH_UI[evaluation.verdict] : null;
  const showPhrase = hint || evaluation !== null || error === 'unsupported';

  return (
    <Card className="flex flex-col gap-4">
      {showPhrase ? (
        <div className="flex items-start gap-2">
          <Hr as="p" className="min-w-0 flex-1 font-heading text-h3 break-words">
            {answer}
          </Hr>
          <AudioButton text={answer} />
        </div>
      ) : (
        <button
          type="button"
          onClick={() => setHint(true)}
          className="flex min-h-11 items-center gap-2 self-start rounded-control px-2 text-label text-ink-muted hover:bg-surface-muted"
        >
          <Lightbulb className="size-4" aria-hidden="true" />
          Підказка
        </button>
      )}

      {!done && error !== 'unsupported' && (
        <div className="flex flex-col items-center gap-3 py-1">
          <button
            type="button"
            onClick={() => (listening ? sessionRef.current?.stop() : void listen())}
            aria-label={listening ? 'Зупинити' : 'Почати говорити'}
            aria-pressed={listening}
            className={cn(
              'flex size-20 items-center justify-center rounded-full text-white shadow-md transition-colors duration-150 active:scale-[0.98]',
              listening ? 'bg-danger animate-pulse' : 'bg-primary hover:bg-primary-hover',
            )}
          >
            {listening ? <Square className="size-7" aria-hidden="true" /> : <Mic className="size-8" aria-hidden="true" />}
          </button>
          <p className="min-h-6 text-center text-label font-normal text-ink-muted" aria-live="polite">
            {listening ? (interim ? <Hr>{interim}</Hr> : MIC_PHASE_TEXT[phase]) : evaluation ? 'Натисніть і спробуйте ще раз' : 'Натисніть і скажіть фразу'}
          </p>
        </div>
      )}

      {error && (
        <p role="alert" className="rounded-card border border-warning-line bg-warning-soft p-4 text-body text-warning-ink">
          {error === 'not-allowed' ? micHelpHere('Або пропустіть вправу.') : SPEECH_ERROR[error]}
        </p>
      )}

      {evaluation && ui && (
        <div
          role="status"
          className={cn(
            'flex flex-col gap-2 rounded-card border p-4',
            ui.ok ? 'border-success-line bg-success-soft text-success-ink' : 'border-warning-line bg-warning-soft text-warning-ink',
          )}
        >
          <p className="flex items-center gap-2 text-label">
            {ui.ok ? <CircleCheck className="size-5" aria-hidden="true" /> : <CircleAlert className="size-5" aria-hidden="true" />}
            {ui.title}
          </p>
          {ui.text && <p className="text-body">{ui.text}</p>}
          {evaluation.transcript && (
            <p className="text-body text-ink">
              Ви сказали: «<Hr>{evaluation.transcript}</Hr>»
            </p>
          )}
        </div>
      )}

      {!done && (
        <ActionBar>
          <Button
            variant="tertiary"
            block
            onClick={() => skip(error ?? (evaluation ? evaluation.verdict : 'skipped'))}
          >
            {evaluation || error ? 'Пропустити й іти далі' : 'Не можу говорити зараз'}
          </Button>
        </ActionBar>
      )}
      <p className="text-caption text-ink-subtle">Аудіо не записуємо: розпізнає браузер, ми бачимо лише текст.</p>
    </Card>
  );
}

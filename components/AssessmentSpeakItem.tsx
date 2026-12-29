'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import { Mic, Square } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import type { PlayerItem } from '@/components/AssessmentPlayer';
import type { ItemResponse } from '@/lib/assessment';
import { micHelpHere, speechInput, speechPrivacyNote } from '@/utils/speech-input';
import { SpeechError, type ListeningSession, type SpeechErrorCode } from '@/lib/speech-provider';
import { BUSY_HELP, DEAF_HELP, LIMIT_HELP, MIC_PHASE_TEXT, type MicPhase } from '@/lib/speech-session';
import { cn } from '@/lib/ui';

const SPEECH_ERROR: Record<SpeechErrorCode, string> = {
  unsupported: 'Цей браузер не розпізнає мовлення (працює в Chrome чи Edge, Safari на iPhone). Завдання можна пропустити — воно не знизить бал.',
  'not-allowed': 'Немає доступу до мікрофона. Дозвольте його в налаштуваннях браузера або пропустіть завдання.',
  'audio-capture': 'Мікрофон не знайдено або він зайнятий іншою програмою.',
  network: 'Розпізнавання мовлення потребує інтернету. Перевірте з’єднання або пропустіть завдання.',
  'no-speech': 'Нічого не почули. Спробуйте ще раз.',
  deaf: DEAF_HELP,
  limit: LIMIT_HELP,
  busy: BUSY_HELP,
  aborted: 'Розпізнавання зупинено.',
  other: 'Не вдалося розпізнати мовлення. Спробуйте ще раз.',
};

/** Скажіть уголос: розпізнає SpeechProvider, оцінює сервер. До 3 спроб, далі — «Далі» або «Пропустити». */
export default function AssessmentSpeakItem({ item, onAnswer }: { item: PlayerItem; onAnswer: (r: ItemResponse) => void }) {
  const supported = useMemo(() => speechInput.isSupported(), []);
  const [listening, setListening] = useState(false);
  const [phase, setPhase] = useState<MicPhase>('wait');
  const [interim, setInterim] = useState('');
  const [transcripts, setTranscripts] = useState<string[]>([]);
  const [tries, setTries] = useState(0);
  const [error, setError] = useState<SpeechErrorCode | null>(supported ? null : 'unsupported');
  const sessionRef = useRef<ListeningSession | null>(null);

  useEffect(() => speechInput.prepare?.(), []);
  useEffect(() => () => sessionRef.current?.abort(), []);

  const listen = async () => {
    if (typeof navigator !== 'undefined' && navigator.onLine === false) {
      setError('network');
      return;
    }
    setError(null);
    setInterim('');
    setPhase('wait');
    setListening(true);
    const session = speechInput.transcribe({ lang: 'hr-HR', maxAlternatives: 3, onInterim: setInterim, onReady: () => setPhase('listen'), onProcessing: () => setPhase('process') });
    sessionRef.current = session;
    try {
      const res = await session.result;
      setTranscripts(res.transcripts);
      setTries((t) => t + 1);
      if (res.transcripts.length === 0) setError('no-speech');
    } catch (err) {
      const code = err instanceof SpeechError ? err.code : 'other';
      if (code !== 'aborted') setError(code);
    } finally {
      setListening(false);
      sessionRef.current = null;
    }
  };

  const heard = transcripts[0] ?? '';
  return (
    <div className="flex flex-col gap-4">
      <h2 className="font-heading text-h3 break-words">{item.prompt_ua}</h2>
      <Card className="flex flex-col gap-4">
        {error !== 'unsupported' && (
          <div className="flex flex-col items-center gap-3 py-1">
            <button
              type="button"
              disabled={!listening && tries >= 3}
              onClick={() => (listening ? sessionRef.current?.stop() : void listen())}
              aria-label={listening ? 'Зупинити' : 'Почати говорити'}
              aria-pressed={listening}
              className={cn(
                'flex size-20 items-center justify-center rounded-full text-white shadow-md transition-colors duration-150 active:scale-[0.98] disabled:opacity-50',
                listening ? 'bg-danger animate-pulse' : 'bg-primary hover:bg-primary-hover',
              )}
            >
              {listening ? <Square className="size-7" aria-hidden="true" /> : <Mic className="size-8" aria-hidden="true" />}
            </button>
            <p className="min-h-6 text-center text-label font-normal text-ink-muted" aria-live="polite">
              {listening ? (interim ? <Hr>{interim}</Hr> : MIC_PHASE_TEXT[phase]) : heard ? 'Можна сказати ще раз або йти далі' : 'Натисніть і скажіть фразу хорватською'}
            </p>
          </div>
        )}
        {heard && !listening && (
          <p className="text-body">
            Почули: «<Hr>{heard}</Hr>»
          </p>
        )}
        {error && (
          <p role="alert" className="rounded-card border border-warning-line bg-warning-soft p-4 text-body text-warning-ink">
            {error === 'not-allowed' ? micHelpHere('Або пропустіть завдання.') : SPEECH_ERROR[error]}
          </p>
        )}
        <p className="text-caption text-ink-subtle">{speechPrivacyNote()}</p>
      </Card>
      <Button block disabled={!heard || listening} onClick={() => onAnswer({ item_id: item.id, transcripts })}>
        Далі
      </Button>
      <Button variant="tertiary" block onClick={() => { sessionRef.current?.abort(); onAnswer({ item_id: item.id, skipped: true }); }}>
        Не можу говорити — пропустити
      </Button>
    </div>
  );
}

'use client';

import { useEffect, useRef } from 'react';
import { Mic } from 'lucide-react';
import Button from '@/components/ui/Button';
import type { SttConsent } from '@/utils/stt-consent';

/** Запит згоди перед першим записом голосу: які дані, кому, навіщо і що буде, якщо відмовитися. */
export default function SpeechConsentDialog({ onAnswer }: { onAnswer: (value: SttConsent | null) => void }) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    if (!ref.current?.open) ref.current?.showModal();
  }, []);

  return (
    <dialog
      ref={ref}
      aria-labelledby="stt-consent-title"
      onCancel={(e) => {
        e.preventDefault();
        onAnswer(null);
      }}
      className="m-auto max-h-[calc(100dvh-2rem)] w-[calc(100%-2rem)] max-w-md overflow-y-auto rounded-card border border-line bg-surface p-5 text-ink shadow-md backdrop:bg-ink/40"
    >
      <div className="flex flex-col gap-4">
        <h2 id="stt-consent-title" className="flex items-start gap-3 font-heading text-h3">
          <Mic className="mt-0.5 size-6 shrink-0 text-primary" aria-hidden="true" />
          Надсилати запис голосу в Google Gemini?
        </h2>
        <p className="text-body">
          На iPhone вбудоване розпізнавання часто не чує. Застосунок може записати вашу фразу, а сервіс AI{' '}
          <strong>Google Gemini</strong> перетворить її на текст.
        </p>
        <ul className="flex list-disc flex-col gap-2 pl-5 text-body">
          <li>Записуємо лише після натискання на мікрофон, до 12 секунд.</li>
          <li>Ми запис не зберігаємо — лишається тільки текст.</li>
          <li>Google може використати запис, щоб покращувати свої сервіси, і його можуть прослухати люди. Не кажіть особистого.</li>
        </ul>
        <p className="text-label font-normal text-ink-muted">Без згоди слухатиме сам телефон, як і раніше. Змінити рішення можна в «Профілі».</p>
        <div className="flex flex-col gap-2">
          <Button block onClick={() => onAnswer('yes')}>
            Погоджуюся
          </Button>
          <Button block variant="tertiary" onClick={() => onAnswer('no')}>
            Ні, хай слухає телефон
          </Button>
        </div>
      </div>
    </dialog>
  );
}

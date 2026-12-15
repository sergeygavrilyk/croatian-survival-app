'use client';

import { useEffect, useState } from 'react';
import Card from '@/components/ui/Card';
import { cn } from '@/lib/ui';
import { isIosHere } from '@/utils/speech-input';
import { fetchSttAccess, getSttConsent, setSttConsent } from '@/utils/stt-consent';

/** «Профіль» → «Розпізнавання голосу»: дати або відкликати згоду. Лише там, де запис узагалі використовується. */
export default function SpeechConsentSection() {
  const [enabled, setEnabled] = useState<boolean | null>(null); // null — не показуємо

  useEffect(() => {
    if (!isIosHere()) return;
    let gone = false;
    void fetchSttAccess().then((ok) => {
      if (ok && !gone) setEnabled(getSttConsent() === 'yes');
    });
    return () => {
      gone = true;
    };
  }, []);

  if (enabled === null) return null;
  const toggle = () => {
    setSttConsent(enabled ? 'no' : 'yes');
    setEnabled(!enabled);
  };

  return (
    <section aria-labelledby="stt-title" className="flex flex-col gap-3">
      <h2 id="stt-title" className="font-heading text-h2">
        Розпізнавання голосу
      </h2>
      <Card className="flex flex-col gap-3">
        <button type="button" role="switch" aria-checked={enabled} aria-describedby="stt-hint" onClick={toggle} className="flex min-h-11 w-full items-center gap-3 text-left">
          <span className="flex-1 text-body font-semibold">Надсилати записи в Google Gemini</span>
          <span className="text-label text-ink-muted">{enabled ? 'увімкнено' : 'вимкнено'}</span>
          <span aria-hidden="true" className={cn('relative inline-flex h-7 w-12 shrink-0 items-center rounded-full transition-colors duration-150', enabled ? 'bg-primary' : 'bg-line-strong')}>
            <span className={cn('absolute size-5 rounded-full bg-surface shadow-sm transition-transform duration-150', enabled ? 'translate-x-6' : 'translate-x-1')} />
          </span>
        </button>
        <p id="stt-hint" className="text-label font-normal text-ink-muted">
          AI перетворює вашу фразу на текст. Ми запис не зберігаємо; Google може використати його, щоб покращувати свої сервіси, і його можуть прослухати люди.
          Вимкнено — слухає сам телефон.
        </p>
      </Card>
    </section>
  );
}

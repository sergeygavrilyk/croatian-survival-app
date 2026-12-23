'use client';

import { useEffect, useState } from 'react';
import SwitchRow from '@/components/ui/SwitchRow';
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
    <SwitchRow
      id="stt"
      label="Розпізнавання голосу: надсилати записи в Google Gemini"
      hint="AI перетворює вашу фразу на текст. Ми запис не зберігаємо; Google може використати його, щоб покращувати свої сервіси, і його можуть прослухати люди. Вимкнено — слухає сам телефон."
      checked={enabled}
      onToggle={toggle}
    />
  );
}

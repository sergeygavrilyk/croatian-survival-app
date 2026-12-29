'use client';

import { useState } from 'react';
import Button from '@/components/ui/Button';
import type { PracticeOutcome } from '@/lib/lesson-flow';
import ActionBar from './ActionBar';

/** Екран вправи не завантажився (components/lazy-or.ts): вправу можна пропустити. */
export function Unavailable({ onSkip }: { onSkip: () => void }) {
  const [skipped, setSkipped] = useState(false);
  return (
    <div className="flex flex-col gap-3">
      <p role="alert" className="rounded-card border border-warning-line bg-warning-soft p-4 text-body text-warning-ink">
        Не вдалося відкрити вправу. Її можна пропустити — це не помилка.
      </p>
      {!skipped && (
        <ActionBar>
          <Button block onClick={() => { setSkipped(true); onSkip(); }}>
            Пропустити
          </Button>
        </ActionBar>
      )}
    </div>
  );
}

export default function ScreenUnavailable({ onNext }: { onNext: (outcome: PracticeOutcome) => void }) {
  return <Unavailable onSkip={() => onNext('skipped')} />;
}

'use client';

import { useState } from 'react';
import { CircleCheck, Plus } from 'lucide-react';
import Button from '@/components/ui/Button';
import Hr from '@/components/ui/Hr';
import type { LessonWord } from '@/lib/lesson-content';
import type { WordSaveResult } from '@/lib/lesson-word-save-client';
import { restWordsTitle } from '@/lib/celebration';
import { choiceLabels } from '@/lib/lesson-flow';
import { cn } from '@/lib/ui';

const FIRST = 8;

/**
 * Підсумок уроку в модулі проби (lib/base-review.ts): слова цього самого уроку, які самі в повторення не йдуть.
 * Торкнулися — слово в повторенні на завтра. `inReview` — ті, що людина вже повторює: одразу позначені.
 */
export default function OptionalWords({
  words,
  inReview,
  onAdd,
}: {
  words: readonly LessonWord[];
  inReview: readonly string[];
  onAdd: (lexemeId: string) => Promise<WordSaveResult>;
}) {
  const [state, setState] = useState<Record<string, WordSaveResult | 'adding'>>({});
  const [all, setAll] = useState(false);
  const [status, setStatus] = useState('');

  const add = async (word: LessonWord) => {
    setState((s) => ({ ...s, [word.id]: 'adding' }));
    const res = await onAdd(word.id).catch((): WordSaveResult => 'error');
    setState((s) => ({ ...s, [word.id]: res }));
    setStatus(
      res === 'error'
        ? `Не вдалося додати «${word.hr_text}». Торкніться ще раз.`
        : res === 'queued'
          ? `«${word.hr_text}» додамо, щойно з’явиться інтернет.`
          : `«${word.hr_text}» — у повторенні.`,
    );
  };

  return (
    <section aria-labelledby="optional-words" className="w-full rounded-card border border-line bg-surface p-4 text-left">
      <h2 id="optional-words" className="text-label">
        {restWordsTitle(words.length)}
      </h2>
      <p className="mt-1 text-body text-ink-muted">Торкніться тих, які теж хочете повторювати.</p>
      <ul className="mt-3 flex flex-wrap gap-2">
        {(all ? words : words.slice(0, FIRST)).map((w) => {
          const now = state[w.id];
          const on = inReview.includes(w.id) || (now !== undefined && now !== 'error');
          return (
            <li key={w.id} className="max-w-full">
              <button
                type="button"
                aria-pressed={on}
                aria-label={`${w.hr_text} — ${w.ua_translation}`}
                onClick={() => !on && void add(w)}
                className={cn(
                  'inline-flex min-h-12 max-w-full items-center gap-2 rounded-card border px-3 py-1.5 text-left',
                  on ? 'border-success bg-success-soft text-success-ink' : 'border-line bg-surface',
                )}
              >
                {on ? <CircleCheck className="size-4 shrink-0" aria-hidden="true" /> : <Plus className="size-4 shrink-0 text-ink-muted" aria-hidden="true" />}
                <span className="flex min-w-0 flex-col">
                  <Hr className="break-words text-body font-semibold">{w.hr_text}</Hr>
                  <span className={cn('break-words text-caption', !on && 'text-ink-muted')}>{choiceLabels([w.ua_translation])[0]}</span>
                </span>
              </button>
            </li>
          );
        })}
      </ul>
      {!all && words.length > FIRST && (
        <Button block variant="tertiary" className="mt-1" onClick={() => setAll(true)}>
          Показати ще {words.length - FIRST}
        </Button>
      )}
      <p role="status" className={cn('text-body text-ink-muted', status && 'mt-2')}>
        {status}
      </p>
    </section>
  );
}

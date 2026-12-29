'use client';

import { useId, useRef, useState } from 'react';
import { CircleAlert, CircleCheck } from 'lucide-react';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import FeedbackBanner, { type FeedbackKind } from '@/components/ui/FeedbackBanner';
import Hr from '@/components/ui/Hr';
import MixedText from '@/components/ui/MixedText';
import { checkFix, FIX_MAX_MISSES, type FixTask } from '@/lib/fix-error';
import type { PracticeOutcome } from '@/lib/lesson-flow';
import ActionBar, { KEYBOARD_HIDDEN } from './ActionBar';
import { cn } from '@/lib/ui';

/**
 * «Виправте помилку» (fix_error, B1): натиснути хибне слово → написати правильне → пояснення.
 * Вибрали правильне слово — кажемо про це після «Перевірити»; після двох таких спроб хибне слово показуємо самі.
 */
export default function FixErrorExercise({
  task,
  retry,
  onNext,
  onGiven,
}: {
  task: FixTask;
  retry: boolean;
  onNext: (outcome: PracticeOutcome, verdict?: string) => void;
  onGiven?: (given: string) => void;
}) {
  const [picked, setPicked] = useState<number | null>(null);
  const [value, setValue] = useState('');
  const [missed, setMissed] = useState<readonly number[]>([]);
  const [note, setNote] = useState<string | null>(null);
  const [result, setResult] = useState<FeedbackKind | null>(null);
  const inputRef = useRef<HTMLInputElement>(null);
  const formId = useId();
  const shown = missed.length >= FIX_MAX_MISSES;
  const done = result !== null;

  const pick = (i: number) => {
    setPicked(i);
    setNote(null);
    // клавіатура — одразу: наступна дія завжди «написати слово»
    requestAnimationFrame(() => inputRef.current?.focus());
  };

  const check = () => {
    if (picked === null || !value.trim()) return;
    if (picked !== task.index) {
      const next = [...missed, picked];
      const last = next.length >= FIX_MAX_MISSES;
      setMissed(next);
      setNote(
        last
          ? 'І це слово правильне. Помилка — у виділеному слові: напишіть, як має бути.'
          : `Слово «${task.words[picked].word}» тут правильне. Пошукайте інше.`,
      );
      setPicked(last ? task.index : null);
      setValue('');
      if (last) requestAnimationFrame(() => inputRef.current?.focus());
      return;
    }
    const verdict = checkFix(task, value);
    onGiven?.(value);
    if (verdict !== 'empty') setResult(verdict);
  };

  const ok = result === 'exact' || result === 'diacritics';

  return (
    <div className="flex flex-col gap-4">
      <h2 className="font-heading text-h3">У реченні одне слово неправильне. Натисніть його й напишіть правильно</h2>

      <Card>
        <p lang="hr" role="group" aria-label="Речення з помилкою" className="flex flex-wrap items-center gap-x-1 gap-y-2 text-body-lg">
          {task.words.map((w, i) => {
            if (!w.word) return <span key={i}>{w.before}</span>;
            const isError = i === task.index;
            const state = done && isError ? (ok ? 'fixed' : 'error') : picked === i ? 'picked' : 'idle';
            return (
              <span key={i} className="inline-flex items-center">
                {w.before}
                <button
                  type="button"
                  disabled={done || (shown && !isError) || missed.includes(i)}
                  aria-pressed={picked === i}
                  onClick={() => pick(i)}
                  className={cn(
                    'min-h-11 min-w-11 rounded-control border-2 px-2 transition-colors duration-150',
                    state === 'idle' && 'border-line bg-surface enabled:hover:border-primary',
                    state === 'picked' && 'border-primary bg-primary-soft font-semibold text-primary-ink',
                    state === 'error' && 'border-danger-line bg-danger-soft text-danger-ink line-through',
                    state === 'fixed' && 'border-success-line bg-success-soft font-semibold text-success-ink',
                  )}
                >
                  {state === 'fixed' ? task.right : w.word}
                </button>
                {w.after}
              </span>
            );
          })}
        </p>
      </Card>

      {note && !done && (
        <p role="status" className="flex items-start gap-2 rounded-card border border-warning-line bg-warning-soft p-3 text-body text-warning-ink">
          <CircleAlert className="mt-0.5 size-5 shrink-0" aria-hidden="true" />
          <span>{note}</span>
        </p>
      )}

      {!done && (
        <form
          id={formId}
          className="flex flex-col gap-3"
          onSubmit={(e) => {
            e.preventDefault();
            check();
          }}
        >
          {picked !== null && (
            <div>
              <label htmlFor="fix-word" className="text-label text-ink-muted">
                Правильне слово
              </label>
              <input
                id="fix-word"
                ref={inputRef}
                value={value}
                onChange={(e) => setValue(e.target.value)}
                lang="hr"
                autoCapitalize="none"
                autoCorrect="off"
                autoComplete="off"
                spellCheck={false}
                placeholder={`замість «${task.words[picked].word}»`}
                className="mt-1 min-h-12 w-full rounded-control border-2 border-field bg-surface px-4 text-body-lg focus:border-primary focus:outline-none"
              />
            </div>
          )}
          <ActionBar>
            <Button variant="tertiary" block className={KEYBOARD_HIDDEN} onClick={() => setResult('gave_up')}>
              Не знаю — показати
            </Button>
            <Button type="submit" form={formId} block disabled={picked === null || !value.trim()}>
              Перевірити
            </Button>
          </ActionBar>
        </form>
      )}

      {done && (
        <div className="flex flex-col gap-3">
          <FeedbackBanner kind={result} expected={task.sentence}>
            <AudioButton text={task.sentence} />
          </FeedbackBanner>
          <Card className="flex items-start gap-2">
            <CircleCheck className="mt-0.5 size-5 shrink-0 text-success-ink" aria-hidden="true" />
            <div className="min-w-0 flex-1">
              <p>
                <Hr className="text-ink-muted line-through">{task.wrong}</Hr> <span aria-hidden="true">→</span>
                <span className="sr-only"> правильно: </span> <Hr className="font-semibold">{task.right}</Hr>
              </p>
              <p className="mt-1 text-body">
                <MixedText text={task.why_ua} />
              </p>
            </div>
          </Card>
          {!ok && !retry && <p className="text-label font-normal text-ink-muted">Ще раз запитаємо наприкінці.</p>}
          <ActionBar>
            <Button block autoFocus onClick={() => onNext(ok ? 'correct' : 'wrong', ok && missed.length > 0 ? 'hint' : result)}>
              Далі
            </Button>
          </ActionBar>
        </div>
      )}
    </div>
  );
}

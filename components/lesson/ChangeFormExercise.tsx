'use client';

import { useId, useState } from 'react';
import { CircleAlert, CircleCheck, Lightbulb } from 'lucide-react';
import ReportButton from '@/components/report/ReportButton';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import type { FeedbackKind } from '@/components/ui/FeedbackBanner';
import Hr from '@/components/ui/Hr';
import MixedText from '@/components/ui/MixedText';
import { changedPart, checkForm, type FormTask } from '@/lib/change-form';
import type { PracticeOutcome } from '@/lib/lesson-flow';
import type { ReportAbout } from '@/lib/report-about';
import { cn } from '@/lib/ui';
import { speakCroatian } from '@/utils/speech';
import ActionBar, { KEYBOARD_HIDDEN } from './ActionBar';
import ExerciseResult from './ExerciseResult';

/**
 * «Змініть форму слова» (change_form, макет UI-017): слово в словниковій формі стоїть у реченні, людина пише потрібну форму.
 * Після відповіді — речення з 🔊 і «Чому так»; те саме правило можна відкрити наперед («Підказка»).
 */
export default function ChangeFormExercise({
  task,
  retry,
  about,
  onNext,
  onGiven,
}: {
  task: FormTask;
  retry: boolean;
  /** Повідомлення «Моя відповідь теж правильна» */
  about: (given: string) => ReportAbout;
  onNext: (outcome: PracticeOutcome, verdict?: string) => void;
  onGiven?: (given: string) => void;
}) {
  const [value, setValue] = useState('');
  const [hint, setHint] = useState(false);
  const [result, setResult] = useState<FeedbackKind | null>(null);
  const formId = useId();
  const inputId = useId();
  const done = result !== null;
  const ok = result === 'exact' || result === 'diacritics';
  const { same, changed } = changedPart(task.base, task.right);

  const check = () => {
    const verdict = checkForm(task, value);
    if (verdict === 'empty') return;
    onGiven?.(value);
    setResult(verdict);
    if (verdict !== 'wrong') speakCroatian(task.sentence);
  };

  return (
    <div className="flex flex-col gap-4">
      <div>
        <p className="text-body-lg text-ink-muted">Змініть форму слова</p>
        <h2 lang="hr" className="mt-1 font-heading text-h2 leading-relaxed break-words">
          {task.before}
          <span
            className={cn(
              'rounded-control border-2 box-decoration-clone px-2',
              done ? 'border-success-line bg-success-soft text-success-ink' : 'border-dashed border-primary bg-primary-soft text-primary-ink',
            )}
          >
            {done ? task.right : task.base}
          </span>
          {task.after}
        </h2>
        <p className="mt-1 text-body text-ink-muted">{task.ua}</p>
      </div>

      <form
        id={formId}
        className="flex flex-col gap-3"
        onSubmit={(e) => {
          e.preventDefault();
          check();
        }}
      >
        {(!done || value.trim() !== '') && (
          <div>
            <label htmlFor={inputId} className="text-label text-ink-muted">
              Правильна форма
            </label>
            <div className="relative mt-1">
              <input
                id={inputId}
                value={value}
                onChange={(e) => setValue(e.target.value)}
                disabled={done}
                lang="hr"
                autoCapitalize="none"
                autoCorrect="off"
                autoComplete="off"
                spellCheck={false}
                className={cn(
                  'min-h-14 w-full rounded-control border-2 px-4 text-body-lg focus:border-primary focus:outline-none',
                  !done && 'border-field bg-surface',
                  done && 'pr-12',
                  done && ok && 'border-success-line bg-success-soft text-success-ink',
                  done && !ok && 'border-danger-line bg-danger-soft text-danger-ink',
                )}
              />
              {done && (
                <span className={cn('absolute inset-y-0 right-4 flex items-center', ok ? 'text-success-ink' : 'text-danger-ink')}>
                  {ok ? <CircleCheck className="size-5" aria-hidden="true" /> : <CircleAlert className="size-5" aria-hidden="true" />}
                </span>
              )}
            </div>
          </div>
        )}
        {!done && (
          <>
            <p className="text-caption text-ink-subtle">Можна писати c, s, z, d замість č, ć, š, ž, đ.</p>
            {hint ? (
              <p role="status" className="flex items-start gap-2 rounded-card border border-line bg-surface-muted p-3 text-body">
                <Lightbulb className="mt-0.5 size-5 shrink-0 text-primary-ink" aria-hidden="true" />
                <span>
                  <MixedText text={task.rule_ua} />
                </span>
              </p>
            ) : (
              <Button variant="tertiary" className="-ml-3 self-start" onClick={() => setHint(true)}>
                <Lightbulb className="size-5" aria-hidden="true" />
                Підказка: правило
              </Button>
            )}
            <ActionBar>
              <Button variant="tertiary" block className={KEYBOARD_HIDDEN} onClick={() => setResult('gave_up')}>
                Не знаю — показати
              </Button>
              <Button type="submit" form={formId} block disabled={!value.trim()}>
                Перевірити
              </Button>
            </ActionBar>
          </>
        )}
      </form>

      {done && (
        <>
          <ExerciseResult kind={result} answer={{ right: task.sentence, pair: null, mistake: null }} repeats={!retry && !ok}>
            {result === 'wrong' && (
              <ReportButton about={{ ...about(value), reason: 'also_correct' }} text="Моя відповідь теж правильна" className="-ml-3 min-h-11 justify-start text-left" />
            )}
          </ExerciseResult>
          <Card className="p-4">
            <p className="text-label text-ink-muted">Чому так</p>
            <p className="mt-1 font-heading text-h3 break-words">
              <Hr>{task.base}</Hr> <span aria-hidden="true">→</span>
              <span className="sr-only"> стає </span>{' '}
              <Hr>
                {same}
                <span className="text-success-ink underline underline-offset-4">{changed}</span>
              </Hr>
            </p>
            <p className="mt-1 text-body">
              <MixedText text={task.rule_ua} />
            </p>
          </Card>
          <ActionBar>
            <Button block autoFocus onClick={() => onNext(ok ? 'correct' : 'wrong', ok && hint ? 'hint' : result)}>
              Далі
            </Button>
          </ActionBar>
        </>
      )}
    </div>
  );
}

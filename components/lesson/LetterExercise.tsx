'use client';

import { useEffect, useRef, useState, type ReactNode } from 'react';
import { CircleAlert, CircleCheck, Eye, Lightbulb, PencilLine, Square, Volume2 } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import MixedText from '@/components/ui/MixedText';
import { pluralUk } from '@/lib/format';
import type { PracticeOutcome } from '@/lib/lesson-flow';
import ActionBar, { KEYBOARD_HIDDEN } from './ActionBar';
import { checkLetter, checkStep, letterSentences, letterWords, roomForStep, type LetterTask, type StepCheck } from '@/lib/letter';
import type { DiacriticHint } from '@/lib/writing';
import { track } from '@/lib/analytics-client';
import { cn } from '@/lib/ui';
import { useScriptPlayer } from '@/utils/use-script-player';
import { useKeepLetter, useSavedLetter } from './useLetterDraft';

/** Готовий лист — LessonPlayer зберігає його (writing_attempts, лише текст). */
export interface LetterAttempt {
  /** Текст кожного кроку */
  parts: string[];
  outcome: PracticeOutcome;
}

/**
 * «Лист по кроках» (letter, B1): замість порожнього поля — план і запитання; з 1–2 речень на крок складається лист.
 * Перевірка без AI (lib/letter.ts): чи є головне в кроці й діакритики. Крок із прогалиною можна лишити після прикладу —
 * тоді вправа не зарахована, але лист є. Готовий лист: слухати, змінити крок, порівняти зі зразком.
 * Недописаний лист зберігається на пристрої (lib/letter-draft.ts) і повертається на тому самому кроці.
 */
export default function LetterExercise({
  id,
  task,
  title,
  onNext,
  onAttempt,
}: {
  /** id вправи — ключ чернетки */
  id: string;
  task: LetterTask;
  title: string;
  onNext: (outcome: PracticeOutcome, verdict?: string) => void;
  /** Зберегти лист; true — текст у базі або в черзі, чернетка більше не потрібна. Немає — лист нікуди не зберігаємо (зразки вправ) */
  onAttempt?: (attempt: LetterAttempt) => Promise<boolean>;
}) {
  const total = task.steps.length;
  const draft = useSavedLetter(id, total);
  const [resumed, setResumed] = useState(draft !== null);
  const [parts, setParts] = useState<string[]>(() => draft?.parts ?? task.steps.map(() => ''));
  const [at, setAt] = useState(draft?.step ?? 0);
  /** Скільки кроків уже пройдено — далі них у листі ще порожньо */
  const [reached, setReached] = useState(draft?.reached ?? 0);
  const [helped, setHelped] = useState(draft?.helped ?? false);
  const finished = at >= total;
  const closeDraft = useKeepLetter(id, { parts, step: at, reached, helped });

  const recorded = onAttempt !== undefined;
  const trackedRef = useRef(false);
  useEffect(() => {
    if (!draft || !recorded || trackedRef.current) return;
    trackedRef.current = true;
    track('exercise_started', { exercise_id: id, exercise_type: 'letter', source: 'draft', count: draft.reached });
  }, [draft, recorded, id]);

  const save = (value: string) => setParts((p) => p.map((t, i) => (i === at ? value : t)));
  const next = () => {
    const done = Math.max(reached, at + 1);
    setReached(done);
    // редагували крок готового листа — назад до листа
    setAt(done);
    setResumed(false);
    window.scrollTo({ top: 0 });
  };

  /** Чернетку прибираємо, лише коли текст у базі або в черзі на відправлення (lib/letter-save-client.ts) */
  const send = (outcome: PracticeOutcome) => {
    const clearDraft = closeDraft();
    if (!onAttempt || parts.every((p) => !p.trim())) clearDraft();
    else void onAttempt({ parts, outcome }).then((saved) => { if (saved) clearDraft(); }).catch(() => {});
  };
  const finish = () => {
    const outcome: PracticeOutcome = checkLetter(task, parts).correct ? 'correct' : 'wrong';
    send(outcome);
    onNext(outcome, outcome === 'correct' && helped ? 'hint' : undefined);
  };
  const skip = () => {
    send('skipped');
    onNext('skipped');
  };

  const edit = (step: number) => {
    setResumed(false);
    setAt(step);
  };

  const note = resumed && (
    <p role="status" className="rounded-card bg-surface-muted px-4 py-3 text-body">Ми зберегли ваш лист. Можна продовжувати.</p>
  );
  if (finished) return <>{note}<Finished task={task} parts={parts} onEdit={edit} onDone={finish} /></>;
  return (
    <>
      {note}
      <Step
        key={at}
        task={task}
        title={title}
        at={at}
        parts={parts}
        onChange={save}
        onHelp={() => setHelped(true)}
        onNext={next}
        onSkip={skip}
        lastLabel={reached >= total ? 'До листа' : at + 1 === total ? 'Готовий лист' : 'Наступний крок'}
      />
    </>
  );
}

function Step({
  task, title, at, parts, onChange, onHelp, onNext, onSkip, lastLabel,
}: {
  task: LetterTask;
  title: string;
  at: number;
  parts: readonly string[];
  onChange: (value: string) => void;
  onHelp: () => void;
  onNext: () => void;
  onSkip: () => void;
  lastLabel: string;
}) {
  const step = task.steps[at];
  const text = parts[at];
  const [hint, setHint] = useState(false);
  const [check, setCheck] = useState<StepCheck | null>(null);
  const [example, setExample] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const areaRef = useRef<HTMLTextAreaElement>(null);
  const headingRef = useRef<HTMLHeadingElement>(null);
  const hasHint = step.starters.length + step.hints.length > 0;
  const earlier = parts.slice(0, at).filter((p) => p.trim());

  // новий крок: читач екрана чує запитання, а не лишається на кнопці, якої вже немає
  useEffect(() => {
    if (at > 0) headingRef.current?.focus({ preventScroll: true });
  }, [at]);

  const change = (value: string) => {
    onChange(value.slice(0, roomForStep(parts, at)));
    setCheck(null);
    setError(null);
  };
  const insert = (word: string) => {
    const el = areaRef.current;
    const from = el?.selectionStart ?? text.length;
    const before = text.slice(0, from);
    const added = `${before}${before && !/\s$/.test(before) ? ' ' : ''}${word.replace(/\s*…$/, '')} `;
    change(added + text.slice(el?.selectionEnd ?? text.length).trimStart());
    requestAnimationFrame(() => {
      el?.focus();
      el?.setSelectionRange(added.length, added.length);
    });
  };
  const submit = () => {
    const r = checkStep(step, text);
    if (r.tooShort) {
      setError('Напишіть хоча б одне коротке речення.');
      return;
    }
    setCheck(r);
  };

  return (
    <div className="flex flex-col gap-4">
      <p className="self-start rounded-full bg-surface-muted px-2.5 py-0.5 text-caption font-semibold text-ink-muted">Крок {at + 1} з {task.steps.length}</p>
      {at === 0 && (
        <div>
          <h2 className="font-heading text-h2 break-words">{title}</h2>
          <p className="mt-1 text-body text-ink-muted">{task.intro_ua ?? 'Пишіть по одному кроку: з ваших речень складеться лист.'}</p>
        </div>
      )}

      <Card className="flex flex-col gap-1">
        <p className="text-label text-ink-muted">Ваш лист</p>
        {earlier.length === 0 ? (
          <ol className="flex list-decimal flex-col gap-0.5 pl-5 text-body">
            {task.steps.map((s, i) => <li key={i} className={cn(i === at ? 'font-semibold' : 'text-ink-muted')}>{s.title_ua}</li>)}
          </ol>
        ) : (
          earlier.map((p, i) => <Hr as="p" key={i} className="text-body break-words whitespace-pre-line">{p}</Hr>)
        )}
      </Card>

      <div>
        <h3 ref={headingRef} tabIndex={-1} id="letter-question" className="font-heading text-h3 focus:outline-none">{step.q_ua}</h3>
        {step.note_ua && <p id="letter-note" className="mt-0.5 text-label font-normal text-ink-muted">{step.note_ua}</p>}
        <textarea
          ref={areaRef}
          lang="hr"
          rows={3}
          value={text}
          onChange={(e) => change(e.target.value)}
          aria-labelledby="letter-question"
          aria-describedby={error ? 'letter-error' : step.note_ua ? 'letter-note' : undefined}
          aria-invalid={error ? true : undefined}
          placeholder="Пишіть хорватською…"
          className="mt-2 w-full rounded-control border-2 border-field bg-surface px-4 py-3 text-body-lg focus:border-primary focus:outline-none"
        />
        {error && <p id="letter-error" role="alert" className="mt-1 text-label text-danger-ink">{error}</p>}
      </div>

      {hint && !check?.correct && (
        <section aria-label="Підказка" className="flex flex-col gap-2">
          <Chips title="Підказка: почніть так" words={step.starters} onPick={insert} />
          <Chips title="Слова уроку" words={step.hints} onPick={insert} />
        </section>
      )}

      {check && (
        <div role="status" className="flex flex-col gap-2">
          <ul className="flex flex-col gap-1.5">
            {check.points.map((p) => (
              <li key={p.ua} className={cn('flex items-start gap-2 text-body', p.done ? 'text-success-ink' : 'text-warning-ink')}>
                {p.done ? <CircleCheck className="mt-0.5 size-5 shrink-0" aria-hidden="true" /> : <CircleAlert className="mt-0.5 size-5 shrink-0" aria-hidden="true" />}
                <span>
                  {p.done ? 'Є: ' : 'Бракує: '}{p.ua}{!p.done && p.tip_ua && <>. <MixedText text={p.tip_ua} /></>}
                  {p.advice_ua && <span className="mt-0.5 block text-ink-muted"><MixedText text={p.advice_ua} /></span>}
                </span>
              </li>
            ))}
          </ul>
          <Diacritics list={check.diacritics} />
        </div>
      )}

      {example && (
        <Card>
          <p className="text-label text-ink-muted">Приклад</p>
          <Hr as="p" className="text-body-lg italic break-words">{step.example}</Hr>
        </Card>
      )}

      {!check?.correct && hasHint && !hint && !check && (
        <Button block variant="secondary" onClick={() => { setHint(true); onHelp(); }}>
          <Lightbulb className="size-4" aria-hidden="true" /> Підказка
        </Button>
      )}
      {check && !check.correct && !example && (
        <Button block variant="secondary" onClick={() => { setExample(true); onHelp(); }}>
          <Eye className="size-4" aria-hidden="true" /> Показати приклад
        </Button>
      )}
      <ActionBar>
        {check?.correct ? (
          <Button block autoFocus onClick={onNext}>{lastLabel}</Button>
        ) : (
          <>
            {!example && <Button block variant="tertiary" className={KEYBOARD_HIDDEN} onClick={onSkip}>Пропустити лист</Button>}
            {check && example && <Button block variant="tertiary" className={KEYBOARD_HIDDEN} onClick={onNext}>Лишити як є — далі</Button>}
            <Button block onClick={submit}>{check ? 'Перевірити ще раз' : 'Перевірити'}</Button>
          </>
        )}
      </ActionBar>
    </div>
  );
}

function Finished({ task, parts, onEdit, onDone }: { task: LetterTask; parts: readonly string[]; onEdit: (step: number) => void; onDone: () => void }) {
  const [compare, setCompare] = useState(false);
  const player = useScriptPlayer(letterSentences(parts));
  const headingRef = useRef<HTMLHeadingElement>(null);
  const check = checkLetter(task, parts);
  const words = letterWords(parts);
  const missing = check.steps.flatMap((ok, i) => (ok ? [] : [i + 1]));
  useEffect(() => headingRef.current?.focus({ preventScroll: true }), []);

  return (
    <div className="flex flex-col gap-4">
      <h2 ref={headingRef} tabIndex={-1} className="font-heading text-h2 focus:outline-none">Лист готовий</h2>
      <Card className="flex flex-col gap-1">
        {parts.map((p, i) => (
          <div key={i}>
            <button
              type="button"
              onClick={() => { player.stop(); onEdit(i); }}
              aria-label={`Змінити крок ${i + 1}: ${task.steps[i].title_ua}`}
              className="flex min-h-11 w-full items-start gap-2 rounded-control px-2 py-1.5 text-left hover:bg-surface-muted"
            >
              <Hr className="min-w-0 flex-1 text-body-lg break-words whitespace-pre-line">{p.trim()}</Hr>
              <PencilLine className="mt-1 size-4 shrink-0 text-ink-subtle" aria-hidden="true" />
            </button>
            {compare && <Hr as="p" className="mb-1 rounded-control bg-surface-muted px-2 py-1.5 text-body italic">{task.steps[i].example}</Hr>}
          </div>
        ))}
        <div className="flex items-center justify-between gap-2 border-t border-line pt-2">
          <p className="px-2 text-label font-normal text-ink-muted">
            <span className="font-semibold text-ink">{words} {pluralUk(words, ['слово', 'слова', 'слів'])}</span>, {check.done} {pluralUk(check.done, ['крок', 'кроки', 'кроків'])} із {check.total}
          </p>
          <Button variant="tertiary" size="sm" className="min-h-11" onClick={() => (player.playing ? player.stop() : player.play({ pauseMs: 350 }))}>
            {player.playing ? <Square className="size-4" aria-hidden="true" /> : <Volume2 className="size-4" aria-hidden="true" />}
            {player.playing ? 'Зупинити' : 'Послухати'}
          </Button>
        </div>
      </Card>
      {player.failed && <p role="status" className="text-label font-normal text-ink-muted">Не вдалося відтворити звук.</p>}

      <ul className="flex flex-col gap-2 text-body">
        <Line ok={missing.length === 0}>
          {missing.length === 0 ? 'Головне є в кожному кроці' : `Ще бракує головного: ${pluralUk(missing.length, ['крок', 'кроки', 'кроки'])} ${missing.join(', ')}`}
        </Line>
        {task.reread_ua && <Line>{task.reread_ua}</Line>}
        <Line>Натисніть речення, щоб змінити його</Line>
      </ul>
      <Diacritics list={check.diacritics.slice(0, 5)} />
      <p className="text-caption text-ink-subtle">Застосунок перевіряє, чи є головне, і літери č, ć, š, ž, đ. Усю граматику він не перевіряє.</p>

      <Button variant="secondary" block onClick={() => setCompare((c) => !c)}>{compare ? 'Сховати зразок' : 'Порівняти зі зразком'}</Button>
      <ActionBar>
        <Button block onClick={() => { player.stop(); onDone(); }}>Далі</Button>
      </ActionBar>
    </div>
  );
}

function Line({ ok, children }: { ok?: boolean; children: ReactNode }) {
  const Icon = ok === undefined ? PencilLine : ok ? CircleCheck : CircleAlert;
  return (
    <li className={cn('flex items-start gap-2', ok === true && 'text-success-ink', ok === false && 'text-warning-ink')}>
      <Icon className={cn('mt-0.5 size-5 shrink-0', ok === undefined && 'text-ink-subtle')} aria-hidden="true" />
      <span>{children}</span>
    </li>
  );
}

function Chips({ title, words, onPick }: { title: string; words: readonly string[]; onPick: (w: string) => void }) {
  if (words.length === 0) return null;
  return (
    <div>
      <p className="text-label text-ink-muted">{title}</p>
      <div className="mt-1 flex flex-wrap gap-2">
        {words.map((w) => (
          <button key={w} type="button" onClick={() => onPick(w)} className="min-h-11 rounded-control border border-line bg-surface px-3 text-body hover:border-primary active:scale-[0.98]">
            <Hr>{w}</Hr>
          </button>
        ))}
      </div>
    </div>
  );
}

function Diacritics({ list }: { list: readonly DiacriticHint[] }) {
  if (list.length === 0) return null;
  return (
    <p className="text-body text-warning-ink">
      Зверніть увагу на літери:{' '}
      {list.map((d, i) => (
        <span key={d.written}>
          {i > 0 && ', '}
          <Hr className="line-through">{d.written}</Hr> → <Hr className="font-semibold">{d.correct}</Hr>
        </span>
      ))}
    </p>
  );
}

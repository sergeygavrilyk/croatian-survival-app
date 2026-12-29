'use client';

import { useEffect, useMemo, useRef, useState, type ReactNode } from 'react';
import { CircleCheck, CircleDashed, CircleX, Eye, Lightbulb, Mic, ScrollText, Square } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import AudioButton from '@/components/ui/AudioButton';
import { micHelpHere, speechInput } from '@/utils/speech-input';
import { SpeechError, type ListeningSession } from '@/lib/speech-provider';
import { BUSY_HELP, DEAF_HELP, LIMIT_HELP } from '@/lib/speech-session';
import {
  answerLang,
  answerStarter,
  checkWriting,
  friendReply,
  MAX_ANSWER,
  pointsCountLabel,
  pointsHiddenUntilCheck,
  withoutStarter,
  type WritingCheck,
  type WritingTask,
} from '@/lib/writing';
import type { PracticeOutcome } from '@/lib/lesson-flow';
import ActionBar, { KEYBOARD_HIDDEN } from './ActionBar';
import { cn } from '@/lib/ui';

/** Спроба письма / переказу — LessonPlayer зберігає її (writing_attempts / mediation_attempts, лише текст). */
export interface WritingAttempt {
  text: string;
  check: WritingCheck;
  outcome: PracticeOutcome;
  inputMode: 'typed' | 'voice';
}

/**
 * «Напишіть повідомлення» і «Перекажіть другу» (§57, §58). Перевірка без AI — lib/writing.ts:
 * пункти ✓ / ✗, підказки діакритик, зразок. Неправильну не повертаємо в чергу; вправу можна пропустити
 * (тоді вона не рахується як власне мовлення).
 * Переказ — як переписка (2026-12-08): текст хорватською → питання друга → ваша відповідь; у переказі hr → ua
 * «головне» видно лише після перевірки (до неї — «Підказка» по одній думці), у полі — початок речення,
 * після перевірки відповідає друг. Слова уроку (task.hints) сховано: «Підказка» відкриває по одному — спершу людина
 * згадує сама. Зараховано з будь-якою підказкою — verdict «hint» у exercise_completed.
 */
export default function WritingExercise({
  task,
  onNext,
  onAttempt,
}: {
  task: WritingTask;
  onNext: (outcome: PracticeOutcome, verdict?: string) => void;
  onAttempt?: (attempt: WritingAttempt) => void;
}) {
  const lang = answerLang(task);
  const isMediation = task.type === 'mediation';
  const hidePoints = pointsHiddenUntilCheck(task);
  const [text, setText] = useState(() => answerStarter(task));
  const [revealed, setRevealed] = useState(0);
  /** Скільки слів уроку вже відкрито «Підказкою» */
  const [wordsShown, setWordsShown] = useState(0);
  /** Уже перевіряли — «головне» лишається на виду, навіть коли людина дописує відповідь */
  const [tried, setTried] = useState(false);
  const [check, setCheck] = useState<WritingCheck | null>(null);
  const [showModel, setShowModel] = useState(false);
  const [voiceUsed, setVoiceUsed] = useState(false);
  const [listening, setListening] = useState(false);
  const [recognizing, setRecognizing] = useState(false);
  const [voiceError, setVoiceError] = useState<string | null>(null);
  const [inputError, setInputError] = useState<string | null>(null);
  const areaRef = useRef<HTMLTextAreaElement>(null);
  const sessionRef = useRef<ListeningSession | null>(null);
  const voiceSupported = useMemo(() => speechInput.isSupported(), []);
  const solved = check?.correct === true;
  const finished = solved || showModel;

  useEffect(() => speechInput.prepare?.(), []);
  useEffect(() => () => sessionRef.current?.abort(), []);

  const insertHint = (word: string) => {
    const el = areaRef.current;
    const start = el?.selectionStart ?? text.length;
    const end = el?.selectionEnd ?? text.length;
    const before = text.slice(0, start);
    const pad = before && !/\s$/.test(before) ? ' ' : '';
    const next = (before + pad + word + ' ' + text.slice(end)).slice(0, MAX_ANSWER);
    setText(next);
    setCheck(null);
    requestAnimationFrame(() => {
      el?.focus();
      const pos = (before + pad + word + ' ').length;
      el?.setSelectionRange(pos, pos);
    });
  };

  const dictate = async () => {
    if (listening) {
      sessionRef.current?.stop();
      return;
    }
    setVoiceError(null);
    setRecognizing(false);
    setListening(true);
    const session = speechInput.transcribe({ lang: lang === 'hr' ? 'hr-HR' : 'uk-UA', maxAlternatives: 1, onProcessing: () => setRecognizing(true) });
    sessionRef.current = session;
    try {
      const { transcripts } = await session.result;
      const said = transcripts[0]?.trim();
      if (said) {
        setText((t) => (t.trim() ? `${t.trim()} ${said}` : said).slice(0, MAX_ANSWER));
        setVoiceUsed(true);
        setCheck(null);
      } else setVoiceError('Нічого не почули. Спробуйте ще раз або напишіть.');
    } catch (err) {
      const code = err instanceof SpeechError ? err.code : 'other';
      if (code === 'deaf') setVoiceError(`${DEAF_HELP} Або напишіть відповідь.`);
      else if (code === 'limit') setVoiceError(`${LIMIT_HELP} Напишіть відповідь.`);
      else if (code === 'not-allowed') setVoiceError(micHelpHere('Або напишіть відповідь.'));
      else if (code === 'busy') setVoiceError(`${BUSY_HELP} Або напишіть відповідь.`);
      else if (code !== 'aborted') setVoiceError('Не вдалося розпізнати мовлення. Напишіть відповідь або спробуйте ще раз.');
    } finally {
      setListening(false);
      sessionRef.current = null;
    }
  };

  const ownText = withoutStarter(task, text).trim();

  const submit = () => {
    if (!ownText) {
      setInputError(lang === 'hr' ? 'Напишіть відповідь хорватською.' : 'Допишіть речення українською.');
      return;
    }
    const r = checkWriting(task, text);
    if (r.tooShort) {
      setInputError('Напишіть хоча б одне коротке речення.');
      return;
    }
    setInputError(null);
    setCheck(r);
    setTried(true);
    if (r.correct) onAttempt?.({ text, check: r, outcome: 'correct', inputMode: voiceUsed ? 'voice' : 'typed' });
  };

  const revealModel = () => {
    setShowModel(true);
    if (check && ownText) onAttempt?.({ text, check, outcome: 'wrong', inputMode: voiceUsed ? 'voice' : 'typed' });
  };

  const skip = () => {
    sessionRef.current?.abort();
    if (ownText) {
      const r = checkWriting(task, text);
      onAttempt?.({ text, check: r, outcome: 'skipped', inputMode: voiceUsed ? 'voice' : 'typed' });
    }
    onNext('skipped');
  };

  const showPointList = !hidePoints || tried || finished;
  const answerLabel = isMediation
    ? lang === 'hr' ? 'Ви — хорватською' : 'Ви — другові'
    : lang === 'hr' ? 'Ваша відповідь хорватською' : 'Ваша відповідь українською';

  return (
    <div className="flex flex-col gap-4">
      {isMediation && task.source_hr && (
        <ChatBubble avatar={<ScrollText className="size-4" aria-hidden="true" />} name="Текст хорватською" tone="source">
          <div className="flex items-start gap-2">
            <Hr as="p" className="min-w-0 flex-1 whitespace-pre-line font-semibold text-body-lg break-words">{task.source_hr}</Hr>
            <AudioButton text={task.source_hr} className="-my-2 -mr-2 shrink-0" />
          </div>
        </ChatBubble>
      )}
      {isMediation && task.friend_ua && (
        <ChatBubble avatar="Д" name="Друг" srPrefix="Друг питає: ">
          {task.friend_ua}
        </ChatBubble>
      )}

      {showPointList ? (
        <section aria-label="Що має бути у відповіді">
          <p className="text-label text-ink-muted">{isMediation ? 'Головне, що треба передати' : 'Має бути в повідомленні'}</p>
          <PointList task={task} check={check} />
        </section>
      ) : (
        <section aria-label="Що має бути у відповіді">
          <div className="flex items-center justify-between gap-2">
            <p className="text-label text-ink-muted">{pointsCountLabel(task.points.length)}</p>
            {revealed < task.points.length && (
              <Button variant="tertiary" onClick={() => setRevealed((n) => n + 1)}>
                <Lightbulb className="size-4" aria-hidden="true" /> Підказка
              </Button>
            )}
          </div>
          {revealed > 0 && <PointList task={task} check={null} limit={revealed} />}
        </section>
      )}

      {task.hints.length > 0 && !finished && (
        <section aria-label="Слова з уроку" aria-live="polite">
          <div className="flex min-h-11 items-center justify-between gap-2">
            <p className="text-label text-ink-muted">{wordsShown > 0 ? 'Натисніть, щоб вставити' : 'Забули слово?'}</p>
            {wordsShown < task.hints.length && (
              <Button variant="tertiary" className="shrink-0 whitespace-nowrap" onClick={() => setWordsShown((n) => n + 1)}>
                <Lightbulb className="size-4" aria-hidden="true" /> {wordsShown > 0 ? 'Ще слово' : 'Підказка'}
              </Button>
            )}
          </div>
          <div className="mt-1 flex flex-wrap gap-2 empty:hidden">
            {task.hints.slice(0, wordsShown).map((h) => (
              <button
                key={h}
                type="button"
                onClick={() => insertHint(h)}
                className="min-h-11 rounded-control border border-line bg-surface px-3 text-body hover:border-primary active:scale-[0.98]"
              >
                <Hr>{h}</Hr>
              </button>
            ))}
          </div>
        </section>
      )}

      <div className={cn(isMediation && 'ml-8')}>
        <label htmlFor="writing-answer" className={cn('text-label text-ink-muted', isMediation && 'block text-right')}>
          {answerLabel}
        </label>
        <textarea
          id="writing-answer"
          ref={areaRef}
          lang={lang === 'hr' ? 'hr' : 'uk'}
          value={text}
          readOnly={finished}
          maxLength={MAX_ANSWER}
          rows={3}
          onChange={(e) => {
            setText(e.target.value);
            setInputError(null);
            if (check && !finished) setCheck(null);
          }}
          onFocus={(e) => {
            // курсор — у кінець підставленого початку речення
            if (text === answerStarter(task)) e.currentTarget.setSelectionRange(text.length, text.length);
          }}
          aria-invalid={inputError ? true : undefined}
          aria-describedby={inputError ? 'writing-error' : undefined}
          className={cn(
            'mt-1 w-full border-2 bg-surface px-4 py-3 text-body-lg focus:border-primary focus:outline-none read-only:bg-surface-muted',
            isMediation ? 'rounded-card rounded-tr-sm border-primary/40' : 'rounded-control border-field',
          )}
          placeholder={lang === 'hr' ? 'Пишіть хорватською…' : 'Там написано, що …'}
        />
        {inputError && (
          <p id="writing-error" role="alert" className="mt-1 text-label text-danger-ink">{inputError}</p>
        )}
        {voiceError && <p role="status" className="mt-1 text-label text-ink-muted">{voiceError}</p>}
      </div>

      {check && hidePoints && (
        <div role="status" className="flex flex-col gap-1">
          <ChatBubble avatar="Д" name="Друг" srPrefix="Друг відповідає: " tone={solved ? 'success' : 'default'}>
            {friendReply(check)}
          </ChatBubble>
          {!solved && (
            <p className="ml-11 text-label text-warning-ink">Є {check.done} з {check.total}. Допишіть те, чого бракує, і перевірте ще раз.</p>
          )}
        </div>
      )}

      {check && !hidePoints && (
        <div role="status" className={cn('rounded-card px-4 py-3', solved ? 'bg-success-soft text-success-ink' : 'bg-warning-soft text-warning-ink')}>
          <p className="font-semibold">
            {solved
              ? task.type === 'mediation' ? 'Друг усе зрозумів.' : 'Усі пункти є — повідомлення зрозуміле.'
              : `Є ${check.done} з ${check.total}. Допишіть те, чого бракує, і перевірте ще раз.`}
          </p>
          {check.diacritics.length > 0 && (
            <p className="mt-1 text-body">
              Діакритики:{' '}
              {check.diacritics.map((d, i) => (
                <span key={d.written}>
                  {i > 0 && ', '}
                  <Hr className="line-through">{d.written}</Hr> → <Hr className="font-semibold">{d.correct}</Hr>
                </span>
              ))}
            </p>
          )}
        </div>
      )}

      {finished && (
        <Card className="flex flex-col gap-2">
          <p className="text-label text-ink-muted">{task.models.length > 1 ? 'Зразки' : 'Зразок'}</p>
          {task.models.map((m) =>
            lang === 'hr' ? (
              <div key={m} className="flex items-start gap-2">
                <Hr as="p" className="min-w-0 flex-1 text-body-lg italic break-words">{m}</Hr>
                <AudioButton text={m} />
              </div>
            ) : (
              <p key={m} className="text-body-lg italic">{m}</p>
            ),
          )}
        </Card>
      )}

      {finished ? (
        <ActionBar>
          <Button block autoFocus onClick={() => onNext(solved ? 'correct' : 'wrong', solved && revealed + wordsShown > 0 ? 'hint' : undefined)}>
            Далі
          </Button>
        </ActionBar>
      ) : (
        <div className="flex flex-col gap-2">
          {voiceSupported && (
            <Button block variant="secondary" onClick={dictate} aria-pressed={listening}>
              {listening ? <Square className="size-4" aria-hidden="true" /> : <Mic className="size-4" aria-hidden="true" />}
              {listening ? (recognizing ? 'Розпізнаю…' : 'Зупинити') : 'Сказати вголос'}
            </Button>
          )}
          {check && !solved && (
            <Button block variant="tertiary" onClick={revealModel}>
              <Eye className="size-4" aria-hidden="true" /> Показати зразок
            </Button>
          )}
          <ActionBar>
            <Button block variant="tertiary" className={KEYBOARD_HIDDEN} onClick={skip}>
              Пропустити
            </Button>
            <Button block onClick={submit}>
              Перевірити
            </Button>
          </ActionBar>
        </div>
      )}
    </div>
  );
}

/** Репліка в переписці: кружечок (літера чи іконка), підпис і бульбашка. */
function ChatBubble({
  avatar,
  name,
  srPrefix,
  tone = 'default',
  children,
}: {
  avatar: ReactNode;
  name: string;
  srPrefix?: string;
  tone?: 'default' | 'source' | 'success';
  children: ReactNode;
}) {
  return (
    <div className="flex items-start gap-2">
      <span
        aria-hidden="true"
        className={cn(
          'grid size-9 shrink-0 place-items-center rounded-full text-label font-semibold',
          tone === 'source' ? 'bg-surface-muted text-ink-muted' : 'bg-primary-soft text-primary-ink',
        )}
      >
        {avatar}
      </span>
      <div
        className={cn(
          'min-w-0 flex-1 rounded-card rounded-tl-sm px-4 py-3 text-body',
          tone === 'source' ? 'border border-line bg-surface' : tone === 'success' ? 'bg-success-soft text-success-ink' : 'bg-surface-muted',
        )}
      >
        <p className={cn('text-caption', tone === 'success' ? 'text-success-ink' : 'text-ink-muted')} aria-hidden={srPrefix ? true : undefined}>
          {name}
        </p>
        {srPrefix && <span className="sr-only">{srPrefix}</span>}
        {children}
      </div>
    </div>
  );
}

/** Пункти «головного»: до перевірки — порожні кружечки, після — ✓ / ✗ іконкою й текстом (не лише кольором). */
function PointList({ task, check, limit }: { task: WritingTask; check: WritingCheck | null; limit?: number }) {
  const points = limit === undefined ? task.points : task.points.slice(0, limit);
  return (
    <ul className="mt-1 flex flex-col gap-1">
      {points.map((p, i) => {
        const st = check ? (check.points[i]?.done ? 'done' : 'missed') : 'todo';
        const Icon = st === 'done' ? CircleCheck : st === 'missed' ? CircleX : CircleDashed;
        return (
          <li key={p.ua} className={cn('flex items-center gap-2 text-body', st === 'done' && 'text-success-ink', st === 'missed' && 'text-danger-ink')}>
            <Icon className="size-5 shrink-0" aria-hidden="true" />
            <span>
              {p.ua}
              {st !== 'todo' && <span className="sr-only">{st === 'done' ? ' — є' : ' — бракує'}</span>}
            </span>
          </li>
        );
      })}
    </ul>
  );
}

'use client';

import { useMemo, useState } from 'react';
import { CircleAlert, CircleCheck, Play, Square, Turtle, WifiOff } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import { useOnline } from '@/components/useOnline';
import { pluralUk } from '@/lib/format';
import type { PracticeOutcome } from '@/lib/lesson-flow';
import ActionBar, { KEYBOARD_HIDDEN } from './ActionBar';
import {
  allAnswered, durationLabel, estimateSeconds, markedLine, PAUSE_MS, playsLeft, scoreListening,
  type ListeningAnswer, type ListeningKind, type ListeningQuestion, type ListeningScore, type ListeningTask,
} from '@/lib/listening';
import { cn } from '@/lib/ui';
import { playCroatian } from '@/utils/speech';
import { useScriptPlayer } from '@/utils/use-script-player';
import type { ListeningDetails } from './ListeningDialogueExercise';

const KIND_LABEL: Record<ListeningKind, string> = {
  dialogue: 'Розмова',
  announcement: 'Оголошення',
  voicemail: 'Голосове повідомлення',
  forecast: 'Прогноз погоди',
  news: 'Новина',
  story: 'Розповідь',
  report: 'Репортаж',
  advice: 'Рубрика порад',
};
/** «Повільніше»: голос на 15 % повільніший і довші паузи. */
const SLOW_RATE = 0.85;

const questionsLeft = (n: number) => `Ще ${n} ${pluralUk(n, ['запитання', 'запитання', 'запитань'])} без відповіді`;

/**
 * Довге слухання (listening_dialogue з `long`, B1): спершу запитання → запис до max_plays разів → відповіді →
 * текст із підсвіченими місцями й переклад. Без звуку чи інтернету вправу можна пропустити — це не помилка.
 */
export default function LongListeningExercise({
  task,
  title,
  onNext,
}: {
  task: ListeningTask;
  title: string;
  onNext: (outcome: PracticeOutcome, details?: ListeningDetails) => void;
}) {
  const lines = useMemo(() => task.script.map((l) => l.hr), [task.script]);
  const player = useScriptPlayer(lines);
  const [plays, setPlays] = useState(0);
  const [slow, setSlow] = useState(false);
  const [slowUsed, setSlowUsed] = useState(false);
  const [answers, setAnswers] = useState<ListeningAnswer[]>(() => task.questions.map(() => null));
  const [score, setScore] = useState<ListeningScore | null>(null);
  const [translated, setTranslated] = useState(false);
  const offline = !useOnline();
  const cantListen = offline || player.failed;
  const left = playsLeft(plays, task.max_plays);
  const started = plays > 0 || cantListen;
  const done = score !== null;

  /** Звук не відтворився — це прослуховування не рахуємо */
  const refund = () => setPlays((p) => Math.max(0, p - 1));

  const listen = () => {
    if (player.playing) return player.stop();
    if (!done) {
      if (left === 0) return;
      setPlays((p) => p + 1);
      if (slow) setSlowUsed(true);
    }
    player.play({ pauseMs: slow ? PAUSE_MS.slow : PAUSE_MS.normal, rate: slow ? SLOW_RATE : undefined, onFail: done ? undefined : refund });
  };

  const check = () => {
    if (!allAnswered(task, answers)) return;
    player.stop();
    setScore(scoreListening(task, answers));
    window.scrollTo({ top: 0 });
  };

  const finish = (outcome: PracticeOutcome) => {
    player.stop();
    onNext(outcome, { count: task.questions.length, correct_count: score?.correct ?? 0, plays, slow_used: slowUsed });
  };

  if (score) {
    const wrong = task.questions.flatMap((q, i) => (score.results[i] ? [] : [{ q, i }]));
    return (
      <div className="flex flex-col gap-4">
        <div
          role="status"
          className={cn(
            'flex items-center gap-2 rounded-card px-4 py-3 font-semibold',
            wrong.length === 0 ? 'bg-success-soft text-success-ink' : 'bg-warning-soft text-warning-ink',
          )}
        >
          {wrong.length === 0 ? <CircleCheck className="size-5 shrink-0" aria-hidden="true" /> : <CircleAlert className="size-5 shrink-0" aria-hidden="true" />}
          {score.correct} з {score.total} правильно
        </div>
        {wrong.length > 0 && (
          <ul className="flex flex-col gap-2">
            {wrong.map(({ q, i }) => (
              <li key={i} className="rounded-card border border-danger-line bg-danger-soft p-3 text-danger-ink">
                <p className="font-semibold">{i + 1}. {q.q_ua}</p>
                <p>Ваша відповідь — {answerText(q, answers[i])}</p>
                <p>Правильно — <span className="font-semibold">{q.kind === 'choice' ? q.options[q.correct] : q.answer_text}</span></p>
              </li>
            ))}
          </ul>
        )}
        <Card className="flex flex-col gap-1">
          <div className="flex items-center justify-between gap-2">
            <h2 className="font-heading text-h3">Текст запису</h2>
            <Button variant="tertiary" size="sm" className="min-h-11" disabled={offline} onClick={listen}>
              {player.playing ? <Square className="size-4" aria-hidden="true" /> : <Play className="size-4" aria-hidden="true" />}
              {player.playing ? 'Зупинити' : 'Весь запис'}
            </Button>
          </div>
          {task.script.map((l, i) => (
            <div key={i}>
              <button
                type="button"
                onClick={() => {
                  player.stop();
                  playCroatian(l.hr, { raw: true });
                }}
                aria-label={`Прослухати: ${l.hr}`}
                className={cn(
                  'min-h-11 w-full rounded-control px-2 py-1.5 text-left text-body-lg transition-colors duration-150 hover:bg-surface-muted',
                  player.line === i && 'bg-primary-soft',
                )}
              >
                <Hr>
                  {markedLine(task, i).map((p, j) =>
                    p.mark ? <mark key={j} className="rounded-sm bg-warning-soft px-0.5 font-semibold text-warning-ink">{p.text}</mark> : <span key={j}>{p.text}</span>,
                  )}
                </Hr>
              </button>
              {translated && <p className="px-2 pb-1.5 text-body text-ink-muted">{l.ua}</p>}
            </div>
          ))}
        </Card>
        <p className="text-caption text-ink-subtle">Підсвічено місця, де були відповіді. Натисніть речення, щоб почути його ще раз.</p>
        <Button variant="secondary" block onClick={() => setTranslated((t) => !t)}>
          {translated ? 'Сховати переклад' : 'Показати переклад'}
        </Button>
        <ActionBar>
          <Button block onClick={() => finish(score.outcome)}>Далі</Button>
        </ActionBar>
      </div>
    );
  }

  const unanswered = task.questions.filter((q, i) => !allAnswered({ questions: [q] }, [answers[i]])).length;

  return (
    <div className="flex flex-col gap-4">
      {plays === 0 && (
        <div>
          <p className="text-label text-ink-muted">{KIND_LABEL[task.kind]}, {durationLabel(estimateSeconds(task.script))}</p>
          <h2 className="mt-1 font-heading text-h2 break-words">{title}</h2>
          <p className="mt-1 text-body">{task.situation_ua}</p>
        </div>
      )}

      <Card className="flex flex-col gap-3">
        <div className="flex items-center gap-3">
          <button
            type="button"
            onClick={listen}
            disabled={!player.playing && (left === 0 || offline)}
            aria-label={player.playing ? 'Зупинити запис' : plays === 0 ? 'Увімкнути запис' : 'Увімкнути запис ще раз'}
            className="flex size-14 shrink-0 items-center justify-center rounded-full bg-primary text-white transition-colors duration-150 hover:bg-primary-hover active:scale-[0.98] disabled:bg-surface-muted disabled:text-ink-subtle"
          >
            {player.playing ? <Square className="size-5" aria-hidden="true" /> : <Play className="size-6 translate-x-0.5" aria-hidden="true" />}
          </button>
          <div className="min-w-0 flex-1">
            <div className="h-2 overflow-hidden rounded-full bg-surface-muted" aria-hidden="true">
              <div
                className="h-full rounded-full bg-primary transition-[width] duration-300"
                style={{ width: `${player.line === null ? 0 : ((player.line + 1) / lines.length) * 100}%` }}
              />
            </div>
            <p className="mt-1.5 text-label font-normal text-ink-muted" aria-live="polite">
              {player.playing
                ? `Звучить речення ${player.line! + 1} з ${lines.length}`
                : left > 0
                  ? `Можна прослухати ${plays > 0 ? 'ще ' : ''}${left} ${pluralUk(left, ['раз', 'рази', 'разів'])}`
                  : 'Прослуховування закінчились — відповідайте'}
            </p>
          </div>
        </div>
        <button
          type="button"
          onClick={() => setSlow((s) => !s)}
          disabled={player.playing}
          aria-pressed={slow}
          className={cn(
            'flex min-h-11 items-center gap-1.5 self-start rounded-full border-2 px-3 text-label transition-colors duration-150 disabled:opacity-50',
            slow ? 'border-primary bg-primary-soft text-primary-ink' : 'border-line bg-surface text-ink-muted hover:border-primary',
          )}
        >
          <Turtle className="size-4" aria-hidden="true" />
          Повільніше
        </button>
      </Card>

      {cantListen && (
        <div role="status" className="flex gap-2 rounded-card border border-warning-line bg-warning-soft p-3 text-warning-ink">
          <WifiOff className="mt-0.5 size-5 shrink-0" aria-hidden="true" />
          <p className="text-label font-normal">
            {offline ? 'Аудіо доступне з інтернетом.' : 'Не вдалося відтворити звук. Натисніть ▶, щоб спробувати ще раз.'} Вправу можна пропустити — це не помилка.
          </p>
        </div>
      )}

      {!started ? (
        <>
          <section aria-labelledby="long-questions">
            <h3 id="long-questions" className="font-semibold">Спершу прочитайте запитання</h3>
            <ol className="mt-2 flex list-decimal flex-col gap-1.5 pl-6 text-body-lg">
              {task.questions.map((q, i) => <li key={i}>{q.q_ua}</li>)}
            </ol>
          </section>
          <p className="text-label font-normal text-ink-muted">Текст відкриється після відповідей.</p>
          <ActionBar>
            <Button block variant="tertiary" onClick={() => finish('skipped')}>Не можу слухати зараз — пропустити</Button>
            <Button block onClick={listen}>
              <Play className="size-4" aria-hidden="true" /> Слухати
            </Button>
          </ActionBar>
        </>
      ) : (
        <>
          <ol className="flex flex-col gap-5">
            {task.questions.map((q, i) => (
              <li key={i}>
                <Question q={q} n={i + 1} value={answers[i]} onChange={(v) => setAnswers((all) => all.map((a, j) => (j === i ? v : a)))} />
              </li>
            ))}
          </ol>
          {unanswered > 0 && <p className="text-center text-label font-normal text-ink-muted" aria-live="polite">{questionsLeft(unanswered)}</p>}
          <ActionBar>
            <Button block variant="tertiary" className={KEYBOARD_HIDDEN} onClick={() => finish('skipped')}>
              {cantListen ? 'Пропустити' : 'Не можу слухати зараз — пропустити'}
            </Button>
            <Button block onClick={check} disabled={unanswered > 0}>Перевірити</Button>
          </ActionBar>
        </>
      )}
    </div>
  );
}

const answerText = (q: ListeningQuestion, a: ListeningAnswer): string =>
  q.kind === 'choice' ? (typeof a === 'number' ? q.options[a] : '') : typeof a === 'string' ? a.trim() : '';

function Question({ q, n, value, onChange }: { q: ListeningQuestion; n: number; value: ListeningAnswer; onChange: (v: ListeningAnswer) => void }) {
  const id = `long-q${n}`;
  if (q.kind === 'short')
    return (
      <div>
        <label htmlFor={id} className="font-semibold">{n}. {q.q_ua}</label>
        <p id={`${id}-hint`} className="text-label font-normal text-ink-muted">Напишіть своїми словами — хорватською чи українською</p>
        <input
          id={id}
          value={typeof value === 'string' ? value : ''}
          onChange={(e) => onChange(e.target.value)}
          maxLength={200}
          autoComplete="off"
          spellCheck={false}
          aria-describedby={`${id}-hint`}
          className="mt-2 min-h-12 w-full rounded-control border-2 border-field bg-surface px-4 text-body-lg focus:border-primary focus:outline-none"
        />
      </div>
    );
  return (
    <div role="group" aria-labelledby={id}>
      <p id={id} className="font-semibold">{n}. {q.q_ua}</p>
      <div className="mt-2 flex flex-col gap-2">
        {q.options.map((opt, j) => (
          <button
            key={opt}
            type="button"
            aria-pressed={value === j}
            onClick={() => onChange(j)}
            className={cn(
              'min-h-12 rounded-control border-2 px-4 py-2 text-left text-body transition-colors duration-150',
              value === j ? 'border-primary bg-primary-soft text-primary-ink' : 'border-line bg-surface hover:border-primary',
            )}
          >
            {opt}
          </button>
        ))}
      </div>
    </div>
  );
}

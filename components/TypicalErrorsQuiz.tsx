'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import { CircleCheck, CircleX, WifiOff } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import AudioButton from '@/components/ui/AudioButton';
import FeedbackBanner from '@/components/ui/FeedbackBanner';
import ProgressBar from '@/components/ui/ProgressBar';
import SessionDone from '@/components/ui/SessionDone';
import TypicalErrorExplanation from '@/components/TypicalErrorExplanation';
import ReportButton from '@/components/report/ReportButton';
import { answerTypicalError } from '@/app/actions/interference';
import { track } from '@/lib/analytics-client';
import {
  canPractiseAsSentence, categoryIcon, categoryLabel, isSpoken, pickQuiz, QUIZ_SIZE, quizOptions, quizQuestion, spokenSample, typicalHref, type TypicalError,
} from '@/lib/interference';
import { nowMs } from '@/lib/clock';
import { isBrowserOffline, queuedQuietly, queueProgress } from '@/lib/offline-client';
import { seededRandom } from '@/lib/random';
import { cn } from '@/lib/ui';

/**
 * «Типові помилки українців» (§19): вправа «Яке речення правильне?» — усі категорії або одна.
 * Після відповіді — пояснення з прикладами. Неправильна відповідь додає помилку в «Мої помилки»
 * (її там треба буде скласти з плиток), щоб вона повторилась пізніше.
 */
export default function TypicalErrorsQuiz({
  items,
  category,
  savedIds,
  seed,
}: {
  items: TypicalError[];
  /** Лише ця категорія; null — усі */
  category: string | null;
  savedIds: string[];
  seed: string;
}) {
  const [round, setRound] = useState(0);
  const [index, setIndex] = useState(0);
  const [choice, setChoice] = useState<boolean | null>(null);
  const [correctCount, setCorrectCount] = useState(0);
  const [saved, setSaved] = useState<'saved' | 'queued' | 'failed' | null>(null);
  const [savedNow, setSavedNow] = useState<Set<string>>(() => new Set(savedIds));
  const shownAtRef = useRef(0);
  const sessionStartRef = useRef(0); // ставимо при першій відповіді
  const startedRef = useRef(false);
  useEffect(() => {
    shownAtRef.current = Date.now(); // перше питання показане
  }, []);

  // Новий набір — після «Ще раз» (round); savedNow навмисно не в залежностях,
  // щоб набір не змінювався посеред сесії
  const session = useMemo(
    // seed від сервера: набір і варіанти однакові на сервері й у браузері (інакше помилка React #418)
    () => pickQuiz(items, { category, exclude: savedNow, size: QUIZ_SIZE, random: seededRandom(`${seed}:${category ?? 'all'}:${round}`) }),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [items, category, round, seed],
  );
  const item = session[index];
  const options = useMemo(() => (item ? quizOptions(item, seededRandom(`${seed}:${item.id}:${round}`)) : []), [item, seed, round]);

  const restart = () => {
    setRound((r) => r + 1);
    setIndex(0);
    setChoice(null);
    setSaved(null);
    setCorrectCount(0);
    startedRef.current = false;
  };

  const answer = async (correct: boolean) => {
    if (!item || choice !== null) return;
    if (!startedRef.current) {
      startedRef.current = true;
      sessionStartRef.current = nowMs();
      track('review_started', { count: session.length, source: 'typical_errors' });
    }
    setChoice(correct);
    if (correct) setCorrectCount((c) => c + 1);
    const durationMs = nowMs() - shownAtRef.current;
    const at = new Date();
    const added = () => {
      setSaved('saved');
      setSavedNow((s) => new Set(s).add(item.id));
    };
    // Без мережі чи коли сервер дав збій (офлайн без втрат) — у чергу на телефоні; відправиться сама
    const queue = (silent = false) => {
      if (!queueProgress('srs_rating', { target: 'typical', error_id: item.id, correct, duration_ms: durationMs }, at)) return false;
      if (!correct && canPractiseAsSentence(item)) added();
      if (!silent) setSaved('queued');
      return true;
    };
    if (isBrowserOffline() && queue()) return;
    try {
      const res = await answerTypicalError(item.id, correct, durationMs);
      if (!res.ok) {
        if (!(res.retry && queue(true))) setSaved('failed');
      } else if (res.savedToMistakes) added();
    } catch (error) {
      if (!queue(queuedQuietly(error))) setSaved('failed');
    }
  };

  const next = () => {
    if (index + 1 >= session.length) {
      track('review_completed', {
        count: session.length,
        correct_count: correctCount,
        duration_ms: Date.now() - sessionStartRef.current,
        source: 'typical_errors',
        success: true,
      });
    }
    setIndex((i) => i + 1);
    setChoice(null);
    setSaved(null);
    shownAtRef.current = Date.now();
  };

  // Підсумок
  if (!item) {
    return (
      <div className="flex flex-col gap-4">
        <SessionDone
          correct={correctCount}
          total={session.length}
          actions={
            <>
              <Button block onClick={() => restart()}>
                Ще раз
              </Button>
              <Button block variant="secondary" href={typicalHref('list', category)}>
                До списку помилок
              </Button>
            </>
          }
        >
          Правильно: {correctCount} з {session.length}.
          {correctCount < session.length && ' Помилки, у яких ви помилились, — у «Моїх помилках»: там їх треба буде скласти правильно.'}
        </SessionDone>
      </div>
    );
  }

  const spoken = isSpoken(item.category);
  const audio = spoken ? spokenSample(item) : item.correct_text;

  return (
    <div className="flex flex-col gap-4">
      <div className="flex items-center gap-3">
        <ProgressBar value={index} max={session.length} label="Прогрес вправи" className="flex-1" />
        <span className="font-heading text-label tabular-nums text-ink-muted">
          {index + 1} з {session.length}
        </span>
        <ReportButton
          about={{ target: 'exercise', id: item.id, context: { title: 'Типові помилки', shown: options.map((o) => o.text).join(' / '), answer: item.correct_text } }}
          className="-mr-3"
        />
      </div>

      <div>
        <p className="text-label text-ink-muted">
          <span aria-hidden="true">{categoryIcon(item.category)}</span> {categoryLabel(item.category)}
        </p>
        <h2 className="mt-1 font-heading text-h2">{quizQuestion(item.category)}</h2>
      </div>

      <div className="flex flex-col gap-2" role="group" aria-label="Варіанти відповіді">
        {options.map((o) => {
          const picked = choice !== null;
          return (
            <button
              key={o.text}
              type="button"
              disabled={picked}
              onClick={() => void answer(o.correct)}
              className={cn(
                'flex min-h-14 items-center justify-between gap-3 rounded-control border-2 px-4 py-3 text-left text-body-lg transition-colors duration-150',
                !picked && 'border-line bg-surface hover:border-primary',
                picked && o.correct && 'border-success-line bg-success-soft text-success-ink',
                picked && !o.correct && 'border-danger-line bg-danger-soft text-danger-ink',
              )}
            >
              <span
                lang={spoken ? undefined : 'hr'}
                className={cn('min-w-0 flex-1', picked && !o.correct && 'line-through decoration-danger-line')}
              >
                {o.text}
              </span>
              {picked && o.correct && <CircleCheck className="size-5 shrink-0" aria-label="Правильний варіант" />}
              {picked && !o.correct && <CircleX className="size-5 shrink-0" aria-label="Неправильний варіант" />}
            </button>
          );
        })}
      </div>

      {choice !== null && (
        <>
          <FeedbackBanner kind={choice ? 'exact' : 'wrong'} expected={choice ? undefined : item.correct_text}>
            {audio && <AudioButton text={audio} label={`Прослухати «${audio}»`} className="-my-2 -mr-2" />}
          </FeedbackBanner>
          <Card className="p-4">
            <h3 className="mb-2 font-heading text-h3">{item.title_ua}</h3>
            <TypicalErrorExplanation error={item} />
          </Card>
          {saved === 'saved' && (
            <p className="text-label text-ink-muted" role="status">
              Додано в «Мої помилки» — повторимо пізніше.
            </p>
          )}
          {saved === 'queued' && (
            <p role="status" className="flex items-start gap-2 text-label font-normal text-warning-ink">
              <WifiOff className="mt-0.5 size-4 shrink-0" aria-hidden="true" />
              Відповідь збережемо, щойно з’явиться інтернет.
            </p>
          )}
          {saved === 'failed' && (
            <p className="text-label text-danger-ink" role="status">
              Не вдалося зберегти відповідь. Перевірте інтернет.
            </p>
          )}
          <Button block onClick={next}>
            {index + 1 >= session.length ? 'Завершити' : 'Далі'}
          </Button>
        </>
      )}
    </div>
  );
}

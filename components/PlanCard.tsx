'use client';

import { useEffect, useSyncExternalStore } from 'react';
import Link from 'next/link';
import { ArrowRight, Check } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import TopicIcon from '@/components/ui/TopicIcon';
import { DEFAULT_DAILY_MINUTES, lessonPart, parsePartRecord, parsePracticeDone, partKey, practiceDoneKey, wordsText, type PlanStep } from '@/lib/day-plan';
import { GOAL_SHORT, isGoal, practiceHref } from '@/lib/goal-practice';
import { moduleIcon } from '@/lib/levels';
import { peekLessonPlace, placeKey } from '@/lib/lesson-place';
import { currentUserId } from '@/lib/offline-client';
import { LEARNING_GOALS } from '@/lib/onboarding';
import { onPhoneStorage } from '@/lib/phone-signal';
import { dayKey } from '@/lib/progress';
import { cn } from '@/lib/ui';

type Part = ReturnType<typeof lessonPart>;

/** Записи цього телефона для плану (рядком — щоб React порівнював значення); на сервері й під час гідратації — null. */
function usePhoneValue(keyOf: (userId: string) => string): string | null {
  return useSyncExternalStore(
    onPhoneStorage,
    () => {
      const uid = currentUserId();
      try {
        return uid ? localStorage.getItem(keyOf(uid)) : null;
      } catch {
        return null;
      }
    },
    () => null,
  );
}

/** Місце в уроці й день першої частини — лише на цьому телефоні. */
function useLessonPart(lessonId: string | null, today: string, timeZone: string): Part {
  const places = usePhoneValue(placeKey);
  const record = usePhoneValue(partKey);
  let part: Part = 'none';
  let recorded = false;
  if (lessonId) {
    const at = peekLessonPlace(places, lessonId, Date.parse(`${today}T23:59:59Z`));
    const saved = parsePartRecord(record);
    recorded = saved?.lessonId === lessonId;
    part = lessonPart(lessonId, at && { stage: at.stage, day: dayKey(new Date(at.at), timeZone) }, saved, today);
  }

  // Запам'ятати день першої частини: завтра той самий урок — уже «лишилися вправи», навіть коли його знову відкрили
  useEffect(() => {
    if (part === 'none' || recorded || !lessonId) return;
    const uid = currentUserId();
    if (!uid) return;
    try {
      localStorage.setItem(partKey(uid), JSON.stringify({ lessonId, day: part === 'today' ? today : '' }));
    } catch {
      // сховище недоступне — крок просто лишиться відкритим
    }
  }, [part, recorded, lessonId, today]);

  return part;
}

/**
 * «План на сьогодні» (DESIGN_SYSTEM §7.1): повторення, урок і практика під мету на обрані хвилини. Одна головна
 * кнопка — перший незроблений крок; кожен крок — теж посилання, порядок не нав'язуємо.
 */
export default function PlanCard({
  steps,
  goal,
  dailyMinutes,
  level,
  done,
  total,
  next,
  today,
  timeZone,
  onChangeGoal,
}: {
  steps: PlanStep[];
  goal: string | null;
  dailyMinutes: number | null;
  level: string;
  done: number;
  total: number;
  /** Наступний урок за програмою */
  next: { id: string; title: string } | null;
  today: string;
  timeZone: string;
  onChangeGoal: () => void;
}) {
  const open = steps.find((s) => s.kind === 'lesson' && !s.done);
  const openLesson = open?.kind === 'lesson' ? open : null;
  const part = useLessonPart(openLesson?.lesson.id ?? null, today, timeZone);

  // Практику щойно зробили на цьому телефоні, а подія ще в дорозі
  const phonePractice = parsePracticeDone(usePhoneValue(practiceDoneKey));
  const practiced = phonePractice !== null && dayKey(new Date(phonePractice.at), timeZone) === today;

  const isDone = (s: PlanStep) =>
    s.done || (s === openLesson && s.partial && part === 'today') || (s.kind === 'practice' && practiced && s.practice.key === phonePractice.practice);
  const currentIndex = steps.findIndex((s) => !isDone(s));
  const current = currentIndex >= 0 ? steps[currentIndex] : null;
  const goalInfo = LEARNING_GOALS.find((g) => g.key === goal);
  const goalName = isGoal(goal) ? GOAL_SHORT[goal] : null;

  const href = (s: PlanStep): string =>
    s.kind === 'review' ? '/trainer' : s.kind === 'lesson' ? `/lesson/${s.lesson.id}` : practiceHref(s.practice.key);

  const title = (s: PlanStep): React.ReactNode => {
    if (s.kind === 'review') return `Повторити ${wordsText(s.words)}`;
    if (s.kind === 'lesson') return s.lesson.title;
    return (
      <>
        {goalName}: {s.practice.title}
        {s.practice.question && (
          <>
            {' '}
            «<Hr>{s.practice.question}</Hr>»
          </>
        )}
      </>
    );
  };

  const meta = (s: PlanStep): string => {
    if (s === openLesson && !s.done && part !== 'none') {
      return isDone(s) ? 'перша частина · зроблено' : `~${Math.max(5, Math.round(s.lesson.minutes / 2))} хв · лишилися вправи`;
    }
    if (isDone(s)) return 'зроблено';
    const time = `~${s.minutes} хв`;
    if (s.kind === 'review') return time;
    if (s.kind === 'practice') return s.practice.meta ? `${time} · ${s.practice.meta}` : time;
    return [time, s.ahead && `наперед, заради мети «${goalName}»`, s.lesson.forGoal && `для мети «${goalName}»`, s.partial && 'решта завтра, місце збережеться'].filter(Boolean).join(' · ');
  };

  const icon = (s: PlanStep): React.ReactNode =>
    s.kind === 'review' ? null : s.kind === 'lesson' && !s.ahead ? <TopicIcon level={level} icon={moduleIcon(level, s.lesson.moduleOrder)} /> : goalInfo ? <TopicIcon icon={goalInfo.emoji} /> : null;

  const action = (s: PlanStep): string =>
    s.kind === 'review' ? 'Повторити слова' : s.kind === 'practice' ? 'Почати практику' : s === openLesson && part !== 'none' ? 'Продовжити урок' : 'Почати урок';

  const more = openLesson && part === 'today' ? { id: openLesson.lesson.id, text: 'Ще трохи: завершити урок' } : next && { id: next.id, text: 'Ще трохи: наступний урок' };

  return (
    <Card hero className="flex flex-col gap-4" data-testid="day-plan">
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <h2 className="font-heading text-h2">План на сьогодні</h2>
          <p className="mt-0.5 text-label font-normal text-ink-muted">
            {goalName ? `Мета: ${goalName}` : 'Мети не обрано'} · {dailyMinutes ?? DEFAULT_DAILY_MINUTES} хв на день
          </p>
        </div>
        <Button variant="tertiary" size="sm" onClick={onChangeGoal} className="-mt-1 -mr-3 min-h-11 shrink-0 text-primary-ink" aria-label="Змінити мету">
          Змінити
        </Button>
      </div>

      <ol className="-mx-3 flex flex-col gap-1">
        {steps.map((s, i) => {
          const finished = isDone(s);
          const now = i === currentIndex;
          const emoji = icon(s);
          return (
            <li key={`${s.kind}-${s.kind === 'lesson' ? s.lesson.id : s.kind === 'practice' ? s.practice.key : ''}`}>
              <Link
                href={href(s)}
                aria-current={now ? 'step' : undefined}
                className={cn('flex items-start gap-3 rounded-control p-3 transition-colors duration-150', now ? 'bg-primary-soft' : 'hover:bg-surface-muted')}
              >
                <span
                  aria-hidden="true"
                  className={cn(
                    'flex size-8 shrink-0 items-center justify-center rounded-full text-label font-bold',
                    finished ? 'bg-success text-white' : now ? 'bg-primary text-white' : 'border-2 border-line-strong text-ink-muted',
                  )}
                >
                  {finished ? <Check className="size-[18px]" strokeWidth={3} /> : i + 1}
                </span>
                <span className="min-w-0 flex-1">
                  <span className={cn('block text-body break-words', now ? 'font-bold' : 'font-semibold', finished && 'text-ink-muted')}>{title(s)}</span>
                  <span className="mt-0.5 block text-label font-normal text-ink-muted">{meta(s)}</span>
                </span>
                {emoji && !finished && (
                  <span className="shrink-0 text-2xl leading-8" aria-hidden="true">
                    {emoji}
                  </span>
                )}
              </Link>
            </li>
          );
        })}
      </ol>

      {current ? (
        <>
          <Button href={href(current)} block>
            {action(current)}
            <ArrowRight className="size-5" aria-hidden="true" />
          </Button>
          {(openLesson?.ahead || openLesson?.lesson.forGoal) && next && part === 'none' && !steps.some((s) => s.kind === 'lesson' && s.lesson.id === next.id) && (
            <Button href={`/lesson/${next.id}`} variant="tertiary" block className="-mt-2">
              Краще за програмою: {next.title.split(':')[0].toLowerCase()}
            </Button>
          )}
        </>
      ) : (
        <>
          <div role="status" className="rounded-control border border-success-line bg-success-soft p-4 text-success-ink">
            <p className="font-heading text-h3">
              На сьогодні все! <span aria-hidden="true">🎉</span>
            </p>
            <p className="mt-1 text-label font-normal">{part === 'today' ? 'Завтра — решта уроку.' : 'Завтра чекає новий план.'}</p>
          </div>
          {more && (
            <Button href={`/lesson/${more.id}`} variant="secondary" block>
              {more.text}
            </Button>
          )}
        </>
      )}

      {total > 0 && (
        <p className="text-center text-caption text-ink-subtle">
          Рівень {level} · пройдено {done} з {total} уроків
        </p>
      )}
    </Card>
  );
}

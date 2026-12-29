'use client';

import { useEffect, useRef } from 'react';
import { CircleAlert, CircleCheck, Lightbulb } from 'lucide-react';
import AudioButton from '@/components/ui/AudioButton';
import type { FeedbackKind } from '@/components/ui/FeedbackBanner';
import Hr from '@/components/ui/Hr';
import { isUkrainian, type ExplainedAnswer } from '@/lib/lesson-flow';

const TITLE: Record<FeedbackKind, string> = {
  exact: 'Правильно!',
  diacritics: 'Правильно. Зверніть увагу на літери:',
  typo: 'Майже — одна одруківка. Правильно:',
  wrong: 'Ще ні. Правильно:',
  gave_up: 'Правильна відповідь:',
};

const Mixed = ({ children }: { children: string }) => (isUkrainian(children) ? <>{children}</> : <Hr>{children}</Hr>);

/**
 * Результат одразу під відповіддю людини: правильна пара зеленим, під нею — що означає вибране (якщо помилилися).
 * Головне слово — завжди правильне, щоб запам'яталася саме ця пара.
 */
export default function ExerciseResult({
  kind,
  answer,
  order,
  repeats,
  children,
}: {
  kind: FeedbackKind;
  answer: ExplainedAnswer;
  /** Інший правильний порядок слів, який склала людина: показуємо його, а головний — рядком нижче */
  order?: string;
  repeats: boolean;
  children?: React.ReactNode;
}) {
  const ref = useRef<HTMLDivElement>(null);
  // На малому екрані результат міг опинитися під закріпленою кнопкою
  useEffect(() => {
    void ref.current?.scrollIntoView({ block: 'nearest' }); // нові версії Chrome повертають Promise — ефект його повертати не має
  }, []);
  const { pair, mistake } = answer;
  const right = order ?? answer.right;
  const title = kind === 'wrong' ? <span className="sr-only">{TITLE.wrong}</span> : TITLE[kind];
  const Icon = kind === 'typo' ? CircleAlert : kind === 'gave_up' ? Lightbulb : null;

  return (
    <div ref={ref} role="status" className="flex scroll-mt-20 scroll-mb-40 items-center gap-3 animate-fade-in-up">
      <div className="min-w-0 flex-1">
        <p className={kind === 'typo' ? 'text-label text-warning-ink' : kind === 'gave_up' ? 'text-label text-ink-muted' : 'text-label text-success-ink'}>
          {Icon && <Icon className="mr-1.5 inline size-4 align-[-2px]" aria-hidden="true" />}
          {title}
        </p>
        <p className="flex items-start gap-2 text-body-lg font-semibold break-words text-success-ink">
          <CircleCheck className="mt-1 size-5 shrink-0" aria-hidden="true" />
          <span className="min-w-0">
            <Mixed>{right}</Mixed>
            {pair && <> — {pair}</>}
          </span>
        </p>
        {order && (
          <p className="mt-0.5 text-body break-words text-ink-muted">
            Можна й так: <Hr>{answer.right}</Hr>
          </p>
        )}
        {mistake && (
          <p className="mt-0.5 text-body break-words text-ink-muted">
            {isUkrainian(mistake.from) ? <>«{mistake.from}» — це <Hr>{mistake.to}</Hr></> : <><Hr>{mistake.from}</Hr> — це «{mistake.to}»</>}
          </p>
        )}
        {repeats && <p className="mt-1 text-label font-normal text-ink-muted">Ще раз запитаємо наприкінці.</p>}
        {children}
      </div>
      {!isUkrainian(right) && <AudioButton text={right} className="shrink-0" />}
    </div>
  );
}

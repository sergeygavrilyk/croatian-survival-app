'use client';

import { CircleCheck, Target } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Disclosure from '@/components/ui/Disclosure';
import Mascot from '@/components/ui/Mascot';
import TopicIcon from '@/components/ui/TopicIcon';
import { useStoredMascot } from '@/utils/use-stored-mascot';
import { AREA_ICONS } from '@/components/assessment-icons';
import { AREA_LABELS, AREAS, percent } from '@/lib/assessment';
import type { AssessmentIntro } from '@/lib/assessment-intro';
import { countUk } from '@/lib/format';
import { levelStyle } from '@/lib/levels';
import type { MascotKind } from '@/lib/mascot';
import { cn } from '@/lib/ui';

/**
 * Вступ перевірки рівня (§60, макет 2026-12-15): тема й час, талісман каже, що було минулого разу, 4 навички, мета,
 * одна кнопка (не докінчили — «Продовжити» й «Почати спочатку», як в уроці). Решта правил — під «Докладніше»; мету й «не офіційний сертифікат» видно завжди.
 */
export default function AssessmentIntroView({
  cefr,
  icon,
  topic,
  count,
  minutes,
  passRatio,
  areaMinRatio,
  hasSpeaking,
  intro,
  mascot,
  onStart,
  resume,
}: {
  cefr: string;
  icon: string;
  topic: string | null;
  count: number;
  minutes: number | null;
  passRatio: number;
  areaMinRatio: number;
  hasSpeaking: boolean;
  intro: AssessmentIntro;
  mascot: MascotKind | null;
  onStart: () => void;
  /** Перевірку не докінчили: з якого завдання продовжити */
  resume: { next: number; onResume: () => void } | null;
}) {
  const lv = levelStyle(cefr);
  const stored = useStoredMascot();
  const bubble = {
    first: { box: cn(lv.line, lv.soft), ink: lv.ink, label: null, text: 'Перевіримо, що ви вже вмієте?' },
    retry: {
      box: 'border-warning-line bg-warning-soft',
      ink: 'text-warning-ink',
      label: intro.kind === 'retry' ? `Минулого разу · ${intro.lastPct}\u00a0%` : null,
      text: intro.kind === 'retry' ? intro.note : '',
    },
    passed: {
      box: 'border-success-line bg-success-soft',
      ink: 'text-success-ink',
      label: intro.kind === 'passed' ? `Уже пройдено · ${intro.bestPct}\u00a0%` : null,
      text: intro.kind === 'passed' && intro.bestPct >= 100 ? 'Можна пройти ще раз, щоб не забути' : 'Хочете краще? Цей результат не зникне',
    },
  }[intro.kind];

  return (
    <main className="mx-auto flex max-w-md flex-col gap-4 px-4 py-6 md:max-w-2xl md:px-5">
      <Card hero className="flex flex-col gap-4 animate-fade-in-up">
        <div className="flex items-center gap-3">
          <span
            aria-hidden="true"
            className={cn('flex size-14 shrink-0 items-center justify-center rounded-card text-3xl leading-none', lv.soft)}
          >
            <TopicIcon level={cefr} icon={icon} />
          </span>
          <div className="min-w-0 flex-1">
            {topic && <h2 className="font-heading text-h2 break-words">{topic}</h2>}
            <p className="text-label font-normal text-ink-muted">
              {countUk(count, ['завдання', 'завдання', 'завдань'])}
              {minutes ? ` · ~${minutes} хв` : ''}
            </p>
          </div>
        </div>

        <div className="flex items-end gap-1.5" data-testid="assessment-intro" data-kind={intro.kind}>
          <Mascot kind={mascot ?? stored} size={80} hello />
          <div className={cn('mb-3 min-w-0 flex-1 rounded-2xl rounded-bl-sm border px-3.5 py-3', bubble.box)}>
            {bubble.label && <p className={cn('text-label', bubble.ink)}>{bubble.label}</p>}
            <p className="text-body font-semibold">{bubble.text}</p>
          </div>
        </div>

        <ul className="grid grid-cols-[repeat(auto-fit,minmax(8.25rem,1fr))] gap-2" aria-label="Що перевіряємо">
          {AREAS.map((a) => {
            const Icon = AREA_ICONS[a];
            const last = intro.kind === 'retry' ? intro.areas[a] : undefined;
            const weak = last?.ok === false;
            return (
              <li key={a} className={cn('flex min-h-14 items-center gap-2 rounded-card px-3 py-2', weak ? 'bg-warning-soft' : 'bg-surface-muted')}>
                <Icon className={cn('size-5 shrink-0', weak ? 'text-warning-ink' : lv.ink)} aria-hidden="true" />
                <span className="min-w-0 flex-1">
                  <span className="block text-label break-words">{AREA_LABELS[a].title}</span>
                  {last && (
                    <span className={cn('flex flex-wrap items-center gap-x-1 text-caption', weak ? 'text-warning-ink' : 'text-success-ink')}>
                      {`${last.correct} з ${last.total}${weak ? `, треба ${last.needed}` : ''}`}
                      {!weak && <CircleCheck className="size-3.5" aria-label="достатньо" />}
                    </span>
                  )}
                </span>
              </li>
            );
          })}
        </ul>

        <p className="flex items-start gap-2 text-label font-normal">
          <Target className={cn('mt-0.5 size-4 shrink-0', lv.ink)} aria-hidden="true" />
          {`Мета: ${percent(passRatio)}\u00a0% загалом і хоча б ${percent(areaMinRatio)}\u00a0% у кожній навичці`}
        </p>
      </Card>

      {resume ? (
        <div className="flex flex-col gap-2">
          <p className="text-center text-label font-normal text-ink-muted">
            Ви зупинилися на завданні {resume.next} з {count}
          </p>
          <Button block onClick={resume.onResume}>
            Продовжити
          </Button>
          <Button block variant="tertiary" onClick={onStart}>
            Почати спочатку
          </Button>
        </div>
      ) : (
        <Button block onClick={onStart}>
          {intro.kind === 'first' ? 'Почати' : 'Пройти ще раз'}
        </Button>
      )}

      <Disclosure className="rounded-card border border-line bg-surface px-4">
        <ul className="flex list-disc flex-col gap-1 pl-5">
          <li>Правильні відповіді покажемо наприкінці.</li>
          <li>Закрили сторінку — продовжити можна протягом доби на цьому самому пристрої.</li>
          {hasSpeaking && <li>Завдання «вголос» можна пропустити — у бал вони не підуть.</li>}
          <li>Уроки відкриті за будь-якого результату.</li>
          {AREAS.map((a) => (
            <li key={a}>
              «{AREA_LABELS[a].title}» — {AREA_LABELS[a].hint}.
            </li>
          ))}
        </ul>
      </Disclosure>
      <p className="text-center text-caption text-ink-subtle">Це оцінка застосунку, а не офіційний сертифікат.</p>
    </main>
  );
}

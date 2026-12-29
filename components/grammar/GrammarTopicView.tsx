'use client';

import { useEffect, useState, useTransition } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { Check, ChevronRight, Dumbbell, Play, Puzzle } from 'lucide-react';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import EmptyState from '@/components/ui/EmptyState';
import ErrorState from '@/components/ui/ErrorState';
import Hr from '@/components/ui/Hr';
import PageHeader from '@/components/ui/PageHeader';
import TypicalErrorCard from '@/components/TypicalErrorCard';
import GrammarPractice from '@/components/grammar/GrammarPractice';
import ReportButton from '@/components/report/ReportButton';
import { exercisesWord, grammarLevelHref, lessonsLocative } from '@/lib/grammar';
import type { TopicPageData } from '@/lib/grammar-repo-supabase';
import { levelStyle } from '@/lib/levels';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';

/**
 * Екран теми граматики (DESIGN_SYSTEM §7.9): правила → типові помилки → уроки з темою;
 * знизу — «Потренувати тему» (вправи на речення з уроків теми, ті самі, що в уроках). Комп'ютер (від 1120 px): зміст теми
 * й «Потренувати» — праворуч від правил.
 */
export default function GrammarTopicView({ data, failed }: { data: TopicPageData | null; failed: boolean }) {
  const router = useRouter();
  const [, startRetry] = useTransition();
  const [practiceRun, setPracticeRun] = useState(0);
  const [practicing, setPracticing] = useState(false);

  if (!data) {
    return (
      <div className="min-h-screen">
        <PageHeader title="Граматика" backHref="/lessons/grammar" />
        <main className="mx-auto max-w-2xl px-5 pt-4">
          {failed ? (
            <ErrorState
              text="Не вдалося завантажити тему. Перевірте інтернет і спробуйте ще раз."
              onRetry={() => startRetry(() => router.refresh())}
            />
          ) : (
            <EmptyState
              icon={<Puzzle className="size-6" aria-hidden="true" />}
              title="Тему не знайдено"
              text="Можливо, її ще не опубліковано. Усі теми — у розділі «Граматика рівня»."
              action={<Button href="/lessons/grammar">До граматики</Button>}
            />
          )}
        </main>
      </div>
    );
  }

  const { topic, lessons, pitfalls, exercises, done } = data;
  const level = topic.cefr || 'A0';
  const lv = levelStyle(level);
  const backHref = grammarLevelHref(level);

  if (practicing) {
    return (
      <div className="min-h-screen">
        <PageHeader title={topic.title_ua} closeMode backLabel="Закрити тренування" onBack={() => setPracticing(false)} />
        <main className="mx-auto max-w-2xl px-5 pt-4 pb-10">
          <GrammarPractice
            key={practiceRun}
            exercises={exercises}
            level={level}
            source="grammar_topic"
            topicId={topic.id}
            doneTitle="Тему потреновано!"
            doneActions={
              <>
                <Button block onClick={() => setPracticing(false)}>
                  До теми
                </Button>
                <Button block variant="secondary" onClick={() => setPracticeRun((n) => n + 1)}>
                  Ще раз
                </Button>
                <Button block variant="tertiary" href={backHref}>
                  Усі теми {level}
                </Button>
              </>
            }
          />
        </main>
      </div>
    );
  }

  const train =
    exercises.length > 0 ? (
      <Button block onClick={() => setPracticing(true)}>
        <Dumbbell className="size-5" aria-hidden="true" />
        Потренувати тему · {exercisesWord(exercises.length)}
      </Button>
    ) : (
      <p className="py-2 text-center text-label font-normal text-ink-muted">Окремих вправ на цю тему поки немає — тренуйте її в уроках.</p>
    );
  const firstModule = lessons.find((l) => l.moduleCode)?.moduleCode ?? null;

  return (
    <div className="min-h-screen pb-40 wide:pb-10">
      <PageHeader
        title={topic.title_ua}
        wrapTitle
        backHref={backHref}
        wide
        action={
          <ReportButton
            about={{ target: 'grammar', id: topic.id, context: { title: topic.title_ua }, items: topic.rules.map((r) => ({ id: r.id, label: r.title_ua })) }}
          />
        }
      />
      <main
        className={cn(
          'mx-auto max-w-2xl px-5 pt-4 wide:grid wide:grid-cols-[minmax(0,1fr)_19.5rem] wide:items-start wide:gap-6 wide:pt-6',
          WIDE_CONTAINER,
        )}
      >
        <div className="flex min-w-0 flex-col gap-4">
          <div className="flex flex-wrap gap-2">
            <span className={cn('rounded-full px-2.5 py-0.5 text-caption font-semibold', lv.soft, lv.ink)}>
              {firstModule ? `Модуль ${firstModule}` : level}
              {lessons.length > 0 && ` · у ${lessonsLocative(lessons.length)}`}
            </span>
            {done && (
              <span className="inline-flex items-center gap-1 rounded-full bg-success-soft px-2.5 py-0.5 text-caption font-semibold text-success-ink">
                <Check className="size-3.5" strokeWidth={3} aria-hidden="true" />
                Пройдено
              </span>
            )}
          </div>
          <div>
            {topic.title_hr && (
              <Hr as="p" className={cn('text-body-lg font-semibold', lv.ink)}>
                {topic.title_hr}
              </Hr>
            )}
            {topic.description && <p className="mt-1 text-body text-ink-muted">{topic.description}</p>}
          </div>
          {topic.rules.length > 1 && (
            <nav aria-label="Правила теми" className="flex flex-wrap gap-2 wide:hidden">
              {topic.rules.map((r, i) => (
                <a
                  key={r.id}
                  href={`#rule-${i + 1}`}
                  aria-label={`Правило ${i + 1}: ${r.title_ua}`}
                  className="flex size-11 items-center justify-center rounded-control border border-line bg-surface font-heading text-label text-ink hover:bg-surface-muted"
                >
                  {i + 1}
                </a>
              ))}
            </nav>
          )}
          {topic.rules.length === 0 && <p className="text-body text-ink-muted">Правила цієї теми ще готуються.</p>}
          {topic.rules.map((rule, i) => (
            <Card key={rule.id} id={`rule-${i + 1}`} className={cn('flex scroll-mt-24 flex-col gap-3 border-t-4', lv.line)}>
              <h2 className={cn('text-label', lv.ink)}>
                {i + 1}. {rule.title_ua}
              </h2>
              <p className="text-body">{rule.explanation_ua}</p>
              {rule.pattern_hr && (
                <Hr as="p" className={cn('rounded-control px-3 py-2 text-center font-heading text-body', lv.soft)}>
                  {rule.pattern_hr}
                </Hr>
              )}
              {rule.examples.length > 0 && (
                <ul className="flex flex-col gap-1">
                  {rule.examples.map((ex, j) => (
                    <li key={j} className="flex items-center gap-2">
                      <div className="min-w-0 flex-1">
                        <Hr as="p" className="text-body font-semibold">
                          {ex.hr}
                        </Hr>
                        <p className="text-label font-normal text-ink-muted">{ex.ua}</p>
                      </div>
                      <AudioButton text={ex.hr} label={`Прослухати «${ex.hr}»`} />
                    </li>
                  ))}
                </ul>
              )}
            </Card>
          ))}

          {pitfalls.map((e) => (
            <TypicalErrorCard key={e.code} error={e} />
          ))}

          {lessons.length > 0 && (
            <section aria-labelledby="topic-lessons" className="flex flex-col gap-2">
              <h2 id="topic-lessons" className="font-heading text-h3">
                Уроки з цією темою
              </h2>
              <ul className="flex flex-col gap-2">
                {lessons.map((l) => (
                  <li key={l.id}>
                    <Link
                      href={`/lesson/${l.id}`}
                      aria-label={l.done ? `${l.title_ua} — пройдено` : l.title_ua}
                      className={cn(
                        'flex min-h-14 items-center gap-3 rounded-control border px-4 py-3 transition-colors duration-150 active:scale-[0.98]',
                        l.done ? 'border-success-line bg-success-soft hover:bg-success-soft/70' : 'border-line bg-surface hover:bg-surface-muted',
                      )}
                    >
                      <span
                        aria-hidden="true"
                        className={cn('flex size-9 shrink-0 items-center justify-center rounded-full', l.done ? 'bg-success text-white' : cn(lv.soft, lv.ink))}
                      >
                        {l.done ? <Check className="size-5" strokeWidth={3} /> : <Play className="size-4 translate-x-px fill-current" />}
                      </span>
                      <span className="min-w-0 flex-1">
                        <span className="block text-body font-semibold text-ink">{l.title_ua}</span>
                        <span className="block text-label font-normal text-ink-muted">
                          {l.moduleCode && `Модуль ${l.moduleCode}`}
                          {l.moduleCode && l.title_hr && ' · '}
                          {l.title_hr && <Hr>{l.title_hr}</Hr>}
                        </span>
                      </span>
                      <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
                    </Link>
                  </li>
                ))}
              </ul>
            </section>
          )}
        </div>

        <Card className="hidden flex-col gap-4 p-4 wide:sticky wide:top-24 wide:flex">
          {topic.rules.length > 1 && <Contents rules={topic.rules} />}
          {train}
        </Card>
      </main>

      <div className="fixed inset-x-0 bottom-0 z-30 border-t border-line bg-surface px-5 pt-3 pb-[calc(1rem+env(safe-area-inset-bottom))] wide:hidden">
        <div className="mx-auto max-w-2xl md:px-5">{train}</div>
      </div>
    </div>
  );
}

/** Зміст теми поруч із правилами: правило, яке зараз читають, виділено. */
function Contents({ rules }: { rules: TopicPageData['topic']['rules'] }) {
  const [current, setCurrent] = useState(0);
  useEffect(() => {
    // правило стає поточним, коли його картка перетинає верхню третину екрана
    const seen = new IntersectionObserver(
      (entries) => entries.forEach((e) => e.isIntersecting && setCurrent(Number(e.target.id.slice(5)) - 1)),
      { rootMargin: '-15% 0px -70% 0px' },
    );
    document.querySelectorAll('[id^="rule-"]').forEach((el) => seen.observe(el));
    return () => seen.disconnect();
  }, [rules]);
  return (
    <nav aria-labelledby="topic-contents">
      <h2 id="topic-contents" className="text-label">
        У цій темі
      </h2>
      <ol className="mt-2 flex flex-col gap-1">
        {rules.map((r, i) => (
          <li key={r.id}>
            <a
              href={`#rule-${i + 1}`}
              aria-current={i === current ? 'location' : undefined}
              className={cn(
                'flex min-h-11 items-center rounded-control px-3 py-2 text-body transition-colors duration-150',
                i === current ? 'bg-primary-soft font-semibold text-primary-ink' : 'text-ink-muted hover:bg-surface-muted',
              )}
            >
              {i + 1}. {r.title_ua}
            </a>
          </li>
        ))}
      </ol>
    </nav>
  );
}

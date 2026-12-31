'use client';

import { Suspense, useState } from 'react';
import { lazyOr } from '@/components/lazy-or';
import ScreenUnavailable from '@/components/lesson/ScreenUnavailable';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import PageHeader from '@/components/ui/PageHeader';
import { EXERCISE_SAMPLES } from '@/lib/exercise-samples';

const LessonExercise = lazyOr(() => import('@/components/lesson/LessonExercise'), ScreenUnavailable);

const NAMES: Record<string, string> = { change_form: '🔤 Змініть форму слова', fix_error: '🔎 Виправте помилку', listening_dialogue: '🎧 Довге слухання', letter: '✍️ Лист по кроках' };
const OUTCOME = { correct: 'зараховано', wrong: 'не зараховано', skipped: 'пропущено' } as const;

/** Зразки вправ: список → вправа, як в уроці. Нічого не зберігається. */
export default function ExerciseSamplesView() {
  const [open, setOpen] = useState<number | null>(null);
  const [last, setLast] = useState<string | null>(null);
  const sample = open === null ? null : EXERCISE_SAMPLES[open];

  const show = (index: number | null) => {
    setOpen(index);
    window.scrollTo({ top: 0 });
  };

  return (
    <>
      <PageHeader title={sample ? NAMES[sample.exercise_type] : 'Зразки вправ'} {...(sample ? { onBack: () => show(null) } : { backHref: '/profile' })} />
      <main className="mx-auto flex min-h-screen w-full max-w-md flex-col gap-4 px-4 py-6 md:max-w-2xl md:px-5">
        {sample ? (
          <Suspense fallback={<div className="h-64 rounded-card bg-surface-muted" aria-busy="true" />}>
            <LessonExercise
              key={sample.id}
              exercise={sample}
              retry={false}
              onNext={(outcome) => {
                setLast(`${NAMES[sample.exercise_type]}: ${OUTCOME[outcome]}`);
                show(null);
              }}
            />
          </Suspense>
        ) : (
          <>
            <p className="text-body text-ink-muted">Нові види вправ. Відповіді тут не зберігаються.</p>
            {last && <p role="status" className="rounded-card bg-surface-muted px-4 py-3 text-body">{last}</p>}
            {EXERCISE_SAMPLES.map((s, i) => (
              <Card key={s.id} className="flex flex-col gap-3">
                <div>
                  <h2 className="text-label text-ink-muted">{NAMES[s.exercise_type]}</h2>
                  <p className="text-body-lg" lang={s.exercise_type === 'fix_error' || s.exercise_type === 'change_form' ? 'hr' : undefined}>{s.question_text}</p>
                </div>
                <Button variant="secondary" block onClick={() => show(i)}>Спробувати</Button>
              </Card>
            ))}
          </>
        )}
      </main>
    </>
  );
}

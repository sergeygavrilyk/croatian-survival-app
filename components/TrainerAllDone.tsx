'use client';

import { useEffect, useState } from 'react';
import { ArrowRight, Repeat } from 'lucide-react';
import { countUk } from '@/lib/format';
import { MASCOT_SCENES } from '@/lib/mascot';
import { createClient } from '@/utils/supabase/client';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import EmptyState from '@/components/ui/EmptyState';
import MascotScene from '@/components/ui/MascotScene';

export interface AllDone {
  /** Скільки слів ще чекає сьогодні на інших рівнях чи в іншому режимі */
  elsewhere: number;
  /** Скільки слів чекатиме завтра */
  tomorrow: number;
}

const words = (n: number) => countUk(n, ['слово', 'слова', 'слів']);

/**
 * Слів на сьогодні більше немає (рішення власника 2026-12-23): далматинець спить, «Vidimo se sutra!», скільки слів завтра;
 * головна дія — «Новий урок», повторити наперед — за бажанням. Якщо слова чекають на інших рівнях — спершу вони.
 */
export default function TrainerAllDone({
  elsewhere,
  tomorrow,
  correct,
  total,
  onAhead,
  onShowRest,
}: AllDone & {
  /** Підсумок сесії, якщо екран — одразу після неї */
  correct?: number;
  total?: number;
  onAhead: () => void;
  onShowRest: () => void;
}) {
  // Наступний урок шукаємо, коли екран уже видно; доки шукаємо чи без мережі — сторінка «Уроки»
  const [lessonId, setLessonId] = useState<string | null>(null);
  useEffect(() => {
    if (elsewhere > 0) return;
    let cancelled = false;
    void import('@/lib/next-lesson-repo-supabase')
      .then(({ loadNextLessonId }) => loadNextLessonId(createClient()))
      .then((id) => {
        if (!cancelled) setLessonId(id);
      })
      .catch(() => undefined);
    return () => {
      cancelled = true;
    };
  }, [elsewhere]);

  const score = total ? `Знаєте ${correct} з ${countUk(total, ['слова', 'слів', 'слів'])}. ` : '';

  if (elsewhere > 0) {
    return (
      <EmptyState
        icon={<Repeat className="size-6" aria-hidden="true" />}
        title="Тут усе повторено"
        text={`${score}Сьогодні ще чекає повторення: ${words(elsewhere)}.`}
        action={<Button onClick={onShowRest}>Повторити решту</Button>}
      />
    );
  }
  return (
    <EmptyState
      className="animate-fade-in-up pt-4"
      art={<MascotScene scene="all-done" audio={<AudioButton text={MASCOT_SCENES['all-done'].hr} />} />}
      title="На сьогодні все"
      text={`${score}${tomorrow > 0 ? `Завтра повторимо ${words(tomorrow)}.` : 'Завтра повторень немає — саме час для нового уроку.'}`}
      action={
        <div className="flex w-72 max-w-full flex-col gap-2">
          <Button href={lessonId ? `/lesson/${lessonId}` : '/lessons'} block>
            Новий урок
            <ArrowRight className="size-5" aria-hidden="true" />
          </Button>
          <Button variant="secondary" onClick={onAhead} block>
            <Repeat className="size-5" aria-hidden="true" />
            Повторити наперед
          </Button>
        </div>
      }
    />
  );
}

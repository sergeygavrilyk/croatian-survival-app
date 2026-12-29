'use client';

import { useState, useTransition } from 'react';
import { useRouter } from 'next/navigation';
import { Check, ChevronRight } from 'lucide-react';
import { setMainGoal } from '@/app/actions/goals';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import TopicIcon from '@/components/ui/TopicIcon';
import { LEARNING_GOALS } from '@/lib/onboarding';
import { cn } from '@/lib/ui';

/**
 * Вибір головної мети на «Сьогодні»: раз — тим, хто обрав кілька цілей ще до появи плану (`asking`),
 * далі — за кнопкою «Змінити». Нові цілі й хвилини — у «Профіль» → «Навчання».
 */
export default function GoalPicker({ goals, asking, onDone }: { goals: readonly string[]; asking: boolean; onDone?: () => void }) {
  const router = useRouter();
  const [saving, setSaving] = useState<string | null>(null);
  const [refreshing, startRefresh] = useTransition();
  const [error, setError] = useState<string | null>(null);
  const busy = saving !== null || refreshing;

  const choose = async (goal: string) => {
    if (busy) return;
    setSaving(goal);
    setError(null);
    try {
      const res = await setMainGoal(goal);
      if (res.ok) {
        startRefresh(() => router.refresh());
        onDone?.();
      } else setError(res.error);
    } catch {
      setError('Немає зв’язку. Перевірте інтернет і спробуйте ще раз.');
    } finally {
      setSaving(null);
    }
  };

  return (
    <Card hero className="flex flex-col gap-4" data-testid="goal-picker">
      <div>
        <h2 className="font-heading text-h2">Яка мета зараз головна?</h2>
        <p className="mt-1 text-body text-ink-muted">Від неї залежить практика в плані. Змінити можна будь-коли.</p>
      </div>
      <ul className="flex flex-col gap-2">
        {goals.map((key, i) => {
          const goal = LEARNING_GOALS.find((g) => g.key === key);
          if (!goal) return null;
          const current = !asking && i === 0;
          return (
            <li key={key}>
              <button
                type="button"
                disabled={busy}
                aria-busy={saving === key || undefined}
                aria-current={current || undefined}
                onClick={() => (current ? onDone?.() : void choose(key))}
                className={cn(
                  'flex min-h-12 w-full items-center gap-3 rounded-control border px-4 py-2.5 text-left text-body font-semibold transition-colors duration-150 active:scale-[0.98] disabled:opacity-60',
                  current ? 'border-primary bg-primary-soft' : 'border-line bg-surface hover:border-primary/40',
                )}
              >
                <span className="text-xl leading-none" aria-hidden="true">
                  <TopicIcon icon={goal.emoji} />
                </span>
                <span className="min-w-0 flex-1">{goal.label}</span>
                {current ? (
                  <Check className="size-5 shrink-0 text-primary-ink" aria-label="зараз головна" />
                ) : (
                  <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
                )}
              </button>
            </li>
          );
        })}
      </ul>
      {error && (
        <p role="alert" className="rounded-control border border-danger-line bg-danger-soft p-3 text-body text-danger-ink">
          {error}
        </p>
      )}
      {!asking && (
        <div className="flex flex-col gap-1">
          <Button href="/profile#learning" variant="tertiary" block>
            Інші цілі й хвилини на день
          </Button>
          <Button variant="tertiary" onClick={onDone} block>
            Закрити
          </Button>
        </div>
      )}
    </Card>
  );
}

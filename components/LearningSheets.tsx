'use client';

import { useState } from 'react';
import { setDailyGoal, setGoals, setLevel } from '@/app/actions/learning-settings';
import Button from '@/components/ui/Button';
import ChoiceButton from '@/components/ui/ChoiceButton';
import LevelBadge from '@/components/ui/LevelBadge';
import Sheet from '@/components/ui/Sheet';
import { levelStyle } from '@/lib/levels';
import { DAILY_GOALS, LEARNING_GOALS } from '@/lib/onboarding';

/**
 * «Профіль» → «Навчання»: кожен рядок має свою панель і зберігає лише своє (UI-012, 2026-12-23).
 * Раніше всі три рядки вели в повний онбординг, де зміна зберігалась аж наприкінці й лише разом з рівнем.
 */
interface SheetProps<T> {
  onSaved: (patch: T) => void;
  onClose: () => void;
}

type Result = { ok: true } | { ok: false; error: string };

/** Збереження панелі: очікування, помилка, без повторного натискання. */
function useSaving() {
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const save = async (action: () => Promise<Result>, done: () => void) => {
    if (saving) return;
    setSaving(true);
    setError(null);
    try {
      const res = await action();
      if (res.ok) return done();
      setError(res.error);
    } catch {
      setError('Немає зв’язку. Перевірте інтернет і спробуйте ще раз.');
    }
    setSaving(false);
  };
  return { saving, error, save };
}

function SaveError({ text }: { text: string | null }) {
  return text ? (
    <p role="alert" className="rounded-control border border-danger-line bg-danger-soft p-3 text-body text-danger-ink">
      {text}
    </p>
  ) : null;
}

export function LevelSheet({
  level,
  levels,
  test,
  onSaved,
  onClose,
}: SheetProps<{ currentLevel: string }> & {
  level: string | null;
  /** Рівні з опублікованими уроками */
  levels: string[];
  /** «Тест рівня 12.12.2026: A1, …»; null — ще не проходили */
  test: string | null;
}) {
  const [value, setValue] = useState(level);
  const { saving, error, save } = useSaving();
  return (
    <Sheet title="Рівень" onClose={onClose}>
      <p className="text-body text-ink-muted">З якого рівня продовжуємо? Пройдені уроки й слова не зміняться.</p>
      <div role="radiogroup" aria-label="Рівень" className="flex flex-col gap-2">
        {levels.map((l) => (
          <ChoiceButton key={l} selected={value === l} onClick={() => setValue(l)} label={levelStyle(l).name} badge={<LevelBadge level={l} />} />
        ))}
      </div>
      <div className="flex items-center gap-3 border-t border-line pt-4">
        <p className="min-w-0 flex-1 text-label font-normal text-ink-muted">{test ?? 'Не знаєте свого рівня? Тест — 5–10 хвилин.'}</p>
        <Button href="/onboarding?test=1" variant="secondary" className="shrink-0">
          {test ? 'Пройти ще раз' : 'Пройти тест'}
        </Button>
      </div>
      <SaveError text={error} />
      <Button
        block
        loading={saving}
        disabled={!value}
        onClick={() => value && (value === level ? onClose() : void save(() => setLevel(value), () => onSaved({ currentLevel: value })))}
      >
        Зберегти
      </Button>
    </Sheet>
  );
}

export function MinutesSheet({ minutes, onSaved, onClose }: SheetProps<{ dailyGoalMinutes: number }> & { minutes: number | null }) {
  const [value, setValue] = useState(minutes);
  const { saving, error, save } = useSaving();
  return (
    <Sheet title="Щоденна ціль" onClose={onClose}>
      <p className="text-body text-ink-muted">Скільки часу на день плануєте вчитися?</p>
      <div role="radiogroup" aria-label="Щоденна ціль" className="flex flex-col gap-2">
        {DAILY_GOALS.map((d) => (
          <ChoiceButton key={d.minutes} selected={value === d.minutes} onClick={() => setValue(d.minutes)} label={d.label} hint={d.hint} />
        ))}
      </div>
      <SaveError text={error} />
      <Button
        block
        loading={saving}
        disabled={value === null}
        onClick={() => value !== null && (value === minutes ? onClose() : void save(() => setDailyGoal(value), () => onSaved({ dailyGoalMinutes: value })))}
      >
        Зберегти
      </Button>
    </Sheet>
  );
}

/** Цілі → «Що зараз найважливіше?» (лише коли їх кілька; окремий крок — рішення власника 2026-12-22). */
export function GoalsSheet({ goals: initial, onSaved, onClose }: SheetProps<{ goals: string[] }> & { goals: string[] }) {
  const [goals, setChosen] = useState(initial);
  const [main, setMain] = useState<string | null>(initial[0] ?? null);
  const [step, setStep] = useState<'goals' | 'main'>('goals');
  const { saving, error, save } = useSaving();
  const mainGoal = goals.length === 1 ? goals[0] : main && goals.includes(main) ? main : null;

  const submit = () => {
    if (!mainGoal) return;
    void save(
      () => setGoals(goals, mainGoal),
      () => onSaved({ goals: [mainGoal, ...goals.filter((g) => g !== mainGoal)] }),
    );
  };

  if (step === 'main') {
    return (
      <Sheet title="Що зараз найважливіше?" onClose={onClose}>
        <p className="text-body text-ink-muted">З цього почнемо практику, решту цілей не забудемо.</p>
        <div role="radiogroup" aria-label="Головна мета" className="flex flex-col gap-2">
          {LEARNING_GOALS.filter((g) => goals.includes(g.key)).map((g) => (
            <ChoiceButton key={g.key} selected={mainGoal === g.key} onClick={() => setMain(g.key)} label={g.label} emoji={g.emoji} />
          ))}
        </div>
        <SaveError text={error} />
        <div className="flex flex-col gap-2">
          <Button block loading={saving} disabled={!mainGoal} onClick={submit}>
            Зберегти
          </Button>
          <Button block variant="tertiary" disabled={saving} onClick={() => setStep('goals')}>
            Назад до цілей
          </Button>
        </div>
      </Sheet>
    );
  }
  return (
    <Sheet title="Мета" onClose={onClose}>
      <p className="text-body text-ink-muted">Можна обрати кілька: від цілей залежить план на день.</p>
      <div role="group" aria-label="Мета навчання" className="flex flex-col gap-2">
        {LEARNING_GOALS.map((g) => (
          <ChoiceButton
            key={g.key}
            multi
            selected={goals.includes(g.key)}
            onClick={() => setChosen((v) => (v.includes(g.key) ? v.filter((x) => x !== g.key) : [...v, g.key]))}
            label={g.label}
            emoji={g.emoji}
          />
        ))}
      </div>
      <SaveError text={error} />
      <Button block loading={saving} disabled={goals.length === 0} onClick={() => (goals.length > 1 ? setStep('main') : submit())}>
        {goals.length > 1 ? 'Далі' : 'Зберегти'}
      </Button>
    </Sheet>
  );
}

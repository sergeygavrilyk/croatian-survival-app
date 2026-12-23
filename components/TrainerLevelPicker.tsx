'use client';

import { useState } from 'react';
import { Check, ChevronDown } from 'lucide-react';
import { levelStyle } from '@/lib/levels';
import { DECK_LEVEL_ALL, type LevelDue } from '@/lib/trainer-deck';
import { cn } from '@/lib/ui';
import LevelBadge from '@/components/ui/LevelBadge';
import Sheet from '@/components/ui/Sheet';

/** Рівень слів у тренажері: кнопка поруч з лічильником → панель лише з рівнями, де людина вже має слова (UI-008). */
export default function TrainerLevelPicker({ value, levels, onChange }: { value: string; levels: readonly LevelDue[]; onChange: (level: string) => void }) {
  const [open, setOpen] = useState(false);
  // Обирати немає з чого (усі слова одного рівня) — без кнопки
  if (levels.length < 2 && value === DECK_LEVEL_ALL) return null;
  const options = [{ level: DECK_LEVEL_ALL, due: levels.reduce((sum, l) => sum + l.due, 0) }, ...levels];
  const pick = (level: string) => {
    setOpen(false);
    onChange(level);
  };
  return (
    <>
      <button
        type="button"
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-label={value === DECK_LEVEL_ALL ? 'Рівень слів: усі рівні' : `Рівень слів: ${value}`}
        onClick={() => setOpen(true)}
        className="flex min-h-11 shrink-0 items-center gap-2 rounded-control border border-line bg-surface px-3 text-label transition-colors duration-150 hover:bg-surface-muted"
      >
        {value === DECK_LEVEL_ALL ? 'Усі рівні' : `Рівень ${value}`}
        <ChevronDown className="size-4" aria-hidden="true" />
      </button>
      {open && (
        <Sheet title="Рівень слів" onClose={() => setOpen(false)}>
          <ul className="flex flex-col gap-2">
            {options.map(({ level, due }) => {
              const active = level === value;
              return (
                <li key={level}>
                  <button
                    type="button"
                    aria-pressed={active}
                    onClick={() => pick(level)}
                    className={cn(
                      'flex min-h-14 w-full items-center gap-3 rounded-control border px-4 text-left transition-colors duration-150 hover:bg-surface-muted',
                      active ? 'border-primary ring-1 ring-primary' : 'border-line',
                    )}
                  >
                    {level !== DECK_LEVEL_ALL && <LevelBadge level={level} />}
                    <span className="flex-1 text-body font-semibold">{level === DECK_LEVEL_ALL ? 'Усі рівні' : levelStyle(level).name}</span>
                    <span className="text-label font-normal text-ink-muted">{due > 0 ? `${due} на сьогодні` : 'повторено'}</span>
                    {active && <Check className="size-5 text-primary-ink" strokeWidth={3} aria-hidden="true" />}
                  </button>
                </li>
              );
            })}
          </ul>
        </Sheet>
      )}
    </>
  );
}

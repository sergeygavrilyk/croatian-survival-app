import { Check } from 'lucide-react';
import TopicIcon from './TopicIcon';
import { cn } from '@/lib/ui';

/** Варіант вибору рядком: один (`radio`) або кілька (`multi`). Онбординг і панелі «Профілю» (docs/DESIGN_SYSTEM.md §8). */
export default function ChoiceButton({
  selected,
  onClick,
  label,
  hint,
  emoji,
  badge,
  multi,
}: {
  selected: boolean;
  onClick: () => void;
  label: string;
  hint?: string;
  /** Знак варіанта (мета навчання) */
  emoji?: string;
  /** Бейдж справа (рівень) */
  badge?: React.ReactNode;
  multi?: boolean;
}) {
  return (
    <button
      type="button"
      role={multi ? undefined : 'radio'}
      aria-pressed={multi ? selected : undefined}
      aria-checked={multi ? undefined : selected}
      onClick={onClick}
      className={cn(
        'flex min-h-14 w-full items-center gap-3 rounded-card border px-4 py-3 text-left transition-colors duration-150 active:scale-[0.98]',
        selected ? 'border-primary bg-primary-soft' : 'border-line bg-surface hover:border-primary/40',
      )}
    >
      <span
        aria-hidden="true"
        className={cn(
          'flex size-6 shrink-0 items-center justify-center border-2',
          multi ? 'rounded-md' : 'rounded-full',
          selected ? 'border-primary bg-primary text-white' : 'border-line-strong',
        )}
      >
        {selected && <Check className="size-4" strokeWidth={3} />}
      </span>
      {emoji && (
        <span
          aria-hidden="true"
          className={cn(
            'flex size-10 shrink-0 items-center justify-center rounded-control text-2xl leading-none',
            selected ? 'bg-surface' : 'bg-surface-muted',
          )}
        >
          <TopicIcon icon={emoji} />
        </span>
      )}
      <span className="min-w-0 flex-1">
        <span className="block text-body font-semibold">{label}</span>
        {hint && <span className="block text-label font-normal text-ink-muted">{hint}</span>}
      </span>
      {badge && <span className="shrink-0">{badge}</span>}
    </button>
  );
}

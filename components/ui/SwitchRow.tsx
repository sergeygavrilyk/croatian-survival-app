import { cn } from '@/lib/ui';

/**
 * Перемикач рядком у картці налаштувань (`Card` з `p-0`, docs/DESIGN_SYSTEM.md §10). Увесь рядок — кнопка;
 * стан — кольором і положенням, на широкому екрані — ще й словом (§98). `hint` — що саме вмикається; під рядком — `children` (підтвердження, повідомлення).
 */
export default function SwitchRow({
  id,
  label,
  hint,
  checked,
  disabled,
  onToggle,
  children,
}: {
  /** Унікальний id: якір і зв'язок підказки з перемикачем */
  id: string;
  label: string;
  hint: string;
  checked: boolean;
  disabled?: boolean;
  onToggle: () => void;
  children?: React.ReactNode;
}) {
  return (
    <div id={id} className="flex scroll-mt-6 flex-col gap-2 px-4 py-3">
      <button
        type="button"
        role="switch"
        aria-checked={checked}
        aria-label={label}
        aria-describedby={`${id}-hint`}
        disabled={disabled}
        onClick={onToggle}
        className="flex min-h-11 w-full items-center gap-3 text-left disabled:opacity-60"
      >
        <span className="flex-1 text-body">{label}</span>
        <span className="hidden text-label font-normal text-ink-muted sm:inline">{checked ? 'увімкнено' : 'вимкнено'}</span>
        <span
          aria-hidden="true"
          className={cn('relative inline-flex h-7 w-12 shrink-0 items-center rounded-full transition-colors duration-150', checked ? 'bg-primary' : 'bg-field')}
        >
          <span className={cn('absolute size-5 rounded-full bg-surface shadow-sm transition-transform duration-150', checked ? 'translate-x-6' : 'translate-x-1')} />
        </span>
      </button>
      <p id={`${id}-hint`} className="text-caption text-ink-muted">
        {hint}
      </p>
      {children}
    </div>
  );
}

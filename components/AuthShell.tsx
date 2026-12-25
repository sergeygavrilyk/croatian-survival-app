import Card from '@/components/ui/Card';
import Mascot from '@/components/ui/Mascot';
import { useStoredMascot } from '@/utils/use-stored-mascot';

/**
 * Обгортка сторінок входу й нового пароля (радісний дизайн, DESIGN_SYSTEM §3.4):
 * талісман вітається (обраний на цьому пристрої, інакше Pjegica; з «Зменшити рух» — стоїть), назва застосунку, картка з формою.
 * Від 1024 px — дві половини: привітання ліворуч, форма праворуч, тож кнопку видно й на низькому екрані ноутбука.
 */
export default function AuthShell({ title, subtitle, children }: { title: string; subtitle?: React.ReactNode; children: React.ReactNode }) {
  const mascot = useStoredMascot();
  return (
    <div className="flex min-h-screen flex-col items-center justify-center gap-6 px-5 py-10 lg:grid lg:grid-cols-[4fr_5fr] lg:items-stretch lg:gap-0 lg:p-0">
      <div className="flex w-full max-w-sm animate-fade-in-up flex-col items-center gap-3 text-center lg:max-w-none lg:justify-center lg:bg-level-a0-soft lg:p-10">
        <Mascot kind={mascot} size={112} hello className="lg:size-56" />
        <div>
          <p className="font-heading text-label text-level-a0-ink">Croatia survival</p>
          <h1 className="font-heading text-h1 lg:text-display">{title}</h1>
          {subtitle && <p className="mt-1 text-body text-balance text-ink-muted lg:max-w-80 lg:text-body-lg">{subtitle}</p>}
        </div>
      </div>
      <div className="flex w-full max-w-sm animate-fade-in-up flex-col lg:max-w-md lg:place-self-center lg:px-5 lg:py-8">
        <Card hero className="flex flex-col gap-4">
          {children}
        </Card>
      </div>
    </div>
  );
}

/** Поле форми входу: підпис + поле 16 px (iOS не збільшує сторінку) + підказка. */
export function AuthField({
  id,
  label,
  hint,
  ...input
}: React.InputHTMLAttributes<HTMLInputElement> & { id: string; label: string; hint?: string }) {
  return (
    <div className="flex flex-col gap-1.5">
      <label htmlFor={id} className="text-label text-ink">
        {label}
      </label>
      <input
        id={id}
        aria-describedby={hint ? `${id}-hint` : undefined}
        className="min-h-12 w-full rounded-control border border-field bg-surface px-4 text-body placeholder:text-ink-subtle focus:border-primary"
        {...input}
      />
      {hint && (
        <p id={`${id}-hint`} className="text-caption text-ink-subtle">
          {hint}
        </p>
      )}
    </div>
  );
}

/** Повідомлення під формою: помилка (рожеве) або успіх (зелене), з role для читачів екрана. */
export function AuthMessage({ kind, children }: { kind: 'error' | 'ok'; children: React.ReactNode }) {
  return (
    <p
      role={kind === 'error' ? 'alert' : 'status'}
      className={
        kind === 'error'
          ? 'rounded-card border border-danger-line bg-danger-soft px-4 py-3 text-label font-normal text-danger-ink'
          : 'rounded-card border border-success-line bg-success-soft px-4 py-3 text-label font-normal text-success-ink'
      }
    >
      {children}
    </p>
  );
}

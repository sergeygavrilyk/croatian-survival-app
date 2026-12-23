import { cn } from '@/lib/ui';

/** Порожній стан: що тут буде і що зробити зараз (docs/DESIGN_SYSTEM.md §11). */
export default function EmptyState({
  icon,
  art,
  title,
  text,
  action,
  headingAs: Heading = 'h2',
  className,
}: {
  icon?: React.ReactNode;
  /** Сцена з талісманом замість іконки — <MascotScene /> */
  art?: React.ReactNode;
  title: string;
  text?: string;
  /** Одна дія, напр. <Button href="/lessons">…</Button> */
  action?: React.ReactNode;
  /** h1 — коли це вся сторінка (not-found.tsx), §98 */
  headingAs?: 'h1' | 'h2';
  className?: string;
}) {
  return (
    <div className={cn('flex flex-col items-center px-6 py-12 text-center', className)}>
      {art ?? (icon && <div className="mb-4 flex size-14 items-center justify-center rounded-full bg-primary-soft text-primary-ink">{icon}</div>)}
      <Heading className="font-heading text-h3">{title}</Heading>
      {text && <p className="mt-2 max-w-sm text-body text-ink-muted">{text}</p>}
      {action && <div className="mt-6">{action}</div>}
    </div>
  );
}

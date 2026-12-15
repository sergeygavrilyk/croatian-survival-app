import { ChevronDown } from 'lucide-react';
import { cn } from '@/lib/ui';

/**
 * «Докладніше»: правила й пояснення, без яких можна почати (docs/DESIGN_SYSTEM.md §8). Рідний <details> — працює
 * з клавіатури й читачем екрана. Сюди не ховаємо мету, «не офіційний сертифікат» і «це AI» — їх видно завжди.
 */
export default function Disclosure({
  label = 'Докладніше',
  className,
  children,
}: {
  label?: string;
  className?: string;
  children: React.ReactNode;
}) {
  return (
    <details className={cn('group', className)}>
      <summary className="flex min-h-11 cursor-pointer list-none items-center justify-between gap-2 rounded-control text-label text-ink-muted hover:text-ink [&::-webkit-details-marker]:hidden">
        {label}
        <ChevronDown className="size-5 shrink-0 transition-transform duration-150 group-open:rotate-180" aria-hidden="true" />
      </summary>
      <div className="pb-4 text-body text-ink-muted">{children}</div>
    </details>
  );
}

import { Sparkles } from 'lucide-react';
import { cn } from '@/lib/ui';

/**
 * Чип «тут є AI» поруч із рівнями (docs/DESIGN_SYSTEM.md §3.4, §8). Нейтральний: індиго — колір рівня A1,
 * тож AI впізнають за ✦ і словом. Відповідь AI показує AiPanel.
 */
export default function AiBadge({ children, className }: { children: React.ReactNode; className?: string }) {
  return (
    <span
      className={cn(
        'inline-flex items-center gap-1 rounded-full bg-surface-muted px-2.5 py-0.5 text-caption font-semibold text-ink-muted',
        className,
      )}
    >
      <Sparkles className="size-3.5" aria-hidden="true" />
      {children}
    </span>
  );
}

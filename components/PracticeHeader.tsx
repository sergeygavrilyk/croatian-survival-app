import PracticeTabs from '@/components/ui/PracticeTabs';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';

/**
 * Шапка «Практики» — однакова на чотирьох вкладках (docs/DESIGN_SYSTEM.md §13): до 1024 px назва й під нею вкладки
 * на всю ширину; на комп'ютері — одним рядком, вкладки посередині. children — керування вкладки, шириною з її вміст.
 */
export default function PracticeHeader({ children, className }: { children?: React.ReactNode; className?: string }) {
  return (
    <header className={cn('mx-auto max-w-2xl px-5 pt-[calc(2.5rem+env(safe-area-inset-top))] pb-4 lg:pt-6', WIDE_CONTAINER, className)}>
      <div className="lg:grid lg:grid-cols-[1fr_auto_1fr] lg:items-center lg:border-b lg:border-line">
        <h1 className="font-heading text-h1 lg:justify-self-start">Практика</h1>
        <PracticeTabs className="mt-2 lg:mt-0 lg:-mb-px" />
      </div>
      {children && <div className="mt-4 wide:mx-auto wide:w-158">{children}</div>}
    </header>
  );
}

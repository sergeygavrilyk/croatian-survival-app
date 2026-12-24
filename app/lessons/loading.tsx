import Skeleton from '@/components/ui/Skeleton';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';

/** Поки сервер готує список уроків (або перевірки рівня) — скелет, як і раніше в client-сторінці. */
export default function Loading() {
  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <div className={cn('mx-auto flex max-w-2xl flex-col gap-4 px-5 pt-[calc(2.5rem+env(safe-area-inset-top))] pb-4 lg:pt-8', WIDE_CONTAINER)}>
        <Skeleton className="h-10 w-40" />
        <Skeleton className="h-12 wide:hidden" />
      </div>
      <div className={cn('mx-auto flex max-w-2xl flex-col gap-4 px-5', WIDE_CONTAINER)} role="status" aria-busy="true" aria-label="Завантаження уроків">
        <Skeleton className="h-20" />
        <Skeleton className="h-24" />
        <Skeleton className="h-24" />
        <Skeleton className="h-24" />
      </div>
    </div>
  );
}

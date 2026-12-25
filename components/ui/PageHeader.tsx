'use client';

import { useRouter } from 'next/navigation';
import { ArrowLeft, X } from 'lucide-react';
import IconButton from './IconButton';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';

/**
 * Шапка екрана: ← Назад (або × Закрити) + заголовок + дія справа (docs/DESIGN_SYSTEM.md §7.2).
 * `backHref` — куди повертатися; без нього — крок назад в історії.
 */
export default function PageHeader({
  title,
  wrapTitle,
  backHref,
  closeMode,
  backLabel,
  onBack,
  action,
  wide,
  innerClassName,
  className,
  children,
}: {
  title: string;
  /** Довга назва — у два рядки, а не з «…» */
  wrapTitle?: boolean;
  backHref?: string;
  /** × замість ← (модалки, повноекранні заняття) */
  closeMode?: boolean;
  /** Назва кнопки ← / × для програм читання з екрана, коли «Назад» чи «Закрити» неточно */
  backLabel?: string;
  /** Власна дія для ← (напр. підтвердження виходу) */
  onBack?: () => void;
  action?: React.ReactNode;
  /** Сторінка у дві колонки (lib/wide.ts): на комп'ютері шапка такої ж ширини, вкладки — в одному рядку з назвою */
  wide?: boolean;
  /** Своя ширина вмісту шапки замість звичайної */
  innerClassName?: string;
  className?: string;
  /** Додатковий вміст під заголовком (вкладки, прогрес) */
  children?: React.ReactNode;
}) {
  const router = useRouter();
  const hasBack = Boolean(backHref || onBack || closeMode);
  const goBack = () => {
    if (onBack) return onBack();
    if (backHref) return router.push(backHref);
    router.back();
  };
  const Icon = closeMode ? X : ArrowLeft;

  return (
    <header className={cn('sticky top-0 z-20 border-b border-line bg-surface px-4 pt-[calc(0.75rem+env(safe-area-inset-top))] pb-3', wide && 'wide:px-0', className)}>
      <div className={cn('mx-auto', innerClassName ?? 'max-w-2xl md:px-5', wide && cn('wide:flex wide:items-center wide:gap-6', WIDE_CONTAINER))}>
        <div className={cn('flex items-center gap-2', wide && 'wide:min-w-0 wide:flex-1')}>
          {hasBack && (
            <IconButton label={backLabel ?? (closeMode ? 'Закрити' : 'Назад')} onClick={goBack} className="-ml-2">
              <Icon className="size-6" aria-hidden="true" />
            </IconButton>
          )}
          <h1 className={cn('min-w-0 flex-1 font-heading text-h2', wrapTitle ? 'line-clamp-2' : 'truncate')}>{title}</h1>
          {action}
        </div>
        {children && <div className={cn('mt-3', wide && 'wide:mt-0 wide:w-80')}>{children}</div>}
      </div>
    </header>
  );
}

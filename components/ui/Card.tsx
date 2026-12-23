import { cn, hasOwnPadding } from '@/lib/ui';

type CardProps = React.HTMLAttributes<HTMLDivElement> & {
  /** hero — навчальна картка: більший радіус і відступи */
  hero?: boolean;
};

/** Стандартна картка (docs/DESIGN_SYSTEM.md §5): фон, рамка, легка тінь. Свій відступ (`p-4`) замінює типовий. */
export default function Card({ hero, className, ...rest }: CardProps) {
  return (
    <div
      className={cn(
        'bg-surface border border-line shadow-sm',
        hero ? 'rounded-hero' : 'rounded-card',
        !hasOwnPadding(className) && (hero ? 'p-6' : 'p-5'),
        className,
      )}
      {...rest}
    />
  );
}

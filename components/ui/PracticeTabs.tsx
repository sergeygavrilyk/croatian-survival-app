'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { cn } from '@/lib/ui';

const TABS = [
  { href: '/trainer', label: 'Тренажер' },
  { href: '/mistakes', label: 'Помилки' },
  { href: '/reading', label: 'Читання' },
  { href: '/dictionary', label: 'Словник' },
] as const;

/**
 * Вкладки розділу «Практика»: тренажер, помилки, читання, словник (docs/DESIGN_SYSTEM.md §7.1).
 * Телефон і планшет — чотири рівні частини на всю ширину; дуже великий шрифт — рядок гортається вбік.
 * Комп'ютер — групою посередині, лінію під рядком малює PracticeHeader.
 */
export default function PracticeTabs({ className }: { className?: string }) {
  const pathname = usePathname() ?? '';
  return (
    <nav aria-label="Розділи практики" className={cn('scroll-row grid grid-cols-[repeat(4,minmax(max-content,1fr))] border-b border-line lg:flex lg:gap-6 lg:border-b-0', className)}>
      {TABS.map(({ href, label }) => {
        const active = pathname.startsWith(href);
        return (
          <Link
            key={href}
            href={href}
            aria-current={active ? 'page' : undefined}
            className={cn(
              '-mb-px flex min-h-11 shrink-0 items-center justify-center border-b-2 px-0.5 text-label transition-colors duration-150 lg:px-0',
              active ? 'border-primary text-primary-ink' : 'border-transparent text-ink-muted hover:text-ink',
            )}
          >
            {label}
          </Link>
        );
      })}
    </nav>
  );
}

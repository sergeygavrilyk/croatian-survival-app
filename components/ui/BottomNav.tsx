'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { House, BookOpen, Layers, MessagesSquare, User, type LucideIcon } from 'lucide-react';
import { TABS, activeTab, showsBottomNav, type TabKey } from '@/lib/navigation';
import { cn } from '@/lib/ui';

const ICONS: Record<TabKey, LucideIcon> = {
  today: House,
  lessons: BookOpen,
  practice: Layers,
  situations: MessagesSquare,
  profile: User,
};

/**
 * Єдина головна навігація застосунку (docs/DESIGN_SYSTEM.md §7.2): телефон і вертикальний планшет — панель знизу
 * (сторінки під нею мають `pb-28`), від 1024 px — меню збоку на всю висоту (місце йому дає AppShell).
 */
export default function BottomNav() {
  const pathname = usePathname() ?? '/';
  if (!showsBottomNav(pathname)) return null;
  const current = activeTab(pathname);

  return (
    <nav
      aria-label="Головна навігація"
      className="fixed inset-x-0 bottom-0 z-40 border-t border-line bg-surface pb-[env(safe-area-inset-bottom)] lg:inset-y-0 lg:right-auto lg:w-58 lg:overflow-y-auto lg:border-t-0 lg:border-r lg:px-3 lg:pt-[calc(1.5rem+env(safe-area-inset-top))] lg:pl-[calc(0.75rem+env(safe-area-inset-left))]"
    >
      <p className="mb-6 hidden px-3 font-heading text-h3 lg:block">Croatia survival</p>
      <ul className="mx-auto grid max-w-2xl grid-cols-5 lg:flex lg:flex-col lg:gap-1">
        {TABS.map(({ key, href, label }) => {
          const active = current === key;
          const Icon = ICONS[key];
          return (
            <li key={key}>
              <Link
                href={href}
                aria-current={active ? 'page' : undefined}
                className={cn(
                  'flex min-h-16 flex-col items-center justify-center gap-1 px-1 text-caption transition-colors duration-150',
                  'lg:min-h-12 lg:flex-row lg:justify-start lg:gap-3 lg:rounded-control lg:px-3 lg:text-body',
                  active
                    ? 'font-bold text-primary-ink lg:bg-primary-soft'
                    : 'text-ink-subtle hover:text-ink lg:font-normal lg:text-ink-muted lg:hover:bg-surface-muted',
                )}
              >
                <Icon className="size-6" strokeWidth={active ? 2.5 : 2} aria-hidden="true" />
                <span className="truncate">{label}</span>
              </Link>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}

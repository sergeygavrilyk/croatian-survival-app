'use client';

import { usePathname } from 'next/navigation';
import BottomNav from '@/components/ui/BottomNav';
import { showsBottomNav } from '@/lib/navigation';

/**
 * Сторінка й головна навігація (docs/DESIGN_SYSTEM.md §7.2). Телефон і вертикальний планшет — панель знизу;
 * від 1024 px — меню збоку, і сторінка поступається йому місцем (`lg:pl-58` = ширина меню). Де навігації немає
 * (урок, вхід, рольова гра), сторінка — на весь екран.
 */
export default function AppShell({ children }: { children: React.ReactNode }) {
  const withNav = showsBottomNav(usePathname() ?? '/');
  return (
    <>
      <div className={withNav ? 'lg:pl-58' : undefined}>{children}</div>
      <BottomNav />
    </>
  );
}

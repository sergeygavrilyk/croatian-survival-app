import Link from 'next/link';
import { redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';

export default async function AdminLayout({ children }: { children: React.ReactNode }) {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect('/login');

  // Адмін — за таблицею app_admins (міграція M3, §124), а не за email.
  // Ту саму перевірку робить база (RLS), тож обійти її з браузера не вийде.
  const { data: isAdmin, error } = await supabase.rpc('is_admin');
  if (error || isAdmin !== true) {
    redirect('/');
  }

  return (
    <div className="min-h-screen bg-canvas font-sans">
      <nav className="flex flex-wrap items-center justify-between gap-x-3 border-b border-line bg-surface px-4 py-3 shadow-sm sm:px-6">
        <p className="font-heading text-h3">
          <span aria-hidden="true">🛠️</span> Croatia survival CMS
        </p>
        <div className="-mx-2 flex sm:-mx-3">
          {[
            { href: '/admin', label: 'Контент' },
            { href: '/admin/reports', label: 'Повідомлення' },
            { href: '/', label: 'У застосунок' },
          ].map((l) => (
            <Link key={l.href} href={l.href} className="flex min-h-11 items-center rounded-control px-2 text-label text-primary-ink sm:px-3 hover:bg-primary-soft">
              {l.label}
            </Link>
          ))}
        </div>
      </nav>
      {children}
    </div>
  );
}

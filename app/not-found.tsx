// Сторінки за адресою немає: і хибні адреси, і notFound() на сторінках (docs/DESIGN_SYSTEM.md §11).
// Статус лишається 404 — на нього спирається оновлення збережених офлайн-сторінок (ARCHITECTURE §76).
import { Compass } from 'lucide-react';
import Button from '@/components/ui/Button';
import EmptyState from '@/components/ui/EmptyState';
import { NOT_FOUND_COPY } from '@/lib/error-page';

export const metadata = { title: `${NOT_FOUND_COPY.title} · Croatian Survival App` };

export default function NotFound() {
  return (
    <main className="flex min-h-[80dvh] items-center justify-center pb-28">
      <EmptyState
        headingAs="h1"
        icon={<Compass className="size-6" aria-hidden="true" />}
        title={NOT_FOUND_COPY.title}
        text={NOT_FOUND_COPY.text}
        action={
          <div className="flex flex-col items-center gap-3 sm:flex-row">
            <Button href="/">На головну</Button>
            <Button href="/lessons" variant="secondary">
              До уроків
            </Button>
          </div>
        }
      />
    </main>
  );
}

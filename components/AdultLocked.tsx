import { EyeOff } from 'lucide-react';
import Button from '@/components/ui/Button';
import EmptyState from '@/components/ui/EmptyState';

/** Урок чи перевірка модуля 18+ за прямим посиланням, коли «Показувати контент 18+» вимкнено. */
export default function AdultLocked({ what }: { what: 'урок' | 'перевірка' }) {
  return (
    <div className="mx-auto flex min-h-screen max-w-md flex-col justify-center px-4">
      <EmptyState
        headingAs="h1"
        icon={<EyeOff className="size-6" aria-hidden="true" />}
        title="Контент 18+ приховано"
        text={`${what === 'урок' ? 'Цей урок' : 'Ця перевірка'} — з модуля «18+». Щоб відкрити, увімкніть «Показувати контент 18+» у «Профілі».`}
        action={
          <div className="flex flex-col gap-2">
            <Button href="/profile#adult-title">До «Профілю»</Button>
            <Button href="/lessons" variant="secondary">
              До уроків
            </Button>
          </div>
        }
      />
    </div>
  );
}

'use client';

import { Suspense, useState } from 'react';
import { createPortal } from 'react-dom';
import { Flag } from 'lucide-react';
import Button from '@/components/ui/Button';
import IconButton from '@/components/ui/IconButton';
import { lazyOr } from '@/components/lazy-or';
import type { ReportAbout } from '@/lib/report-about';

const ReportSheet = lazyOr(() => import('./ReportSheet'), SheetUnavailable);

/**
 * «Повідомити про помилку» — прапорець 44 × 44; `text` — кнопка зі словами; `trigger` — свій вигляд (рядок у «Профілі»).
 * Панель приходить окремим файлом, коли натиснули, і стоїть поза сторінкою: дотик по ній не перевертає картку під нею.
 */
export default function ReportButton({
  about,
  text,
  trigger,
  className,
}: {
  about: ReportAbout | (() => ReportAbout);
  text?: string;
  trigger?: (open: () => void) => React.ReactNode;
  className?: string;
}) {
  const [shown, setShown] = useState<ReportAbout | null>(null);
  const open = () => setShown(typeof about === 'function' ? about() : about);
  const close = () => setShown(null);
  return (
    <>
      {trigger ? (
        trigger(open)
      ) : text ? (
        <Button variant="tertiary" size="sm" onClick={open} aria-haspopup="dialog" className={className}>
          <Flag className="size-4" aria-hidden="true" />
          {text}
        </Button>
      ) : (
        <IconButton label="Повідомити про помилку" onClick={open} aria-haspopup="dialog" className={className}>
          <Flag className="size-5" aria-hidden="true" />
        </IconButton>
      )}
      {shown &&
        createPortal(
          // Події порталу React піднімає до батьків: картка тренажера перевернулася б від дотику до панелі
          <div onClick={stop} onPointerDown={stop}>
            <Suspense fallback={null}>
              <ReportSheet about={shown} onClose={close} />
            </Suspense>
          </div>,
          document.body,
        )}
    </>
  );
}

const stop = (e: React.SyntheticEvent) => e.stopPropagation();

function SheetUnavailable({ onClose }: { about: ReportAbout; onClose: () => void }) {
  return (
    <div role="alert" className="fixed inset-x-4 bottom-4 z-50 mx-auto flex max-w-md flex-col gap-2 rounded-card border border-warning-line bg-warning-soft p-4 text-body text-warning-ink shadow-md">
      Не вдалося відкрити. Перевірте інтернет і оновіть сторінку.
      <Button size="sm" variant="tertiary" onClick={onClose}>
        Закрити
      </Button>
    </div>
  );
}

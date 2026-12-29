'use client';

import { useId, useState } from 'react';
import { CircleCheck } from 'lucide-react';
import Button from '@/components/ui/Button';
import Hr from '@/components/ui/Hr';
import Sheet from '@/components/ui/Sheet';
import { APP_VERSION } from '@/lib/app-version';
import { commentRequired, REASON_LABELS, REPORT_COMMENT_MAX, reportReasons, type ReportReason } from '@/lib/content-reports';
import { type ReportAbout } from '@/lib/report-about';
import { isUkrainian } from '@/lib/lesson-flow';
import { saveReport, type ReportOutcome } from '@/lib/report-save-client';
import { cn } from '@/lib/ui';
import { useKeyboardInset } from '@/utils/use-keyboard-inset';

const FIELD = 'w-full rounded-control border-2 border-field bg-surface px-3 text-body focus:border-primary focus:outline-none';

/** Панель «Повідомити про помилку»: про що → причина → кілька слів. Не збереглося — текст лишається, можна повторити. */
export default function ReportSheet({ about, onClose }: { about: ReportAbout; onClose: () => void }) {
  const { target, items = [], context = {} } = about;
  // «Моя відповідь теж правильна» — лише коли відповідь уже є
  const reasons = reportReasons(target).filter((r) => r !== 'also_correct' || context.given || items.length > 0);
  const [item, setItem] = useState('');
  const [reason, setReason] = useState<ReportReason | null>(about.reason ?? null);
  const [comment, setComment] = useState('');
  const [state, setState] = useState<'edit' | 'sending' | ReportOutcome>('edit');
  const id = useId();
  const keyboard = useKeyboardInset();

  const required = reason !== null && commentRequired(target, reason);
  const ready = reason !== null && (!required || comment.trim() !== '');
  const shown = context.shown ?? context.title;
  const app = target === 'app';

  const send = async (e: React.FormEvent) => {
    e.preventDefault();
    e.stopPropagation(); // форма вправи під панеллю цього не чує
    if (!reason || !ready || state === 'sending') return;
    setState('sending');
    const picked = items[Number(item)];
    const chosen = item !== '' && picked ? picked : null;
    setState(
      await saveReport({
        target,
        targetId: chosen?.id ?? about.id ?? null,
        lessonId: about.lessonId ?? null,
        reason,
        comment: comment.trim() || null,
        context: { ...context, ...(chosen ? { shown: chosen.label, ...chosen.context } : {}), path: window.location.pathname + window.location.search },
        appVersion: APP_VERSION,
      }),
    );
  };

  // Клавіші сторінки під панеллю мовчать; Escape закриває лише панель, а не картку слова під нею
  const onKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Tab') return;
    e.stopPropagation();
    if (e.key === 'Escape') onClose();
  };

  return (
    <div onKeyDown={onKeyDown}>
      <Sheet title={app ? 'Написати нам' : 'Повідомити про помилку'} onClose={onClose} bottom={keyboard}>
        {state === 'sent' || state === 'queued' ? (
          <div role="status" className="flex flex-col gap-4">
            <p className="flex items-start gap-2 text-body-lg">
              <CircleCheck className="mt-0.5 size-6 shrink-0 text-success" aria-hidden="true" />
              <span>
                Дякуємо! {state === 'queued' ? 'Надішлемо, щойно з’явиться інтернет.' : 'Ми прочитаємо й перевіримо.'}
                <span className="mt-1 block text-body text-ink-muted">Відповісти особисто поки не можемо.</span>
              </span>
            </p>
            <Button block onClick={onClose}>
              Готово
            </Button>
          </div>
        ) : (
          <form onSubmit={(e) => void send(e)} className="flex flex-col gap-4">
            {shown && items.length === 0 && (
              <div className="rounded-control bg-surface-muted px-3 py-2 text-body break-words">
                <p>{isUkrainian(shown) ? shown : <Hr>{shown}</Hr>}</p>
                {context.given && (
                  <p className="text-ink-muted">
                    Ваша відповідь: {isUkrainian(context.given) ? context.given : <Hr>{context.given}</Hr>}
                  </p>
                )}
              </div>
            )}
            {items.length > 0 && (
              <label className="flex flex-col gap-1 text-label">
                Про що саме?
                <select value={item} onChange={(e) => setItem(e.target.value)} className={cn(FIELD, 'min-h-12 font-normal')}>
                  <option value="">Про все на екрані</option>
                  {items.map((it, i) => (
                    <option key={i} value={i}>
                      {it.label}
                    </option>
                  ))}
                </select>
              </label>
            )}
            <fieldset className="grid gap-2 sm:grid-cols-2">
              <legend className="mb-2 text-label">{app ? 'Про що ви пишете?' : 'Що не так?'}</legend>
              {reasons.map((r) => (
                <label
                  key={r}
                  className={cn(
                    'flex min-h-12 items-center gap-3 rounded-control border-2 px-3 py-2 text-body transition-colors duration-150 has-focus-visible:outline-2',
                    r === reason ? 'border-primary bg-primary-soft text-primary-ink' : 'border-line hover:border-primary',
                  )}
                >
                  <input type="radio" name={`${id}-reason`} checked={r === reason} onChange={() => setReason(r)} className="size-5 shrink-0 accent-primary" />
                  {REASON_LABELS[r]}
                </label>
              ))}
            </fieldset>
            <label className="flex flex-col gap-1 text-label">
              {required ? 'Розкажіть, що сталося' : 'Кілька слів (необов’язково)'}
              <textarea
                value={comment}
                onChange={(e) => setComment(e.target.value)}
                maxLength={REPORT_COMMENT_MAX}
                required={required}
                rows={2}
                className={cn(FIELD, 'py-2 font-normal')}
              />
            </label>
            <p className="text-caption text-ink-muted">
              {app ? 'Не пишіть паролів і особистих даних.' : 'Ми побачимо цей екран і вашу відповідь. Не пишіть особистих даних.'}
            </p>
            {(state === 'failed' || state === 'limit') && (
              <p role="alert" className="rounded-card border border-warning-line bg-warning-soft p-3 text-body text-warning-ink">
                {state === 'limit'
                  ? 'Сьогодні від вас уже багато повідомлень — дякуємо! Решту надішліть завтра.'
                  : 'Не вдалося надіслати. Перевірте інтернет і спробуйте ще раз.'}
              </p>
            )}
            {/* Малий екран: кнопку видно, поки причини гортаються */}
            <div className="sticky -bottom-[calc(1.25rem+env(safe-area-inset-bottom))] -mx-5 -mb-[calc(1.25rem+env(safe-area-inset-bottom))] border-t border-line bg-surface px-5 pt-3 pb-[calc(1.25rem+env(safe-area-inset-bottom))]">
              <Button type="submit" block disabled={!ready} loading={state === 'sending'}>
                {state === 'failed' ? 'Спробувати ще раз' : 'Надіслати'}
              </Button>
            </div>
          </form>
        )}
      </Sheet>
    </div>
  );
}

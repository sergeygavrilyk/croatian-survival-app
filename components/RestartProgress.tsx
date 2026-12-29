'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { ArrowRight, ChevronRight, History, RotateCcw } from 'lucide-react';
import { restartProgress, undoProgressRestart } from '@/app/actions/restart';
import Button from '@/components/ui/Button';
import { countUk } from '@/lib/format';
import { clearLessonPlaces } from '@/lib/lesson-place';
import { clearLetterDrafts } from '@/lib/letter-draft';
import { clearAllUnsent } from '@/lib/assessment-unsent';
import { currentUserId } from '@/lib/offline-client';
import { browserStorage } from '@/lib/offline-copy';
import { clearPageCaches } from '@/lib/offline-prefetch-client';
import { pendingCount } from '@/lib/offline-queue';
import type { RestartOption, RestartScope, RestorableProgress } from '@/lib/restart';
import { deckKey } from '@/lib/trainer-deck';
import { cn } from '@/lib/ui';

const summary = (lessons: number, words: number) =>
  `${countUk(lessons, ['урок', 'уроки', 'уроків'])} і ${countUk(words, ['слово', 'слова', 'слів'])}`;

/** Збережене на телефоні показувало б старий прогрес: сторінки, колода тренажера, недокінчені уроки, листи й перевірки. */
async function forgetLocalCopies(): Promise<void> {
  const userId = currentUserId();
  if (userId) browserStorage()?.removeItem(deckKey(userId));
  clearLessonPlaces(browserStorage(), userId);
  clearLetterDrafts(browserStorage(), userId);
  clearAllUnsent(browserStorage(), userId);
  await clearPageCaches().catch(() => {});
}

/** «Почати з початку» — рядок у «Профіль» → «Акаунт» (UI-012): вибір обсягу → підтвердження; протягом 30 днів — «Повернути попередній прогрес». */
export default function RestartProgress({
  options,
  canRestart,
  restorable,
  initiallyOpen,
}: {
  options: RestartOption[];
  /** Є що починати заново (пройдені уроки, слова чи перевірки) */
  canRestart: boolean;
  restorable: RestorableProgress | null;
  /** Прийшли з картки «З поверненням» */
  initiallyOpen: boolean;
}) {
  const router = useRouter();
  const [open, setOpen] = useState(initiallyOpen && canRestart);
  const [scope, setScope] = useState<RestartScope>('ALL');
  const [busy, setBusy] = useState(false);
  const [done, setDone] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  if (!canRestart && !restorable && !done) return null;

  const run = async (action: () => ReturnType<typeof restartProgress>, message: (lessons: number, words: number) => string) => {
    if (busy) return;
    setError(null);
    setDone(null);
    if (pendingCount(browserStorage(), currentUserId()) > 0) {
      setError('Частина занять без інтернету ще не збережена. Зачекайте хвилину з увімкненим інтернетом і спробуйте ще раз.');
      return;
    }
    setBusy(true);
    try {
      const res = await action();
      if (!res.ok) {
        setError(res.error);
        return;
      }
      await forgetLocalCopies();
      setOpen(false);
      setDone(message(res.lessons, res.words));
      router.refresh();
    } catch {
      setError('Немає зв’язку з сервером. Перевірте інтернет і спробуйте ще раз.');
    } finally {
      setBusy(false);
    }
  };

  return (
    <div id="restart" className="flex scroll-mt-6 flex-col divide-y divide-line">
      {done && (
        <div role="status" className="flex flex-col gap-3 bg-success-soft p-4 text-body text-success-ink">
          <p>{done}</p>
          <Button href="/" block>
            До навчання
            <ArrowRight className="size-5" aria-hidden="true" />
          </Button>
        </div>
      )}
      {error && (
        <p role="alert" className="bg-danger-soft p-4 text-body text-danger-ink">
          {error}
        </p>
      )}

      {canRestart && (
        <>
          {!open ? (
            <button
              type="button"
              onClick={() => setOpen(true)}
              className="flex min-h-14 w-full items-center gap-3 px-4 py-2 text-left transition-colors duration-150 hover:bg-surface-muted focus-visible:-outline-offset-2"
            >
              <RotateCcw className="size-5 text-ink-muted" aria-hidden="true" />
              <span className="flex-1 text-body">Почати з початку</span>
              <ChevronRight className="size-5 text-ink-subtle" aria-hidden="true" />
            </button>
          ) : (
            <div className="flex flex-col gap-4 p-4">
              <div>
                <h3 className="font-heading text-h3">Почати з початку</h3>
                <p className="mt-1 text-body text-ink-muted">
                  Довго не вчилися й багато забули? Пройдіть курс або рівень заново. Передумаєте — за 30 днів усе можна повернути.
                </p>
              </div>
              <fieldset className="flex flex-col gap-2">
                <legend className="mb-2 text-label">Що почати заново?</legend>
                {options.map((o) => (
                  <label
                    key={o.scope}
                    className={cn(
                      'flex cursor-pointer items-start gap-3 rounded-control border-2 p-4 transition-colors duration-150',
                      scope === o.scope ? 'border-primary bg-primary-soft' : 'border-line bg-surface hover:border-primary',
                    )}
                  >
                    <input
                      type="radio"
                      name="restart-scope"
                      value={o.scope}
                      checked={scope === o.scope}
                      onChange={() => setScope(o.scope)}
                      className="mt-1 size-5 shrink-0 accent-primary"
                    />
                    <span className="min-w-0">
                      <span className="block text-body font-semibold">{o.title}</span>
                      <span className="block text-label font-normal text-ink-muted">{o.text}</span>
                    </span>
                  </label>
                ))}
              </fieldset>
              <p className="text-body text-ink-muted">
                Серія днів, мета, талісман і налаштування не зміняться. Попередній прогрес зберігаємо 30 днів, потім видаляємо.
              </p>
              <div className="flex flex-col gap-2">
                <Button
                  block
                  loading={busy}
                  onClick={() =>
                    void run(
                      () => restartProgress(scope),
                      (lessons, words) =>
                        `Готово, починаємо заново! Прибрано ${summary(lessons, words)}. Повернути їх можна тут протягом 30 днів.`,
                    )
                  }
                >
                  Так, почати заново
                </Button>
                <Button block variant="tertiary" disabled={busy} onClick={() => setOpen(false)}>
                  Скасувати
                </Button>
              </div>
            </div>
          )}
        </>
      )}

      {restorable && (
        <div className="flex flex-col gap-3 p-4">
          <p className="text-body text-ink-muted">
            Попередній прогрес{restorable.scope === 'ALL' ? '' : ` рівня ${restorable.scope}`}: {summary(restorable.lessons, restorable.words)}.
            Зберігаємо до {new Date(restorable.expiresAt).toLocaleDateString('uk-UA', { timeZone: 'Europe/Zagreb' })}. Те, що вивчили
            після цього, теж лишиться.
          </p>
          <Button
            variant="secondary"
            block
            loading={busy}
            onClick={() => void run(undoProgressRestart, (lessons, words) => `Повернуто ${summary(lessons, words)}.`)}
          >
            <History className="size-5" aria-hidden="true" />
            Повернути попередній прогрес
          </Button>
        </div>
      )}
    </div>
  );
}

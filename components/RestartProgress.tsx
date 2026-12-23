'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { ArrowRight, History, RotateCcw } from 'lucide-react';
import { restartProgress, undoProgressRestart } from '@/app/actions/restart';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import { countUk } from '@/lib/format';
import { clearLessonPlaces } from '@/lib/lesson-place';
import { currentUserId } from '@/lib/offline-client';
import { browserStorage } from '@/lib/offline-copy';
import { clearPageCaches } from '@/lib/offline-prefetch-client';
import { pendingCount } from '@/lib/offline-queue';
import type { RestartOption, RestartScope, RestorableProgress } from '@/lib/restart';
import { deckKey } from '@/lib/trainer-deck';
import { cn } from '@/lib/ui';
import { clearDrafts } from '@/lib/writing-draft';

const summary = (lessons: number, words: number) =>
  `${countUk(lessons, ['урок', 'уроки', 'уроків'])} і ${countUk(words, ['слово', 'слова', 'слів'])}`;

/** Збережене на телефоні показувало б старий прогрес: сторінки, колода тренажера, недокінчені уроки, чернетки. */
async function forgetLocalCopies(): Promise<void> {
  const userId = currentUserId();
  if (userId) browserStorage()?.removeItem(deckKey(userId));
  clearLessonPlaces(browserStorage(), userId);
  clearDrafts(browserStorage(), userId);
  await clearPageCaches().catch(() => {});
}

/** «Почати з початку» в «Профілі»: вибір обсягу → підтвердження; протягом 30 днів — «Повернути попередній прогрес». */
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
    <section id="restart" aria-labelledby="restart-title" className="flex scroll-mt-6 flex-col gap-3">
      <h2 id="restart-title" className="font-heading text-h2">
        Почати з початку
      </h2>

      {done && (
        <div role="status" className="flex flex-col gap-3 rounded-card border border-success-line bg-success-soft p-4 text-body text-success-ink">
          <p>{done}</p>
          <Button href="/" block>
            До навчання
            <ArrowRight className="size-5" aria-hidden="true" />
          </Button>
        </div>
      )}
      {error && (
        <p role="alert" className="rounded-card border border-danger-line bg-danger-soft p-4 text-body text-danger-ink">
          {error}
        </p>
      )}

      {canRestart && (
        <Card className="flex flex-col gap-4">
          {!open ? (
            <>
              <p className="text-body text-ink-muted">
                Довго не вчилися й багато забули? Пройдіть курс або рівень заново. Передумаєте — за 30 днів усе можна повернути.
              </p>
              <Button variant="secondary" block onClick={() => setOpen(true)}>
                <RotateCcw className="size-5" aria-hidden="true" />
                Почати з початку
              </Button>
            </>
          ) : (
            <>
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
            </>
          )}
        </Card>
      )}

      {restorable && (
        <Card className="flex flex-col gap-3">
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
        </Card>
      )}
    </section>
  );
}

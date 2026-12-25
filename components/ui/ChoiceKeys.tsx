import KeyHint from './KeyHint';
import { compactChoices } from '@/lib/choices';
import { cn } from '@/lib/ui';

/**
 * Список варіантів відповіді: короткі — у два стовпчики, коли колонка ширша за 512 px (планшет, комп'ютер),
 * довгі й на телефоні — один під одним.
 */
export function ChoiceList({ labels, children, ...rest }: { labels: readonly string[]; children: React.ReactNode; role: string; 'aria-label': string }) {
  return (
    <div className="@container">
      <div className={cn('flex flex-col gap-2', compactChoices(labels) && '@lg:grid @lg:grid-cols-2 @lg:gap-3')} {...rest}>
        {children}
      </div>
    </div>
  );
}

/** Номер варіанта = клавіша. Для програм читання з екрана приховано: назва варіанта не змінюється. */
export function ChoiceNumber({ index }: { index: number }) {
  return (
    <span
      aria-hidden="true"
      className="hidden size-6 shrink-0 items-center justify-center rounded-md border border-line-strong bg-surface text-caption text-ink-muted lg:pointer-fine:flex"
    >
      {index + 1}
    </span>
  );
}

/** Підказка під варіантами: «[1–4] обрати [Enter] далі». */
export function ChoiceKeysHint({ count }: { count: number }) {
  return (
    <p aria-hidden="true" className="hidden items-center justify-center gap-5 text-caption text-ink-muted lg:pointer-fine:flex">
      <KeyHint keys={`1–${count}`}>обрати</KeyHint>
      <KeyHint keys="Enter">далі</KeyHint>
    </p>
  );
}

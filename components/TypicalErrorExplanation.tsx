import AudioButton from '@/components/ui/AudioButton';
import Hr from '@/components/ui/Hr';
import type { TypicalError } from '@/lib/interference';
import { cn } from '@/lib/ui';

/** Пояснення типової помилки й приклади з 🔊 — спільне для картки в уроці, списку й вправи. */
export default function TypicalErrorExplanation({
  error,
  className,
}: {
  error: Pick<TypicalError, 'explanation_ua' | 'examples'>;
  className?: string;
}) {
  return (
    <div className={cn('flex flex-col gap-3', className)}>
      <p className="text-body">{error.explanation_ua}</p>
      {error.examples.length > 0 && (
        <ul className="flex flex-col gap-1 border-t border-line pt-3">
          {error.examples.map((ex) => (
            <li key={ex.hr} className="flex items-center gap-2">
              <div className="min-w-0 flex-1">
                <Hr as="p" className="text-body font-semibold">
                  {ex.hr}
                </Hr>
                <p className="text-label font-normal text-ink-muted">{ex.ua}</p>
              </div>
              <AudioButton text={ex.hr} label={`Прослухати «${ex.hr}»`} className="-mr-2" />
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}

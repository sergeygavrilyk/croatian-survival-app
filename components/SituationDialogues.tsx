'use client';

import { useEffect, useRef } from 'react';
import { ArrowRight, ChevronRight, Eye, EyeOff } from 'lucide-react';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import LevelBadge from '@/components/ui/LevelBadge';
import PageHeader from '@/components/ui/PageHeader';
import { levelStyle } from '@/lib/levels';
import { groupByLevel } from '@/lib/situations';
import { cn } from '@/lib/ui';

export interface SituationDialogue {
  id: string;
  title_ua: string | null;
  title_hr: string | null;
  level: string | null;
  turns: Array<{ id: string; speaker_name: string; hr_text: string; ua_translation: string }>;
}

/** id рядка діалогу в списку — туди повертається фокус після «Назад». */
export const dialogueRowId = (id: string) => `dialogue-${id}`;

/** Назви діалогів за рівнями (UI-011, 2026-12-23): дотик відкриває один діалог, а не всі одразу на сторінці. */
export function DialogueTitles({ dialogues, onOpen }: { dialogues: SituationDialogue[]; onOpen: (id: string) => void }) {
  return (
    <div className="flex flex-col gap-5">
      {groupByLevel(dialogues).map((g) => (
        <section key={g.level ?? 'none'} className="flex flex-col gap-2" aria-labelledby={`dialogues-${g.level ?? 'none'}`}>
          <h2 id={`dialogues-${g.level ?? 'none'}`} className="text-label text-ink-muted">
            {g.level ? `${g.level} · ${levelStyle(g.level).name}` : 'Без рівня'}
          </h2>
          <Card className="overflow-hidden p-0">
            <ul className="divide-y divide-line">
              {g.items.map((d) => (
                <li key={d.id}>
                  <button
                    type="button"
                    id={dialogueRowId(d.id)}
                    onClick={() => onOpen(d.id)}
                    className="flex min-h-14 w-full items-center gap-3 px-4 py-2.5 text-left transition-colors duration-150 hover:bg-surface-muted focus-visible:-outline-offset-2"
                  >
                    <span className="min-w-0 flex-1">
                      <span className="block text-body font-semibold">{d.title_ua || d.title_hr}</span>
                      {d.title_hr && d.title_ua && (
                        <Hr as="span" className="block text-label font-normal text-ink-muted">
                          {d.title_hr}
                        </Hr>
                      )}
                    </span>
                    <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
                  </button>
                </li>
              ))}
            </ul>
          </Card>
        </section>
      ))}
    </div>
  );
}

/** Один діалог: репліки-хмаринки, переклад можна сховати, внизу — наступний діалог списку. */
export function DialogueScreen({
  dialogue,
  next,
  showTranslation,
  onToggleTranslation,
  onBack,
  onNext,
}: {
  dialogue: SituationDialogue;
  /** Наступний у списку (з урахуванням вибраного рівня); null — останній */
  next: SituationDialogue | null;
  showTranslation: boolean;
  onToggleTranslation: () => void;
  onBack: () => void;
  onNext: (id: string) => void;
}) {
  const main = useRef<HTMLElement>(null);
  // Відкрили діалог або перейшли до наступного — з початку, фокус на вміст (читач екрана й клавіатура)
  useEffect(() => {
    window.scrollTo(0, 0);
    main.current?.focus({ preventScroll: true });
  }, [dialogue.id]);

  const title = dialogue.title_ua || dialogue.title_hr || 'Діалог';
  const speakers = [...new Set(dialogue.turns.map((t) => t.speaker_name))];

  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <PageHeader title={title} wrapTitle onBack={onBack} />
      <main ref={main} tabIndex={-1} aria-label={title} className="mx-auto max-w-2xl px-5 pt-3 outline-none">
        <div className="mb-2 flex min-h-11 items-center gap-2">
          {dialogue.level && <LevelBadge level={dialogue.level} />}
          <span className="min-w-0 flex-1">
            {dialogue.title_ua && dialogue.title_hr && (
              <Hr as="p" className="text-label font-normal text-ink-muted">
                {dialogue.title_hr}
              </Hr>
            )}
          </span>
          <Button variant="tertiary" size="sm" className="-mr-3 min-h-11 shrink-0" onClick={onToggleTranslation}>
            {showTranslation ? <EyeOff className="size-5" aria-hidden="true" /> : <Eye className="size-5" aria-hidden="true" />}
            {showTranslation ? 'Без перекладу' : 'З перекладом'}
          </Button>
        </div>

        <ol className="flex flex-col gap-3">
          {dialogue.turns.map((t) => {
            const right = speakers.indexOf(t.speaker_name) % 2 === 1;
            return (
              <li key={t.id} className={cn('flex flex-col', right ? 'items-end' : 'items-start')}>
                <span className="mb-1 px-1 text-caption text-ink-muted">{t.speaker_name}</span>
                <div className={cn('flex max-w-[90%] items-start gap-2 rounded-card px-4 py-3', right ? 'bg-primary-soft' : 'bg-surface-muted')}>
                  <div className="min-w-0">
                    <Hr as="p" className="text-body-lg break-words">
                      {t.hr_text}
                    </Hr>
                    {showTranslation && <p className="mt-0.5 text-label font-normal text-ink-muted">{t.ua_translation}</p>}
                  </div>
                  <AudioButton text={t.hr_text} className="-mr-2 -mt-1" />
                </div>
              </li>
            );
          })}
        </ol>

        {next ? (
          <Button variant="secondary" block className="mt-6" onClick={() => onNext(next.id)}>
            <span className="min-w-0 truncate">Далі: {next.title_ua || next.title_hr}</span>
            <ArrowRight className="size-5 shrink-0" aria-hidden="true" />
          </Button>
        ) : (
          <Button variant="secondary" block className="mt-6" onClick={onBack}>
            До списку діалогів
          </Button>
        )}
      </main>
    </div>
  );
}

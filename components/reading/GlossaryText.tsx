'use client';

import { useMemo, useState, type ReactNode } from 'react';
import { Languages, Lightbulb, Square, Volume2, X } from 'lucide-react';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import IconButton from '@/components/ui/IconButton';
import WordLabels from '@/components/ui/WordLabels';
import ReportButton from '@/components/report/ReportButton';
import { wordLabel } from '@/lib/report-about';
import { DEFAULT_LABELS } from '@/lib/lexeme-labels';
import { glossaryIndex, paragraphs, tokenize, type GlossaryEntry } from '@/lib/reading';
import { cn } from '@/lib/ui';
import { useReadAloud } from './useReadAloud';

/**
 * Хорватський текст зі словничком (§56): «Прослухати», «Переклад», натиснути слово — переклад і форма.
 * Спільний для «Читання» (components/ReadingView.tsx) і етапу «Історія» в уроці (components/lesson/StoryStep.tsx).
 */
export default function GlossaryText({
  bodyHr,
  bodyUa,
  glossary: entries,
  isSign = false,
  highlight,
  wordAction,
  sheetClassName,
}: {
  bodyHr: string;
  bodyUa: string;
  glossary: readonly GlossaryEntry[];
  /** Вивіски (A0): кожен рядок — окрема табличка */
  isSign?: boolean;
  /** Леми (малими), які виділити в тексті, — слова цього уроку */
  highlight?: ReadonlySet<string>;
  /** Дія під перекладом слова, напр. «Зберегти в тренажер» */
  wordAction?: (entry: GlossaryEntry) => ReactNode;
  /** Де стоїть картка слова на комп'ютері, напр. вище за нижню панель уроку */
  sheetClassName?: string;
}) {
  const glossary = useMemo(() => glossaryIndex(entries), [entries]);
  const lines = useMemo(() => paragraphs(bodyHr), [bodyHr]);
  const [selected, setSelected] = useState<GlossaryEntry | null>(null);
  const [showTranslation, setShowTranslation] = useState(false);
  const { playing, toggle: play } = useReadAloud(bodyHr);

  return (
    <>
      <div className="mb-4 flex gap-2">
        <Button size="sm" variant="secondary" onClick={play} aria-pressed={playing}>
          {playing ? <Square className="size-4" aria-hidden="true" /> : <Volume2 className="size-4" aria-hidden="true" />}
          {playing ? 'Зупинити' : 'Прослухати'}
        </Button>
        <Button size="sm" variant="tertiary" onClick={() => setShowTranslation((v) => !v)} aria-pressed={showTranslation}>
          <Languages className="size-4" aria-hidden="true" />
          {showTranslation ? 'Сховати переклад' : 'Переклад'}
        </Button>
      </div>

      <p className="mb-2 text-label text-ink-muted">Натисніть слово, щоб побачити переклад.</p>
      <Card className={cn('mb-4 flex flex-col', isSign ? 'items-center gap-2' : 'gap-3')}>
        {lines.map((line, li) => (
          <Hr
            as="p"
            key={li}
            className={cn(
              'text-body-lg leading-relaxed',
              // Вивіски (A0): кожен рядок — окрема табличка
              isSign && 'w-full rounded-control border-2 border-ink px-3 py-2 text-center font-heading tracking-wide',
            )}
          >
            {tokenize(line).map((seg, si) =>
              seg.word && glossary.has(seg.word) ? (
                <button
                  key={si}
                  type="button"
                  onClick={() => setSelected(glossary.get(seg.word!) ?? null)}
                  className={cn(
                    'rounded-sm px-px underline decoration-line decoration-dotted underline-offset-4 transition-colors duration-150 hover:bg-primary-soft',
                    highlight?.has(glossary.get(seg.word)?.lemma.toLowerCase() ?? '') && 'bg-primary-soft font-semibold text-primary-ink decoration-primary-ink',
                      selected && selected.form === seg.word && 'bg-primary-soft text-primary-ink',
                  )}
                >
                  {seg.text}
                </button>
              ) : (
                <span key={si}>{seg.text}</span>
              ),
            )}
          </Hr>
        ))}
      </Card>

      {showTranslation && (
        <Card className="mb-4 flex flex-col gap-2 bg-surface-muted">
          <p className="text-label text-ink-muted">Переклад</p>
          {paragraphs(bodyUa).map((l, i) => (
            <p key={i} className="text-body">
              {l}
            </p>
          ))}
        </Card>
      )}

      {/* Переклад слова: нижній лист; комп'ютер — картка під текстом, яку видно й посеред довгого тексту */}
      {selected && (
        <div
          role="dialog"
          aria-label={`Слово «${selected.form}»`}
          className={cn('fixed inset-x-0 bottom-0 z-40 mx-auto max-h-[85dvh] max-w-2xl overflow-y-auto rounded-t-hero border border-line bg-surface p-5 pb-[calc(1.25rem+env(safe-area-inset-bottom))] shadow-md animate-fade-in-up wide:sticky wide:max-w-none wide:rounded-card wide:pb-5', sheetClassName)}
        >
          <div className="flex items-start gap-2">
            <div className="min-w-0 flex-1">
              <Hr as="p" className="font-heading text-word">
                {selected.lemma}
              </Hr>
              {selected.pos && <p className="text-caption text-ink-muted">{selected.pos}</p>}
              <p className="mt-1 text-body-lg">{selected.ua}</p>
              {(selected.labels || selected.standard_lemma) && (
                <WordLabels
                  labels={selected.labels ?? DEFAULT_LABELS}
                  standardLemma={selected.standard_lemma}
                  className="mt-1.5"
                />
              )}
            </div>
            <AudioButton text={selected.lemma} label={`Прослухати «${selected.lemma}»`} />
            <IconButton label="Закрити переклад" onClick={() => setSelected(null)}>
              <X className="size-5" aria-hidden="true" />
            </IconButton>
          </div>
          {(selected.gram || selected.form !== selected.lemma.toLowerCase()) && (
            <div className="mt-3 flex gap-2 rounded-control border border-warning-line bg-warning-soft p-3 text-warning-ink">
              <Lightbulb className="mt-0.5 size-4 shrink-0" aria-hidden="true" />
              <div className="min-w-0 text-label font-normal">
                <p>
                  <span className="sr-only">Граматика: </span>
                  у тексті — <Hr className="font-semibold">{selected.form}</Hr>
                </p>
                {selected.gram && <p className="mt-0.5">{selected.gram}</p>}
              </div>
            </div>
          )}
          {wordAction?.(selected)}
          <ReportButton
            key={selected.form}
            about={{ target: 'word', context: { title: `«${selected.form}» у тексті: ${lines[0]}`, shown: wordLabel(selected.lemma, selected.ua) } }}
            text="Повідомити про помилку"
            className="mt-2 -ml-3 text-ink-muted"
          />
        </div>
      )}
    </>
  );
}

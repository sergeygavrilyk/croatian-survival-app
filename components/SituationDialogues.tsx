'use client';

import { useEffect, useRef } from 'react';
import { ArrowRight, ChevronRight, Eye, EyeOff } from 'lucide-react';
import { dialogueStore, useDialogueTurns } from '@/components/useDialogueTurns';
import { useOnline } from '@/components/useOnline';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import ErrorState from '@/components/ui/ErrorState';
import Hr from '@/components/ui/Hr';
import LevelBadge from '@/components/ui/LevelBadge';
import Skeleton from '@/components/ui/Skeleton';
import ReportButton from '@/components/report/ReportButton';
import { lineItems } from '@/lib/report-about';
import type { DialogueTurn } from '@/lib/dialogue-lines';
import { levelStyle } from '@/lib/levels';
import { groupByLevel } from '@/lib/situations';
import { cn } from '@/lib/ui';
import { WIDE_QUERY } from '@/lib/wide';

/** Рядок списку: лише назва. Репліки приходять, коли діалог відкрили (lib/dialogue-lines.ts). */
export interface SituationDialogue {
  id: string;
  title_ua: string | null;
  title_hr: string | null;
  level: string | null;
}

/** id рядка діалогу в списку — туди повертається фокус після «Назад». */
export const dialogueRowId = (id: string) => `dialogue-${id}`;

/** Назви діалогів за рівнями (UI-011, 2026-12-23): дотик відкриває один діалог, а не всі одразу на сторінці. */
export function DialogueTitles({
  dialogues,
  currentId,
  onOpen,
}: {
  dialogues: SituationDialogue[];
  /** Комп'ютер: діалог, показаний поруч зі списком */
  currentId: string | null;
  onOpen: (id: string) => void;
}) {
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
                    aria-current={d.id === currentId || undefined}
                    // Мишка над рядком чи палець торкнувся — репліки вже в дорозі
                    onPointerEnter={() => dialogueStore.preload(d.id)}
                    onPointerDown={() => dialogueStore.preload(d.id)}
                    onClick={() => onOpen(d.id)}
                    className={cn(
                      'flex min-h-14 w-full scroll-my-24 items-center gap-3 px-4 py-2.5 text-left transition-colors duration-150 focus-visible:-outline-offset-2',
                      d.id === currentId ? 'wide:bg-primary-soft wide:text-primary-ink' : 'hover:bg-surface-muted',
                    )}
                  >
                    <span className="min-w-0 flex-1">
                      <span className="block text-body font-semibold">{d.title_ua || d.title_hr}</span>
                      {d.title_hr && d.title_ua && (
                        <Hr as="span" className="block text-label font-normal text-ink-muted">
                          {d.title_hr}
                        </Hr>
                      )}
                    </span>
                    <ChevronRight className="size-5 shrink-0 text-ink-subtle wide:hidden" aria-hidden="true" />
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

/**
 * Один діалог: репліки-хмаринки, переклад можна сховати, внизу — наступний діалог списку. На телефоні — на весь екран
 * (назва — у шапці сторінки); на комп'ютері — картка праворуч від списку: лишається на місці, поки гортають назви.
 */
export function DialoguePane({
  dialogue,
  initialTurns,
  next,
  showTranslation,
  onToggleTranslation,
  onBack,
  onNext,
}: {
  dialogue: SituationDialogue;
  /** Репліки із сервера — коли сторінку відкрито одразу на цьому діалозі (`?d=<id>`) */
  initialTurns: DialogueTurn[] | null;
  /** Наступний у списку (з урахуванням вибраного рівня); null — останній */
  next: SituationDialogue | null;
  showTranslation: boolean;
  onToggleTranslation: () => void;
  onBack: () => void;
  onNext: (id: string) => void;
}) {
  const pane = useRef<HTMLElement>(null);
  // Відкрили діалог або перейшли до наступного — з початку. Телефон: фокус на вміст (читач екрана й клавіатура);
  // комп'ютер: фокус лишається в списку чи на «Далі», а рядок діалогу видно в списку
  useEffect(() => {
    if (window.matchMedia(WIDE_QUERY).matches) {
      pane.current?.scrollTo(0, 0);
      document.getElementById(dialogueRowId(dialogue.id))?.scrollIntoView({ block: 'nearest' });
      return;
    }
    window.scrollTo(0, 0);
    pane.current?.focus({ preventScroll: true });
  }, [dialogue.id]);

  const { turns, failed, retry } = useDialogueTurns(dialogue.id, initialTurns);
  const online = useOnline();
  const ready = turns !== null;
  const nextId = next?.id ?? null;
  // Наступний діалог — наперед, щоб «Далі» відкривало одразу
  useEffect(() => {
    if (ready && nextId) dialogueStore.preload(nextId);
  }, [ready, nextId]);

  const title = dialogue.title_ua || dialogue.title_hr || 'Діалог';
  const speakers = [...new Set(turns?.map((t) => t.speaker_name))];

  return (
    <section
      ref={pane}
      tabIndex={-1}
      aria-label={title}
      className="min-w-0 outline-none wide:sticky wide:top-24 wide:max-h-[calc(100dvh-7.5rem)] wide:overflow-y-auto wide:rounded-hero wide:border wide:border-line wide:bg-surface wide:p-5 wide:shadow-sm"
    >
      <div className="mb-2 flex min-h-11 items-center gap-2">
        {dialogue.level && <LevelBadge level={dialogue.level} />}
        <div className="min-w-0 flex-1">
          <h2 className="hidden font-heading text-h2 break-words wide:block">{title}</h2>
          {dialogue.title_ua && dialogue.title_hr && (
            <Hr as="p" className="text-label font-normal text-ink-muted">
              {dialogue.title_hr}
            </Hr>
          )}
        </div>
        <Button variant="tertiary" size="sm" className="-mr-3 min-h-11 shrink-0" onClick={onToggleTranslation}>
          {showTranslation ? <EyeOff className="size-5" aria-hidden="true" /> : <Eye className="size-5" aria-hidden="true" />}
          {showTranslation ? 'Без перекладу' : 'З перекладом'}
        </Button>
        <ReportButton about={{ target: 'dialogue', id: dialogue.id, context: { title }, items: lineItems(turns ?? []) }} className="-mr-3" />
      </div>

      {turns ? (
        <DialogueLines turns={turns} speakers={speakers} showTranslation={showTranslation} />
      ) : failed ? (
        <ErrorState
          title={online ? 'Не вдалося завантажити діалог' : 'Цей діалог відкриється з інтернетом'}
          text={
            online
              ? 'Перевірте інтернет і спробуйте ще раз.'
              : 'Без мережі працюють діалоги, які ви вже відкривали, і всі діалоги збережених уроків.'
          }
          onRetry={retry}
        />
      ) : (
        <LinesLoading />
      )}

      {next ? (
        <Button variant="secondary" block className="mt-6" onClick={() => onNext(next.id)}>
          <span className="min-w-0 truncate">Далі: {next.title_ua || next.title_hr}</span>
          <ArrowRight className="size-5 shrink-0" aria-hidden="true" />
        </Button>
      ) : (
        <Button variant="secondary" block className="mt-6 wide:hidden" onClick={onBack}>
          До списку діалогів
        </Button>
      )}
    </section>
  );
}

function DialogueLines({ turns, speakers, showTranslation }: { turns: DialogueTurn[]; speakers: string[]; showTranslation: boolean }) {
  return (
    <ol className="flex flex-col gap-3">
      {turns.map((t) => {
        const right = speakers.indexOf(t.speaker_name) % 2 === 1;
        return (
          <li key={t.id} className={cn('flex flex-col', right ? 'items-end' : 'items-start')}>
            <span className="mb-1 px-1 text-caption text-ink-muted">{t.speaker_name}</span>
            <div className={cn('flex max-w-[90%] items-start gap-2 rounded-card px-4 py-3', right ? 'bg-primary-soft' : 'bg-surface-muted')}>
              <div className="min-w-0">
                <Hr as="p" className="text-body-lg break-words">
                  {t.hr_text}
                </Hr>
                {showTranslation && t.ua_translation && <p className="mt-0.5 text-label font-normal text-ink-muted">{t.ua_translation}</p>}
              </div>
              <AudioButton text={t.hr_text} className="-mr-2 -mt-1" />
            </div>
          </li>
        );
      })}
    </ol>
  );
}

/** Місце під репліки, поки вони їдуть: сторінка не стрибає. */
function LinesLoading() {
  return (
    <div role="status" className="flex flex-col gap-3">
      <span className="sr-only">Завантаження діалогу…</span>
      {[0, 1, 2, 3].map((i) => (
        <Skeleton key={i} className={cn('h-20 w-3/4', i % 2 === 1 && 'self-end')} />
      ))}
    </div>
  );
}

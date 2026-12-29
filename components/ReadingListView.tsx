import Link from 'next/link';
import { BookOpenText, ChevronDown, ChevronRight, CircleCheck } from 'lucide-react';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import EmptyState from '@/components/ui/EmptyState';
import MascotScene from '@/components/ui/MascotScene';
import ProgressBar from '@/components/ui/ProgressBar';
import TopicIcon from '@/components/ui/TopicIcon';
import { countUk } from '@/lib/format';
import { levelStyle, moduleIcon } from '@/lib/levels';
import { MASCOT_SCENES } from '@/lib/mascot';
import { knownLabel, levelIntro, moduleHeading, planReading, readingMinutes, textTypeIcon, textTypeLabel } from '@/lib/reading';
import { cn } from '@/lib/ui';

export interface ReadingListItem {
  id: string;
  code: string;
  text_type: string;
  module_order: number | null;
  title_ua: string;
  title_hr: string;
  word_count: number;
  known_ratio: number | null;
}

export interface ReadingModule {
  order: number;
  title_ua: string;
}

/**
 * Список текстів одного рівня (§6; UI-013, 2026-12-23): «Далі почитайте» → непрочитані за модулями → згорнуті «Прочитані».
 * Усе прочитано — далматинець радіє й кличе на наступний рівень. Прочитане позначено іконкою й текстом (§98).
 */
export default function ReadingListView({
  level = 'A1',
  items,
  modules,
  progress,
  nextLevel = null,
}: {
  level?: string;
  items: ReadingListItem[];
  modules: ReadingModule[];
  /** id тексту → правильних відповідей / питань */
  progress: Record<string, { correct: number; total: number }>;
  /** Найближчий вищий рівень, де ще є непрочитане; null — такого немає */
  nextLevel?: { code: string; left: number } | null;
}) {
  if (items.length === 0) {
    return (
      <EmptyState
        icon={<BookOpenText className="size-6" aria-hidden="true" />}
        title={`Текстів ${level} поки немає`}
        text="Тут з’являться короткі тексти: вивіски, повідомлення, оголошення, меню, листи й історії — з перекладом кожного слова."
      />
    );
  }
  const { next, groups, read } = planReading(items, (id) => Boolean(progress[id]));
  const heading = (order: number) => moduleHeading(level, order, modules.find((m) => m.order === order)?.title_ua);
  const lv = levelStyle(level);

  return (
    <div className="flex flex-col gap-5">
      {read.length === 0 && <p className="text-body text-ink-muted">{levelIntro(level)}</p>}
      <div className="flex items-center gap-3">
        <div className="flex-1">
          <ProgressBar value={read.length} max={items.length} label={`Прочитано текстів ${level}`} barClassName={lv.bar} />
        </div>
        <p className="text-label font-normal text-ink-muted">
          {read.length} з {items.length} прочитано
        </p>
      </div>

      {next ? <NextText text={next} level={level} /> : <AllRead level={level} nextLevel={nextLevel} />}

      {groups.map((g) => (
        <section key={g.order} className="flex flex-col gap-2" aria-labelledby={`reading-module-${g.order}`}>
          <h2 id={`reading-module-${g.order}`} className="flex items-center gap-2 text-label text-ink-muted">
            {g.order > 0 && (
              <span aria-hidden="true" className="shrink-0">
                <TopicIcon level={level} icon={moduleIcon(level, g.order)} className="size-6" />
              </span>
            )}
            {heading(g.order)}
          </h2>
          <TextRows texts={g.items} level={level} progress={progress} />
        </section>
      ))}

      {read.length > 0 && (
        <details className="group">
          <summary className="flex min-h-12 cursor-pointer list-none items-center gap-2 rounded-card border border-line bg-surface px-4 text-label shadow-sm [&::-webkit-details-marker]:hidden">
            <CircleCheck className="size-5 shrink-0 text-success-ink" aria-hidden="true" />
            <span className="flex-1">Прочитані · {read.length}</span>
            <ChevronDown className="size-5 shrink-0 text-ink-muted transition-transform duration-150 group-open:rotate-180" aria-hidden="true" />
          </summary>
          <div className="mt-3">
            <TextRows texts={read} level={level} progress={progress} />
          </div>
        </details>
      )}
    </div>
  );
}

/** «Вивіски · 1 хв · знайомих слів 100 %» */
function textMeta(t: ReadingListItem): string {
  return [textTypeLabel(t.text_type), `${readingMinutes(t.word_count)} хв`, knownLabel(t.known_ratio)].filter(Boolean).join(' · ');
}

/** Одна головна дія екрана — перший непрочитаний текст. */
function NextText({ text, level }: { text: ReadingListItem; level: string }) {
  const lv = levelStyle(level);
  return (
    <Card hero className="flex flex-col gap-4 p-5" data-testid="reading-next">
      <div className="flex items-center gap-4">
        <span className={cn('flex size-14 shrink-0 items-center justify-center rounded-card text-3xl leading-none', lv.soft)} aria-hidden="true">
          {textTypeIcon(text.text_type)}
        </span>
        <div className="min-w-0">
          <p className={cn('text-label', lv.ink)}>Далі почитайте</p>
          <h2 className="font-heading text-h2">{text.title_ua}</h2>
          <Hr as="p" className="text-body text-ink-muted">
            {text.title_hr}
          </Hr>
        </div>
      </div>
      <p className="text-label font-normal text-ink-muted">{textMeta(text)}</p>
      <Button href={`/reading/${text.id}`} block>
        Читати
      </Button>
    </Card>
  );
}

function AllRead({ level, nextLevel }: { level: string; nextLevel: { code: string; left: number } | null }) {
  return (
    <Card hero className="flex flex-col items-center p-5 text-center" data-testid="reading-all-read">
      <MascotScene scene="no-mistakes" audio={<AudioButton text={MASCOT_SCENES['no-mistakes'].hr} />} />
      <h2 className="font-heading text-h2">Усі тексти {level} прочитано</h2>
      {nextLevel ? (
        <>
          <p className="mt-1 mb-4 text-body text-ink-muted">
            На рівні {nextLevel.code} — ще {countUk(nextLevel.left, ['текст', 'тексти', 'текстів'])}.
          </p>
          <Button href={`/reading?level=${nextLevel.code}`} block>
            До текстів {nextLevel.code}
          </Button>
        </>
      ) : (
        <p className="mt-1 text-body text-ink-muted">Будь-який текст можна прочитати ще раз — він у списку нижче.</p>
      )}
    </Card>
  );
}

function TextRows({ texts, level, progress }: { texts: ReadingListItem[]; level: string; progress: Record<string, { correct: number; total: number }> }) {
  const lv = levelStyle(level);
  return (
    <Card className="overflow-hidden p-0">
      <ul className="divide-y divide-line">
        {texts.map((t) => {
          const done = progress[t.id];
          return (
            <li key={t.id}>
              <Link
                href={`/reading/${t.id}`}
                className="flex min-h-14 items-center gap-3 px-4 py-2.5 transition-colors duration-150 hover:bg-surface-muted focus-visible:-outline-offset-2"
              >
                <span className={cn('flex size-11 shrink-0 items-center justify-center rounded-card text-2xl leading-none', lv.soft)} aria-hidden="true">
                  {textTypeIcon(t.text_type)}
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block text-body font-semibold">{t.title_ua}</span>
                  <Hr as="span" className="block text-label font-normal text-ink-muted">
                    {t.title_hr}
                  </Hr>
                  {!done && <span className="block text-caption text-ink-muted">{textMeta(t)}</span>}
                </span>
                {done ? (
                  <span className="flex shrink-0 items-center gap-1 text-label text-success-ink">
                    <CircleCheck className="size-5" aria-hidden="true" />
                    {done.correct}/{done.total}
                    <span className="sr-only"> — прочитано</span>
                  </span>
                ) : (
                  <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
                )}
              </Link>
            </li>
          );
        })}
      </ul>
    </Card>
  );
}

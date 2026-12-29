'use client';

import { useState, useTransition } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { ArrowRight, BookOpen, Check, ChevronDown, ChevronRight, ClipboardCheck, Play, Puzzle, Sparkles } from 'lucide-react';
import { assessmentSlug, type LevelTestLinks } from '@/lib/assessment';
import { currentLesson, lessonsHref, type CurrentLesson } from '@/lib/curriculum';
import { grammarLevelHref, grammarReviewHref } from '@/lib/grammar';
import { levelTabs } from '@/lib/level-tabs';
import { assessmentIcon, levelStyle, moduleIcon } from '@/lib/levels';
import { moduleTrack } from '@/lib/module-track';
import { moduleCardTitles } from '@/lib/module-titles';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';
import Button from '@/components/ui/Button';
import OfflinePendingNote from '@/components/OfflinePendingNote';
import EmptyState from '@/components/ui/EmptyState';
import ErrorState from '@/components/ui/ErrorState';
import Hr from '@/components/ui/Hr';
import ProgressBar from '@/components/ui/ProgressBar';
import SegmentedLinks from '@/components/ui/SegmentedLinks';
import TopicIcon from '@/components/ui/TopicIcon';

export interface CurriculumModule {
  id: string;
  level_code: string;
  title_ua: string;
  title_hr: string | null;
  description: string | null;
  order_index: number;
  /** Вид модуля (lib/module-track.ts) */
  track?: string;
}

export interface CurriculumUnit {
  id: string;
  module_id: string;
  title_ua: string;
  title_hr: string | null;
  order_index: number;
}

export interface CurriculumLesson {
  id: string;
  unit_id: string;
  title_ua: string;
  title_hr: string | null;
}

/**
 * «Уроки» (UI-003, 2026-10-20 — на дизайн-системі): рівні → модулі → юніти → уроки.
 * З 2026-10-27: угорі — «Граматика рівня», у кінці рівня — «Підсумок граматики» перед фінальною перевіркою.
 * Кожен рівень — свій колір, кожен модуль — тематична іконка (lib/levels.ts, рішення власника 2026-10-20).
 * З 2026-10-21 дані бере сервер (app/lessons/page.tsx, §75): рівень — в адресі (?level=A1),
 * тут — лише розгортання модулів. З 2026-12-23 модуль, у якому людина зараз, — першим, карткою «Ви тут» з кнопкою. Офлайн (§76) — сторінку, як і решту, кешує PWA.
 * Комп'ютер і горизонтальний iPad (UI-009): модулі ліворуч (від 1280 px уроки модуля — у дві колонки); рівень, прогрес, граматика й перевірки — праворуч.
 */
export default function LessonsView({
  level: activeLevel,
  levels,
  modules,
  beyond,
  unitsByModule,
  lessonsByUnit,
  completedIds: completed,
  progressFailed,
  tests,
  failed,
}: {
  level: string;
  /** Рівні, у яких уже є уроки (з бази) */
  levels: readonly string[];
  modules: CurriculumModule[];
  /** «Поза рівнем»: додаткові й 18+ (вже лише видимі людині) */
  beyond: CurriculumModule[];
  unitsByModule: Record<string, CurriculumUnit[]>;
  lessonsByUnit: Record<string, CurriculumLesson[]>;
  completedIds: string[];
  /** Прогрес не завантажився — не вгадуємо, де людина */
  progressFailed: boolean;
  /** Опубліковані перевірки рівня (з бази) */
  tests: LevelTestLinks;
  failed: boolean;
}) {
  const router = useRouter();
  const [, startRetry] = useTransition();
  const completedIds = new Set(completed);
  const current = progressFailed ? null : currentLesson(modules.map((m) => m.id), unitsByModule, lessonsByUnit, completedIds);
  const here = modules.find((m) => m.id === current?.moduleId);
  const ordered = here ? [here, ...modules.filter((m) => m !== here)] : modules;
  // Розгорнуто перший у списку: де людина зараз, а якщо рівень пройдено — перший модуль рівня
  const [expandedModuleId, setExpandedModuleId] = useState<string | null>(ordered[0]?.id ?? null);

  const assessed = tests.any;
  const levelLessons = modules.flatMap((m) => (unitsByModule[m.id] ?? []).flatMap((u) => lessonsByUnit[u.id] ?? []));
  const levelDone = levelLessons.filter((l) => completedIds.has(l.id)).length;
  const lv = levelStyle(activeLevel);
  const moduleCard = (mod: CurriculumModule) => (
    <ModuleCard
      key={mod.id}
      mod={mod}
      current={mod === here ? current : null}
      isExpanded={mod.id === expandedModuleId}
      onToggle={() => setExpandedModuleId(mod.id === expandedModuleId ? null : mod.id)}
      unitsByModule={unitsByModule}
      lessonsByUnit={lessonsByUnit}
      completedIds={completedIds}
      tests={tests}
    />
  );

  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <header className={cn('mx-auto max-w-2xl px-5 pt-[calc(2.5rem+env(safe-area-inset-top))] lg:pt-8 wide:pb-4', WIDE_CONTAINER)}>
        <h1 className="font-heading text-h1">Уроки</h1>
      </header>

      <main
        className={cn(
          'mx-auto flex max-w-2xl flex-col gap-4 px-5 wide:grid wide:grid-cols-[minmax(0,1fr)_17.5rem] wide:items-start wide:gap-5 xl:grid-cols-[minmax(0,1fr)_19.5rem]',
          WIDE_CONTAINER,
        )}
      >
        <div className="flex flex-col gap-4 wide:sticky wide:top-6 wide:col-start-2">
          <div className="wide:order-2 wide:rounded-card wide:border wide:border-line wide:bg-surface wide:p-4 wide:shadow-sm">
            <p className={cn('text-label wide:font-heading wide:text-h3', lv.ink)}>
              {activeLevel} · {lv.name}
            </p>
            <p className="text-label font-normal text-ink-muted">{lv.goal}</p>
            {!failed && !progressFailed && levelLessons.length > 0 && (
              <div className="mt-3 hidden flex-col gap-1.5 wide:flex">
                <ProgressBar value={levelDone} max={levelLessons.length} label={`Пройдено уроків ${activeLevel}`} className="h-1.5" barClassName={lv.bar} />
                <p className="text-caption text-ink-subtle">
                  Пройдено {levelDone} з {levelLessons.length} уроків
                </p>
              </div>
            )}
          </div>
          <OfflinePendingNote className="items-start wide:order-last" />
          {levels.length > 1 && (
            <SegmentedLinks items={levelTabs(levels, lessonsHref)} activeHref={lessonsHref(activeLevel)} label="Рівень" className="wide:order-1" />
          )}
          {/* Телефон — дві маленькі плитки в ряд (лише іконка й слово), ширше — з поясненням */}
          {!failed && modules.length + beyond.length > 0 && (
            <div className={cn('grid gap-3 wide:order-3', assessed && 'grid-cols-2 wide:grid-cols-1')}>
              <Link
                href={grammarLevelHref(activeLevel)}
                aria-label={`Граматика рівня ${activeLevel}`}
                className={cn(
                  'flex min-h-14 items-center gap-2 rounded-card border bg-surface px-3 py-2 shadow-sm sm:min-h-16 sm:gap-3 sm:border-2 sm:p-4 transition-colors duration-150 hover:bg-surface-muted',
                  lv.line,
                )}
              >
                <span className={cn('flex size-9 shrink-0 items-center justify-center rounded-full sm:size-10', lv.solid)}>
                  <Puzzle className="size-5" aria-hidden="true" />
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block font-heading text-label text-ink sm:text-h3">
                    Граматика<span className="hidden sm:inline"> рівня {activeLevel}</span>
                  </span>
                  <span className="hidden text-label font-normal text-ink-muted sm:block">Усі правила рівня в одному місці</span>
                </span>
                <ChevronRight className="hidden size-5 shrink-0 text-ink-subtle sm:block" aria-hidden="true" />
              </Link>
              {assessed && (
                <Link
                  href={`/lessons/tests?level=${activeLevel}`}
                  aria-label={`Перевірки рівня ${activeLevel}`}
                  className="flex min-h-14 items-center gap-2 rounded-card border border-line bg-surface px-3 py-2 sm:min-h-16 sm:gap-3 sm:p-4 shadow-sm transition-colors duration-150 hover:bg-surface-muted"
                >
                  <span className={cn('flex size-9 shrink-0 items-center justify-center rounded-full sm:size-10', lv.soft, lv.ink)}>
                    <ClipboardCheck className="size-5" aria-hidden="true" />
                  </span>
                  <span className="min-w-0 flex-1">
                    <span className="block font-heading text-label text-ink sm:text-h3">
                      Перевірки<span className="hidden sm:inline"> рівня {activeLevel}</span>
                    </span>
                    <span className="hidden text-label font-normal text-ink-muted sm:block">Після модуля, середина й фінал: розумію, кажу, спілкуюся, переказую</span>
                  </span>
                  <ChevronRight className="hidden size-5 shrink-0 text-ink-subtle sm:block" aria-hidden="true" />
                </Link>
              )}
            </div>
          )}
        </div>

        <div className="flex min-w-0 flex-col gap-4 wide:col-start-1 wide:row-start-1">
          {failed ? (
            <ErrorState
              text="Не вдалося завантажити уроки. Перевірте інтернет і спробуйте ще раз."
              onRetry={() => startRetry(() => router.refresh())}
            />
          ) : modules.length + beyond.length === 0 ? (
            <EmptyState
              icon={<BookOpen className="size-6" aria-hidden="true" />}
              title={`Уроки рівня ${activeLevel} ще готуються`}
              text="Поки що вчіть уроки попередніх рівнів — вони вже відкриті."
              action={
                <Button variant="secondary" href={lessonsHref('A0')}>
                  До уроків A0
                </Button>
              }
            />
          ) : (
            <>
              {ordered.map((mod) => moduleCard(mod))}

              <div className="mt-2 flex items-center gap-3" aria-hidden="true">
                <span className="h-px flex-1 bg-line-strong" />
                <span className="text-caption uppercase tracking-wide text-ink-muted">Кінець рівня</span>
                <span className="h-px flex-1 bg-line-strong" />
              </div>
              <Link
                href={grammarReviewHref(activeLevel)}
                className={cn(
                  'flex min-h-16 items-center gap-3 rounded-card border-2 border-dashed p-4 transition-colors duration-150 hover:bg-surface',
                  lv.line,
                  lv.soft,
                )}
              >
                <span className={cn('flex size-10 shrink-0 items-center justify-center rounded-full bg-surface', lv.ink)}>
                  <Sparkles className="size-5" aria-hidden="true" />
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block font-heading text-h3 text-ink">Підсумок граматики {activeLevel}</span>
                  <span className="block text-label font-normal text-ink-muted">Згадати все й потренувати слабке перед фінальною перевіркою · ~15 хв</span>
                </span>
                <ChevronRight className={cn('size-5 shrink-0', lv.ink)} aria-hidden="true" />
              </Link>
              {tests.final && (
                <Link
                  href={`/assessment/${assessmentSlug(activeLevel, 'final')}`}
                  className="flex min-h-16 items-center gap-3 rounded-card border border-line bg-surface p-4 shadow-sm transition-colors duration-150 hover:bg-surface-muted"
                >
                  <span className={cn('flex size-10 shrink-0 items-center justify-center rounded-full text-xl leading-none', lv.soft)} aria-hidden="true">
                    <TopicIcon level={activeLevel} icon={assessmentIcon('final', activeLevel)} />
                  </span>
                  <span className="min-w-0 flex-1">
                    <span className="block font-heading text-h3 text-ink">Фінальна перевірка {activeLevel}</span>
                    <span className="block text-label font-normal text-ink-muted">Розумію, кажу, спілкуюся, переказую</span>
                  </span>
                  <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
                </Link>
              )}

              {beyond.length > 0 && (
                <section aria-labelledby="beyond-title" className="mt-4 flex flex-col gap-4">
                  <div>
                    <h2 id="beyond-title" className="font-heading text-h2">
                      Поза рівнем
                    </h2>
                    <p className="text-label font-normal text-ink-muted">За бажанням: на прогрес рівня {activeLevel} і фінальну перевірку не впливає.</p>
                  </div>
                  {beyond.map((mod) => moduleCard(mod))}
                </section>
              )}
            </>
          )}
        </div>
      </main>
    </div>
  );
}

/** Модуль: картка з прогресом, розгортається в юніти й уроки. `current` — картка «Ви тут» з кнопкою наступного уроку. */
function ModuleCard({
  mod,
  current,
  isExpanded,
  onToggle,
  unitsByModule,
  lessonsByUnit,
  completedIds,
  tests,
}: {
  mod: CurriculumModule;
  current: CurrentLesson | null;
  isExpanded: boolean;
  onToggle: () => void;
  unitsByModule: Record<string, CurriculumUnit[]>;
  lessonsByUnit: Record<string, CurriculumLesson[]>;
  completedIds: ReadonlySet<string>;
  tests: LevelTestLinks;
}) {
  const lv = levelStyle(mod.level_code);
                const moduleUnits = unitsByModule[mod.id] || [];
  const moduleLessons = moduleUnits.flatMap((u) => lessonsByUnit[u.id] || []);
  const doneCount = moduleLessons.filter((l) => completedIds.has(l.id)).length;
  const complete = moduleLessons.length > 0 && doneCount === moduleLessons.length;
  const head = moduleCardTitles(mod.title_ua, mod.title_hr, mod.level_code, mod.order_index);
  const panelId = `module-${mod.id}`;

  return (
    <div
      key={mod.id}
      className={cn(
        'overflow-hidden bg-surface shadow-sm transition-colors duration-150',
        current ? 'rounded-hero border-2' : 'rounded-card border',
        current || isExpanded ? lv.line : 'border-line',
      )}
    >
      <div className={cn(current && 'xl:flex xl:items-center')}>
        <button
          type="button"
          aria-expanded={isExpanded}
          aria-controls={panelId}
          onClick={onToggle}
          className="flex w-full min-w-0 items-center gap-4 p-4 text-left transition-colors duration-150 hover:bg-surface-muted"
        >
          <span
            className={cn('relative flex size-14 shrink-0 items-center justify-center rounded-card text-3xl leading-none', lv.soft)}
            aria-hidden="true"
          >
            <TopicIcon level={mod.level_code} icon={moduleIcon(mod.level_code, mod.order_index, mod.title_hr ?? mod.title_ua)} />
            {complete && (
              <span className="absolute -right-1.5 -bottom-1.5 flex size-6 items-center justify-center rounded-full border-2 border-surface bg-success text-white">
                <Check className="size-3.5" strokeWidth={3} />
              </span>
            )}
          </span>
          <span className="min-w-0 flex-1">
            <span className={cn('flex flex-wrap items-center gap-2 text-caption', current ? 'font-semibold' : 'uppercase tracking-wide', lv.ink)}>
                  {current ? `${current.started ? 'Ви тут' : 'Почніть звідси'} · модуль ${mod.level_code}.${mod.order_index}` : head.kicker}
                  {moduleTrack(mod.track) === 'adult' && (
                    <span className="rounded-full bg-ink px-2 py-0.5 text-surface">18+</span>
                  )}
                </span>
            <span className={cn('block font-heading break-words line-clamp-2', current ? 'text-h2' : 'text-h3')}>{head.title}</span>
            {head.subtitle && (
              <Hr className="block text-label font-normal text-ink-muted line-clamp-1">{head.subtitle}</Hr>
            )}
            {moduleLessons.length > 0 && (
              <span className="mt-2 flex items-center gap-2">
                <ProgressBar
                  value={doneCount}
                  max={moduleLessons.length}
                  label={`Пройдено уроків модуля ${mod.order_index}`}
                  className="h-1.5 flex-1"
                  barClassName={complete ? 'bg-success' : lv.bar}
                />
                <span className={cn('shrink-0 text-caption', complete ? 'text-success-ink' : 'text-ink-subtle')}>
                  {complete ? '🎉 Пройдено!' : `${doneCount} з ${moduleLessons.length}`}
                </span>
              </span>
            )}
          </span>
          <ChevronDown
            className={cn('size-5 shrink-0 text-ink-subtle transition-transform duration-200', isExpanded && 'rotate-180')}
            aria-hidden="true"
          />
        </button>

        {current && (
          <div className="px-4 pb-4 xl:shrink-0 xl:p-4">
            <Button href={`/lesson/${current.lessonId}`} block>
              {current.started ? 'Продовжити урок' : 'Почати перший урок'}
              <ArrowRight className="size-5" aria-hidden="true" />
            </Button>
          </div>
        )}
      </div>

      {isExpanded && (
        <div id={panelId} className="animate-fade-in-up border-t border-line p-4">
          {mod.description && <p className="mb-4 text-body text-ink-muted">{mod.description}</p>}

          {moduleUnits.length === 0 ? (
            <p className="text-label font-normal text-ink-subtle">Уроків поки немає</p>
          ) : (
            <div className="flex flex-col gap-5">
              {moduleUnits.map((unit) => (
                <section key={unit.id} aria-label={unit.title_ua} className="flex flex-col gap-2">
                  {moduleUnits.length > 1 && (
                    <h3 className="text-label text-ink-muted">
                      Юніт {unit.order_index}: {unit.title_ua}
                    </h3>
                  )}
                  {(lessonsByUnit[unit.id] || []).length === 0 ? (
                    <p className="text-label font-normal text-ink-subtle">Уроків поки немає</p>
                  ) : (
                    <ul className="flex flex-col gap-2 xl:grid xl:grid-cols-2">
                      {(lessonsByUnit[unit.id] || []).map((lesson) => {
                        const done = completedIds.has(lesson.id);
                        const nextUp = lesson.id === current?.lessonId;
                        return (
                          <li key={lesson.id}>
                            <Link
                              href={`/lesson/${lesson.id}`}
                              aria-label={done ? `${lesson.title_ua} — пройдено` : lesson.title_ua}
                              className={cn(
                                'relative isolate flex h-full min-h-14 items-center gap-3 rounded-control border px-4 py-3 transition-colors duration-150 active:scale-[0.98]',
                                done
                                  ? 'border-success-line bg-success-soft hover:bg-success-soft/70'
                                  : 'border-line bg-surface hover:bg-surface-muted',
                              )}
                            >
                              {/* Комп'ютер: урок, з якого продовжити, підсвічено — у двох колонках його важче знайти */}
                              {nextUp && <span aria-hidden="true" className={cn('absolute -inset-px -z-10 hidden rounded-control border wide:block', lv.line, lv.soft)} />}
                              <span
                                className={cn(
                                  'flex size-9 shrink-0 items-center justify-center rounded-full',
                                  done ? 'bg-success text-white' : cn(lv.soft, lv.ink),
                                )}
                                aria-hidden="true"
                              >
                                {done ? <Check className="size-5" strokeWidth={3} /> : <Play className="size-4 translate-x-px fill-current" />}
                              </span>
                              <span className="min-w-0 flex-1">
                                <span className="block text-body font-semibold text-ink">{lesson.title_ua}</span>
                                {lesson.title_hr && (
                                  <Hr className="block text-label font-normal text-ink-muted">{lesson.title_hr}</Hr>
                                )}
                                {done && <span className="mt-0.5 block text-caption text-success-ink xl:hidden">Пройдено · можна повторити</span>}
                              </span>
                              <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
                            </Link>
                          </li>
                        );
                      })}
                    </ul>
                  )}
                </section>
              ))}
            </div>
          )}

          {tests.moduleIds.includes(mod.id) && moduleUnits.length > 0 && (
            <Link
              href={`/assessment/${assessmentSlug(mod.level_code, 'module', mod.order_index)}`}
              className={cn(
                'mt-4 flex min-h-12 items-center gap-3 rounded-control border px-4 py-3 transition-colors duration-150 hover:bg-surface',
                lv.line,
                lv.soft,
                lv.ink,
              )}
            >
              <ClipboardCheck className="size-5 shrink-0" aria-hidden="true" />
              <span className="min-w-0 flex-1 text-body font-semibold">Перевірка модуля · ~5 хв</span>
              <ChevronRight className="size-5 shrink-0" aria-hidden="true" />
            </Link>
          )}
        </div>
      )}
    </div>
  );
}

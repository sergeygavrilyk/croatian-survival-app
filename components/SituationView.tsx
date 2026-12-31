'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import { useSearchParams } from 'next/navigation';
import { OFFLINE_COPY_PHRASES } from '@/lib/offline-refresh';
import { CloudOff, ListChecks, Mic, RotateCcw, Sparkles } from 'lucide-react';
import PageHeader from '@/components/ui/PageHeader';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import ProgressBar from '@/components/ui/ProgressBar';
import EmptyState from '@/components/ui/EmptyState';
import ErrorState from '@/components/ui/ErrorState';
import SessionDone from '@/components/ui/SessionDone';
import TopicIcon from '@/components/ui/TopicIcon';
import SpeakingPractice from '@/components/SpeakingPractice';
import { DialoguePane, DialogueTitles, ListHeading, dialogueRowId, type SituationDialogue } from '@/components/SituationDialogues';
import ReportButton from '@/components/report/ReportButton';
import { track } from '@/lib/analytics-client';
import { wordLabel } from '@/lib/report-about';
import type { DialogueTurn } from '@/lib/dialogue-lines';
import { countUk } from '@/lib/format';
import { LEVEL_CODES, levelStyle } from '@/lib/levels';
import { startLevel, topicOf, type DialogueTopic } from '@/lib/dialogue-topics';
import { LEVEL_FILTER_FROM, groupPhrases, shortTranslation } from '@/lib/phrase-groups';
import type { SituationPhraseRow } from '@/lib/situation-repo-supabase';
import { speakCroatian } from '@/utils/speech';
import { useWide } from '@/components/useWide';
import { cn, shuffle } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';
import { seededRandom } from '@/lib/random';
import {
  ALL_LEVELS,
  groupByLevel,
  levelFilterOptions,
  matchesLevel,
  nextById,
  type LevelFilterOption,
  type SituationInfo,
} from '@/lib/situations';

export type SituationPhrase = SituationPhraseRow;

export type { SituationDialogue };

type Tab = 'phrases' | 'dialogues';

/** Ключ рівня для діалогів, у яких рівня немає. */
const NO_LEVEL = 'none';

/**
 * Екран ситуації: фрази (список або «Перевір себе») і діалоги (docs/DESIGN_SYSTEM.md §9.4).
 * UI-016 (2026-12-31): угорі — розмова з AI, фрази — групами за метою (lib/phrase-groups.ts), «Перевір себе» й «Говорити» —
 * у смузі над навігацією; діалоги — рівень людини, далі «Почніть із цих» і теми (lib/dialogue-topics.ts).
 * UI-011 (2026-12-23): діалоги — спершу назви, відкритий — в адресі
 * (`?d=<id>`), тож «Назад» телефона повертає до списку, а не виходить із ситуації.
 * Комп'ютер (UI-009): список і діалог поруч; нічого не вибрано — показуємо перший.
 */
export default function SituationView({
  situation,
  phrases,
  dialogues,
  topics = {},
  myLevel = null,
  openedTurns = null,
  loadError,
  roleplay,
  seed,
  dialoguesOnline = 0,
}: {
  situation: SituationInfo;
  phrases: SituationPhrase[];
  /** Лише назви; репліки — коли діалог відкрили */
  dialogues: SituationDialogue[];
  /** Теми діалогів за ключем `dialogue.topic` */
  topics?: Readonly<Record<string, DialogueTopic>>;
  /** Рівень людини з профілю — з нього відкриваються діалоги */
  myLevel?: string | null;
  /** Репліки діалогу, з яким відкрито сторінку (`?d=<id>`) */
  openedTurns?: { id: string; turns: DialogueTurn[] } | null;
  loadError?: boolean;
  /**
   * Копія для офлайну (§76, 2026-11-16): сторінку збережено наперед лише з фразами, а стільки діалогів
   * відкриються з інтернетом. 0 — звичайна сторінка.
   */
  dialoguesOnline?: number;
  /** Seed перемішування з сервера (newSeed): порядок фраз без Math.random під час рендеру (lib/random.ts) */
  seed: string;
  /** Рольова гра з AI для цієї ситуації (VS-004) */
  roleplay?: { titleUa: string; turns: number } | null;
}) {
  const openId = useSearchParams().get('d');
  const [tab, setTab] = useState<Tab>(phrases.length > 0 && !openId ? 'phrases' : 'dialogues');
  const [practice, setPracticeMode] = useState<'recall' | 'speak' | null>(null);
  // Кожен новий запуск вправи — свій порядок фраз (seed сторінки + номер запуску)
  const [runs, setRuns] = useState(0);
  const setPractice = (next: 'recall' | 'speak' | null) => {
    if (next) setRuns((n) => n + 1);
    setPracticeMode(next);
  };
  const practiceSeed = `${seed}:${runs}`;

  // Фільтр фраз за рівнем (запит власника 2026-11-14): «Перевір себе» і «Говорити» — лише вибрані фрази
  const [phraseLevel, setPhraseLevel] = useState<string>(ALL_LEVELS);
  const phraseLevelOptions = useMemo(() => (phrases.length < LEVEL_FILTER_FROM ? [] : levelFilterOptions(phrases.map((p) => p.cefr))), [phrases]);
  const visiblePhrases = useMemo(() => phrases.filter((p) => matchesLevel(p.cefr, phraseLevel)), [phrases, phraseLevel]);

  // Діалоги: рівень і «без перекладу» лишаються, поки людина переходить між списком і діалогами
  const levelGroups = useMemo(() => groupByLevel(dialogues).map((g) => ({ key: g.level ?? NO_LEVEL, items: g.items })), [dialogues]);
  const [dialogueLevel, setDialogueLevel] = useState<string>(() => {
    const linked = dialogues.find((d) => d.id === openId);
    return linked ? (linked.level ?? NO_LEVEL) : (startLevel(levelGroups.map((g) => g.key), myLevel, LEVEL_CODES) ?? NO_LEVEL);
  });
  const [openTopics, setOpenTopics] = useState<ReadonlySet<string>>(() => {
    const linked = dialogues.find((d) => d.id === openId);
    return new Set(linked ? [topicOf(linked, topics)] : []);
  });
  const toggleTopic = (key: string) =>
    setOpenTopics((prev) => {
      const next = new Set(prev);
      if (!next.delete(key)) next.add(key);
      return next;
    });
  const [showTranslation, setShowTranslation] = useState(true);
  const visibleDialogues = levelGroups.find((g) => g.key === dialogueLevel)?.items ?? [];
  const opened = openId ? (dialogues.find((d) => d.id === openId) ?? null) : null;
  const cameFromList = useRef(false);
  const listScroll = useRef(0);
  const lastOpened = useRef<string | null>(null);
  const isOpen = opened !== null;
  const activeTab: Tab = isOpen ? 'dialogues' : tab;
  const wide = useWide();
  const shown = opened ?? (wide && activeTab === 'dialogues' ? (visibleDialogues[0] ?? null) : null);

  const listUrl = `/situations/${situation.code}`;
  const showDialogue = (id: string) => window.history.replaceState(null, '', `${listUrl}?d=${id}`);
  const openDialogue = (id: string, rowId: string) => {
    if (wide) return showDialogue(id); // список поруч: «Назад» браузера виходить із ситуації, а не гортає діалоги
    listScroll.current = window.scrollY;
    cameFromList.current = true;
    lastOpened.current = rowId;
    window.history.pushState(null, '', `${listUrl}?d=${id}`);
  };
  const nextDialogue = (id: string) => {
    if (!wide) lastOpened.current = dialogueRowId(id);
    const next = dialogues.find((d) => d.id === id);
    if (next) setOpenTopics((prev) => new Set([...prev, topicOf(next, topics)])); // рядок наступного діалогу має бути видно в списку
    showDialogue(id); // «Назад» — одразу до списку, а не через усі діалоги
  };
  const closeDialogue = () => {
    if (cameFromList.current) window.history.back();
    else window.history.replaceState(null, '', listUrl); // відкрили за посиланням: списку в історії немає
  };
  /** Рівень змінили, поки діалог відкрито поруч (комп'ютер): іншого рівня — лишаємо перший зі списку */
  const chooseDialogueLevel = (level: string) => {
    setDialogueLevel(level);
    setOpenTopics(new Set());
    if (opened && (opened.level ?? NO_LEVEL) !== level) window.history.replaceState(null, '', listUrl);
  };
  // Повернулися до списку (кнопкою чи «Назад» телефона) — на те саме місце, фокус на відкритий рядок
  useEffect(() => {
    if (isOpen || !lastOpened.current) return;
    window.scrollTo(0, listScroll.current);
    document.getElementById(lastOpened.current)?.focus({ preventScroll: true });
    lastOpened.current = null;
    cameFromList.current = false;
  }, [isOpen]);

  const tabs: Array<{ key: Tab; label: string; count: number }> = [
    { key: 'phrases', label: 'Фрази', count: phrases.length },
    { key: 'dialogues', label: 'Діалоги', count: dialogues.length || dialoguesOnline },
  ];

  const talkCard = roleplay ? (
    <Card className="flex flex-col gap-3 p-4">
      <div className="flex items-center gap-4">
        <span aria-hidden="true" className="flex size-15 shrink-0 items-center justify-center text-5xl leading-none">
          <TopicIcon icon={situation.emoji} className="size-15" />
        </span>
        <div className="min-w-0 flex-1">
          <h2 className="font-heading text-h3">{roleplay.titleUa}</h2>
          <p className="text-label font-normal text-ink-muted">Коротка розмова з AI, до {roleplay.turns} реплік</p>
        </div>
      </div>
      <Button href={`/situations/${situation.code}/roleplay`} block>
        <Sparkles className="size-5" aria-hidden="true" />
        Почати розмову
      </Button>
    </Card>
  ) : null;
  const practiceButtons = (
    <>
      <Button variant="secondary" className="flex-auto px-3 whitespace-nowrap max-[359px]:[&>svg]:hidden" onClick={() => setPractice('recall')}>
        <ListChecks className="size-5" aria-hidden="true" />
        Перевір себе
      </Button>
      <Button variant="secondary" className="flex-auto px-3 whitespace-nowrap max-[359px]:[&>svg]:hidden" onClick={() => setPractice('speak')}>
        <Mic className="size-5" aria-hidden="true" />
        Говорити
      </Button>
    </>
  );
  const listing = activeTab === 'phrases' && practice === null && phrases.length > 0;

  return (
    // Позначка копії «лише фрази» (§76): після оновлення застосунку її оновлюємо так само, без діалогів (lib/offline-refresh.ts)
    <div className={cn('min-h-screen', listing ? 'pb-48 lg:pb-28 wide:pb-10' : 'pb-28 lg:pb-10')} data-offline-copy={dialoguesOnline > 0 ? OFFLINE_COPY_PHRASES : undefined}>
      {opened && <PageHeader title={opened.title_ua || opened.title_hr || 'Діалог'} wrapTitle onBack={closeDialogue} className="wide:hidden" />}
      <PageHeader
        title={situation.label}
        backHref="/situations"
        wide
        className={opened ? 'hidden wide:block' : undefined}
        action={
          activeTab === 'phrases' && (
            <ReportButton
              about={() => ({
                target: 'phrase',
                context: { title: situation.label },
                items: visiblePhrases.map((p) => ({ id: p.id, label: wordLabel(p.text_hr, p.ukrainian_translation) })),
              })}
            />
          )
        }
      >
        <div role="tablist" aria-label="Розділи ситуації" className="grid grid-cols-2 gap-1 rounded-control bg-surface-muted p-1">
          {tabs.map((t) => (
            <button
              key={t.key}
              type="button"
              role="tab"
              aria-selected={activeTab === t.key}
              disabled={t.count === 0}
              onClick={() => {
                setTab(t.key);
                setPractice(null);
                if (opened && t.key !== 'dialogues') window.history.replaceState(null, '', listUrl);
              }}
              className={cn(
                'min-h-11 rounded-control text-label transition-colors duration-150 disabled:opacity-40',
                activeTab === t.key ? 'bg-surface text-primary-ink shadow-sm' : 'text-ink-muted hover:text-ink',
              )}
            >
              {t.label}
            </button>
          ))}
        </div>
      </PageHeader>

      <main className={cn('mx-auto max-w-2xl px-5', opened ? 'pt-3 wide:pt-4' : 'pt-4', WIDE_CONTAINER)}>
        {loadError && <ErrorState className="py-6" text="Частину даних не вдалося завантажити. Оновіть сторінку." />}

        {activeTab === 'phrases' && (
          <>
            {practice === 'recall' ? (
              <div className="wide:max-w-2xl">
                <PhrasePractice situation={situation.code} phrases={visiblePhrases} seed={practiceSeed} onExit={() => setPractice(null)} />
              </div>
            ) : practice === 'speak' ? (
              <div className="wide:max-w-2xl">
                <SpeakingPractice
                  situation={situation.code}
                  phrases={visiblePhrases}
                  seed={practiceSeed}
                  onExit={() => setPractice(null)}
                  onFallback={() => setPractice('recall')}
                />
              </div>
            ) : (
              <div className="flex flex-col gap-5 wide:grid wide:grid-cols-[20rem_minmax(0,1fr)] wide:items-start xl:grid-cols-[22.5rem_minmax(0,1fr)]">
                <div className="flex flex-col gap-4 wide:sticky wide:top-24">
                  {talkCard}
                  {phrases.length > 0 && (
                    <Card className="hidden flex-col gap-3 p-4 wide:flex">
                      <h2 className="text-label">Потренувати {countUk(visiblePhrases.length, ['фразу', 'фрази', 'фраз'])}</h2>
                      {practiceButtons}
                    </Card>
                  )}
                </div>
                <PhraseList phrases={visiblePhrases} total={phrases.length} levelOptions={phraseLevelOptions} level={phraseLevel} onLevel={setPhraseLevel} />
              </div>
            )}
          </>
        )}

        {activeTab === 'dialogues' && (
          <div className="wide:grid wide:grid-cols-[20rem_minmax(0,1fr)] wide:items-start wide:gap-5 xl:grid-cols-[22.5rem_minmax(0,1fr)]">
            {/* На телефоні відкритий діалог — замість списку */}
            <div className={cn('min-w-0', opened && 'hidden wide:block')}>
              {dialogues.length === 0 && dialoguesOnline > 0 ? (
                <DialoguesOnlineNote />
              ) : (
                <DialogueList
                  levels={levelGroups.map((g) => g.key)}
                  visible={visibleDialogues}
                  topics={topics}
                  openTopics={openTopics}
                  onToggleTopic={toggleTopic}
                  currentId={shown?.id ?? null}
                  level={dialogueLevel}
                  onLevel={chooseDialogueLevel}
                  onOpen={openDialogue}
                />
              )}
              {/* Є лише діалоги — рольова гра тут, інакше до неї не було б входу */}
              {phrases.length === 0 && talkCard && <div className="mt-5">{talkCard}</div>}
            </div>
            {shown && (
              <DialoguePane
                dialogue={shown}
                initialTurns={openedTurns?.id === shown.id ? openedTurns.turns : null}
                next={nextById(visibleDialogues, shown.id)}
                showTranslation={showTranslation}
                onToggleTranslation={() => setShowTranslation((v) => !v)}
                onBack={closeDialogue}
                onNext={nextDialogue}
              />
            )}
          </div>
        )}
      </main>
      {/* Смуга дій над навігацією: телефон і планшет; від 1024 px навігація збоку, від 1120 — кнопки в картці ліворуч */}
      {listing && (
        <div className="fixed inset-x-0 bottom-[calc(4rem+env(safe-area-inset-bottom))] z-30 border-t border-line bg-surface px-5 py-3 lg:bottom-0 lg:left-58 wide:hidden">
          <div className="mx-auto flex max-w-2xl gap-2 md:px-5">{practiceButtons}</div>
        </div>
      )}
    </div>
  );
}

// ---------------------------------------------------------------- Діалоги — лише з інтернетом (копія для офлайну)
function DialoguesOnlineNote() {
  return (
    <Card data-testid="situation-dialogues-online" className="flex animate-fade-in-up items-start gap-3 p-4">
      <CloudOff className="mt-0.5 size-5 shrink-0 text-ink-muted" aria-hidden="true" />
      <div className="min-w-0 flex-1">
        <p className="text-body">Діалоги відкриються з інтернетом. Без мережі тут — фрази ситуації.</p>
        <Button variant="secondary" size="sm" className="mt-3" onClick={() => window.location.reload()}>
          <RotateCcw className="size-5" aria-hidden="true" />
          Оновити сторінку
        </Button>
      </div>
    </Card>
  );
}

// ---------------------------------------------------------------- Фільтр за рівнем (фрази й діалоги)
/**
 * Кнопки рівнів: для довгого списку фраз — «Усі · N», «A0 · N»…, для діалогів — «A0», «A1»… без «Усі» (UI-016): вибраний рівень — у кольорі рівня,
 * `aria-pressed`, ≥ 44 px, гортаються вбік. Порожній список варіантів (рівень лише один) — нічого не показуємо.
 */
function LevelFilter({
  label,
  options,
  value,
  onChange,
}: {
  label: string;
  options: ReadonlyArray<Pick<LevelFilterOption, 'key' | 'label'> & { count?: number }>;
  value: string;
  onChange: (level: string) => void;
}) {
  if (options.length === 0) return null;
  return (
    <div className="scroll-row scroll-fade -mx-5 mb-3 flex gap-2 px-5 pb-1 wide:mx-0 wide:flex-wrap wide:px-0 wide:mask-none" role="group" aria-label={label}>
      {options.map((o) => {
        const active = o.key === value;
        const s = o.key === ALL_LEVELS || o.key === NO_LEVEL ? null : levelStyle(o.key);
        return (
          <button
            key={o.key}
            type="button"
            aria-pressed={active}
            onClick={() => onChange(o.key)}
            className={cn(
              'flex min-h-11 shrink-0 items-center gap-1.5 rounded-full border px-4 text-label transition-colors duration-150 wide:px-3 xl:px-4',
              active
                ? s
                  ? cn(s.line, s.soft, s.ink, 'font-semibold')
                  : 'border-primary bg-primary-soft font-semibold text-primary-ink'
                : 'border-line bg-surface text-ink-muted hover:text-ink',
            )}
          >
            {o.count === undefined ? o.label : `${o.label} · ${o.count}`}
          </button>
        );
      })}
    </div>
  );
}

/**
 * «5 фраз · рівень A1» — лише коли вибрано рівень. Для «Усі» число вже є на вкладці й у фільтрі, тож бачить його
 * тільки читач екрана (aria-live повідомляє про зміну фільтра).
 */
function FilteredCount({ text, level, className }: { text: string; level: string; className?: string }) {
  const all = level === ALL_LEVELS;
  return (
    <p className={all ? 'sr-only' : cn('text-label text-ink-muted', className)} aria-live="polite">
      {text}
      {!all && ` · рівень ${level}`}
    </p>
  );
}

// ---------------------------------------------------------------- Фрази: групи за метою
function PhraseList({
  phrases,
  total,
  levelOptions,
  level,
  onLevel,
}: {
  /** Фрази за вибраним рівнем */
  phrases: SituationPhrase[];
  /** Усього фраз у ситуації (без фільтра) */
  total: number;
  /** Порожньо — фраз небагато, вистачає груп */
  levelOptions: LevelFilterOption[];
  level: string;
  onLevel: (level: string) => void;
}) {
  if (total === 0) {
    return <EmptyState title="Фраз поки немає" text="Перегляньте діалоги цієї ситуації." />;
  }
  return (
    <div className="min-w-0">
      <LevelFilter label="Рівень фраз" options={levelOptions} value={level} onChange={onLevel} />
      <FilteredCount text={countUk(phrases.length, ['фраза', 'фрази', 'фраз'])} level={level} className="mb-3" />
      <div className="flex flex-col gap-5">
        {groupPhrases(phrases).map((g) => {
          const list = g.code === 'fillers' ? <FillerChips phrases={g.items} /> : <PhraseRows phrases={g.items} />;
          if (!g.label) return <div key={g.code}>{list}</div>;
          return (
            <section key={g.code} aria-labelledby={`phrases-${g.code}`} className="flex flex-col gap-2">
              <ListHeading id={`phrases-${g.code}`} count={g.items.length}>
                {g.label}
              </ListHeading>
              {list}
            </section>
          );
        })}
      </div>
    </div>
  );
}

function PhraseRows({ phrases }: { phrases: SituationPhrase[] }) {
  return (
    <Card className="overflow-hidden p-0">
      <ul className="divide-y divide-line">
        {phrases.map((p) => (
          <li key={p.id} className="flex min-h-14 items-center gap-2 py-2.5 pr-2 pl-4">
            <div className="min-w-0 flex-1">
              <Hr as="p" className="font-heading text-body-lg font-semibold break-words">
                {p.text_hr}
              </Hr>
              <p className="text-body text-ink-muted">{p.ukrainian_translation}</p>
            </div>
            <AudioButton text={p.text_hr} />
          </li>
        ))}
      </ul>
    </Card>
  );
}

/** Короткі слівця — плитками: дотик озвучує. */
function FillerChips({ phrases }: { phrases: SituationPhrase[] }) {
  return (
    <ul className="flex flex-wrap gap-2">
      {phrases.map((p) => (
        <li key={p.id}>
          <button
            type="button"
            onClick={() => speakCroatian(p.text_hr)}
            className="min-h-13 rounded-card border border-line bg-surface px-3 py-1.5 text-left transition-colors duration-150 hover:bg-surface-muted"
          >
            <span className="sr-only">Прослухати: </span>
            <Hr as="span" className="block text-body font-semibold">
              {p.text_hr}
            </Hr>
            <span className="block text-caption text-ink-muted">{shortTranslation(p.ukrainian_translation)}</span>
          </button>
        </li>
      ))}
    </ul>
  );
}

// ---------------------------------------------------------------- Фрази: «Перевір себе» (retrieval)
function PhrasePractice({
  situation,
  phrases,
  seed,
  onExit,
}: {
  situation: string;
  phrases: SituationPhrase[];
  seed: string;
  onExit: () => void;
}) {
  const [round, setRound] = useState(0);
  // Нове коло — новий порядок; seed замість Math.random, тож рендер чистий (однаковий на сервері й у браузері)
  const order = useMemo(() => shuffle(phrases, seededRandom(`${seed}:${round}`)), [phrases, seed, round]);
  const [index, setIndex] = useState(0);
  const [revealed, setRevealed] = useState(false);
  const [known, setKnown] = useState(0);
  const shownAt = useRef(0);
  useEffect(() => {
    shownAt.current = Date.now(); // перша фраза показана
  }, []);

  const done = index >= order.length;
  const current = order[index];

  const answer = (success: boolean) => {
    track('exercise_completed', {
      exercise_type: 'phrase_recall',
      source: 'situation',
      situation,
      phrase_id: current.id,
      level: current.cefr ?? undefined,
      success,
      duration_ms: Date.now() - shownAt.current,
    });
    if (success) setKnown((k) => k + 1);
    setRevealed(false);
    setIndex((i) => i + 1);
    shownAt.current = Date.now();
  };

  const restart = () => {
    setRound((r) => r + 1);
    setIndex(0);
    setKnown(0);
    setRevealed(false);
    shownAt.current = Date.now();
  };

  if (done) {
    // Кінець «Перевір себе» — спільний екран кінця сесії (🎉 / 💪 / 🌱, на 🎉 — конфеті)
    return (
      <SessionDone
        correct={known}
        total={order.length}
        barLabel="Фраз згадали самі"
        actions={
          <>
            <Button onClick={restart} block>
              <RotateCcw className="size-5" aria-hidden="true" />
              Ще раз
            </Button>
            <Button variant="tertiary" onClick={onExit} block>
              До списку фраз
            </Button>
          </>
        }
      >
        Згадали самі: {known} з {order.length}.{' '}
        {known === order.length ? 'Усі фрази — без підказок!' : 'Фрази, які не згадали, варто пройти ще раз.'}
      </SessionDone>
    );
  }

  return (
    <div className="flex flex-col gap-4">
      <div className="flex items-center gap-3">
        <ProgressBar value={index} max={order.length} label="Прогрес вправи" />
        <span className="shrink-0 text-label text-ink-muted">
          {index + 1} / {order.length}
        </span>
      </div>

      <Card hero className="flex min-h-64 flex-col">
        <p className="text-label text-ink-muted">Як сказати хорватською?</p>
        <p className="mt-2 font-heading text-h2">{current.ukrainian_translation}</p>

        <div className="mt-6 flex-1" aria-live="polite">
          {revealed && (
            <div className="flex items-start gap-3 rounded-card bg-surface-muted p-4 animate-fade-in-up">
              <Hr as="p" className="min-w-0 flex-1 font-heading text-h2 break-words">
                {current.text_hr}
              </Hr>
              <AudioButton text={current.text_hr} />
            </div>
          )}
        </div>

        <div className="mt-6 grid grid-cols-2 gap-2">
          {revealed ? (
            <>
              <Button variant="secondary" onClick={() => answer(false)}>
                Ще ні
              </Button>
              <Button variant="success" onClick={() => answer(true)}>
                Знав
              </Button>
            </>
          ) : (
            <>
              <Button variant="tertiary" onClick={onExit}>
                Завершити
              </Button>
              <Button onClick={() => setRevealed(true)}>Показати</Button>
            </>
          )}
        </div>
      </Card>
      <p className="text-center text-label font-normal text-ink-muted">
        Спершу скажіть фразу вголос або подумки, потім перевірте себе.
      </p>
    </div>
  );
}

// ---------------------------------------------------------------- Діалоги
function DialogueList({
  levels,
  visible,
  topics,
  openTopics,
  onToggleTopic,
  currentId,
  level,
  onLevel,
  onOpen,
}: {
  /** Рівні, на яких є діалоги, від нижчого */
  levels: string[];
  /** Діалоги вибраного рівня */
  visible: SituationDialogue[];
  topics: Readonly<Record<string, DialogueTopic>>;
  openTopics: ReadonlySet<string>;
  onToggleTopic: (key: string) => void;
  /** Комп'ютер: діалог, показаний поруч */
  currentId: string | null;
  level: string;
  onLevel: (level: string) => void;
  onOpen: (id: string, rowId: string) => void;
}) {
  if (visible.length === 0) {
    return <EmptyState title="Діалогів поки немає" text="Перегляньте фрази цієї ситуації." />;
  }
  return (
    <>
      <LevelFilter
        label="Рівень діалогів"
        options={levels.length < 2 ? [] : levels.map((key) => ({ key, label: key === NO_LEVEL ? 'Без рівня' : key }))}
        value={level}
        onChange={onLevel}
      />
      <DialogueTitles dialogues={visible} topics={topics} openTopics={openTopics} onToggleTopic={onToggleTopic} currentId={currentId} onOpen={onOpen} />
    </>
  );
}

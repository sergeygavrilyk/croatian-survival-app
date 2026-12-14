'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import Link from 'next/link';
import { OFFLINE_COPY_PHRASES } from '@/lib/offline-refresh';
import { ChevronRight, CloudOff, Eye, EyeOff, ListChecks, Mic, RotateCcw, Sparkles } from 'lucide-react';
import PageHeader from '@/components/ui/PageHeader';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import AudioButton from '@/components/ui/AudioButton';
import LevelBadge from '@/components/ui/LevelBadge';
import Button from '@/components/ui/Button';
import ProgressBar from '@/components/ui/ProgressBar';
import EmptyState from '@/components/ui/EmptyState';
import ErrorState from '@/components/ui/ErrorState';
import SessionDone from '@/components/ui/SessionDone';
import SpeakingPractice from '@/components/SpeakingPractice';
import { track } from '@/lib/analytics-client';
import { countUk } from '@/lib/format';
import { levelStyle } from '@/lib/levels';
import { cn, shuffle } from '@/lib/ui';
import { seededRandom } from '@/lib/random';
import {
  ALL_LEVELS,
  levelFilterOptions,
  matchesLevel,
  situationCounts,
  sortedLevels,
  type LevelFilterOption,
  type SituationInfo,
} from '@/lib/situations';

export interface SituationPhrase {
  id: string;
  text_hr: string;
  ukrainian_translation: string;
  cefr: string | null;
}

export interface SituationDialogue {
  id: string;
  title_ua: string | null;
  title_hr: string | null;
  level: string | null;
  turns: Array<{ id: string; speaker_name: string; hr_text: string; ua_translation: string }>;
}

type Tab = 'phrases' | 'dialogues';

/**
 * Екран ситуації: фрази (список або «Перевір себе») і діалоги (docs/DESIGN_SYSTEM.md §9.4).
 * Радісний стиль (§3.4, 2026-10-20): угорі — знак ситуації на фоні кольору першого рівня, бейджі рівнів і кількість.
 */
export default function SituationView({
  situation,
  phrases,
  dialogues,
  loadError,
  roleplay,
  seed,
  dialoguesOnline = 0,
}: {
  situation: SituationInfo;
  phrases: SituationPhrase[];
  dialogues: SituationDialogue[];
  loadError?: boolean;
  /**
   * Копія для офлайну (§76, 2026-11-16): сторінку збережено наперед лише з фразами, а стільки діалогів
   * відкриються з інтернетом. 0 — звичайна сторінка.
   */
  dialoguesOnline?: number;
  /** Seed перемішування з сервера (newSeed): порядок фраз без Math.random під час рендеру (lib/random.ts) */
  seed: string;
  /** Рольова гра з AI для цієї ситуації (VS-004) */
  roleplay?: { aiRoleUa: string; goalUa: string } | null;
}) {
  const [tab, setTab] = useState<Tab>(phrases.length > 0 ? 'phrases' : 'dialogues');
  const [practice, setPracticeMode] = useState<'recall' | 'speak' | null>(null);
  // Кожен новий запуск вправи — свій порядок фраз (seed сторінки + номер запуску)
  const [runs, setRuns] = useState(0);
  const setPractice = (next: 'recall' | 'speak' | null) => {
    if (next) setRuns((n) => n + 1);
    setPracticeMode(next);
  };
  const practiceSeed = `${seed}:${runs}`;

  const levels = useMemo(
    () => sortedLevels([...phrases.map((p) => p.cefr), ...dialogues.map((d) => d.level)]),
    [phrases, dialogues],
  );

  // Фільтр фраз за рівнем (запит власника 2026-11-14): «Перевір себе» і «Говорити» — лише вибрані фрази
  const [phraseLevel, setPhraseLevel] = useState<string>(ALL_LEVELS);
  const phraseLevelOptions = useMemo(() => levelFilterOptions(phrases.map((p) => p.cefr)), [phrases]);
  const visiblePhrases = useMemo(() => phrases.filter((p) => matchesLevel(p.cefr, phraseLevel)), [phrases, phraseLevel]);

  const tabs: Array<{ key: Tab; label: string; count: number }> = [
    { key: 'phrases', label: 'Фрази', count: phrases.length },
    { key: 'dialogues', label: 'Діалоги', count: dialogues.length || dialoguesOnline },
  ];
  const dialoguesCount = dialogues.length || dialoguesOnline;

  return (
    // Позначка копії «лише фрази» (§76): після оновлення застосунку її оновлюємо так само, без діалогів (lib/offline-refresh.ts)
    <div className="min-h-screen pb-28" data-offline-copy={dialoguesOnline > 0 ? OFFLINE_COPY_PHRASES : undefined}>
      <PageHeader title={situation.label} backHref="/situations">
        <div role="tablist" aria-label="Розділи ситуації" className="grid grid-cols-2 gap-1 rounded-control bg-surface-muted p-1">
          {tabs.map((t) => (
            <button
              key={t.key}
              type="button"
              role="tab"
              aria-selected={tab === t.key}
              disabled={t.count === 0}
              onClick={() => {
                setTab(t.key);
                setPractice(null);
              }}
              className={cn(
                'min-h-10 rounded-control text-label transition-colors duration-150 disabled:opacity-40',
                tab === t.key ? 'bg-surface text-primary-ink shadow-sm' : 'text-ink-muted hover:text-ink',
              )}
            >
              {t.label} · {t.count}
            </button>
          ))}
        </div>
      </PageHeader>

      <main className="mx-auto max-w-2xl px-5 pt-4">
        {loadError && <ErrorState className="py-6" text="Частину даних не вдалося завантажити. Оновіть сторінку." />}

        {!practice && (
          <div className="mb-4 flex animate-fade-in-up items-center gap-4">
            <span
              aria-hidden="true"
              className={cn(
                'flex size-16 shrink-0 items-center justify-center rounded-card text-4xl leading-none',
                levels[0] ? levelStyle(levels[0]).soft : 'bg-surface-muted',
              )}
            >
              {situation.emoji}
            </span>
            <div className="min-w-0">
              <p className="text-body text-ink-muted">
                {situationCounts({ phrases: phrases.length, dialogues: dialoguesCount })}
              </p>
              {levels.length > 0 && (
                <p className="mt-1 flex flex-wrap gap-1.5">
                  {levels.map((l) => (
                    <LevelBadge key={l} level={l} />
                  ))}
                </p>
              )}
            </div>
          </div>
        )}

        {roleplay && !practice && (
          <Link
            href={`/situations/${situation.code}/roleplay`}
            className="mb-4 flex items-center gap-3 rounded-card border border-ai-line bg-ai-soft p-4 transition-colors duration-150 hover:border-ai active:scale-[0.98]"
          >
            <span className="flex size-10 shrink-0 items-center justify-center rounded-full bg-surface text-ai-ink" aria-hidden="true">
              <Sparkles className="size-5" />
            </span>
            <span className="min-w-0 flex-1">
              <span className="block font-heading text-h3">Рольова гра з AI</span>
              <span className="block text-label font-normal text-ink-muted">
                Розмова з: {roleplay.aiRoleUa}. {roleplay.goalUa}
              </span>
            </span>
            <ChevronRight className="size-5 shrink-0 text-ai-ink" aria-hidden="true" />
          </Link>
        )}

        {tab === 'phrases' &&
          (practice === 'recall' ? (
            <PhrasePractice situation={situation.code} phrases={visiblePhrases} seed={practiceSeed} onExit={() => setPractice(null)} />
          ) : practice === 'speak' ? (
            <SpeakingPractice
              situation={situation.code}
              phrases={visiblePhrases}
              seed={practiceSeed}
              onExit={() => setPractice(null)}
              onFallback={() => setPractice('recall')}
            />
          ) : (
            <PhraseList
              phrases={visiblePhrases}
              total={phrases.length}
              levelOptions={phraseLevelOptions}
              level={phraseLevel}
              onLevel={setPhraseLevel}
              onPractice={setPractice}
            />
          ))}

        {tab === 'dialogues' &&
          (dialogues.length === 0 && dialoguesOnline > 0 ? <DialoguesOnlineNote /> : <DialogueList dialogues={dialogues} />)}
      </main>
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
 * Кнопки «Усі · N», «A0 · N», «A1 · N»… (запити власника 2026-11-14 — діалоги, потім фрази): вибраний рівень — у кольорі рівня,
 * `aria-pressed`, ≥ 44 px, гортаються вбік. Порожній список варіантів (рівень лише один) — нічого не показуємо.
 */
function LevelFilter({
  label,
  options,
  value,
  onChange,
}: {
  label: string;
  options: LevelFilterOption[];
  value: string;
  onChange: (level: string) => void;
}) {
  if (options.length === 0) return null;
  return (
    <div className="scroll-row scroll-fade -mx-5 mb-3 flex gap-2 px-5 pb-1" role="group" aria-label={label}>
      {options.map((o) => {
        const active = o.key === value;
        const s = o.key === ALL_LEVELS ? null : levelStyle(o.key);
        return (
          <button
            key={o.key}
            type="button"
            aria-pressed={active}
            onClick={() => onChange(o.key)}
            className={cn(
              'flex min-h-11 shrink-0 items-center gap-1.5 rounded-full border px-4 text-label transition-colors duration-150',
              active
                ? s
                  ? cn(s.line, s.soft, s.ink, 'font-semibold')
                  : 'border-primary bg-primary-soft font-semibold text-primary-ink'
                : 'border-line bg-surface text-ink-muted hover:text-ink',
            )}
          >
            {o.label} · {o.count}
          </button>
        );
      })}
    </div>
  );
}

// ---------------------------------------------------------------- Фрази: список
function PhraseList({
  phrases,
  total,
  levelOptions,
  level,
  onLevel,
  onPractice,
}: {
  /** Фрази за вибраним рівнем */
  phrases: SituationPhrase[];
  /** Усього фраз у ситуації (без фільтра) */
  total: number;
  levelOptions: LevelFilterOption[];
  level: string;
  onLevel: (level: string) => void;
  onPractice: (mode: 'recall' | 'speak') => void;
}) {
  if (total === 0) {
    return <EmptyState title="Фраз поки немає" text="Перегляньте діалоги цієї ситуації." />;
  }
  return (
    <>
      <LevelFilter label="Рівень фраз" options={levelOptions} value={level} onChange={onLevel} />

      <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
        <p className="text-label text-ink-muted" aria-live="polite">
          {countUk(phrases.length, ['фраза', 'фрази', 'фраз'])}
          {level !== ALL_LEVELS && ` · рівень ${level}`}
        </p>
        <div className="flex gap-2">
          <Button variant="secondary" size="sm" onClick={() => onPractice('recall')}>
            <ListChecks className="size-5" aria-hidden="true" />
            Перевір себе
          </Button>
          <Button size="sm" onClick={() => onPractice('speak')}>
            <Mic className="size-5" aria-hidden="true" />
            Говорити
          </Button>
        </div>
      </div>
      <ul className="flex flex-col gap-3">
        {phrases.map((p) => (
          <li key={p.id}>
            <Card className="flex items-start gap-3 p-4">
              <div className="min-w-0 flex-1">
                <Hr as="p" className="font-heading text-body-lg font-semibold break-words">
                  {p.text_hr}
                </Hr>
                <p className="mt-0.5 text-body text-ink-muted">{p.ukrainian_translation}</p>
              </div>
              <div className="flex shrink-0 flex-col items-end gap-1">
                <AudioButton text={p.text_hr} />
                {p.cefr && <LevelBadge level={p.cefr} />}
              </div>
            </Card>
          </li>
        ))}
      </ul>
    </>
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
function DialogueList({ dialogues }: { dialogues: SituationDialogue[] }) {
  const [showTranslation, setShowTranslation] = useState(true);
  // Фільтр за рівнем (2026-11-14): кнопки «Усі · A0 · A1 · A2…», лише коли рівнів ≥ 2
  const [level, setLevel] = useState<string>(ALL_LEVELS);
  const options = useMemo(() => levelFilterOptions(dialogues.map((d) => d.level)), [dialogues]);
  const visible = useMemo(() => dialogues.filter((d) => matchesLevel(d.level, level)), [dialogues, level]);

  if (dialogues.length === 0) {
    return <EmptyState title="Діалогів поки немає" text="Перегляньте фрази цієї ситуації." />;
  }

  return (
    <>
      <LevelFilter label="Рівень діалогів" options={options} value={level} onChange={setLevel} />

      <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
        <p className="text-label text-ink-muted" aria-live="polite">
          {countUk(visible.length, ['діалог', 'діалоги', 'діалогів'])}
          {level !== ALL_LEVELS && ` · рівень ${level}`}
        </p>
        <Button variant="tertiary" size="sm" aria-pressed={!showTranslation} onClick={() => setShowTranslation((v) => !v)}>
          {showTranslation ? <EyeOff className="size-5" aria-hidden="true" /> : <Eye className="size-5" aria-hidden="true" />}
          {showTranslation ? 'Сховати переклад' : 'Показати переклад'}
        </Button>
      </div>

      <div className="flex flex-col gap-4">
        {visible.map((d) => {
          const speakers = [...new Set(d.turns.map((t) => t.speaker_name))];
          return (
            <Card key={d.id}>
              <div className="mb-4 flex items-start justify-between gap-3">
                <div className="min-w-0">
                  <h2 className="font-heading text-h3">{d.title_ua || d.title_hr}</h2>
                  {d.title_hr && d.title_ua && (
                    <Hr as="p" className="text-label font-normal text-ink-muted">
                      {d.title_hr}
                    </Hr>
                  )}
                </div>
                {d.level && <LevelBadge level={d.level} />}
              </div>

              <ol className="flex flex-col gap-3">
                {d.turns.map((t) => {
                  const right = speakers.indexOf(t.speaker_name) % 2 === 1;
                  return (
                    <li key={t.id} className={cn('flex flex-col', right ? 'items-end' : 'items-start')}>
                      <span className="mb-1 px-1 text-caption text-ink-subtle">{t.speaker_name}</span>
                      <div
                        className={cn(
                          'flex max-w-[90%] items-start gap-2 rounded-card px-4 py-3',
                          right ? 'bg-primary-soft' : 'bg-surface-muted',
                        )}
                      >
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
            </Card>
          );
        })}
      </div>
    </>
  );
}

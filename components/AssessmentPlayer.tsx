'use client';

import { Suspense, useEffect, useMemo, useRef, useState, useSyncExternalStore } from 'react';
import { Play } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import AudioButton from '@/components/ui/AudioButton';
import { ChoiceKeysHint, ChoiceList, ChoiceNumber } from '@/components/ui/ChoiceKeys';
import PageHeader from '@/components/ui/PageHeader';
import ProgressBar from '@/components/ui/ProgressBar';
import ErrorState from '@/components/ui/ErrorState';
import EmptyState from '@/components/ui/EmptyState';
import AssessmentIntroView from '@/components/AssessmentIntroView';
import { AREA_ICONS } from '@/components/assessment-icons';
import { submitAssessment, type AssessmentResultView } from '@/app/actions/assessment';
import ReportButton from '@/components/report/ReportButton';
import { track } from '@/lib/analytics-client';
import { AREA_LABELS, type Area, type ItemResponse } from '@/lib/assessment';
import type { AssessmentIntro } from '@/lib/assessment-intro';
import { isUkrainian, tilesFrom } from '@/lib/lesson-flow';
import { assessmentIcon, levelStyle } from '@/lib/levels';
import type { MascotKind } from '@/lib/mascot';
import { speakCroatian } from '@/utils/speech';
import { useChoiceKeys } from '@/utils/use-choice-keys';
import { cn } from '@/lib/ui';
import { lazyOr } from '@/components/lazy-or';
import { clearUnsent, readUnfinished, readUnsent, saveUnsent, unsentKey, type SavedAnswers } from '@/lib/assessment-unsent';
import { nowMs } from '@/lib/clock';
import { currentUserId } from '@/lib/offline-client';
import { browserStorage, readOfflineRaw } from '@/lib/offline-copy';
import { onPhoneStorage } from '@/lib/phone-signal';

// Говоріння (з розпізнаванням мовлення) і результат — окремими файлами (межа ваги сторінки, lib/js-budget.ts).
// Беремо їх наперед, щойно відкрито перевірку. Не завантажилися — відповіді людини не губимо: завдання можна пропустити,
// а результат уже збережено на сервері.
const loadSpeakItem = () => import('@/components/AssessmentSpeakItem');
const loadResult = () => import('@/components/AssessmentResult');
const SpeakItem = lazyOr(loadSpeakItem, SpeakUnavailable);
const AssessmentResult = lazyOr(loadResult, ResultUnavailable);

/** Завдання без правильної відповіді (її знає лише сервер). */
export interface PlayerItem {
  id: string;
  area: Area;
  skill: string;
  item_type: string;
  prompt_ua: string;
  prompt_hr: string | null;
  options: string[];
  audio_hr: string | null;
  passage_hr: string | null;
}

const SKILL_TITLE: Record<string, string> = {
  listening: 'Послухайте',
  reading: 'Прочитайте',
  interaction: 'Розмова',
  mediation: 'Допоможіть другу',
  writing: 'Напишіть хорватською',
  speaking: 'Скажіть уголос',
};

/** Емодзі завдання — категорія поруч із назвою (DESIGN_SYSTEM §3.4), не кнопка. */
const SKILL_EMOJI: Record<string, string> = {
  listening: '🎧',
  reading: '📖',
  interaction: '💬',
  mediation: '🤝',
  writing: '✍️',
  speaking: '🎙️',
};

type Phase = 'intro' | 'items' | 'submitting' | 'error' | 'result';

/**
 * Тест рівня (§60): вступ → завдання по одному (відповіді не показуємо до кінця) →
 * перевірка на сервері → результат за 4 навичками. Говоріння можна пропустити.
 */
export default function AssessmentPlayer(props: {
  slug: string;
  kind: string;
  cefr: string;
  title: string;
  /** Про що перевірка: тема модуля, «Модулі 1–6», «Усі модулі рівня» */
  topic: string | null;
  /** Номер модуля (перевірка модуля) — для емодзі теми */
  moduleOrder?: number | null;
  minutes: number | null;
  passRatio: number;
  areaMinRatio: number;
  items: PlayerItem[];
  loadError: boolean;
  /** Минулі спроби: що сказати на вступі */
  intro: AssessmentIntro;
  /** Талісман з профілю (null — не обрано або не завантажився) */
  mascot: MascotKind | null;
}) {
  const { slug, kind, cefr, title, topic, minutes, passRatio, areaMinRatio, items, loadError, intro } = props;
  const backHref = `/lessons/tests?level=${cefr}`;
  // Радісний стиль (DESIGN_SYSTEM §3.4): колір рівня й знак перевірки (емодзі модуля, 🚩 середина, 🏆 фінал)
  const lv = levelStyle(cefr);
  const icon = assessmentIcon(kind, cefr, props.moduleOrder);
  const [phase, setPhase] = useState<Phase>('intro');
  const [index, setIndex] = useState(0);
  const [responses, setResponses] = useState<Record<string, ItemResponse>>({});
  const [result, setResult] = useState<AssessmentResultView | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [run, setRun] = useState(0); // «Пройти ще раз» — нові ключі завдань
  const startedAt = useRef<string | null>(null);
  // Відповіді минулого разу на пристрої (lib/assessment-unsent.ts): не докінчили або закінчили, а перевірити не вдалося
  const unsentRaw = useSyncExternalStore(
    onPhoneStorage,
    () => {
      const userId = currentUserId();
      return userId ? readOfflineRaw(browserStorage(), unsentKey(userId)) : null;
    },
    () => null,
  );
  const { unsent, unfinished } = useMemo(() => {
    if (phase !== 'intro' || !unsentRaw) return { unsent: null, unfinished: null };
    const ids = items.map((it) => it.id);
    return { unsent: readUnsent(unsentRaw, slug, ids, nowMs()), unfinished: readUnfinished(unsentRaw, slug, ids, nowMs()) };
  }, [phase, unsentRaw, slug, items]);

  const hasSpeaking = items.some((it) => it.item_type === 'speaking');
  useEffect(() => {
    void loadResult().catch(() => {});
    if (hasSpeaking) void loadSpeakItem().catch(() => {});
  }, [hasSpeaking]);

  if (loadError) {
    return (
      <div className="min-h-screen">
        <PageHeader title={title} backHref={backHref} closeMode />
        <main className="mx-auto max-w-md px-4 py-10">
          <EmptyState title="Тест поки недоступний" text="Перевірте інтернет або спробуйте пізніше." action={<Button href={backHref}>До перевірок</Button>} />
        </main>
      </div>
    );
  }

  const start = () => {
    clearUnsent(browserStorage(), currentUserId(), slug);
    startedAt.current = new Date().toISOString();
    setResponses({});
    setIndex(0);
    setResult(null);
    setRun((r) => r + 1);
    setPhase('items');
    track('assessment_started', { level: cefr, assessment_kind: kind, assessment_slug: slug, count: items.length });
  };

  const keep = (all: Record<string, ItemResponse>): boolean =>
    saveUnsent(
      browserStorage(), currentUserId(), slug,
      { responses: Object.values(all), spentMs: startedAt.current ? nowMs() - Date.parse(startedAt.current) : 0 },
      nowMs(),
    );

  /** Повернути збережене. Початок — так, ніби перерви не було: час перевірки рахує лише роботу */
  const restore = (saved: SavedAnswers): Record<string, ItemResponse> => {
    const all = Object.fromEntries(saved.responses.map((r) => [r.item_id, r]));
    startedAt.current = new Date(nowMs() - saved.spentMs).toISOString();
    setResponses(all);
    return all;
  };

  const resume = (saved: SavedAnswers) => {
    restore(saved);
    setIndex(saved.responses.length);
    setRun((r) => r + 1);
    setPhase('items');
    track('assessment_started', { level: cefr, assessment_kind: kind, assessment_slug: slug, count: items.length, source: 'resume' });
  };

  const submit = async (all: Record<string, ItemResponse>) => {
    setPhase('submitting');
    setError(null);
    // До відправлення: телефон може закрити сторінку й посеред перевірки
    const kept = keep(all);
    try {
      const res = await submitAssessment(slug, Object.values(all), startedAt.current);
      if (res.ok) {
        clearUnsent(browserStorage(), currentUserId(), slug);
        setResult(res.result);
        setPhase('result');
      } else {
        setError(res.error);
        setPhase('error');
      }
    } catch {
      setError(
        kept
          ? 'Немає інтернету — результат не перевірено. Відповіді збережено на цьому пристрої: сторінку можна закрити й перевірити пізніше.'
          : 'Немає інтернету — результат не перевірено. Відповіді збережено на цьому екрані: спробуйте ще раз.',
      );
      setPhase('error');
    }
  };

  const answer = (r: ItemResponse) => {
    const next = { ...responses, [r.item_id]: r };
    setResponses(next);
    if (index + 1 < items.length) {
      keep(next);
      setIndex(index + 1);
    } else void submit(next);
  };

  if (unsent) {
    return (
      <div className="min-h-screen">
        <PageHeader title={title} backHref={backHref} closeMode />
        <main className="mx-auto max-w-md px-4 py-10">
          <EmptyState
            title="Відповіді чекають на перевірку"
            text="Минулого разу перевірити їх не вдалося. Вони збережені на цьому пристрої."
            action={
              <div className="flex flex-col gap-2">
                <Button block onClick={() => void submit(restore(unsent))}>Перевірити відповіді</Button>
                <Button block variant="tertiary" onClick={start}>Пройти тест спочатку</Button>
              </div>
            }
          />
        </main>
      </div>
    );
  }

  if (phase === 'intro') {
    return (
      <div className="min-h-screen">
        <PageHeader title={title} backHref={backHref} closeMode />
        <AssessmentIntroView
          cefr={cefr}
          icon={icon}
          topic={topic}
          count={items.length}
          minutes={minutes}
          passRatio={passRatio}
          areaMinRatio={areaMinRatio}
          hasSpeaking={hasSpeaking}
          intro={intro}
          mascot={props.mascot}
          onStart={start}
          resume={unfinished && { next: unfinished.responses.length + 1, onResume: () => resume(unfinished) }}
        />
      </div>
    );
  }

  if (phase === 'submitting') return <Checking />;

  if (phase === 'error') {
    return (
      <div className="mx-auto flex min-h-screen max-w-md flex-col justify-center px-4">
        <ErrorState title="Не вдалося перевірити тест" text={error ?? undefined} onRetry={() => void submit(responses)} />
        <Button block variant="tertiary" href={backHref}>
          До перевірок
        </Button>
      </div>
    );
  }

  if (phase === 'result' && result) {
    return (
      <Suspense fallback={<Checking />}>
        <AssessmentResult result={result} title={title} icon={icon} backHref={backHref} onRetry={start} />
      </Suspense>
    );
  }

  const item = items[index];
  const Icon = AREA_ICONS[item.area];
  // Завдання «на слух»: що там сказано, у повідомленні не показуємо
  const asked = item.skill === 'listening' ? item.prompt_ua : [item.prompt_ua, item.prompt_hr].filter(Boolean).join(' ');
  return (
    <div className="min-h-screen pb-10">
      <PageHeader
        title={title}
        backHref={backHref}
        closeMode
        action={<ReportButton about={{ target: 'assessment', id: item.id, context: { title, shown: asked } }} />}
      >
        <div className="flex items-center gap-3">
          <ProgressBar value={index} max={items.length} label="Прогрес тесту" className="flex-1" barClassName={lv.bar} />
          <span className={cn('text-caption tabular-nums', lv.ink)}>
            {index + 1} / {items.length}
          </span>
        </div>
      </PageHeader>
      <main className="mx-auto flex max-w-md flex-col gap-4 px-4 py-6 md:max-w-2xl md:px-5">
        <p className="flex flex-wrap items-center gap-2 text-label text-ink-muted">
          <span className={cn('inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-caption font-semibold', lv.soft, lv.ink)}>
            <Icon className="size-3.5" aria-hidden="true" />
            {AREA_LABELS[item.area].title}
          </span>
          <span>
            <span aria-hidden="true">{SKILL_EMOJI[item.skill] ?? '📝'}</span> {SKILL_TITLE[item.skill] ?? 'Завдання'}
          </span>
        </p>
        <ItemView key={`${run}:${item.id}`} item={item} onAnswer={answer} />
      </main>
    </div>
  );
}

function Checking() {
  return (
    <div className="flex min-h-screen flex-col items-center justify-center gap-4" role="status">
      <div className="size-10 rounded-full border-4 border-primary-soft border-t-primary animate-spin" aria-hidden="true" />
      <p className="text-body text-ink-muted">Перевіряємо відповіді…</p>
    </div>
  );
}

function ResultUnavailable({ title, backHref }: { title: string; backHref: string }) {
  return (
    <div className="min-h-screen">
      <PageHeader title={title} backHref={backHref} closeMode />
      <main className="mx-auto max-w-md px-4 py-10">
        <EmptyState title="Результат збережено" text="Показати його зараз не вдалося. Ваш бал — у списку перевірок." action={<Button href={backHref}>До перевірок</Button>} />
      </main>
    </div>
  );
}

function SpeakUnavailable({ item, onAnswer }: { item: PlayerItem; onAnswer: (r: ItemResponse) => void }) {
  return (
    <div className="flex flex-col gap-4">
      <h2 className="font-heading text-h3 break-words">{item.prompt_ua}</h2>
      <p role="alert" className="rounded-card border border-warning-line bg-warning-soft p-4 text-body text-warning-ink">
        Не вдалося відкрити завдання. Його можна пропустити — воно не знизить бал.
      </p>
      <Button block onClick={() => onAnswer({ item_id: item.id, skipped: true })}>
        Пропустити
      </Button>
    </div>
  );
}

// ---------------------------------------------------------------- одне завдання
function ItemView({ item, onAnswer }: { item: PlayerItem; onAnswer: (r: ItemResponse) => void }) {
  switch (item.item_type) {
    case 'multiple_choice':
      return <ChoiceItem item={item} onAnswer={onAnswer} />;
    case 'type_answer':
      return <TypeItem item={item} onAnswer={onAnswer} />;
    case 'sentence_builder':
      return <TilesItem item={item} onAnswer={onAnswer} />;
    case 'speaking':
      return (
        <Suspense fallback={<div className="h-64 rounded-card bg-surface-muted" aria-busy="true" />}>
          <SpeakItem item={item} onAnswer={onAnswer} />
        </Suspense>
      );
    default:
      return (
        <Button block onClick={() => onAnswer({ item_id: item.id })}>
          Далі
        </Button>
      );
  }
}

function Passage({ text, title }: { text: string; title?: string | null }) {
  return (
    <Card className="flex flex-col gap-1">
      {title && <Hr as="p" className="mb-1 text-label text-ink-muted">{title}</Hr>}
      {text.split('\n').filter((l) => l.trim()).map((line, i) => {
        const m = line.match(/^([^:]{1,30}):\s(.+)$/);
        return (
          <p key={i} className="text-body-lg break-words">
            {m ? (
              <>
                <span className="text-label text-ink-muted">{m[1]}: </span>
                <Hr>{m[2]}</Hr>
              </>
            ) : (
              <Hr>{line}</Hr>
            )}
          </p>
        );
      })}
    </Card>
  );
}

function ListenButton({ text }: { text: string }) {
  const played = useRef(false);
  useEffect(() => {
    // користувач щойно натиснув «Далі» — звук дозволено
    if (!played.current) {
      played.current = true;
      speakCroatian(text);
    }
  }, [text]);
  return (
    <div className="flex flex-col items-center gap-2 py-2">
      <button
        type="button"
        onClick={() => speakCroatian(text)}
        aria-label="Прослухати ще раз"
        className="flex size-20 items-center justify-center rounded-full bg-primary text-white shadow-md transition-colors duration-150 hover:bg-primary-hover active:scale-[0.98]"
      >
        <Play className="size-8 translate-x-0.5" aria-hidden="true" />
      </button>
      <p className="text-label font-normal text-ink-muted">Натисніть, щоб послухати ще раз</p>
    </div>
  );
}

function ChoiceItem({ item, onAnswer }: { item: PlayerItem; onAnswer: (r: ItemResponse) => void }) {
  const [picked, setPicked] = useState<number | null>(null);
  const submit = () => {
    if (picked !== null) onAnswer({ item_id: item.id, choice: picked });
  };
  useChoiceKeys({ count: item.options.length, onPick: setPicked, onEnter: submit });
  const listenOnly = item.skill === 'listening' && item.audio_hr;
  // У читанні prompt_hr — назва тексту («SMS od kurira»): підпис над текстом, а не окрема фраза
  const titleInPassage = item.skill === 'reading' && Boolean(item.passage_hr);
  return (
    <div className="flex flex-col gap-4">
      {item.passage_hr && <Passage text={item.passage_hr} title={titleInPassage ? item.prompt_hr : null} />}
      <h2 className="font-heading text-h3 break-words">{item.prompt_ua}</h2>
      {listenOnly && <ListenButton text={item.audio_hr!} />}
      {!listenOnly && !titleInPassage && item.prompt_hr && (
        <div className="flex items-start gap-2 rounded-card border border-line bg-surface p-4">
          <Hr as="p" className="min-w-0 flex-1 font-heading text-h3 break-words">«{item.prompt_hr}»</Hr>
          {item.skill !== 'reading' && <AudioButton text={item.prompt_hr} />}
        </div>
      )}
      <ChoiceList labels={item.options} role="radiogroup" aria-label="Варіанти відповіді">
        {item.options.map((opt, i) => {
          const Text = isUkrainian(opt) ? 'span' : Hr;
          return (
            <button
              key={`${i}:${opt}`}
              type="button"
              role="radio"
              aria-checked={picked === i}
              onClick={() => setPicked(i)}
              className={cn(
                'flex min-h-14 items-center gap-3 rounded-control border-2 px-4 py-3 text-left text-body-lg transition-colors duration-150',
                picked === i ? 'border-primary bg-primary-soft text-primary-ink' : 'border-line bg-surface hover:border-primary',
              )}
            >
              <ChoiceNumber index={i} />
              <Text className="min-w-0 flex-1">{opt}</Text>
            </button>
          );
        })}
      </ChoiceList>
      <ChoiceKeysHint count={item.options.length} />
      <Button block disabled={picked === null} onClick={submit}>
        Далі
      </Button>
      <Button variant="tertiary" block onClick={() => onAnswer({ item_id: item.id, choice: null })}>
        Не знаю
      </Button>
    </div>
  );
}

function TypeItem({ item, onAnswer }: { item: PlayerItem; onAnswer: (r: ItemResponse) => void }) {
  const [value, setValue] = useState('');
  return (
    <form
      className="flex flex-col gap-3"
      onSubmit={(e) => {
        e.preventDefault();
        if (value.trim()) onAnswer({ item_id: item.id, text: value });
      }}
    >
      <h2 className="font-heading text-h3 break-words">{item.prompt_ua}</h2>
      <input
        value={value}
        onChange={(e) => setValue(e.target.value)}
        lang="hr"
        autoCapitalize="none"
        autoCorrect="off"
        autoComplete="off"
        spellCheck={false}
        aria-label="Ваша відповідь хорватською"
        placeholder="Ваша відповідь…"
        className="min-h-12 w-full rounded-control border-2 border-field bg-surface px-4 text-body-lg focus:border-primary focus:outline-none"
      />
      <p className="text-caption text-ink-subtle">Немає хорватських літер на клавіатурі? Можна писати c, s, z, d замість č, ć, š, ž, đ.</p>
      <Button type="submit" block disabled={!value.trim()}>
        Далі
      </Button>
      <Button variant="tertiary" block onClick={() => onAnswer({ item_id: item.id, text: '' })}>
        Не знаю
      </Button>
    </form>
  );
}

function TilesItem({ item, onAnswer }: { item: PlayerItem; onAnswer: (r: ItemResponse) => void }) {
  const tiles = useMemo(() => tilesFrom(item.options), [item.options]);
  const [picked, setPicked] = useState<typeof tiles>([]);
  const pool = tiles.filter((t) => !picked.some((p) => p.key === t.key));
  return (
    <div className="flex flex-col gap-4">
      <h2 className="font-heading text-h3 break-words">{item.prompt_ua}</h2>
      <div aria-live="polite" className="flex min-h-20 flex-wrap items-center gap-2 rounded-card border-2 border-dashed border-line bg-surface p-3">
        {picked.length === 0 && <span className="text-label font-normal text-ink-subtle">Натискайте слова нижче…</span>}
        {picked.map((t) => (
          <button key={t.key} type="button" lang="hr" onClick={() => setPicked((p) => p.filter((x) => x.key !== t.key))}
            className="min-h-11 rounded-control bg-primary-soft px-3 text-body text-primary-ink">
            {t.text}
          </button>
        ))}
      </div>
      <div className="flex flex-wrap justify-center gap-2">
        {pool.map((t) => (
          <button key={t.key} type="button" lang="hr" onClick={() => setPicked((p) => [...p, t])}
            className="min-h-11 rounded-control border border-line bg-surface px-3 text-body shadow-sm active:scale-[0.98]">
            {t.text}
          </button>
        ))}
      </div>
      <Button block disabled={picked.length === 0} onClick={() => onAnswer({ item_id: item.id, text: picked.map((t) => t.text).join(' ') })}>
        Далі
      </Button>
      <Button variant="tertiary" block onClick={() => onAnswer({ item_id: item.id, text: '' })}>
        Не знаю
      </Button>
    </div>
  );
}

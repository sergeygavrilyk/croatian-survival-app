'use client';

import { useEffect, useId, useState } from 'react';
import { useRouter } from 'next/navigation';
import { ArrowRight, BadgeCheck, Circle, CircleCheck, Flame, MessageCircle, Repeat, RotateCcw, Send, X } from 'lucide-react';
import { quickTranslateToCroatian, type TranslationSource } from '@/app/actions/translate';
import { countUk } from '@/lib/format';
import { levelStyle, moduleIcon } from '@/lib/levels';
import { STREAK_SHOWN_FROM, type AssessmentSuggestion } from '@/lib/today';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';
import type { LearnedSkills } from '@/lib/lesson-skills';
import type { PlanStep } from '@/lib/day-plan';
import OfflinePendingNote from '@/components/OfflinePendingNote';
import InstallHint from '@/components/InstallHint';
import OfflinePrefetch from '@/components/OfflinePrefetch';
import TodayCopy from '@/components/TodayCopy';
import GoalPicker from '@/components/GoalPicker';
import PlanCard from '@/components/PlanCard';
import AiPanel from '@/components/ui/AiPanel';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import IconButton from '@/components/ui/IconButton';
import LevelBadge from '@/components/ui/LevelBadge';
import ProgressBar from '@/components/ui/ProgressBar';
import Mascot from '@/components/ui/Mascot';
import TopicIcon from '@/components/ui/TopicIcon';
import { MASCOT_SCENES, sceneSrc, storeMascot, type MascotKind } from '@/lib/mascot';

export interface TodayViewProps {
  /** Коли й за скільки сервер склав сторінку (components/TodayCopy.tsx) */
  render: { renderedAt: number; serverMs: number; cold: boolean };
  name: string;
  greeting: string;
  level: string;
  next: { id: string; title: string; moduleOrder: number } | null;
  lessonsDone: number;
  lessonsTotal: number;
  dueCount: number;
  /** «План на сьогодні» (lib/day-plan.ts); порожній — немає ні слів, ні уроків, ні практики */
  plan: PlanStep[];
  /** Цілі з профілю, головна — перша */
  goals: string[];
  dailyMinutes: number | null;
  /** Цілей кілька, а головної ще не обирали — спершу спитати */
  askMainGoal: boolean;
  /** Сьогодні (YYYY-MM-DD) і пояс людини */
  today: string;
  timeZone: string;
  /** Уміння з пройдених уроків (lib/lesson-skills.ts); null — не вдалося прочитати */
  learned: LearnedSkills | null;
  /** Чого навчить перший урок — лише поки не пройдено жодного */
  firstSkills: string[];
  streak: number;
  loadFailed: boolean;
  /** Талісман з профілю (null — не обрано → Pjegica) */
  mascot: MascotKind | null;
  /** Перевірка щойно пройденого модуля / середини / рівня (§60), яку ще не проходили */
  assessment: AssessmentSuggestion | null;
  /** Скільки днів не вчилися, якщо перерва довга (≥ 30); null — картки немає */
  comeback: number | null;
  /** «Почати з початку» вже є в базі (M33) */
  canRestart: boolean;
}

/**
 * «Сьогодні» (docs/DESIGN_SYSTEM.md §7.1): одна головна дія, повторення, «Що сказати?», останні вміння.
 * Комп'ютер (UI-009): план ліворуч, уміння й «Мені потрібно сказати» — праворуч; 1024–1119 px — двома картками під планом.
 */
export default function TodayView(props: TodayViewProps) {
  const { name, greeting, level, next, lessonsDone, lessonsTotal, dueCount, learned, firstSkills, streak, loadFailed, mascot, assessment, comeback, canRestart } = props;
  const { plan, goals, dailyMinutes, askMainGoal, today, timeZone } = props;
  const router = useRouter();
  const [changing, setChanging] = useState(false);
  const showPlan = !loadFailed && !askMainGoal && plan.length > 0;
  const plannedLesson = plan.find((s) => s.kind === 'lesson' && !s.done);
  const planLesson = showPlan && plannedLesson?.kind === 'lesson' ? plannedLesson.lesson : null;
  const plannedPractice = plan.find((s) => s.kind === 'practice' && !s.done);
  const practiceKey = showPlan && plannedPractice?.kind === 'practice' ? plannedPractice.practice.key : null;

  // Копія вибору талісмана в браузері — для святкового екрана після уроку (працює й офлайн)
  useEffect(() => {
    storeMascot(typeof window === 'undefined' ? null : window.localStorage, mascot);
  }, [mascot]);

  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <header
        className={cn(
          'mx-auto flex max-w-2xl items-start justify-between gap-4 px-5 pt-[calc(2.5rem+env(safe-area-inset-top))] pb-4 lg:max-w-3xl lg:pt-8',
          WIDE_CONTAINER,
        )}
      >
        <div className="flex min-w-0 items-center gap-3">
          {/* У день повернення талісман — у картці нижче, двічі не показуємо */}
          {comeback === null && <Mascot kind={mascot} size={72} hello />}
          <div className="min-w-0">
            <p className="truncate text-label font-normal text-ink-muted">
              <Hr>Bok</Hr>, {name}!
            </p>
            <h1 className="font-heading text-display">
              <Hr>{greeting}!</Hr>
            </h1>
          </div>
        </div>
        {streak >= STREAK_SHOWN_FROM && (
          <p
            className="mt-1 flex shrink-0 items-center gap-1.5 rounded-full border border-warning-line bg-warning-soft px-3 py-1.5 text-label text-warning-ink"
            aria-label={`Днів поспіль із навчанням: ${streak}`}
            title="Днів поспіль із навчанням"
          >
            <Flame className="size-4" aria-hidden="true" />
            <span className="font-heading tabular-nums">{streak}</span>
          </p>
        )}
      </header>

      <main
        className={cn(
          'mx-auto flex max-w-2xl animate-fade-in-up flex-col gap-4 px-5 lg:max-w-3xl wide:grid wide:grid-cols-[minmax(0,1fr)_21.25rem] wide:items-start wide:gap-5 xl:grid-cols-[minmax(0,1fr)_23.75rem]',
          WIDE_CONTAINER,
        )}
      >
        <div className="flex min-w-0 flex-col gap-4">
          <OfflinePendingNote className="items-start" />
          {loadFailed && (
            <p role="alert" className="rounded-card border border-warning-line bg-warning-soft p-4 text-body text-warning-ink">
              Частину даних не вдалося завантажити. Ваш прогрес збережено — оновіть сторінку трохи згодом.
            </p>
          )}

          {comeback !== null && (
            <ComebackCard mascot={mascot} days={comeback} dueCount={dueCount} nextLessonId={next?.id ?? null} canRestart={canRestart} />
          )}
          {askMainGoal && !loadFailed ? (
            <GoalPicker goals={goals} asking />
          ) : (
            showPlan &&
            (changing && goals.length > 0 ? (
              <GoalPicker goals={goals} asking={false} onDone={() => setChanging(false)} />
            ) : (
              <PlanCard
                steps={plan}
                goal={goals[0] ?? null}
                dailyMinutes={dailyMinutes}
                level={level}
                done={lessonsDone}
                total={lessonsTotal}
                next={next}
                today={today}
                timeZone={timeZone}
                onChangeGoal={() => (goals.length > 0 ? setChanging(true) : router.push('/onboarding'))}
              />
            ))
          )}
          {/* План містить урок і повторення; окремі картки — поки обирають мету, рівень пройдено або даних немає */}
          {(!showPlan || !next) && <ContinueCard level={level} next={next} done={lessonsDone} total={lessonsTotal} />}
          {/* §76: після першого уроку — «Додати на початковий екран» (iPhone без іконки стирає збережене) */}
          <InstallHint lessonsDone={Math.max(lessonsDone, streak > 0 ? 1 : 0)} />
          {/* §76: урок «Продовжити» з наступними, тексти модуля й фрази ситуацій — на телефон наперед */}
          <TodayCopy {...props.render} />
          {!loadFailed && <OfflinePrefetch lessonId={planLesson?.id ?? next?.id ?? null} includeCurrent situations practice={practiceKey} source="today" />}
          {/* коли всі уроки пройдено, «Перевірити рівень» уже в головній картці */}
          {assessment && next && <AssessmentCard level={level} suggestion={assessment} />}
          {!showPlan && <ReviewCard dueCount={dueCount} />}
        </div>
        <div className="flex min-w-0 flex-col gap-4 lg:grid lg:grid-cols-2 lg:items-start wide:flex wide:items-stretch wide:gap-5">
          <QuickTranslateCard />
          <SkillsCard learned={learned} firstSkills={firstSkills} />
        </div>
      </main>
    </div>
  );
}

// ---------------------------------------------------------------- повернення після довгої перерви
/** Телефон — мала сцена поруч із назвою, щоб план лишався близько; картка від 512 px — сцена ліворуч, вибір праворуч. */
function ComebackCard({ mascot, days, dueCount, nextLessonId, canRestart }: { mascot: MascotKind | null; days: number; dueCount: number; nextLessonId: string | null; canRestart: boolean }) {
  const { hr, ua } = MASCOT_SCENES['welcome-back'];
  return (
    <div className="@container">
      <Card className="grid grid-cols-[minmax(0,7rem)_minmax(min-content,1fr)] gap-x-3 @lg:grid-cols-[14rem_minmax(0,1fr)] @lg:gap-x-6">
        {/* На телефоні обгортка зникає: сцена й репліка — окремі клітинки сітки */}
        <div className="contents @lg:row-span-3 @lg:flex @lg:flex-col @lg:items-center @lg:justify-center">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src={sceneSrc('welcome-back', mascot)} width={136} height={94} alt="" draggable={false} className="row-span-2 h-auto w-full self-center select-none @lg:w-56" />
          <div className="col-start-2 row-start-2 flex items-center self-start @lg:mt-1 @lg:self-center">
            <p className="min-w-0 text-label font-normal text-ink-muted">
              <Hr className="block font-semibold whitespace-nowrap text-ink">{hr}</Hr>
              {ua}
            </p>
            <AudioButton text={hr} className="-mr-3 -ml-1 shrink-0" />
          </div>
        </div>
        <h2 className="col-start-2 row-start-1 self-end font-heading text-h3 @lg:self-start">З поверненням!</h2>
        <div className="col-span-2 mt-3 @lg:col-span-1 @lg:col-start-2 @lg:mt-0">
          <p className="text-body text-ink-muted">
            Ви не вчилися {countUk(days, ['день', 'дні', 'днів'])}. Забути частину слів за цей час — нормально. Як зручніше повернутися?
          </p>
        </div>
        <div className="col-span-2 mt-4 flex flex-col gap-2 @lg:col-span-1 @lg:col-start-2">
          {dueCount > 0 && (
            <Button href="/trainer" variant="secondary" block>
              <Repeat className="size-5" aria-hidden="true" />
              Пригадати слова
            </Button>
          )}
          {nextLessonId && (
            <Button href={`/lesson/${nextLessonId}`} variant="secondary" block>
              <ArrowRight className="size-5" aria-hidden="true" />
              Продовжити, де зупинились
            </Button>
          )}
          {canRestart && (
            <Button href="/profile?restart=1#restart" variant="tertiary" block>
              <RotateCcw className="size-5" aria-hidden="true" />
              Почати з початку
            </Button>
          )}
        </div>
      </Card>
    </div>
  );
}

// ---------------------------------------------------------------- головна дія: наступний урок
function ContinueCard({ level, next, done, total }: { level: string; next: TodayViewProps['next']; done: number; total: number }) {
  const lv = levelStyle(level);
  const icon = next ? moduleIcon(level, next.moduleOrder) : total > 0 ? '🏆' : '📚';
  return (
    <Card hero className="flex flex-col gap-4">
      <div className="flex items-start gap-4">
        <span
          className={cn('flex size-16 shrink-0 items-center justify-center rounded-card text-4xl leading-none', lv.soft)}
          aria-hidden="true"
        >
          <TopicIcon level={level} icon={icon} />
        </span>
        <div className="min-w-0 flex-1">
          <div className="flex items-center justify-between gap-2">
            <p className={cn('text-label', lv.ink)}>
              {next ? `Наступний урок · модуль ${level}.${next.moduleOrder}` : lv.name}
            </p>
            <LevelBadge level={level} />
          </div>
          {next && <h2 className="mt-1 font-heading text-h2 break-words">{next.title}</h2>}
        </div>
      </div>

      {next ? (
        <>
          {total > 0 && (
            <div className="flex flex-col gap-1.5">
              <ProgressBar value={done} max={total} label={`Пройдено уроків ${level}`} barClassName={lv.bar} />
              <p className="text-caption text-ink-subtle">
                Пройдено {done} з {total}
              </p>
            </div>
          )}
          <Button href={`/lesson/${next.id}`} block>
            {done > 0 ? 'Продовжити' : 'Почати'}
            <ArrowRight className="size-5" aria-hidden="true" />
          </Button>
        </>
      ) : total > 0 ? (
        <>
          <h2 className="font-heading text-h2">Усі уроки {level} пройдено! 🎉</h2>
          <p className="text-body text-ink-muted">Перевірте себе: тест покаже, що вже вмієте, і що варто повторити.</p>
          <Button href="/lessons/tests" block>
            Перевірити рівень
            <ArrowRight className="size-5" aria-hidden="true" />
          </Button>
        </>
      ) : (
        <>
          <h2 className="font-heading text-h2">Оберіть урок</h2>
          <Button href="/lessons" block>
            До уроків
            <ArrowRight className="size-5" aria-hidden="true" />
          </Button>
        </>
      )}
    </Card>
  );
}

// ---------------------------------------------------------------- перевірка модуля (§60)
function AssessmentCard({ level, suggestion }: { level: string; suggestion: AssessmentSuggestion }) {
  const lv = levelStyle(level);
  const title =
    suggestion.kind === 'module'
      ? `Модуль ${level}.${suggestion.moduleOrder} пройдено!`
      : suggestion.kind === 'mid'
        ? `Половину ${level} пройдено!`
        : `Рівень ${level} пройдено!`;
  const what =
    suggestion.kind === 'module' ? 'Перевірте себе: що вже вмієте з цього модуля' : 'Перевірте себе: що вже вмієте на цьому рівні';
  return (
    <Card className="flex flex-col gap-3">
      <div className="flex items-start gap-4">
        <span className={cn('flex size-11 shrink-0 items-center justify-center rounded-full', lv.soft, lv.ink)} aria-hidden="true">
          <BadgeCheck className="size-5" />
        </span>
        <div className="min-w-0 flex-1">
          <h2 className="font-heading text-h3 break-words">{title} 🎯</h2>
          <p className="text-body text-ink-muted">
            {what}
            {suggestion.minutes ? ` · ~${suggestion.minutes} хв` : ''}. Тест не блокує уроки.
          </p>
        </div>
      </div>
      <Button href={`/assessment/${suggestion.slug}`} variant="secondary" block>
        Пройти перевірку
        <ArrowRight className="size-5" aria-hidden="true" />
      </Button>
    </Card>
  );
}

// ---------------------------------------------------------------- повторення
function ReviewCard({ dueCount }: { dueCount: number }) {
  return (
    <Card className="flex items-center gap-4">
      <span
        className={cn(
          'flex size-11 shrink-0 items-center justify-center rounded-full',
          dueCount > 0 ? 'bg-primary-soft text-primary-ink' : 'bg-success-soft text-success-ink',
        )}
        aria-hidden="true"
      >
        {dueCount > 0 ? <Repeat className="size-5" /> : <BadgeCheck className="size-5" />}
      </span>
      <div className="min-w-0 flex-1">
        <h2 className="font-heading text-h3">Повторення</h2>
        <p className="text-body text-ink-muted">
          {dueCount > 0 ? `${countUk(dueCount, ['слово', 'слова', 'слів'])} час повторити` : 'Усе повторено. Нові з’являться завтра.'}
        </p>
      </div>
      {dueCount > 0 && (
        <Button href="/trainer" variant="secondary" size="sm" className="shrink-0">
          Повторити
        </Button>
      )}
    </Card>
  );
}

// ---------------------------------------------------------------- «Мені потрібно сказати…»
const SOURCE_TITLE: Record<TranslationSource, string> = {
  verified: 'Перевірена фраза застосунку',
  cache: 'Ваш попередній переклад · AI',
  ai: 'Переклад AI',
};

function QuickTranslateCard() {
  const [phrase, setPhrase] = useState('');
  const [result, setResult] = useState<{ text: string; source: TranslationSource } | null>(null);
  const [error, setError] = useState<{ text: string; retry: boolean } | null>(null);
  const [busy, setBusy] = useState(false);
  const [online, setOnline] = useState(true);

  // Офлайн (§76): AI недоступний — поле вимкнене з поясненням, а не зламане
  useEffect(() => {
    const update = () => setOnline(navigator.onLine);
    update();
    window.addEventListener('online', update);
    window.addEventListener('offline', update);
    return () => {
      window.removeEventListener('online', update);
      window.removeEventListener('offline', update);
    };
  }, []);

  const run = async () => {
    if (!phrase.trim() || busy) return;
    setBusy(true);
    setError(null);
    try {
      const res = await quickTranslateToCroatian(phrase);
      if (res.ok) setResult({ text: res.text, source: res.source });
      else {
        setResult(null);
        setError({ text: res.error, retry: res.retryable });
      }
    } catch {
      setResult(null);
      setError({ text: 'Немає зв’язку з сервером. Перевірте інтернет і спробуйте ще раз.', retry: true });
    } finally {
      setBusy(false);
    }
  };

  const clear = () => {
    setPhrase('');
    setResult(null);
    setError(null);
  };

  return (
    <Card className="flex flex-col gap-4 lg:order-2">
      <div>
        <h2 className="flex items-center gap-2 font-heading text-h3">
          <MessageCircle className="size-5 text-ai-ink" aria-hidden="true" />
          Мені потрібно сказати…
        </h2>
        <p className="mt-1 text-body text-ink-muted">Напишіть українською — підкажемо, як сказати хорватською.</p>
      </div>

      <form
        onSubmit={(e) => {
          e.preventDefault();
          void run();
        }}
        className="flex items-center gap-2"
      >
        <label htmlFor="say-input" className="sr-only">
          Що потрібно сказати
        </label>
        <input
          id="say-input"
          type="text"
          value={phrase}
          onChange={(e) => setPhrase(e.target.value)}
          placeholder="Напр.: Як записатися до лікаря?"
          maxLength={300}
          disabled={!online}
          className="min-h-12 min-w-0 flex-1 rounded-control border border-field bg-surface px-4 text-body placeholder:text-ink-subtle disabled:bg-surface-muted"
        />
        <IconButton
          type="submit"
          label={busy ? 'Перекладаємо…' : 'Перекласти'}
          disabled={!online || busy || !phrase.trim()}
          className="size-12 rounded-control bg-primary text-white hover:bg-primary-hover hover:text-white"
        >
          {busy ? (
            <span className="size-5 animate-spin rounded-full border-2 border-current border-t-transparent" aria-hidden="true" />
          ) : (
            <Send className="size-5" aria-hidden="true" />
          )}
        </IconButton>
      </form>

      {!online && <p className="text-label font-normal text-ink-muted">Немає інтернету — переклад недоступний. Уроки й повторення працюють.</p>}

      {error && (
        <div role="alert" className="flex items-start gap-3 rounded-card border border-danger-line bg-danger-soft p-4 text-danger-ink">
          <div className="flex-1">
            <p className="text-body">{error.text}</p>
            {error.retry && (
              <Button variant="secondary" size="sm" className="mt-3" onClick={() => void run()} loading={busy}>
                Спробувати ще раз
              </Button>
            )}
          </div>
          <IconButton label="Закрити повідомлення" onClick={() => setError(null)} className="-m-2 text-danger-ink hover:bg-danger-line/40">
            <X className="size-5" aria-hidden="true" />
          </IconButton>
        </div>
      )}

      {result && <TranslationResult result={result} onClear={clear} />}
    </Card>
  );
}

function TranslationResult({ result, onClear }: { result: { text: string; source: TranslationSource }; onClear: () => void }) {
  const body = (
    <div className="flex items-start gap-2">
      <Hr as="p" className="min-w-0 flex-1 font-heading text-h3 break-words">
        {result.text}
      </Hr>
      <AudioButton text={result.text} />
      <IconButton label="Очистити переклад" onClick={onClear}>
        <X className="size-5" aria-hidden="true" />
      </IconButton>
    </div>
  );

  // Перевірена фраза — зелена; текст від AI — завжди в AiPanel з міткою (§11)
  if (result.source === 'verified') {
    return (
      <section aria-live="polite" className="animate-fade-in-up rounded-card border border-success-line bg-success-soft p-4">
        <p className="mb-2 flex items-center gap-1.5 text-caption font-semibold text-success-ink">
          <BadgeCheck className="size-4" aria-hidden="true" />
          {SOURCE_TITLE.verified}
        </p>
        {body}
      </section>
    );
  }
  return (
    <div aria-live="polite" className="animate-fade-in-up">
      <AiPanel title={SOURCE_TITLE[result.source]}>{body}</AiPanel>
    </div>
  );
}

// ---------------------------------------------------------------- уміння з пройдених уроків
/** «Ви вже вмієте» — три останні вміння; ще жодного уроку — чого навчить перший. Немає що показати — картки немає. */
function SkillsCard({ learned, firstSkills }: { learned: LearnedSkills | null; firstSkills: string[] }) {
  const headingId = useId();
  const done = learned !== null && learned.total > 0;
  const skills = done ? learned.recent : firstSkills;
  if (skills.length === 0) return null;
  const Icon = done ? CircleCheck : Circle;
  return (
    <Card className="flex flex-col gap-3 lg:order-1">
      <div className="flex items-baseline justify-between gap-3">
        <h2 id={headingId} className="font-heading text-h3">{done ? 'Ви вже вмієте' : 'Після першого уроку ви зможете'}</h2>
        {done && <p className="shrink-0 text-caption text-ink-subtle">{countUk(learned.total, ['уміння', 'уміння', 'умінь'])}</p>}
      </div>
      <ul aria-labelledby={headingId} className="flex flex-col gap-3">
        {skills.map((skill) => (
          <li key={skill} className="flex items-start gap-3 text-body">
            <Icon className={cn('mt-0.5 size-5 shrink-0', done ? 'text-success' : 'text-field')} aria-hidden="true" />
            <span className="min-w-0 break-words">{skill}</span>
          </li>
        ))}
      </ul>
    </Card>
  );
}

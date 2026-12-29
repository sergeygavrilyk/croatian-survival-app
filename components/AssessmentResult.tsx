'use client';

import { useRef, useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { ArrowRight, BookOpen, ChevronDown, CircleCheck, CircleMinus, CircleX, PenLine, RotateCcw } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Confetti from '@/components/ui/Confetti';
import Hr from '@/components/ui/Hr';
import Mascot from '@/components/ui/Mascot';
import { useStoredMascot } from '@/utils/use-stored-mascot';
import ReportButton from '@/components/report/ReportButton';
import PageHeader from '@/components/ui/PageHeader';
import { levelStyle } from '@/lib/levels';
import { mascotInfo } from '@/lib/mascot';
import { moveToLevel, type AssessmentResultView, type AssessmentReviewItem } from '@/app/actions/assessment';
import { AREA_LABELS, areaRatio, percent, type Area } from '@/lib/assessment';
import {
  atThreshold, lessonsToShow, moreCorrect, moreReviewLabel, orderedAreas, practiceLabel, resultSummary,
} from '@/lib/assessment-result';
import { countUk } from '@/lib/format';
import { isUkrainian } from '@/lib/lesson-flow';
import { cn } from '@/lib/ui';
import { AREA_ICONS } from '@/components/assessment-icons';

/** Порада, що робити, коли навичка нижче порогу. */
const AREA_ADVICE: Record<Area, string> = {
  understand: 'Послухайте діалоги уроків ще раз і прочитайте тексти в «Читанні».',
  produce: 'Повторіть слова в тренажері («Написати») і скажіть фрази з уроку вголос.',
  interact: 'Пройдіть діалоги уроків і рольову гру в «Ситуаціях».',
  mediate: 'Перечитайте діалоги з перекладом: хто що сказав і що це означає.',
};

/** Куди піти тренувати навичку (немає — лише порада й уроки). */
const AREA_LINK: Record<Area, { href: string; label: string } | null> = {
  understand: { href: '/reading', label: 'До читання' },
  produce: { href: '/trainer', label: 'До тренажера' },
  interact: { href: '/situations', label: 'До ситуацій' },
  mediate: null,
};

/** Скільки помилок розбору видно одразу (решта — кнопкою). */
const OPEN_MISTAKES = 2;
/** Скільки уроків «Що повторити» видно одразу. */
const OPEN_LESSONS = 2;

/**
 * Результат перевірки рівня (§60, макет 2026-12-14): талісман каже вердикт — чого саме бракує;
 * загалом і слабкі навички — чіпами з порогом; головна дія вгорі (потренувати помилки / далі);
 * навички зі слабкими першими, риска порогу, ✓ / ✗; помилки розгорнуті; уроки під слабку навичку.
 * Комп'ютер (UI-009): вердикт і кнопки — ліворуч, навички, помилки й уроки — праворуч.
 * Без червоного й «провалу»; конфеті — лише коли пройдено. Це оцінка застосунку, не сертифікат.
 */
export default function AssessmentResult({
  result,
  title,
  backHref,
  onRetry,
}: {
  result: AssessmentResultView;
  title: string;
  /** Знак перевірки (емодзі модуля) — більше не показуємо: говорить талісман */
  icon?: string;
  backHref: string;
  onRetry: () => void;
}) {
  const router = useRouter();
  const mascot = useStoredMascot();
  const mascotName = mascotInfo(mascot).name;
  const reviewRef = useRef<HTMLDivElement>(null);
  const [showAllReview, setShowAllReview] = useState(false);
  const [showAllLessons, setShowAllLessons] = useState(false);
  const [moving, setMoving] = useState(false);
  const [moveError, setMoveError] = useState<string | null>(null);

  const { passed } = result;
  const lv = levelStyle(result.cefr);
  const summary = resultSummary(result);
  const minPct = percent(result.areaMinRatio);
  const mistakes = result.review.filter((r) => !r.correct && !r.skipped);
  const others = result.review.filter((r) => r.correct || r.skipped);
  const shownReview: AssessmentReviewItem[] = showAllReview
    ? [...mistakes, ...others]
    : passed
      ? []
      : mistakes.slice(0, OPEN_MISTAKES);
  const hiddenMistakes = showAllReview ? 0 : passed ? mistakes.length : Math.max(0, mistakes.length - OPEN_MISTAKES);
  const hiddenOthers = showAllReview ? 0 : others.length;
  const toReview = lessonsToShow(result.lessons, result.weakAreas);
  const shownLessons = showAllLessons ? toReview.lessons : toReview.lessons.slice(0, OPEN_LESSONS);

  const goNextLevel = async () => {
    if (!result.nextLevel) return;
    setMoving(true);
    setMoveError(null);
    try {
      const res = await moveToLevel(result.nextLevel);
      if (res.ok) router.push('/lessons');
      else setMoveError(res.error);
    } catch {
      setMoveError('Немає інтернету — рівень не змінено.');
    } finally {
      setMoving(false);
    }
  };

  const openReview = () => {
    setShowAllReview(true);
    requestAnimationFrame(() => reviewRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }));
  };

  const skippedNote =
    summary.skipped > 0
      ? `${countUk(summary.skipped, ['завдання', 'завдання', 'завдань'])} вголос пропущено (без мікрофона) — у бал не йде`
      : null;

  return (
    <div className="min-h-screen pb-10">
      {passed && <Confetti />}
      <PageHeader
        title={title}
        backHref={backHref}
        closeMode
        innerClassName="max-w-2xl md:px-5 lg:max-w-240 lg:px-0"
        action={
          <ReportButton
            about={() => ({
              target: 'assessment',
              context: { title },
              items: [...mistakes, ...others].map((r) => ({
                label: `${r.order}. ${r.prompt_ua}`,
                context: { answer: r.correctText, given: r.given ?? undefined },
              })),
            })}
          />
        }
      />
      <main className="mx-auto flex max-w-md flex-col gap-4 px-4 py-6 md:max-w-2xl md:px-5 lg:grid lg:max-w-248 lg:px-4 lg:grid-cols-[26.25rem_minmax(0,1fr)] lg:grid-rows-[auto_1fr] lg:items-start lg:gap-5">
        {passed ? (
          <Card hero role="status" className="relative flex animate-fade-in-up flex-col items-center gap-4 border-success-line text-center">
            <Mascot kind={mascot} size={128} pop />
            <div className="flex flex-col gap-1">
              <p lang="hr" className="text-label text-success-ink">{mascotName}</p>
              <h1 className="font-heading text-h1">
                {result.nextLevel ? `Пройдено! Рівень ${result.cefr} підтверджено` : 'Пройдено! Так тримати'}
              </h1>
              <p className="text-body text-ink-muted">
                {percent(result.score)} % · правильно {result.correct} з {result.total} · усі навички ✓
              </p>
              {skippedNote && <p className="text-caption text-ink-subtle">{skippedNote}</p>}
            </div>
            {result.nextLevel && (
              <p className="text-body text-ink-muted">
                Можна переходити на {result.nextLevel}: застосунок показуватиме уроки й повторення цього рівня. Уроки {result.cefr} лишаються відкриті.
              </p>
            )}
            <div className="flex w-full flex-col gap-2">
              {result.nextLevel ? (
                <Button block onClick={goNextLevel} loading={moving}>
                  Перейти на {result.nextLevel} · {levelStyle(result.nextLevel).name}
                  <ArrowRight className="size-5" aria-hidden="true" />
                </Button>
              ) : (
                <Button block href="/lessons">
                  Далі — до уроків
                  <ArrowRight className="size-5" aria-hidden="true" />
                </Button>
              )}
              {result.review.length > 0 && (
                <Button block variant="secondary" onClick={openReview}>
                  Подивитися відповіді
                </Button>
              )}
            </div>
            {moveError && <p role="alert" className="text-body text-danger-ink">{moveError}</p>}
          </Card>
        ) : (
          <Card hero role="status" className="flex animate-fade-in-up flex-col gap-4">
            <div className="flex items-end gap-1.5">
              <Mascot kind={mascot} size={96} hello />
              <div className="mb-4 min-w-0 flex-1 rounded-2xl rounded-bl-sm border border-warning-line bg-warning-soft px-3.5 py-3">
                <p lang="hr" className="text-label text-warning-ink">{mascotName}</p>
                <h1 className="font-heading text-h2">{summary.headline}</h1>
              </div>
            </div>
            {result.total > 0 && (
              <ul className="grid grid-cols-2 gap-2">
                <Chip
                  ok={summary.overallNeeded === 0}
                  label="Загалом"
                  value={`${percent(result.score)} %`}
                  note={`треба ${percent(result.passRatio)} % — ${summary.overallNeeded === 0 ? 'є' : `ще ${summary.overallNeeded}`}`}
                />
                {summary.weak.map((w) => (
                  <Chip
                    key={w.area}
                    ok={false}
                    label={AREA_LABELS[w.area].title}
                    value={`${percent(areaRatio(result.areaScores[w.area]))} %`}
                    note={`треба ${minPct} % — ще ${w.needed}`}
                  />
                ))}
              </ul>
            )}
            <div className="flex flex-col gap-2">
              {result.savedMistakes > 0 ? (
                <>
                  <Button block href="/mistakes">
                    <PenLine className="size-5" aria-hidden="true" />
                    {practiceLabel(result.savedMistakes)}
                  </Button>
                  <Button block variant="secondary" onClick={onRetry}>
                    <RotateCcw className="size-5" aria-hidden="true" />
                    Пройти ще раз
                  </Button>
                </>
              ) : (
                <Button block onClick={onRetry}>
                  <RotateCcw className="size-5" aria-hidden="true" />
                  Пройти ще раз
                </Button>
              )}
            </div>
            <p className="text-center text-caption text-ink-subtle">
              Правильно {result.correct} з {result.total}
              {skippedNote ? ` · ${skippedNote}` : ''}
            </p>
          </Card>
        )}

        <div className="flex min-w-0 flex-col gap-4 lg:col-start-2 lg:row-span-2 lg:row-start-1 lg:gap-5">
          <Card className="flex flex-col gap-4">
            <div className="flex items-baseline justify-between gap-2">
              <h2 className="font-heading text-h3">Навички</h2>
              <span className="text-caption text-ink-subtle">риска — поріг {minPct} %</span>
            </div>
            <ul className="flex flex-col gap-4">
              {orderedAreas(result.weakAreas).map((a) => {
                const s = result.areaScores[a];
                const ratio = areaRatio(s);
                const weak = summary.weak.find((w) => w.area === a);
                const Icon = AREA_ICONS[a];
                const StatusIcon = ratio === null ? CircleMinus : weak ? CircleX : CircleCheck;
                const status = ratio === null ? 'без відповідей' : weak ? 'нижче порогу' : 'зараховано';
                const link = AREA_LINK[a];
                return (
                  <li key={a} className={cn('flex flex-col gap-1.5', weak && '-mx-1 rounded-control bg-warning-soft p-3')}>
                    <div className="flex items-center gap-2">
                      <span className={cn('flex size-8 shrink-0 items-center justify-center rounded-full', weak ? 'bg-surface text-warning-ink' : cn(lv.soft, lv.ink))}>
                        <Icon className="size-4" aria-hidden="true" />
                      </span>
                      <span className="flex-1 text-body font-semibold">{AREA_LABELS[a].title}</span>
                      <span className={cn('text-label tabular-nums', weak ? 'text-warning-ink' : 'text-ink-muted')}>
                        {ratio === null ? (s.skipped > 0 ? 'пропущено' : '—') : `${s.correct} з ${s.total} · ${percent(ratio)} %`}
                      </span>
                      <StatusIcon
                        className={cn('size-5 shrink-0', ratio === null ? 'text-ink-subtle' : weak ? 'text-warning-ink' : 'text-success-ink')}
                        role="img"
                        aria-label={status}
                      />
                    </div>
                    <div
                      className={cn('relative h-2 rounded-full', weak ? 'bg-warning-line' : 'bg-surface-muted')}
                      role="img"
                      aria-label={`${AREA_LABELS[a].title}: ${ratio === null ? 'без відповідей' : `${percent(ratio)} %`}, поріг ${minPct} %`}
                    >
                      <div
                        className={cn('h-full rounded-full transition-[width] duration-300 ease-out', weak ? 'bg-warning' : 'bg-success')}
                        style={{ width: `${percent(ratio)}%` }}
                      />
                      <div className="absolute -top-1 h-4 w-0.5 rounded-full bg-ink-subtle" style={{ left: `${minPct}%` }} />
                    </div>
                    {s.skipped > 0 && ratio !== null && (
                      <p className="text-caption text-ink-subtle">Пропущено вголос: {s.skipped} — у бал не йде.</p>
                    )}
                    {weak && (
                      <>
                        <p className="text-body text-warning-ink">
                          {moreCorrect(weak.needed)} — і навичку зараховано. {AREA_ADVICE[a]}
                        </p>
                        {link && (
                          <Link href={link.href} className="inline-flex min-h-11 items-center self-start text-body font-semibold text-primary">
                            {link.label} →
                          </Link>
                        )}
                      </>
                    )}
                    {!weak && !passed && atThreshold(s, result.areaMinRatio) && (
                      <p className="text-caption text-ink-subtle">Рівно на порозі — варто повторити.</p>
                    )}
                  </li>
                );
              })}
            </ul>
          </Card>

          {result.review.length > 0 && (
            <div ref={reviewRef} className="scroll-mt-20">
              <Card className="flex flex-col gap-3">
                <h2 className="font-heading text-h3">{mistakes.length > 0 ? `Мої помилки · ${mistakes.length}` : 'Відповіді'}</h2>
                {shownReview.length > 0 && (
                  <ol className="flex flex-col gap-2">
                    {shownReview.map((r) => (
                      <ReviewItem key={r.order} r={r} />
                    ))}
                  </ol>
                )}
                {(hiddenMistakes > 0 || hiddenOthers > 0) && (
                  <button
                    type="button"
                    onClick={() => setShowAllReview(true)}
                    aria-expanded={false}
                    className="flex min-h-11 items-center gap-1 self-start text-body font-semibold text-primary"
                  >
                    {moreReviewLabel(hiddenMistakes, hiddenOthers)}
                    <ChevronDown className="size-5" aria-hidden="true" />
                  </button>
                )}
                {showAllReview && (
                  <button
                    type="button"
                    onClick={() => setShowAllReview(false)}
                    aria-expanded={true}
                    className="flex min-h-11 items-center gap-1 self-start text-body font-semibold text-primary"
                  >
                    Згорнути
                    <ChevronDown className="size-5 rotate-180" aria-hidden="true" />
                  </button>
                )}
              </Card>
            </div>
          )}

          {toReview.lessons.length > 0 && (
            <Card className="flex flex-col gap-3">
              <h2 className="font-heading text-h3">{toReview.heading}</h2>
              <ul className="flex flex-col gap-2">
                {shownLessons.map((l) => (
                  <li key={l.id}>
                    <Link
                      href={`/lesson/${l.id}`}
                      className="flex min-h-11 items-center gap-3 rounded-control border border-line bg-surface px-3 py-2 text-body hover:border-primary"
                    >
                      <BookOpen className={cn('size-5 shrink-0', lv.ink)} aria-hidden="true" />
                      <span className="min-w-0 flex-1">{l.title_ua}</span>
                      <ArrowRight className="size-4 shrink-0 text-ink-subtle" aria-hidden="true" />
                    </Link>
                  </li>
                ))}
              </ul>
              {!showAllLessons && toReview.lessons.length > OPEN_LESSONS && (
                <button
                  type="button"
                  onClick={() => setShowAllLessons(true)}
                  aria-expanded={false}
                  className="flex min-h-11 items-center gap-1 self-start text-body font-semibold text-primary"
                >
                  Ще {countUk(toReview.lessons.length - OPEN_LESSONS, ['урок', 'уроки', 'уроків'])}
                  <ChevronDown className="size-5" aria-hidden="true" />
                </button>
              )}
            </Card>
          )}

          {passed && result.savedMistakes > 0 && (
            <Link
              href="/mistakes"
              className="flex min-h-11 items-center gap-3 rounded-card border border-line bg-surface p-4 hover:border-primary"
            >
              <span className="flex size-10 shrink-0 items-center justify-center rounded-control bg-primary-soft text-primary-ink">
                <PenLine className="size-5" aria-hidden="true" />
              </span>
              <span className="flex min-w-0 flex-1 flex-col">
                <span className="text-body font-semibold">{countUk(result.savedMistakes, ['помилка', 'помилки', 'помилок'])} — у «Помилках»</span>
                <span className="text-caption text-ink-subtle">Потренувати, поки свіже</span>
              </span>
              <ArrowRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
            </Link>
          )}
        </div>

        <div className="flex flex-col gap-4 lg:col-start-1">
          <div className="flex flex-col gap-1">
            {passed && (
              <Button variant="tertiary" block onClick={onRetry}>
                <RotateCcw className="size-5" aria-hidden="true" />
                Пройти ще раз
              </Button>
            )}
            <Button variant="tertiary" block href={backHref}>
              До перевірок
            </Button>
          </div>
          <p className="text-center text-caption text-ink-subtle">
            Оцінка застосунку, не офіційний сертифікат CEFR.
            {result.attemptSaved ? '' : ' Результат не вдалося зберегти — перевірте інтернет.'}
          </p>
        </div>
      </main>
    </div>
  );
}

/** Чіп «Загалом 74 % · треба 70 % — є» / слабка навичка: стан і словом, і значком (§98). */
function Chip({ ok, label, value, note }: { ok: boolean; label: string; value: string; note: string }) {
  const Icon = ok ? CircleCheck : CircleX;
  return (
    <li className={cn('rounded-control border px-3 py-2.5', ok ? 'border-success-line bg-success-soft' : 'border-warning-line bg-warning-soft')}>
      <p className={cn('flex items-center gap-1.5 text-label', ok ? 'text-success-ink' : 'text-warning-ink')}>
        <Icon className="size-4 shrink-0" aria-hidden="true" />
        {label}
      </p>
      <p className="font-heading text-h2 tabular-nums">{value}</p>
      <p className={cn('text-caption', ok ? 'text-success-ink' : 'text-warning-ink')}>{note}</p>
    </li>
  );
}

/** Рядок розбору: помилка — завдання, «Ви:» (закреслено), правильна; правильна / пропущена — коротко. */
function ReviewItem({ r }: { r: AssessmentReviewItem }) {
  const mistake = !r.correct && !r.skipped;
  const StatusIcon = r.skipped ? CircleMinus : r.correct ? CircleCheck : CircleX;
  const status = r.skipped ? 'пропущено' : r.correct ? 'правильно' : 'помилка';
  return (
    <li className="flex gap-3 rounded-control border border-line bg-surface p-3">
      <StatusIcon
        className={cn('mt-0.5 size-5 shrink-0', r.skipped ? 'text-ink-subtle' : r.correct ? 'text-success-ink' : 'text-warning-ink')}
        role="img"
        aria-label={status}
      />
      <div className="min-w-0 flex-1 text-body">
        <p className="text-caption text-ink-subtle">{AREA_LABELS[r.area].title}</p>
        <p className="break-words text-ink-muted">{r.prompt_ua}</p>
        {r.prompt_hr && <Hr as="p" className="break-words text-ink-muted">«{r.prompt_hr}»</Hr>}
        {mistake && r.given && (
          <p className="mt-1 break-words">
            <span className="text-caption text-ink-subtle">Ви: </span>
            <span className="line-through decoration-danger">
              <Answer text={r.given} plain />
            </span>
          </p>
        )}
        {!r.correct && (
          <p className="mt-1 break-words text-success-ink">
            {!mistake && <span className="text-caption">Правильно: </span>}
            <span className="sr-only">Правильно: </span>
            <Answer text={r.correctText} />
          </p>
        )}
        {!r.correct && r.alsoCorrect?.length > 0 && (
          <p className="break-words text-caption text-success-ink">
            Теж правильно:{' '}
            {r.alsoCorrect.map((t, i) => (
              <span key={t}>
                {i > 0 && ' · '}
                <Answer text={t} />
              </span>
            ))}
          </p>
        )}
        {r.correct && (
          <p className="break-words text-ink-muted">
            <Answer text={r.correctText} />
          </p>
        )}
        {mistake && r.explanation && <p className="mt-1 text-caption text-ink-muted">{r.explanation}</p>}
      </div>
    </li>
  );
}

function Answer({ text, plain }: { text: string; plain?: boolean }) {
  const cls = plain ? undefined : 'font-semibold';
  return isUkrainian(text) ? <span className={cls}>{text}</span> : <Hr className={cls}>{text}</Hr>;
}

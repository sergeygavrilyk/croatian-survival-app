'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import { BookmarkPlus, CircleCheck, CircleX, Hourglass } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import PageHeader from '@/components/ui/PageHeader';
import LevelBadge from '@/components/ui/LevelBadge';
import GlossaryText from '@/components/reading/GlossaryText';
import StoryPeople from '@/components/story/StoryPeople';
import StoryPictureCard from '@/components/story/StoryPictureCard';
import SessionDone from '@/components/ui/SessionDone';
import ReportButton from '@/components/report/ReportButton';
import { levelStyle } from '@/lib/levels';
import { track } from '@/lib/analytics-client';
import {
  isCroatianOption, knownLabel, readingMinutes, scoreAnswers, seededShuffle, textTypeIcon, textTypeLabel,
  type GlossaryEntry, type ReadingText,
} from '@/lib/reading';
import { cn } from '@/lib/ui';
import { WIDE_CONTAINER } from '@/lib/wide';

/** Результат збереження; `queued` — мережі немає, збережено в черзі на телефоні (офлайн без втрат). */
export type SaveResult = { ok: true; queued?: boolean } | { ok: false; error: string };

/**
 * Екран читання (§6, §56): текст, у якому можна натиснути будь-яке слово й побачити переклад,
 * зберегти слово в тренажер, прослухати текст, відкрити переклад і відповісти на 3 питання.
 * Дані й збереження — у сторінки (app/reading/[id]/page.tsx).
 */
export default function ReadingView({
  text,
  onComplete,
  onSaveWord,
}: {
  text: ReadingText;
  onComplete: (correct: number, total: number, durationMs: number) => Promise<SaveResult>;
  onSaveWord: (lemma: string, ua: string) => Promise<SaveResult>;
}) {
  const listHref = `/reading?level=${encodeURIComponent(text.cefr)}`;
  const options = useMemo(() => text.questions.map((q, i) => seededShuffle(q.options, `${text.code}:${i}`)), [text]);

  const [answers, setAnswers] = useState<Array<string | null>>(() => text.questions.map(() => null));
  const [checked, setChecked] = useState(false);
  const [saveState, setSaveState] = useState<Record<string, 'saving' | 'saved' | 'queued' | string>>({});
  const [completeError, setCompleteError] = useState<string | null>(null);
  const [completeQueued, setCompleteQueued] = useState(false);
  const startedAtRef = useRef(0); // ставимо в ефекті нижче

  useEffect(() => {
    startedAtRef.current = Date.now();
    track('reading_started', { source: 'reading', level: text.cefr, count: text.word_count, skill: 'reading' });
  }, [text.id, text.cefr, text.word_count]);

  const save = async (entry: GlossaryEntry) => {
    setSaveState((s) => ({ ...s, [entry.lemma]: 'saving' }));
    const res = await onSaveWord(entry.lemma, entry.ua);
    setSaveState((s) => ({ ...s, [entry.lemma]: res.ok ? (res.queued ? 'queued' : 'saved') : res.error }));
  };

  const allAnswered = answers.every((a) => a !== null);
  const correct = scoreAnswers(text.questions, answers);

  const check = async () => {
    setChecked(true);
    const res = await onComplete(correct, text.questions.length, Date.now() - startedAtRef.current);
    if (!res.ok) setCompleteError(res.error);
    else if (res.queued) setCompleteQueued(true);
  };

  const again = () => {
    setAnswers(text.questions.map(() => null));
    setChecked(false);
    setCompleteError(null);
    setCompleteQueued(false);
    startedAtRef.current = Date.now();
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const known = knownLabel(text.known_ratio);
  const [picture = null, ...morePictures] = text.images?.pictures ?? [];
  const saveAction = (entry: GlossaryEntry) => {
    if (!entry.lesson) return null;
    const state = saveState[entry.lemma];
    return (
      <div className="mt-3">
        {state === 'saved' ? (
          <p className="flex items-center gap-2 text-label text-success-ink" role="status">
            <CircleCheck className="size-5" aria-hidden="true" />
            Збережено в тренажер
          </p>
        ) : state === 'queued' ? (
          <p className="flex items-center gap-2 text-label text-warning-ink" role="status">
            <Hourglass className="size-5" aria-hidden="true" />
            Слово додамо в тренажер, щойно з’явиться інтернет
          </p>
        ) : (
          <>
            <Button block size="sm" variant="secondary" loading={state === 'saving'} onClick={() => void save(entry)}>
              <BookmarkPlus className="size-4" aria-hidden="true" />
              Зберегти в тренажер
            </Button>
            {state && state !== 'saving' && (
              <p className="mt-2 text-label text-danger-ink" role="status">
                {state}
              </p>
            )}
          </>
        )}
      </div>
    );
  };

  return (
    <>
      <PageHeader
        title={text.title_ua}
        backHref={listHref}
        closeMode
        wide
        action={
          <ReportButton
            about={{
              target: 'text',
              id: text.id,
              context: { title: text.title_ua },
              items: text.questions.map((q, i) => ({ label: q.question_ua, context: { answer: q.answer, given: answers[i] ?? undefined } })),
            }}
          />
        }
      />
      {/* Комп'ютер (від 1120 px): текст ліворуч лишається на місці (довгий — гортається сам), запитання — праворуч */}
      <main
        className={cn(
          'mx-auto min-h-screen max-w-2xl px-5 pt-5 pb-40 wide:grid wide:grid-cols-[minmax(0,1fr)_27.5rem] wide:items-start wide:gap-8 wide:pt-6 wide:pb-10',
          WIDE_CONTAINER,
        )}
      >
        <div className="min-w-0 wide:sticky wide:top-24 wide:-m-1 wide:max-h-[calc(100dvh-7rem)] wide:overflow-y-auto wide:p-1">

          <div className="mb-4 flex items-start gap-4">
            <span
              className={cn('flex size-16 shrink-0 items-center justify-center rounded-card text-4xl leading-none', levelStyle(text.cefr).soft)}
              aria-hidden="true"
            >
              {textTypeIcon(text.text_type)}
            </span>
            <div className="min-w-0 flex-1">
              <p className="mb-1 flex items-center gap-2">
                <LevelBadge level={text.cefr} />
                <span className="text-label text-ink-muted">{textTypeLabel(text.text_type)}</span>
              </p>
              <Hr as="h2" className="font-heading text-h2 break-words">
                {text.title_hr}
              </Hr>
              {/* У шапці довга назва обрізається — тут вона повністю */}
              <p className="mb-1 text-body text-ink-muted">{text.title_ua}</p>
              <p className="text-caption text-ink-muted">
                ~{readingMinutes(text.word_count)} хв · {text.word_count} слів{known ? ` · ${known}` : ''}
              </p>
            </div>
          </div>

          {picture && <StoryPictureCard picture={picture} className="mb-4 wide:max-w-sm" />}

          <GlossaryText
            bodyHr={text.body_hr}
            bodyUa={text.body_ua}
            glossary={text.glossary}
            isSign={text.text_type === 'sign'}
            wordAction={saveAction}
          />
          {morePictures.map((p) => (
            <StoryPictureCard key={p.src} picture={p} className="mb-4 wide:max-w-sm" />
          ))}
          {text.images && text.images.people.length > 0 && (
            <section aria-labelledby="reading-people" className="mb-4">
              <h2 id="reading-people" className="mb-3 font-heading text-h2">
                Хто є хто
              </h2>
              <StoryPeople people={text.images.people} level={levelStyle(text.cefr)} />
            </section>
          )}
        </div>

        {/* Питання на розуміння */}
        <section aria-labelledby="reading-questions" className="flex flex-col gap-3">
          <h2 id="reading-questions" className="font-heading text-h2">
            Чи все зрозуміло?
          </h2>
          {text.questions.map((q, qi) => (
            <Card key={qi} className="flex flex-col gap-2">
              <p className="font-heading text-body-lg">
                {qi + 1}. {q.question_ua}
              </p>
              <div className="flex flex-col gap-2" role="group" aria-label={q.question_ua}>
                {options[qi].map((o) => {
                  const picked = answers[qi] === o;
                  const isAnswer = o === q.answer;
                  return (
                    <button
                      key={o}
                      type="button"
                      disabled={checked}
                      aria-pressed={picked}
                      onClick={() => setAnswers((a) => a.map((x, i) => (i === qi ? o : x)))}
                      className={cn(
                        'flex min-h-12 items-center gap-2 rounded-control border-2 px-3 py-2 text-left text-body transition-colors duration-150',
                        !checked && (picked ? 'border-primary bg-primary-soft text-primary-ink' : 'border-line bg-surface hover:border-primary'),
                        checked && isAnswer && 'border-success-line bg-success-soft text-success-ink',
                        checked && picked && !isAnswer && 'border-danger-line bg-danger-soft text-danger-ink',
                        checked && !picked && !isAnswer && 'border-line bg-surface text-ink-muted',
                      )}
                    >
                      {checked && isAnswer && <CircleCheck className="size-5 shrink-0" aria-hidden="true" />}
                      {checked && picked && !isAnswer && <CircleX className="size-5 shrink-0" aria-hidden="true" />}
                      {isCroatianOption(o) ? (
                        <Hr className="flex-1">{o}</Hr>
                      ) : (
                        <span className="flex-1">{o}</span>
                      )}
                      {checked && isAnswer && <span className="sr-only">— правильна відповідь</span>}
                      {checked && picked && !isAnswer && <span className="sr-only">— ваша відповідь, неправильна</span>}
                    </button>
                  );
                })}
              </div>
            </Card>
          ))}

          {!checked ? (
            <Button block disabled={!allAnswered} onClick={() => void check()}>
              Перевірити
            </Button>
          ) : (
            <SessionDone
              correct={correct}
              total={text.questions.length}
              actions={
                <>
                  <Button block href={listHref}>
                    До списку текстів
                  </Button>
                  <Button block variant="secondary" onClick={again}>
                    Ще раз
                  </Button>
                </>
              }
            >
              <p>
                Правильно: {correct} з {text.questions.length}.
                {correct < text.questions.length && ' Перечитайте текст — можна відкрити переклад.'}
              </p>
              {completeError && <p className="mt-2 text-label text-danger-ink">{completeError}</p>}
              {completeQueued && (
                <p className="mt-2 flex items-center justify-center gap-2 text-label text-warning-ink" role="status">
                  <Hourglass className="size-4 shrink-0" aria-hidden="true" />
                  Результат збережемо, щойно з’явиться інтернет.
                </p>
              )}
            </SessionDone>
          )}
        </section>
      </main>
    </>
  );
}

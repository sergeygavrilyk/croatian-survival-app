'use client';

import { Suspense, useEffect, useId, useMemo, useRef, useState } from 'react';
import { CircleAlert, CircleCheck, Play, WifiOff } from 'lucide-react';
import Button from '@/components/ui/Button';
import Hr from '@/components/ui/Hr';
import AudioButton from '@/components/ui/AudioButton';
import { ChoiceKeysHint, ChoiceList, ChoiceNumber } from '@/components/ui/ChoiceKeys';
import type { FeedbackKind } from '@/components/ui/FeedbackBanner';
import { speakCroatian, playCroatian } from '@/utils/speech';
import { useChoiceKeys } from '@/utils/use-choice-keys';
import { checkTypedAnswer } from '@/lib/answer';
import { choiceLabels, exerciseHeading, explainAnswer, isUkrainian, shuffledChoices, shuffledTiles, type GlossaryWord, type PracticeOutcome } from '@/lib/lesson-flow';
import { matchSentence, parseSentenceTask } from '@/lib/sentence';
import ReportButton from '@/components/report/ReportButton';
import { aboutExercise } from '@/lib/report-about';
import { cn } from '@/lib/ui';
import { isWritingType, mediationHeading, parseWritingTask } from '@/lib/writing';
import ActionBar, { KEYBOARD_HIDDEN } from './ActionBar';
import ExerciseResult from './ExerciseResult';
import type { WritingAttempt } from './WritingExercise';
import type { ListeningDetails } from './ListeningDialogueExercise';
import { useOnline } from '@/components/useOnline';
import { LISTENING_TYPE, parseListeningTask, withShuffledOptions } from '@/lib/listening';
import { FIX_ERROR_TYPE, parseFixTask } from '@/lib/fix-error';
import { CHANGE_FORM_TYPE, parseFormTask } from '@/lib/change-form';
import { LETTER_TYPE, parseLetterTask } from '@/lib/letter';
import type { LetterAttempt } from './LetterExercise';
import type { LessonSpeechAttempt, SpeakingResult } from './SpeakingExercise';
import { lazyOr } from '@/components/lazy-or';
import ScreenUnavailable, { Unavailable } from './ScreenUnavailable';

// Великі екрани вправ — окремими файлами (межа ваги сторінки, lib/js-budget.ts); preloadExerciseScreens бере їх наперед
const screens = {
  form: () => import('./ChangeFormExercise'),
  fix: () => import('./FixErrorExercise'),
  letter: () => import('./LetterExercise'),
  listening: () => import('./ListeningDialogueExercise'),
  longListening: () => import('./LongListeningExercise'),
  speaking: () => import('./SpeakingExercise'),
  writing: () => import('./WritingExercise'),
};

// Файл не завантажився — вправу можна пропустити, а не втратити урок на сторінці помилки
const ChangeFormExercise = lazyOr(screens.form, ScreenUnavailable);
const FixErrorExercise = lazyOr(screens.fix, ScreenUnavailable);
const LetterExercise = lazyOr(screens.letter, ScreenUnavailable);
const ListeningDialogueExercise = lazyOr(screens.listening, ScreenUnavailable);
const LongListeningExercise = lazyOr(screens.longListening, ScreenUnavailable);
const SpeakingExercise = lazyOr(screens.speaking, SpeakingUnavailable);
const WritingExercise = lazyOr(screens.writing, ScreenUnavailable);

/**
 * Завантажити екрани вправ уроку одразу, як урок відкрито: до вправи людина доходить за кілька хвилин, а за цей час
 * мережа могла зникнути або сайт оновитися (старого файлу вже немає).
 */
export function preloadExerciseScreens(exercises: ReadonlyArray<{ exercise_type: string; task?: unknown }>): void {
  for (const e of exercises) {
    const load =
      e.exercise_type === FIX_ERROR_TYPE ? screens.fix
      : e.exercise_type === CHANGE_FORM_TYPE ? screens.form
      : e.exercise_type === LETTER_TYPE ? screens.letter
      : isWritingType(e.exercise_type) ? screens.writing
      : e.exercise_type === 'speaking' ? screens.speaking
      : e.exercise_type !== LISTENING_TYPE ? null
      : parseListeningTask(e.task)?.long ? screens.longListening : screens.listening;
    void load?.().catch(() => {}); // не вдалося — спробуємо ще раз, коли дійде до вправи
  }
}

export interface LessonExerciseData {
  id: string;
  exercise_type: string;
  question_text: string;
  correct_answer: string;
  options: unknown;
  /** Завдання письма, переказу, «Складіть»… (exercises.task) */
  task?: unknown;
}

interface Result {
  outcome: PracticeOutcome;
  /** Для FeedbackBanner; у «скажіть уголос» — власний відгук */
  kind?: FeedbackKind;
  verdict?: string;
  /** Що людина вибрала чи написала — щоб пояснити помилку */
  given?: string;
  /** «Складіть»: людина склала інший правильний порядок слів — ось він */
  order?: string;
}

const TITLES: Record<string, string> = {
  multiple_choice: 'Оберіть правильний варіант',
  fill_in_the_blank: 'Вставте слово',
  type_answer: 'Напишіть хорватською',
  sentence_builder: 'Складіть речення',
  change_form: 'Змініть форму слова',
  fix_error: 'Виправте помилку',
  listening: 'Прослухайте і складіть фразу',
  listening_dialogue: 'Прослухайте діалог чи оголошення',
  speaking: 'Скажіть уголос хорватською',
  write_message: 'Напишіть повідомлення',
  mediation: 'Перекажіть другу',
  letter: 'Лист',
};

const NO_WORDS: readonly GlossaryWord[] = [];

/**
 * Одна вправа уроку. Показує завдання → відповідь → відгук → «Далі».
 * Рахунок і черга — у LessonPlayer (lib/lesson-flow.ts).
 */
export default function LessonExercise({
  exercise,
  retry,
  repeats = true,
  glossary = NO_WORDS,
  badge,
  lessonId,
  onNext,
  onGiven,
  onSpeechAttempt,
  onWritingAttempt,
  onLetterAttempt,
}: {
  exercise: LessonExerciseData;
  /** Повтор після помилки */
  retry: boolean;
  /** Чи повертається неправильна вправа наприкінці (запитання після порції слів — ні) */
  repeats?: boolean;
  /** Слова уроку — щоб сказати, що означає помилковий варіант */
  glossary?: readonly GlossaryWord[];
  /** Позначка праворуч від завдання: «🔥 3 поспіль!» */
  badge?: React.ReactNode;
  /** Урок, з якого вправа, — для повідомлення про помилку */
  lessonId?: string;
  /** Що людина відповіла — щоб прапорець «Повідомити про помилку» в шапці надіслав і це */
  onGiven?: (given: string) => void;
  /** details — подробиці для події exercise_completed (напр. «Прослухайте діалог»: скільки разів слухали) */
  onNext: (outcome: PracticeOutcome, verdict?: string, details?: ListeningDetails) => void;
  /** Зберегти спробу «Скажіть уголос» (не чекаємо відповіді — навчання не гальмує) */
  onSpeechAttempt?: (attempt: LessonSpeechAttempt) => void;
  /** Зберегти спробу письма / переказу (лише текст) */
  onWritingAttempt?: (attempt: WritingAttempt) => void;
  /** Зберегти лист по кроках (лише текст); true — збережено чи в черзі, чернетку на пристрої можна прибрати */
  onLetterAttempt?: (attempt: LetterAttempt) => Promise<boolean>;
}) {
  const [result, setResult] = useState<Result | null>(null);
  const type = exercise.exercise_type;
  const writingTask = useMemo(() => (isWritingType(type) ? parseWritingTask(type, exercise.task) : null), [type, exercise.task]);
  const [listeningTask] = useState(() => {
    const task = type === LISTENING_TYPE ? parseListeningTask(exercise.task) : null;
    return task && withShuffledOptions(task, Math.random);
  });
  const fixTask = useMemo(
    () => (type === FIX_ERROR_TYPE ? parseFixTask(exercise.question_text, exercise.correct_answer, exercise.task) : null),
    [type, exercise.question_text, exercise.correct_answer, exercise.task],
  );
  const formTask = useMemo(
    () => (type === CHANGE_FORM_TYPE ? parseFormTask(exercise.question_text, exercise.correct_answer, exercise.task) : null),
    [type, exercise.question_text, exercise.correct_answer, exercise.task],
  );
  const letterTask = useMemo(() => (type === LETTER_TYPE ? parseLetterTask(exercise.task) : null), [type, exercise.task]);
  // ці вправи самі показують свій заголовок
  const ownHeading = fixTask !== null || formTask !== null || letterTask !== null || listeningTask?.long === true;
  const answer = exercise.correct_answer;
  const answerIsHr = !isUkrainian(answer);
  const title = listeningTask?.long ? 'Слухання' : (TITLES[type] ?? 'Вправа');
  const heading = useMemo(() => exerciseHeading(type, title, exercise.question_text), [type, title, exercise.question_text]);
  const main = writingTask && mediationHeading(writingTask) ? mediationHeading(writingTask) : heading.main;
  const mainIsWord = (type === 'multiple_choice' || type === 'type_answer') && main !== null && main !== exercise.question_text;

  const finish = (r: Result) => {
    setResult(r);
    if (r.given) onGiven?.(r.given);
    if (r.outcome === 'correct' && answerIsHr && type !== 'listening' && type !== 'speaking') speakCroatian(r.order ?? answer);
  };

  return (
    <div className="flex flex-col gap-4 animate-fade-in-up">
      {(!ownHeading || badge) && (
        <div className="flex items-end justify-between gap-3">
          <div className="min-w-0 flex-1">
            <div className="flex items-start justify-between gap-2">
              {!ownHeading && <p className="text-body-lg text-ink-muted">{heading.prompt}</p>}
              {badge}
            </div>
            {!ownHeading && main && (
              <h2 className={cn('font-heading break-words', mainIsWord ? 'text-word' : 'text-h2')}>
                {mainIsWord && !isUkrainian(main) ? <Hr>{main}</Hr> : <QuestionText text={main} />}
              </h2>
            )}
          </div>
          {mainIsWord && !isUkrainian(main) && <AudioButton text={main} className="shrink-0" />}
        </div>
      )}

      {(ownHeading || listeningTask || writingTask) && (
        <Suspense fallback={<div className="h-64 rounded-card bg-surface-muted" aria-busy="true" />}>
          {writingTask && <WritingExercise task={writingTask} onNext={(o, v) => onNext(o, v)} onAttempt={onWritingAttempt} />}
          {fixTask && <FixErrorExercise task={fixTask} retry={retry} onNext={onNext} onGiven={onGiven} />}
          {formTask && (
            <ChangeFormExercise
              task={formTask}
              retry={retry}
              about={(given) => aboutExercise(exercise, given, undefined, lessonId)}
              onNext={onNext}
              onGiven={onGiven}
            />
          )}
          {letterTask && <LetterExercise id={exercise.id} task={letterTask} title={exercise.question_text} onNext={onNext} onAttempt={onLetterAttempt} />}
          {listeningTask && !listeningTask.long && <ListeningDialogueExercise task={listeningTask} onNext={(o, d) => onNext(o, undefined, d)} />}
          {listeningTask?.long && (
            <LongListeningExercise task={listeningTask} title={exercise.question_text} onNext={(o, d) => onNext(o, undefined, d)} />
          )}
        </Suspense>
      )}

      {(type === 'multiple_choice' || type === 'fill_in_the_blank') && (
        <ChoiceExercise exercise={exercise} locked={result !== null} onAnswer={finish} />
      )}
      {type === 'type_answer' && <TypeExercise answer={answer} locked={result !== null} onAnswer={finish} />}
      {(type === 'sentence_builder' || type === 'listening') && (
        <TilesExercise
          exercise={exercise}
          listening={type === 'listening'}
          locked={result !== null}
          onAnswer={finish}
          onSkip={(reason) => onNext('skipped', reason)}
        />
      )}
      {type === 'speaking' && (
        <Suspense fallback={<div className="h-64 rounded-card bg-surface-muted" aria-busy="true" />}>
          <SpeakingExercise answer={answer} onAnswer={finish} onAttempt={onSpeechAttempt} />
        </Suspense>
      )}

      {result?.kind && (
        <ExerciseResult
          kind={result.kind}
          answer={explainAnswer(exercise, result.given ?? null, glossary)}
          order={result.order}
          repeats={repeats && !retry && result.outcome === 'wrong'}
        >
          {/* Правильних відповідей буває кілька: тут людина могла мати рацію */}
          {result.kind === 'wrong' && result.given && (type === 'type_answer' || type === 'sentence_builder') && (
            <ReportButton
              about={{ ...aboutExercise(exercise, result.given, undefined, lessonId), reason: 'also_correct' }}
              text="Моя відповідь теж правильна"
              className="-ml-3 min-h-11 justify-start text-left"
            />
          )}
        </ExerciseResult>
      )}
      {result && (
        <ActionBar>
          <Button block onClick={() => onNext(result.outcome, result.verdict)} autoFocus>
            Далі
          </Button>
        </ActionBar>
      )}
    </div>
  );
}

/** Питання може містити хорватське слово в «лапках» — його позначаємо lang="hr". */
function QuestionText({ text }: { text: string }) {
  const parts = text.split(/(«[^»]*»)/);
  return (
    <>
      {parts.map((p, i) =>
        p.startsWith('«') && !isUkrainian(p) ? (
          <Hr key={i}>{p}</Hr>
        ) : (
          <span key={i}>{p}</span>
        ),
      )}
    </>
  );
}

// ---------------------------------------------------------------- вибір
function ChoiceExercise({
  exercise,
  locked,
  onAnswer,
}: {
  exercise: LessonExerciseData;
  locked: boolean;
  onAnswer: (r: Result) => void;
}) {
  // Щоразу новий порядок: вправи показуємо лише після дії людини, тож сервер цього не малює (lib/random.ts — навіщо це важливо)
  const [options] = useState(() => shuffledChoices(exercise.options, Math.random));
  const labels = useMemo(() => choiceLabels(options), [options]);
  const [picked, setPicked] = useState<string | null>(null);
  const answerWith = (opt: string) => {
    const right = opt === exercise.correct_answer;
    setPicked(opt);
    onAnswer({ outcome: right ? 'correct' : 'wrong', kind: right ? 'exact' : 'wrong', given: opt });
  };
  // Комп'ютер: 1–4 — відповідь; «Далі» після неї у фокусі, тож Enter веде далі
  useChoiceKeys({ count: options.length, enabled: !locked, onPick: (i) => answerWith(options[i]) });

  return (
    <div className="flex flex-col gap-4">
      <ChoiceList labels={labels} role="group" aria-label="Варіанти відповіді">
        {options.map((opt, i) => {
          const isAnswer = opt === exercise.correct_answer;
          const isPicked = opt === picked;
          const state = !locked ? 'idle' : isAnswer ? 'right' : isPicked ? 'wrong' : 'dim';
          const Text = isUkrainian(opt) ? 'span' : Hr;
          return (
            <button
              key={opt}
              type="button"
              disabled={locked}
              onClick={() => answerWith(opt)}
              className={cn(
                'flex min-h-14 items-center gap-3 rounded-control border-2 px-4 py-3 text-left text-body-lg transition-colors duration-150',
                state === 'idle' && 'border-line bg-surface hover:border-primary active:scale-[0.98]',
                state === 'right' && 'border-success-line bg-success-soft text-success-ink',
                state === 'wrong' && 'border-danger-line bg-danger-soft text-danger-ink',
                state === 'dim' && 'border-line bg-surface opacity-60',
              )}
            >
              <ChoiceNumber index={i} />
              <Text className="min-w-0 flex-1">{labels[i]}</Text>
              {state === 'right' && <CircleCheck className="size-5 shrink-0" aria-label="Правильна відповідь" />}
              {state === 'wrong' && <CircleAlert className="size-5 shrink-0" aria-label="Ваша відповідь" />}
            </button>
          );
        })}
      </ChoiceList>
      {!locked && <ChoiceKeysHint count={options.length} />}
    </div>
  );
}

// ---------------------------------------------------------------- написати
function TypeExercise({ answer, locked, onAnswer }: { answer: string; locked: boolean; onAnswer: (r: Result) => void }) {
  const [value, setValue] = useState('');
  const [right, setRight] = useState<boolean | null>(null);
  const formId = useId();
  const check = () => {
    const res = checkTypedAnswer(value, answer);
    if (res.verdict === 'empty') return;
    setRight(res.correct);
    onAnswer({ outcome: res.correct ? 'correct' : 'wrong', kind: res.verdict, verdict: res.verdict, given: value });
  };
  return (
    <form
      id={formId}
      className="flex flex-col gap-3"
      onSubmit={(e) => {
        e.preventDefault();
        check();
      }}
    >
      {/* «Не знаю» з порожнім полем: показувати нічого */}
      {(!locked || value.trim() !== '') && (
        <div className="relative">
          <input
            value={value}
            onChange={(e) => setValue(e.target.value)}
            disabled={locked}
            lang="hr"
            autoCapitalize="none"
            autoCorrect="off"
            autoComplete="off"
            spellCheck={false}
            aria-label="Ваша відповідь хорватською"
            placeholder="Ваша відповідь…"
            className={cn(
              'min-h-14 w-full rounded-control border-2 px-4 text-body-lg focus:border-primary focus:outline-none',
              right === null && 'border-field bg-surface disabled:opacity-70',
              right === true && 'border-success-line bg-success-soft pr-12 text-success-ink',
              right === false && 'border-danger-line bg-danger-soft pr-12 text-danger-ink',
            )}
          />
          {right !== null && (
            <span className={cn('absolute inset-y-0 right-4 flex items-center', right ? 'text-success-ink' : 'text-danger-ink')}>
              {right ? <CircleCheck className="size-5" aria-hidden="true" /> : <CircleAlert className="size-5" aria-hidden="true" />}
            </span>
          )}
        </div>
      )}
      {!locked && (
        <>
          <p className="text-caption text-ink-subtle">Немає хорватських літер на клавіатурі? Можна писати c, s, z, d замість č, ć, š, ž, đ.</p>
          <ActionBar>
            <Button variant="tertiary" block className={KEYBOARD_HIDDEN} onClick={() => onAnswer({ outcome: 'wrong', kind: 'gave_up', verdict: 'gave_up' })}>
              Не знаю — показати
            </Button>
            <Button type="submit" form={formId} block disabled={!value.trim()}>
              Перевірити
            </Button>
          </ActionBar>
        </>
      )}
    </form>
  );
}

// ---------------------------------------------------------------- плитки (склади / аудіювання)
function TilesExercise({
  exercise,
  listening,
  locked,
  onAnswer,
  onSkip,
}: {
  exercise: LessonExerciseData;
  listening: boolean;
  locked: boolean;
  onAnswer: (r: Result) => void;
  /** Аудіювання без звуку (немає мережі / звук не відтворився): пропуск — не помилка (§76) */
  onSkip?: (reason: 'offline' | 'audio_error') => void;
}) {
  const [{ tiles, answers }] = useState(() => {
    const task = parseSentenceTask(exercise);
    return { answers: task.answers, tiles: shuffledTiles(task.tiles, task.answers, Math.random) };
  });
  const [picked, setPicked] = useState<typeof tiles>([]);
  const [right, setRight] = useState<boolean | null>(null);
  const pool = tiles.filter((t) => !picked.some((p) => p.key === t.key));
  const playedRef = useRef(false);
  const offline = !useOnline();
  const [audioError, setAudioError] = useState(false);
  const cantListen = listening && (offline || audioError);

  const play = () => {
    setAudioError(false);
    playCroatian(exercise.correct_answer, { onError: () => setAudioError(true) });
  };

  // Аудіювання: одразу програємо фразу (користувач щойно натиснув «Далі», тож звук дозволено); без мережі — ні
  useEffect(() => {
    if (listening && !playedRef.current && navigator.onLine) {
      playedRef.current = true;
      playCroatian(exercise.correct_answer, { onError: () => setAudioError(true) });
    }
  }, [listening, exercise.correct_answer]);

  const check = () => {
    const given = picked.map((t) => t.text).join(' ');
    const match = matchSentence(given, answers);
    const ok = match.verdict !== 'wrong';
    setRight(ok);
    onAnswer({
      outcome: ok ? 'correct' : 'wrong',
      kind: ok ? 'exact' : 'wrong',
      given,
      order: match.answer && match.answer !== answers[0] ? match.answer : undefined,
    });
  };

  return (
    <div className="flex flex-col gap-4">
      {listening && (
        <div className="flex flex-col items-center gap-2 py-2">
          <button
            type="button"
            onClick={play}
            disabled={offline}
            aria-label="Прослухати фразу"
            className="flex size-20 items-center justify-center rounded-full bg-primary text-white shadow-md transition-colors duration-150 hover:bg-primary-hover active:scale-[0.98] disabled:bg-surface-muted disabled:text-ink-subtle disabled:shadow-none"
          >
            <Play className="size-8 translate-x-0.5" aria-hidden="true" />
          </button>
          {!offline && <p className="text-label font-normal text-ink-muted">Натисніть, щоб послухати ще раз</p>}
        </div>
      )}

      {cantListen && !locked && (
        <div role="status" className="flex gap-2 rounded-card border border-warning-line bg-warning-soft p-3 text-warning-ink">
          <WifiOff className="mt-0.5 size-5 shrink-0" aria-hidden="true" />
          <p className="text-label font-normal">
            {offline ? 'Аудіо доступне з інтернетом.' : 'Не вдалося відтворити звук.'} Вправу можна пропустити — це не помилка.
          </p>
        </div>
      )}

      {(!locked || picked.length > 0) && (
      <div
        aria-live="polite"
        className={cn(
          'flex min-h-20 flex-wrap items-center gap-2 rounded-card border-2 p-3',
          right === null && 'bg-surface',
          !locked && 'border-dashed',
          right === null ? 'border-line' : right ? 'border-success-line bg-success-soft' : 'border-danger-line bg-danger-soft',
        )}
      >
        {picked.length === 0 && <span className="text-label font-normal text-ink-subtle">Натискайте слова нижче…</span>}
        {picked.map((t) => (
          <button
            key={t.key}
            type="button"
            disabled={locked}
            onClick={() => setPicked((p) => p.filter((x) => x.key !== t.key))}
            className="min-h-11 rounded-control bg-primary-soft px-3 text-body text-primary-ink"
            lang="hr"
          >
            {t.text}
          </button>
        ))}
      </div>
      )}

      {!locked && (
        <>
          <div className="flex flex-wrap justify-center gap-2">
            {pool.map((t) => (
              <button
                key={t.key}
                type="button"
                onClick={() => setPicked((p) => [...p, t])}
                className="min-h-11 rounded-control border border-line bg-surface px-3 text-body shadow-sm active:scale-[0.98]"
                lang="hr"
              >
                {t.text}
              </button>
            ))}
          </div>
          <ActionBar>
            {cantListen && onSkip ? (
              <Button variant="tertiary" block onClick={() => onSkip(offline ? 'offline' : 'audio_error')}>
                Пропустити
              </Button>
            ) : (
              <Button variant="tertiary" block onClick={() => onAnswer({ outcome: 'wrong', kind: 'gave_up' })}>
                Не знаю — показати
              </Button>
            )}
            <Button block disabled={picked.length === 0} onClick={check}>
              Перевірити
            </Button>
          </ActionBar>
        </>
      )}
    </div>
  );
}

function SpeakingUnavailable({ onAnswer }: { onAnswer: (r: SpeakingResult) => void }) {
  return <Unavailable onSkip={() => onAnswer({ outcome: 'skipped', verdict: 'not_loaded' })} />;
}

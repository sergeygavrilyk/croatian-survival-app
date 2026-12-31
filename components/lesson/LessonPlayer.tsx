'use client';

import { Suspense, useEffect, useMemo, useRef, useState, useSyncExternalStore } from 'react';
import { useRouter } from 'next/navigation';
import { ArrowLeft, ArrowRight, CircleCheck, Clock, Hourglass, Languages, Mic, Sparkles, Target, X } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Confetti from '@/components/ui/Confetti';
import Mascot from '@/components/ui/Mascot';
import { useStoredMascot } from '@/utils/use-stored-mascot';
import StatTile from '@/components/ui/StatTile';
import Hr from '@/components/ui/Hr';
import WordLabels from '@/components/ui/WordLabels';
import AudioButton from '@/components/ui/AudioButton';
import IconButton from '@/components/ui/IconButton';
import ProgressBar from '@/components/ui/ProgressBar';
import LevelBadge from '@/components/ui/LevelBadge';
import TopicIcon from '@/components/ui/TopicIcon';
import { lazyOr } from '@/components/lazy-or';
import NativeAudioCard from './NativeAudioCard';
import { ActionFooter, ActionSlot } from './ActionBar';
import LessonExercise, { preloadExerciseScreens } from './LessonExercise';
import type { LessonSpeechAttempt } from './SpeakingExercise';
import TypicalErrorCard from '@/components/TypicalErrorCard';
import type { LessonContent, LessonDialogue, LessonWord } from '@/lib/lesson-content';
import type { WordSaveResult } from '@/lib/lesson-word-save-client';
import OptionalWords from '@/components/lesson/OptionalWords';
import { isPortionCheck, lessonPortions, portionOf, portionQuestions, wordScreens, type PortionQuestion } from '@/lib/word-portions';
import { speakCroatian } from '@/utils/speech';
import { track } from '@/lib/analytics-client';
import { finishSpeaking, saveSpeakingAttempt, startSpeaking } from '@/lib/speaking-save-client';
import { saveLetter, saveWriting } from '@/lib/writing-save-client';
import { isWritingType } from '@/lib/writing';
import { exerciseReady } from '@/lib/exercise-ready';
import { LETTER_TYPE } from '@/lib/letter';
import type { ListeningDetails } from './ListeningDialogueExercise';
import { evaluateSpeech, isUnderstood } from '@/lib/speaking';
import { situationInfo } from '@/lib/situations';
import { wordInitial } from '@/lib/word-theme';
import {
  answerCurrent, estimateMinutes, isDoubleTap, isRetry, lessonProgress, lessonStages, NO_RETRY_TYPES, orderExercises, practiceDone, practiceOrder, practiceStep, startPractice,
  type LessonStage, type PracticeOutcome,
} from '@/lib/lesson-flow';
import { countUk, pluralUk } from '@/lib/format';
import { trainedInLesson, type TrainedRow } from '@/lib/lesson-result';
import ReportButton from '@/components/report/ReportButton';
import { aboutExercise, lineItems, wordLabel, type ReportAbout } from '@/lib/report-about';
import { answerStreakNote, lessonCelebration } from '@/lib/celebration';
import { levelStyle, moduleIcon, moduleLabel, type LevelStyle } from '@/lib/levels';
import type { CompleteLessonResult } from '@/lib/learning';
import { lessonsHref } from '@/lib/curriculum';
import { nowMs } from '@/lib/clock';
import { clearLessonReturn, hasLessonReturn } from '@/lib/native-audio';
import { clearLessonPlace, placeKey, readLessonPlace, saveLessonPlace } from '@/lib/lesson-place';
import { onPhoneStorage } from '@/lib/phone-signal';
import { currentUserId } from '@/lib/offline-client';
import { browserStorage, readOfflineRaw } from '@/lib/offline-copy';
import { pictureForExercise, storyScreens } from '@/lib/story';
import { cn } from '@/lib/ui';

// Типи вмісту уроку й збирання з бази — lib/lesson-content.ts

// Історія є лише в частині уроків — її код окремим файлом (межа ваги сторінки, lib/js-budget.ts); без мережі — з кешу застосунку
const StoryStep = lazyOr(() => import('./StoryStep'), StoryUnavailable);
const StoryPictureCard = lazyOr(() => import('@/components/story/StoryPictureCard'), PictureUnavailable); // вправа працює й без фото

// «Відіграти роль» відкривають кнопкою — теж окремим файлом, разом із розпізнаванням мовлення. Не завантажився — назад до діалогу
const loadRoleplay = () => import('@/components/features/RoleplaySimulator');
const RoleplaySimulator = lazyOr(loadRoleplay, RoleplayUnavailable);

const noSubscribe = () => () => {};

/**
 * Ширина шапки й вмісту — однакова (DESIGN_SYSTEM §13): телефон — 448 px, від планшета — 632 px, як на інших сторінках.
 * `words` і `summary` на комп'ютері ширші — вміст у дві колонки.
 */
const COLUMN = 'max-w-md md:max-w-2xl md:px-5';
const STEP_WIDTH = {
  normal: COLUMN,
  words: `${COLUMN} lg:max-w-4xl lg:px-0`,
  summary: `${COLUMN} wide:max-w-240 wide:px-0`,
} as const;

type Shell = (children: React.ReactNode, footer?: React.ReactNode | 'actions', width?: keyof typeof STEP_WIDTH) => React.ReactNode;

const STAGE_LABEL: Record<LessonStage, string> = {
  intro: 'Вступ',
  story: 'Історія',
  words: 'Слова',
  dialogue: 'Діалоги',
  grammar: 'Граматика',
  practice: 'Вправи',
  summary: 'Підсумок',
};

/** Емодзі етапів (DESIGN_SYSTEM §3.4: емодзі — категорія, не кнопка). */
const STAGE_EMOJI: Record<LessonStage, string> = {
  intro: '👋',
  story: '📖',
  words: '📚',
  dialogue: '💬',
  grammar: '🧩',
  practice: '🏋️',
  summary: '🎉',
};

/**
 * Що повертає збереження уроку: нові слова й серія для святкового екрана (або нічого — тоді без плиток);
 * `queued` — мережі немає, прогрес у черзі на телефоні (офлайн без втрат), відправиться сам.
 */
export type CompleteResult = Pick<CompleteLessonResult, 'addedToReview' | 'lessonWords' | 'streak' | 'inReview'> | { queued: true } | void;

/**
 * Урок повністю: вступ → історія (якщо є) → слова → діалоги → граматика → вправи → святковий підсумок (~10–15 хв).
 * Порядок і черга вправ — lib/lesson-flow.ts. Збереження прогресу — onComplete (сторінка).
 */
export default function LessonPlayer({
  content,
  onComplete,
  onAddWord,
}: {
  content: LessonContent;
  /** Зберегти прогрес уроку; кидає помилку, якщо не вдалося. Повертає нові слова й серію днів 🔥 */
  onComplete: () => Promise<CompleteResult>;
  /** Слово уроку, яке людина вибрала на підсумку, — у повторення */
  onAddWord: (lexemeId: string) => Promise<WordSaveResult>;
}) {
  const router = useRouter();
  const { lesson, words, dialogues, grammar, story } = content;
  const storySteps = storyScreens(story);
  // вправа без коректного завдання (стара офлайн-копія, помилка в даних) — пропускаємо, а не ламаємо урок
  const exercises = useMemo(
    () => orderExercises(content.exercises.filter(exerciseReady)),
    [content.exercises],
  );
  const byId = useMemo(() => new Map(exercises.map((e) => [e.id, e])), [exercises]);
  useEffect(() => preloadExerciseScreens(exercises), [exercises]);
  useEffect(() => {
    if (dialogues.length > 0) void loadRoleplay().catch(() => {}); // наперед, як екрани вправ: далі мережі може не бути
  }, [dialogues.length]);
  const stages = useMemo(
    () => lessonStages({ story: storySteps > 0, words: words.length, dialogues: dialogues.length, grammar: grammar.length, exercises: exercises.length }),
    [storySteps, words.length, dialogues.length, grammar.length, exercises.length],
  );

  // Радісний стиль (DESIGN_SYSTEM §3.4): колір рівня уроку й емодзі теми модуля на всіх етапах
  const lv = levelStyle(lesson.level_code);
  const icon = lesson.module ? moduleIcon(lesson.level_code, lesson.module.order, lesson.module.title) : '📚';

  // Повернулися з «Послухати носія», а телефон за цей час закрив сторінку уроку → одразу діалог із записами, не вступ.
  // Діє, доки людина не перейшла на інший етап (goTo прибирає позначку).
  const returned = useSyncExternalStore(
    noSubscribe,
    () => dialogues.length > 0 && hasLessonReturn(browserStorage(), lesson.id, nowMs()),
    () => false,
  );
  // Слова порціями (A0–A2): список → 4 запитання → наступна порція; `scene` — номер екрана (lib/word-portions.ts)
  const portions = useMemo(() => lessonPortions(lesson.level_code, words), [lesson.level_code, words]);
  const inExercises = useMemo(() => new Set(exercises.flatMap((e) => (e.lexeme_id ? [e.lexeme_id] : []))), [exercises]);
  const [allWords, setAllWords] = useState(false); // «Показати всі»: без порцій і запитань
  const [wordCheck, setWordCheck] = useState<{ questions: PortionQuestion[]; at: number } | null>(null);
  const [recalled, setRecalled] = useState<{ asked: string[]; missed: string[] }>({ asked: [], missed: [] });
  const [actionSlot, setActionSlot] = useState<HTMLElement | null>(null);

  const [chosenStage, setStage] = useState<LessonStage | null>(null);
  const stage: LessonStage = chosenStage ?? (returned ? 'dialogue' : 'intro');
  const [streak, setStreak] = useState(0); // правильні поспіль у вправах — «🔥 3 поспіль!»
  const [chosenScene, setScene] = useState<number | null>(null);
  const scene = chosenScene ?? (returned ? dialogues.length - 1 : 0);
  // Порядок вправ одного типу — новий щоразу, коли урок починають (на вступі, який малює сервер, його не видно)
  const newPractice = () => startPractice(practiceOrder(exercises, Math.random).map((e) => e.id));
  const [practice, setPractice] = useState(newPractice);
  // Місце, де людина зупинилася минулого разу: на вступі — «Продовжити» (lib/lesson-place.ts)
  const placeRaw = useSyncExternalStore(
    onPhoneStorage,
    () => {
      const userId = currentUserId();
      return userId ? readOfflineRaw(browserStorage(), placeKey(userId)) : null;
    },
    () => null,
  );
  const place = useMemo(
    () =>
      chosenStage === null && placeRaw
        ? readLessonPlace(placeRaw, lesson.id, { stages, dialogues: dialogues.length, storyScreens: storySteps, wordScreens: wordScreens(portions), exerciseIds: exercises.map((e) => e.id) }, nowMs())
        : null,
    [chosenStage, placeRaw, lesson.id, stages, dialogues.length, storySteps, portions, exercises],
  );
  useEffect(() => {
    if (chosenStage === null || chosenStage === 'intro') return;
    saveLessonPlace(browserStorage(), currentUserId(), lesson.id, { stage: chosenStage, scene, practice, streak }, nowMs());
  }, [chosenStage, scene, practice, streak, lesson.id]);
  const givenRef = useRef<string | null>(null); // що людина відповіла в цій вправі — для повідомлення про помилку
  const [round, setRound] = useState(0); // щоб скинути стан вправи, коли та сама повертається
  const exerciseStartRef = useRef(0); // ставимо на початку вправ (ефект нижче) і після кожної вправи
  useEffect(() => {
    if (stage === 'practice' || wordCheck) exerciseStartRef.current = Date.now();
  }, [stage, wordCheck]);
  // «Скажіть уголос» → speaking_sessions (source = 'lesson') / speaking_attempts. Заняття створюємо
  // при першій спробі, закриваємо на підсумку. Збій збереження не заважає уроку.
  const speechRef = useRef({
    session: null as Promise<string | null> | null,
    startedAt: 0,
    attempts: 0,
    phrases: new Set<string>(),
    understood: new Set<string>(),
    finished: false,
  });
  const rememberGiven = (given: string) => {
    givenRef.current = given;
  };
  const recordSpeech = (exerciseId: string, attempt: LessonSpeechAttempt) => {
    if (attempt.transcripts[0]) rememberGiven(attempt.transcripts[0]);
    const s = speechRef.current;
    if (!s.session) {
      s.startedAt = nowMs();
      s.session = startSpeaking({ lessonId: lesson.id, mode: 'produce' });
    }
    s.attempts += 1;
    s.phrases.add(exerciseId);
    if (isUnderstood(evaluateSpeech(attempt.targetText, attempt.transcripts).verdict)) s.understood.add(exerciseId);
    void s.session.then((sessionId) => saveSpeakingAttempt({ sessionId, phraseId: null, ...attempt }));
  };
  const finishSpeech = () => {
    const s = speechRef.current;
    if (!s.session || s.finished) return;
    s.finished = true;
    void s.session
      .then((sessionId) =>
        finishSpeaking({
          sessionId,
          lessonId: lesson.id,
          mode: 'produce',
          phrases: s.phrases.size,
          understood: s.understood.size,
          attempts: s.attempts,
          durationMs: nowMs() - s.startedAt,
        }),
      );
  };

  const stageIndex = stages.indexOf(stage);
  // Головна кнопка на всіх кроках — на тому самому місці, тож другий дотик подвійного натиску
  // не має перегортати ще один крок
  const steppedAtRef = useRef(0);
  /** Екранів на етапі: діалоги й історія («Хто є хто» — другий) гортаються всередині етапу */
  const screensOf = (s: LessonStage) => (s === 'dialogue' ? dialogues.length : s === 'story' ? storySteps : s === 'words' && !allWords ? wordScreens(portions) : 1);
  /** Запитання складаємо, коли людина до них дійшла: порядок і варіанти — щоразу нові */
  const openScreen = (s: LessonStage, screen: number) => {
    const check = s === 'words' && portions.length > 0 && isPortionCheck(screen);
    const history = { inExercises, asked: new Set(recalled.asked), missed: new Set(recalled.missed) };
    setWordCheck(check ? { questions: portionQuestions(portions, portionOf(screen), history, Math.random), at: 0 } : null);
    setScene(screen);
  };
  const goTo = (s: LessonStage, screen = 0) => {
    steppedAtRef.current = nowMs();
    openScreen(s, screen);
    setAllWords(false);
    setStage(s);
    clearLessonReturn(browserStorage());
    if (typeof window !== 'undefined') window.scrollTo({ top: 0 });
  };
  const goToScene = (n: number) => {
    steppedAtRef.current = nowMs();
    openScreen(stage, n);
    window.scrollTo({ top: 0 });
  };
  const next = () => {
    if (isDoubleTap(steppedAtRef.current, nowMs())) return;
    if (scene + 1 < screensOf(stage)) goToScene(scene + 1);
    else goTo(stages[Math.min(stageIndex + 1, stages.length - 1)]);
  };
  const back = () => {
    if (isDoubleTap(steppedAtRef.current, nowMs())) return;
    if (stage === 'words' && allWords) {
      steppedAtRef.current = nowMs();
      setAllWords(false);
      window.scrollTo({ top: 0 });
      return;
    }
    const toList = (s: LessonStage, screen: number) => (s === 'words' && isPortionCheck(screen) ? screen - 1 : screen); // назад — до слів, а не до запитань
    if (screensOf(stage) > 1 && scene > 0) goToScene(toList(stage, scene - 1));
    else {
      const previous = stages[Math.max(stageIndex - 1, 0)];
      goTo(previous, toList(previous, Math.max(screensOf(previous) - 1, 0)));
    }
  };

  const resume = () => {
    if (!place) return;
    track('lesson_resumed', { lesson_id: lesson.id, level: lesson.level_code ?? undefined, kind: place.stage, count: practiceDone(place.practice) });
    setPractice(place.practice);
    setStreak(place.streak);
    goTo(place.stage, place.scene);
  };
  // Урок збережено (або в черзі без мережі) — місце більше не потрібне; не вдалося — лишається, щоб спробувати ще
  const complete = async () => {
    const result = await onComplete();
    clearLessonPlace(browserStorage(), currentUserId(), lesson.id);
    return result;
  };

  const situation = dialogues.find((d) => d.situation)?.situation ?? null;
  const placeStep = place?.stage === 'practice' ? practiceStep(place.practice) : null;
  const minutes =
    lesson.estimated_minutes ??
    estimateMinutes({ words: words.length, turns: dialogues.reduce((n, d) => n + d.lines.length, 0), exercises: exercises.length });

  const restart = () => {
    setPractice(newPractice());
    setRound((r) => r + 1);
    setStreak(0);
    setRecalled({ asked: [], missed: [] });
    goTo('intro');
  };

  // ---------------------------------------------------------------- шапка
  const progressValue = lessonProgress(
    {
      story: story?.word_count ?? 0,
      words: words.length,
      wordScreens: allWords ? 1 : wordScreens(portions),
      turns: dialogues.map((d) => d.lines.length),
      rules: grammar.reduce((n, topic) => n + topic.rules.length, 0),
      exercises: exercises.length,
    },
    { stage, scene, practice },
  );

  // Де ви зараз — праворуч від смуги: етап, а у словах і вправах — і номер
  const portion = stage === 'words' && !allWords ? portions[portionOf(scene)] : undefined;
  const portionFrom = portion ? portions.slice(0, portionOf(scene)).reduce((n, p) => n + p.length, 0) : 0;
  const step = stage === 'practice' ? practiceStep(practice) : null;
  const whereNow = step
    ? `${step.retry ? 'Повтор' : 'Вправа'} ${step.number} з ${step.of}`
    : wordCheck
      ? `Слова · ${wordCheck.at + 1} з ${wordCheck.questions.length}`
      : portion
        ? `Слова ${portionFrom + 1}–${portionFrom + portion.length} з ${words.length}`
        : null;

  /** «Повідомити про помилку»: про що — за тим, що зараз на екрані */
  const reportAbout = (): ReportAbout => {
    const about = { lessonId: lesson.id, context: { title: lesson.title_ua } };
    const given = givenRef.current;
    const question = wordCheck ? wordCheck.questions[wordCheck.at] : stage === 'practice' ? byId.get(practice.queue[0]) : undefined;
    if (question) return aboutExercise(question, given, lesson.title_ua, lesson.id);
    if (stage === 'words') return { ...about, target: 'word', items: (portion ?? words).map((w) => ({ id: w.id, label: wordLabel(w.hr_text, w.ua_translation) })) };
    if (stage === 'dialogue') {
      const d = dialogues[Math.min(scene, dialogues.length - 1)];
      return { ...about, target: 'dialogue', id: d.id, items: lineItems(d.lines) };
    }
    if (stage === 'grammar') return { ...about, target: 'grammar', items: grammar.flatMap((t) => t.rules.map((r) => ({ id: r.id, label: r.title_ua }))) };
    return { ...about, target: 'text', id: stage === 'story' ? story?.id : null };
  };

  const header = (width: keyof typeof STEP_WIDTH) => (
    <header className="sticky top-0 z-10 border-b border-line bg-canvas pt-[env(safe-area-inset-top)]">
      <div className={cn('mx-auto flex items-center gap-2 px-2 py-2', STEP_WIDTH[width])}>
        <IconButton label="Закрити урок" onClick={() => router.push(lessonsHref(lesson.level_code))} className="md:-ml-3">
          <X className="size-5" aria-hidden="true" />
        </IconButton>
        <ProgressBar value={progressValue} label="Прогрес уроку" className="flex-1" barClassName={lv.bar} />
        <span className={cn('min-w-24 shrink-0 text-right text-caption', whereNow && 'font-semibold', lv.ink)}>
          {whereNow ?? (
            <>
              <span aria-hidden="true">{STAGE_EMOJI[stage]}</span> {STAGE_LABEL[stage]}
            </>
          )}
        </span>
        <ReportButton about={reportAbout} className="-ml-1 md:-mr-3" />
      </div>
    </header>
  );

  const shell: Shell = (children, footer, width = 'normal') => {
    // Вправи: кнопки приходять із самої вправи (ActionBar) — у ту саму панель, що й на решті кроків
    const actions = footer === 'actions';
    return (
    <div className="flex min-h-screen flex-col">
      {header(width)}
      <main className={cn('mx-auto flex w-full flex-1 flex-col gap-4 px-4 py-5', STEP_WIDTH[width])}>
        {story && stage !== 'intro' && stage !== 'summary' && <StageTabs stages={stages} current={stage} lv={lv} />}
        {children}
      </main>
      {actions && <ActionFooter slotRef={setActionSlot} className={cn('px-4', COLUMN)} />}
      {footer && !actions && (
        <footer className={cn('sticky bottom-0 border-t border-line bg-canvas pb-[calc(0.75rem+env(safe-area-inset-bottom))] pt-3', width === 'summary' && 'wide:hidden')}>
          <div className={cn('mx-auto flex flex-col gap-2 px-4', COLUMN)}>{footer}</div>
        </footer>
      )}
    </div>
    );
  };

  // ---------------------------------------------------------------- вступ
  if (stage === 'intro') {
    const turns = dialogues.reduce((n, d) => n + d.lines.length, 0);
    return shell(
      <Card hero className="flex flex-col gap-4 animate-fade-in-up">
        <div className="flex items-center gap-3">
          <span
            aria-hidden="true"
            className={cn('flex size-14 shrink-0 items-center justify-center rounded-card text-3xl leading-none', lv.soft)}
          >
            <TopicIcon level={lesson.level_code} icon={icon} />
          </span>
          <div className="flex min-w-0 flex-col gap-1">
            <p className="flex flex-wrap items-center gap-2 text-label text-ink-muted">
              {lesson.level_code && <LevelBadge level={lesson.level_code} />}
              <span className="flex items-center gap-1">
                <Clock className="size-4" aria-hidden="true" />~{minutes} хв
              </span>
            </p>
            {lesson.module && (
              <p className={cn('text-label break-words', lv.ink)}>
                {moduleLabel(lesson.level_code, lesson.module.order, lesson.module.title)}
              </p>
            )}
          </div>
        </div>
        <div>
          <h1 className="font-heading text-h1">{lesson.title_ua}</h1>
          {lesson.title_hr && (
            <Hr as="p" className="mt-1 text-body-lg text-ink-muted">
              {lesson.title_hr}
            </Hr>
          )}
        </div>
        {lesson.objectives && lesson.objectives.length > 0 && (
          <div>
            <p className="flex items-center gap-2 text-label">
              <Target className={cn('size-4', lv.ink)} aria-hidden="true" />
              Після уроку ви зможете:
            </p>
            <ul className="mt-2 flex flex-col gap-1.5">
              {lesson.objectives.map((o) => (
                <li key={o} className="flex items-start gap-2 text-body">
                  <CircleCheck className="mt-0.5 size-4 shrink-0 text-success" aria-hidden="true" />
                  {o}
                </li>
              ))}
            </ul>
          </div>
        )}
        <ul className="grid grid-cols-3 gap-2 text-center">
          <Stat lv={lv} emoji="📚" value={words.length} label={pluralUk(words.length, ['слово', 'слова', 'слів'])} />
          <Stat lv={lv} emoji="💬" value={turns} label={pluralUk(turns, ['репліка', 'репліки', 'реплік'])} />
          <Stat lv={lv} emoji="🏋️" value={exercises.length} label={pluralUk(exercises.length, ['вправа', 'вправи', 'вправ'])} />
        </ul>
      </Card>,
      place ? (
        <>
          <p className="text-center text-label font-normal text-ink-muted">
            Ви зупинилися тут: {STAGE_LABEL[place.stage].toLowerCase()}
            {placeStep && `, ${placeStep.retry ? 'повтор ' : ''}${placeStep.number} з ${placeStep.of}`}
            {place.stage === 'dialogue' && dialogues.length > 1 && `, ${place.scene + 1} з ${dialogues.length}`}
          </p>
          <Button block variant="tertiary" onClick={next}>
            Почати спочатку
          </Button>
          <Button block onClick={resume}>
            Продовжити
          </Button>
        </>
      ) : (
        <Button block onClick={next}>
          Почати урок
        </Button>
      ),
    );
  }

  // ---------------------------------------------------------------- історія
  if (stage === 'story' && story) {
    return shell(
      <Suspense fallback={<p role="status" className="text-body text-ink-muted">Відкриваємо історію…</p>}>
        <StoryStep key={scene} story={story} screen={scene} words={words} lessonId={lesson.id} levelCode={lesson.level_code} lv={lv} />
      </Suspense>,
      <StepButtons label={scene + 1 < storySteps ? 'Далі: хто є хто' : 'До слів уроку'} onNext={next} onBack={back} />,
      'words',
    );
  }

  // ---------------------------------------------------------------- слова
  const question = wordCheck?.questions[wordCheck.at];
  if (stage === 'words' && wordCheck && question) {
    const onAnswered = (outcome: PracticeOutcome) => {
      if (isDoubleTap(steppedAtRef.current, nowMs())) return;
      givenRef.current = null;
      const { lexeme_id: id } = question;
      track('exercise_completed', {
        lesson_id: lesson.id,
        lexeme_id: id,
        exercise_type: 'word_check',
        success: outcome === 'correct',
        attempt: 1,
        duration_ms: nowMs() - exerciseStartRef.current,
      });
      setRecalled((r) => ({
        asked: [...r.asked, id],
        missed: outcome === 'correct' ? r.missed.filter((m) => m !== id) : [...r.missed, id],
      }));
      if (wordCheck.at + 1 < wordCheck.questions.length) {
        steppedAtRef.current = nowMs();
        setWordCheck({ ...wordCheck, at: wordCheck.at + 1 });
        window.scrollTo({ top: 0 });
      } else next();
    };
    return shell(
      <ActionSlot value={actionSlot}>
        <LessonExercise key={question.id} exercise={question} retry={false} repeats={false} glossary={words} lessonId={lesson.id} onNext={onAnswered} onGiven={rememberGiven} />
      </ActionSlot>,
      'actions',
    );
  }
  if (stage === 'words' && portion) {
    return shell(
      <>
        <div className="flex items-center justify-between gap-2">
          <h2 className="font-heading text-h2">Нові слова</h2>
          <Button variant="tertiary" size="sm" className="-mr-3 min-h-11 text-primary-ink" onClick={() => { setAllWords(true); window.scrollTo({ top: 0 }); }}>
            Показати всі {words.length}
          </Button>
        </div>
        <ol className="flex flex-col gap-2 lg:grid lg:grid-cols-2 lg:gap-3">
          {portion.map((w) => (
            <WordRow key={w.id} word={w} />
          ))}
        </ol>
      </>,
      <StepButtons label="Перевірити себе" onNext={next} onBack={back} />,
      'words',
    );
  }
  if (stage === 'words') {
    return shell(
      <>
        <StageHeading lv={lv} emoji={<TopicIcon level={lesson.level_code} icon={icon} />} title="Слова уроку" note={countUk(words.length, ['слово', 'слова', 'слів'])}>
          Послухайте кожне слово й повторіть уголос. Після уроку вони потраплять у повторення.
        </StageHeading>
        <ol className="flex flex-col gap-2 lg:grid lg:grid-cols-2 lg:gap-3">
          {words.map((w, i) => (
            <WordRow key={w.id} word={w} number={i + 1} lv={lv} />
          ))}
        </ol>
      </>,
      <StepButtons label="Далі" onNext={next} onBack={back} />,
      'words',
    );
  }

  // ---------------------------------------------------------------- діалоги
  if (stage === 'dialogue') {
    const d = dialogues[Math.min(scene, dialogues.length - 1)];
    return (
      <DialogueStep
        key={d.id}
        shell={shell}
        dialogue={d}
        lv={lv}
        index={scene}
        total={dialogues.length}
        extra={
          scene >= dialogues.length - 1 && content.nativeAudio ? (
            <NativeAudioCard lessonId={lesson.id} level={lesson.level_code} links={content.nativeAudio} />
          ) : null
        }
        onNext={next}
        onBack={back}
      />
    );
  }

  // ---------------------------------------------------------------- граматика
  if (stage === 'grammar') {
    return shell(
      <>
        <StageHeading lv={lv} emoji="🧩" title="Граматика">
          Коротко про те, як це працює, — з прикладами, які можна послухати.
        </StageHeading>
        {grammar.map((topic) => (
          <Card key={topic.id} className={cn('flex flex-col gap-4 border-t-4', lv.line)}>
            <div>
              <h3 className="font-heading text-h3">{topic.title_ua}</h3>
              {topic.title_hr && (
                <Hr as="p" className={cn('text-label', lv.ink)}>
                  {topic.title_hr}
                </Hr>
              )}
              {topic.description && <p className="mt-1 text-body text-ink-muted">{topic.description}</p>}
            </div>
            {topic.rules.map((rule) => (
              <div key={rule.id} className="flex flex-col gap-2 border-t border-line pt-4">
                <p className={cn('text-label', lv.ink)}>{rule.title_ua}</p>
                <p className="text-body">{rule.explanation_ua}</p>
                {rule.pattern_hr && (
                  <Hr as="p" className={cn('rounded-control px-3 py-2 text-center font-heading text-body', lv.soft)}>
                    {rule.pattern_hr}
                  </Hr>
                )}
                {rule.examples.length > 0 && (
                  <ul className="flex flex-col gap-1">
                    {rule.examples.map((ex, i) => (
                      <li key={i} className="flex items-center gap-2">
                        <div className="min-w-0 flex-1">
                          <Hr as="p" className="text-body font-semibold">
                            {ex.hr}
                          </Hr>
                          <p className="text-label font-normal text-ink-muted">{ex.ua}</p>
                        </div>
                        <AudioButton text={ex.hr} label={`Прослухати «${ex.hr}»`} />
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            ))}
          </Card>
        ))}
        {(content.pitfalls ?? []).map((e) => (
          <TypicalErrorCard key={e.code} error={e} />
        ))}
      </>,
      <StepButtons label="До вправ" onNext={next} onBack={back} />,
    );
  }

  // ---------------------------------------------------------------- вправи
  const currentId = practice.queue[0];
  const current = stage === 'practice' && currentId ? byId.get(currentId) : undefined;
  if (current) {
    const retry = isRetry(practice);
    const picture = pictureForExercise(story, current.id);
    const streakNote = answerStreakNote(streak);
    const onNext = (outcome: PracticeOutcome, verdict?: string, details?: ListeningDetails) => {
      track('exercise_completed', {
        lesson_id: lesson.id,
        exercise_id: current.id,
        exercise_type: current.exercise_type,
        success: outcome === 'correct',
        attempt: retry ? 2 : 1,
        duration_ms: nowMs() - exerciseStartRef.current,
        ...(verdict ? { verdict } : {}),
        ...(details ?? {}),
      });
      exerciseStartRef.current = nowMs();
      givenRef.current = null;
      setStreak((n) => (outcome === 'correct' ? n + 1 : 0));
      const after = answerCurrent(practice, outcome, !NO_RETRY_TYPES.has(current.exercise_type));
      setPractice(after);
      setRound((r) => r + 1);
      if (after.queue.length === 0) {
        finishSpeech();
        goTo('summary');
      }
      else window.scrollTo({ top: 0 });
    };
    return shell(
      <ActionSlot value={actionSlot}>
        {picture && (
          <Suspense fallback={<div className="mx-auto aspect-3/2 w-full max-w-72 rounded-card bg-surface-muted md:max-w-sm" />}>
            <StoryPictureCard picture={picture} bare />
          </Suspense>
        )}
        <LessonExercise
          key={`${current.id}:${round}`}
          exercise={current}
          retry={retry}
          glossary={words}
          badge={
            streakNote && (
              <p key={streak} className="animate-pop shrink-0 rounded-full bg-warning-soft px-2.5 py-0.5 text-caption font-semibold text-warning-ink" aria-live="polite">
                {streakNote}
              </p>
            )
          }
          lessonId={lesson.id}
          onNext={onNext}
          onGiven={rememberGiven}
          onSpeechAttempt={current.exercise_type === 'speaking' ? (attempt) => recordSpeech(current.id, attempt) : undefined}
          onWritingAttempt={
            isWritingType(current.exercise_type)
              ? (a) => {
                  rememberGiven(a.text);
                  void saveWriting({ exerciseId: current.id, lessonId: lesson.id, text: a.text, outcome: a.outcome, inputMode: a.inputMode });
                }
              : undefined
          }
          onLetterAttempt={
            current.exercise_type === LETTER_TYPE
              ? (a) => saveLetter({ exerciseId: current.id, lessonId: lesson.id, steps: a.parts, outcome: a.outcome })
              : undefined
          }
        />
      </ActionSlot>,
      'actions',
    );
  }

  // ---------------------------------------------------------------- підсумок
  return (
    <SummaryStep
      shell={shell}
      onComplete={complete}
      onAddWord={onAddWord}
      firstTry={practice.firstTry.length}
      solved={practice.solved.length}
      total={practice.total}
      trained={trainedInLesson(exercises, practice)}
      words={words.length}
      optional={words.filter((w) => w.optional)}
      objectives={lesson.objectives ?? []}
      situation={situation}
      lessonId={lesson.id}
      backHref={lessonsHref(lesson.level_code)}
      onRestart={restart}
    />
  );
}

/** Етапи уроку з історією — видно, де ви зараз. Це підказка, а не кнопки: етапи йдуть по черзі. */
function StageTabs({ stages, current, lv }: { stages: readonly LessonStage[]; current: LessonStage; lv: LevelStyle }) {
  return (
    <ol className="flex flex-wrap gap-1 sm:gap-1.5" aria-label="Етапи уроку">
      {stages
        .filter((s) => s !== 'intro' && s !== 'summary')
        .map((s) => (
          <li
            key={s}
            aria-current={s === current ? 'step' : undefined}
            className={cn(
              'flex min-h-8 flex-auto items-center justify-center rounded-full px-1 text-caption',
              s === current ? cn(lv.solid, 'font-semibold') : 'bg-surface-muted text-ink-muted',
            )}
          >
            {STAGE_LABEL[s]}
          </li>
        ))}
    </ol>
  );
}

/** Низ кроку: ← ліворуч, головна кнопка — останній рядок, тож вона не стрибає від кроку до кроку. */
function StepButtons({ label, onNext, onBack }: { label: string; onNext: () => void; onBack: () => void }) {
  return (
    <div className="flex items-center gap-2">
      <IconButton label="Назад" onClick={onBack} className="min-h-12 min-w-12 border border-line bg-surface">
        <ArrowLeft className="size-5" aria-hidden="true" />
      </IconButton>
      <Button block onClick={onNext}>
        {label}
      </Button>
    </div>
  );
}

/** Слово уроку: хорватською, переклад, мітки й 🔊; номер — лише в повному списку. */
function WordRow({ word: w, number, lv }: { word: LessonWord; number?: number; lv?: LevelStyle }) {
  return (
    <li>
      <Card className={cn('flex h-full items-center gap-3 py-3 pr-2', number ? 'pl-3' : 'pl-4')}>
        {number && (
          <span
            aria-hidden="true"
            className={cn('flex size-8 shrink-0 items-center justify-center rounded-full font-heading text-label tabular-nums', lv?.soft, lv?.ink)}
          >
            {number}
          </span>
        )}
        <div className="min-w-0 flex-1">
          <Hr as="p" className="font-heading text-h3 break-words">
            {w.hr_text}
          </Hr>
          <p className="text-body text-ink-muted">{w.ua_translation}</p>
          {w.labels && <WordLabels labels={w.labels} standardLemma={w.standard_lemma} className="mt-1" />}
        </div>
        <AudioButton text={w.hr_text} label={`Прослухати «${w.hr_text}»`} />
      </Card>
    </li>
  );
}

function Stat({ lv, emoji, value, label }: { lv: LevelStyle; emoji: string; value: number; label: string }) {
  return (
    <li className={cn('flex flex-col items-center gap-0.5 rounded-card px-2 py-3', lv.soft)}>
      <span className="text-2xl leading-none" aria-hidden="true">
        {emoji}
      </span>
      <span className={cn('font-heading text-h3 tabular-nums', lv.ink)}>{value}</span>
      <span className="text-caption text-ink-muted">{label}</span>
    </li>
  );
}

/** Заголовок етапу уроку: емодзі на світлому фоні кольору рівня, назва, підпис. */
function StageHeading({
  lv,
  emoji,
  title,
  note,
  children,
}: {
  lv: LevelStyle;
  /** Емодзі етапу або малюнок теми */
  emoji: React.ReactNode;
  title: string;
  /** Дрібний підпис праворуч від назви, напр. «22 слова» або «Діалог 1 з 2» */
  note?: string;
  children?: React.ReactNode;
}) {
  return (
    <div className="flex items-start gap-3 animate-fade-in-up">
      <span aria-hidden="true" className={cn('flex size-12 shrink-0 items-center justify-center rounded-card text-2xl leading-none', lv.soft)}>
        {emoji}
      </span>
      <div className="min-w-0 flex-1">
        <div className="flex flex-wrap items-baseline gap-x-2">
          <h2 className="font-heading text-h2">{title}</h2>
          {note && <span className={cn('text-label', lv.ink)}>{note}</span>}
        </div>
        {children && <p className="mt-1 text-body text-ink-muted">{children}</p>}
      </div>
    </div>
  );
}

// ---------------------------------------------------------------- діалог
function DialogueStep({
  shell,
  dialogue,
  lv,
  index,
  total,
  extra,
  onNext,
  onBack,
}: {
  shell: Shell;
  dialogue: LessonDialogue;
  lv: LevelStyle;
  index: number;
  total: number;
  /** Під репліками: «Як це звучить у місцевих» */
  extra?: React.ReactNode;
  onNext: () => void;
  onBack: () => void;
}) {
  const [showTranslation, setShowTranslation] = useState(true);
  const [acting, setActing] = useState(false);
  const speakers = useMemo(() => Array.from(new Set(dialogue.lines.map((l) => l.speaker_name))), [dialogue.lines]);
  const situation = dialogue.situation ? situationInfo(dialogue.situation) : null;

  if (acting) {
    return (
      <Suspense fallback={<div className="min-h-screen" role="status" aria-label="Відкриваємо діалог" />}>
        <RoleplaySimulator
          lines={dialogue.lines}
          uniqueSpeakers={speakers}
          title={dialogue.title_ua ?? 'Діалог'}
          level={lv}
          onExit={() => setActing(false)}
        />
      </Suspense>
    );
  }

  return shell(
    <>
      <div className="flex items-start gap-3 animate-fade-in-up">
        <span aria-hidden="true" className={cn('flex size-12 shrink-0 items-center justify-center rounded-card text-2xl leading-none', lv.soft)}>
          <TopicIcon icon={situation?.emoji ?? '💬'} />
        </span>
        <div className="min-w-0 flex-1">
          <p className={cn('text-label', lv.ink)}>
            Діалог {index + 1} з {total}
          </p>
          <h2 className="font-heading text-h2">{dialogue.title_ua ?? 'Діалог'}</h2>
          {dialogue.title_hr && (
            <Hr as="p" className="text-body text-ink-muted">
              {dialogue.title_hr}
            </Hr>
          )}
        </div>
      </div>
      <div className="flex items-center justify-between gap-2">
        <p className="text-caption text-ink-subtle">Натисніть репліку, щоб послухати</p>
        <button
          type="button"
          onClick={() => setShowTranslation((v) => !v)}
          aria-pressed={!showTranslation}
          className="flex min-h-11 items-center gap-1 rounded-control px-2 text-label font-normal text-ink-muted hover:bg-surface-muted"
        >
          <Languages className="size-4" aria-hidden="true" />
          {showTranslation ? 'Сховати переклад' : 'Показати переклад'}
        </button>
      </div>
      <ol className="flex flex-col gap-3">
        {dialogue.lines.map((line) => {
          const right = speakers.indexOf(line.speaker_name) % 2 === 1;
          return (
            <li key={line.id} className={cn('flex flex-col', right ? 'items-end' : 'items-start')}>
              <span className={cn('mb-1 flex items-center gap-1.5 px-1', right && 'flex-row-reverse')}>
                <span
                  aria-hidden="true"
                  className={cn(
                    'flex size-6 items-center justify-center rounded-full font-heading text-caption',
                    right ? 'bg-primary-soft text-primary-ink' : cn(lv.soft, lv.ink),
                  )}
                >
                  {wordInitial(line.speaker_name)}
                </span>
                <Hr className="text-caption text-ink-muted">{line.speaker_name}</Hr>
              </span>
              <button
                type="button"
                onClick={() => speakCroatian(line.hr_text)}
                className={cn(
                  'max-w-[88%] rounded-card px-4 py-3 text-left shadow-sm transition-colors duration-150 active:scale-[0.98]',
                  right ? 'rounded-tr-sm bg-primary-soft text-ink' : cn('rounded-tl-sm border bg-surface text-ink', lv.line),
                )}
              >
                <Hr as="p" className="text-body-lg font-semibold break-words">
                  {line.hr_text}
                </Hr>
                {showTranslation && <p className="mt-0.5 text-label font-normal text-ink-muted">{line.ua_translation}</p>}
              </button>
            </li>
          );
        })}
      </ol>
      {extra}
    </>,
    <>
      <Button block variant="secondary" onClick={() => setActing(true)}>
        <Mic className="size-4" aria-hidden="true" />
        Відіграти роль
      </Button>
      <StepButtons label={index + 1 < total ? 'Наступний діалог' : 'Далі'} onNext={onNext} onBack={onBack} />
    </>,
  );
}

function StoryUnavailable() {
  return (
    <p role="alert" className="rounded-card border border-warning-line bg-warning-soft p-4 text-body text-warning-ink">
      Не вдалося відкрити історію. Урок можна проходити далі.
    </p>
  );
}

function PictureUnavailable() {
  return <p role="status" className="text-center text-label font-normal text-ink-muted">Фото не завантажилось.</p>;
}

function RoleplayUnavailable({ onExit }: { onExit: () => void }) {
  return (
    <div className="mx-auto flex min-h-screen max-w-md flex-col justify-center gap-4 px-4">
      <p role="alert" className="text-center text-body">Не вдалося відкрити гру. Перевірте інтернет. Урок можна проходити далі.</p>
      <Button block onClick={onExit}>
        До діалогу
      </Button>
    </div>
  );
}

// ---------------------------------------------------------------- святковий підсумок
/** Довше за стільки мс наступний урок не шукаємо: головною стає «До уроків». */
const NEXT_LESSON_WAIT_MS = 4000;

/** Наступний урок — той самий, що перший у «Плані на сьогодні»; немає чи не дочекалися — null. */
function findNextLesson(lessonId: string): Promise<string | null> {
  const found = Promise.all([import('@/lib/next-lesson-repo-supabase'), import('@/utils/supabase/client')])
    .then(([{ loadNextLessonId }, { createClient }]) => loadNextLessonId(createClient()))
    .then((id) => (id === lessonId ? null : id))
    .catch(() => null);
  return Promise.race([found, new Promise<null>((resolve) => setTimeout(() => resolve(null), NEXT_LESSON_WAIT_MS))]);
}

/**
 * Свято після уроку (рішення власника 2026-10-20): 🎉 + конфеті один раз, «+N нових слів», серія днів 🔥,
 * «Що ви тренували в уроці», «Тепер ви вмієте…» (цілі уроку). Телефон і планшет — одна картка, кнопки внизу екрана;
 * комп'ютер — дві картки поруч, кнопки в лівій. Тексти — lib/celebration.ts. Прогрес зберігаємо один раз, щойно відкрився підсумок.
 */
function SummaryStep({
  shell,
  onComplete,
  onAddWord,
  firstTry,
  solved,
  total,
  trained,
  words,
  optional,
  objectives,
  situation,
  lessonId,
  backHref,
  onRestart,
}: {
  shell: Shell;
  onComplete: () => Promise<CompleteResult>;
  onAddWord: (lexemeId: string) => Promise<WordSaveResult>;
  firstTry: number;
  solved: number;
  total: number;
  /** Результат цього проходження за видами вправ */
  trained: TrainedRow[];
  words: number;
  /** Слова уроку, які самі в повторення не йдуть (lib/base-review.ts); зазвичай порожньо */
  optional: LessonWord[];
  objectives: string[];
  situation: string | null;
  lessonId: string;
  /** «До уроків» — до списку рівня цього уроку */
  backHref: string;
  onRestart: () => void;
}) {
  const [save, setSave] = useState<'saving' | 'saved' | 'queued' | 'error'>('saving');
  const [result, setResult] = useState<CompleteResult>(undefined);
  const startedRef = useRef(false);
  const completeRef = useRef(onComplete);
  // Головна дія — наступний урок; undefined — ще шукаємо, null — немає (рівень пройдено, без мережі): тоді «До уроків»
  const [nextId, setNextId] = useState<string | null | undefined>(undefined);

  const done = (res: CompleteResult) => {
    if (res && 'queued' in res) {
      setSave('queued');
      setNextId(null);
      return;
    }
    setResult(res);
    setSave('saved');
    // Лише після збереження: інакше «наступним» був би цей самий урок
    void findNextLesson(lessonId).then(setNextId);
  };
  const run = () => completeRef.current().then(done, () => setSave('error'));
  const retrySave = () => {
    setSave('saving');
    void run();
  };

  // Зберігаємо один раз, щойно відкрився підсумок
  useEffect(() => {
    if (startedRef.current) return;
    startedRef.current = true;
    void run();
    // eslint-disable-next-line react-hooks/exhaustive-deps -- зберігаємо рівно один раз
  }, []);

  const info = situation ? situationInfo(situation) : null;
  const mascot = useStoredMascot();
  // Слова, додані на цьому підсумку: одразу в плитці й у рядку про завтра
  const [chosen, setChosen] = useState(0);
  const addWord = async (lexemeId: string) => {
    const res = await onAddWord(lexemeId);
    if (res !== 'error') setChosen((n) => n + 1);
    return res;
  };
  // Є що вибирати — верх коротший, щоб слова було видно без прокручування
  const choosing = optional.length > 0;
  const party = result && !('queued' in result)
    ? lessonCelebration({ newWords: result.addedToReview, lessonWords: result.lessonWords, optionalWords: optional.length, chosenWords: chosen, streak: result.streak })
    : null;

  const actions = (
    <>
      {save === 'error' ? (
        <Button block onClick={retrySave}>
          Зберегти ще раз
        </Button>
      ) : nextId === null ? (
        <Button block href={backHref}>
          До уроків
        </Button>
      ) : nextId ? (
        <Button block href={`/lesson/${nextId}`}>
          Наступний урок
          <ArrowRight className="size-5" aria-hidden="true" />
        </Button>
      ) : (
        <Button block loading>
          Наступний урок
        </Button>
      )}
      {info && (
        <Button block variant="secondary" href={`/situations/${situation}/roleplay`}>
          <Sparkles className="size-4" aria-hidden="true" />
          Розмова з AI: {info.label}
        </Button>
      )}
      <div className="flex gap-2">
        {nextId !== null && (
          <Button variant="tertiary" href={backHref} className="flex-auto px-2!">
            До уроків
          </Button>
        )}
        <Button variant="tertiary" onClick={onRestart} className="flex-auto px-2!">
          Пройти урок ще раз
        </Button>
      </div>
    </>
  );
  // На комп'ютері кожна половина — своя картка
  const panel = 'wide:rounded-hero wide:border wide:border-line wide:bg-surface wide:p-6 wide:shadow-sm';

  return shell(
    <>
      <Confetti />
      <div className="grid animate-fade-in-up gap-5 rounded-hero border border-line bg-surface p-5 shadow-sm md:p-6 wide:grid-cols-[25rem_minmax(0,1fr)] wide:items-start wide:gap-6 wide:rounded-none wide:border-0 wide:bg-transparent wide:p-0 wide:shadow-none">
        <div className={cn('flex flex-col items-center gap-4 text-center', panel)}>
          <div className={choosing ? 'flex items-center gap-3 text-left wide:flex-col wide:gap-4 wide:text-center' : 'contents'}>
            <Mascot kind={mascot} size={128} pop className={choosing ? 'size-14 md:size-20 wide:size-32' : undefined} />
            <div role="status">
              <h1 className={cn('font-heading', choosing ? 'text-h2 md:text-h1' : 'text-h1')}>Урок пройдено!</h1>
              {total > 0 && (
                <p className="mt-1 text-body text-ink-muted">
                  З першої спроби: {firstTry} з {total}
                  {solved > firstTry ? ` · після повтору ще ${solved - firstTry}` : ''}.
                </p>
              )}
            </div>
          </div>
          {save === 'saved' && party && party.tiles.length > 0 && (
            <ul className={cn('grid w-full gap-2', party.tiles.length > 1 ? 'grid-cols-2' : 'grid-cols-1')}>
              {party.tiles.map((t, i) => (
                <StatTile key={t.emoji} {...t} index={i} />
              ))}
            </ul>
          )}
          <p className="text-body">
            {save === 'saving' && 'Зберігаємо прогрес…'}
            {save === 'saved' &&
              (party
                ? [choosing && party.reviewNote ? null : party.streakNote, party.reviewNote].filter(Boolean).join(' ') || 'Прогрес збережено.'
                : words > optional.length
                  ? `Прогрес збережено. ${countUk(words - optional.length, ['слово', 'слова', 'слів'])} уроку чекають на вас у повторенні завтра.`
                  : 'Прогрес збережено.')}
            {save === 'queued' && (
              <span className="inline-flex items-center gap-2 text-warning-ink" role="status">
                <Hourglass className="size-4 shrink-0" aria-hidden="true" />
                🎉 Прогрес збережемо, щойно з’явиться інтернет.
              </span>
            )}
            {save === 'error' && <span className="text-danger-ink">Не вдалося зберегти прогрес — перевірте інтернет.</span>}
          </p>
          <div className="hidden w-full flex-col gap-2 wide:flex">{actions}</div>
        </div>
        {(trained.length > 0 || objectives.length > 0 || optional.length > 0) && (
          <div className={cn('flex flex-col gap-5', panel)}>
            {optional.length > 0 && (save === 'saved' || save === 'queued') && (
              <OptionalWords words={optional} inReview={(result && 'inReview' in result && result.inReview) || []} onAdd={addWord} />
            )}
            {trained.length > 0 && <TrainedSection rows={trained} />}
            {objectives.length > 0 && (
              <div className="rounded-card bg-surface-muted px-4 py-3">
                <h2 className="flex items-center gap-2 text-label">
                  <Target className="size-4 text-success-ink" aria-hidden="true" />
                  Тепер ви вмієте:
                </h2>
                <ul className="mt-2 flex flex-col gap-1.5">
                  {objectives.map((o) => (
                    <li key={o} className="flex items-start gap-2 text-body">
                      <CircleCheck className="mt-0.5 size-4 shrink-0 text-success" aria-hidden="true" />
                      {o}
                    </li>
                  ))}
                </ul>
              </div>
            )}
          </div>
        )}
      </div>
    </>,
    actions,
    'summary',
  );
}

/** Види вправ цього уроку: скільки вдалося з першої спроби (lib/lesson-result.ts). Не рівень навички. */
function TrainedSection({ rows }: { rows: TrainedRow[] }) {
  return (
    <section aria-labelledby="trained-title">
      <h2 id="trained-title" className="text-label">
        Що ви тренували в уроці
      </h2>
      <ul className="mt-3 grid grid-cols-[auto_auto_minmax(2rem,1fr)_auto] items-center gap-x-3 gap-y-2.5">
        {rows.map((r) => (
          <li key={r.key} className="contents">
            <span aria-hidden="true">{r.emoji}</span>
            <span className="text-body">{r.label}</span>
            {r.skipped ? (
              <span className="col-span-2 text-right text-label font-normal text-ink-muted">пропущено</span>
            ) : (
              <>
                <ProgressBar value={r.correct} max={r.total} label={`${r.label}: з першої спроби`} barClassName={r.correct === r.total ? 'bg-success' : undefined} />
                <span className="text-right text-label tabular-nums">
                  {r.correct} з {r.total}
                </span>
              </>
            )}
          </li>
        ))}
      </ul>
    </section>
  );
}

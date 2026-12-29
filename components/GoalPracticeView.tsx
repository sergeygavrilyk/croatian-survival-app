'use client';

import { useEffect, useRef, useState } from 'react';
import { RotateCcw } from 'lucide-react';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import PageHeader from '@/components/ui/PageHeader';
import ProgressBar from '@/components/ui/ProgressBar';
import SessionDone from '@/components/ui/SessionDone';
import ReportButton from '@/components/report/ReportButton';
import { track } from '@/lib/analytics-client';
import { nowMs } from '@/lib/clock';
import { practiceDoneKey } from '@/lib/day-plan';
import { currentUserId } from '@/lib/offline-client';
import type { DialogueTurn } from '@/lib/goal-practice';
import type { PracticePhrase } from '@/lib/goal-practice-repo-supabase';

export type GoalPracticeContent =
  | { kind: 'dialogue'; title: string; level: string | null; role: string; turns: DialogueTurn[] }
  | { kind: 'phrases'; level: string; phrases: PracticePhrase[] };

/** Одне завдання: що сталося перед ним (репліки співрозмовника), що сказати й правильна відповідь. */
interface Task {
  id: string;
  before: DialogueTurn[];
  prompt: string;
  answer: string;
}

function tasksOf(content: GoalPracticeContent): { tasks: Task[]; after: DialogueTurn[] } {
  if (content.kind === 'phrases') {
    return { tasks: content.phrases.map((p) => ({ id: p.id, before: [], prompt: p.ukrainian_translation, answer: p.text_hr })), after: [] };
  }
  const tasks: Task[] = [];
  let before: DialogueTurn[] = [];
  for (const t of content.turns) {
    if (t.speaker_name === content.role && t.ua_translation?.trim()) {
      tasks.push({ id: t.id, before, prompt: t.ua_translation, answer: t.hr_text });
      before = [];
    } else before.push(t);
  }
  return { tasks, after: before };
}

/**
 * Практика під мету. Діалог — «ваша роль»: співрозмовник говорить хорватською, людина згадує свою репліку, потім
 * бачить її й сама оцінює. Фрази — «Як сказати хорватською?». Мікрофон не потрібен; без мережі працює все, крім 🔊.
 * Кінець — подія review_completed (source = goal): за нею «План на сьогодні» ставить галочку.
 */
export default function GoalPracticeView({ practiceKey, content }: { practiceKey: string; content: GoalPracticeContent }) {
  const { tasks, after } = tasksOf(content);
  const [index, setIndex] = useState(0);
  const [revealed, setRevealed] = useState(false);
  const [known, setKnown] = useState(0);
  const startedAt = useRef(0);
  const shownAt = useRef(0);
  useEffect(() => {
    startedAt.current = shownAt.current = nowMs();
  }, []);

  const isDialogue = content.kind === 'dialogue';
  const level = content.level ?? undefined;
  const task = tasks[index];

  const answer = (success: boolean) => {
    const now = nowMs();
    track('exercise_completed', {
      exercise_type: isDialogue ? 'dialogue_role' : 'phrase_recall',
      source: 'goal',
      practice: practiceKey,
      phrase_id: isDialogue ? undefined : task.id,
      level,
      success,
      duration_ms: now - shownAt.current,
    });
    const correct = known + (success ? 1 : 0);
    setKnown(correct);
    setRevealed(false);
    setIndex(index + 1);
    shownAt.current = now;
    if (index + 1 === tasks.length) {
      rememberPractice(practiceKey, now);
      track('review_completed', {
        source: 'goal',
        practice: practiceKey,
        level,
        count: tasks.length,
        correct_count: correct,
        duration_ms: now - startedAt.current,
      });
    }
  };

  const restart = () => {
    setIndex(0);
    setKnown(0);
    setRevealed(false);
    startedAt.current = shownAt.current = nowMs();
  };

  return (
    <div className="min-h-screen pb-10">
      <PageHeader
        title={isDialogue ? content.title : 'Фрази для вашої мети'}
        backHref="/"
        closeMode
        action={
          task && (
            <ReportButton
              about={{
                target: isDialogue ? 'dialogue' : 'phrase',
                id: task.id,
                context: { title: isDialogue ? content.title : undefined, shown: task.prompt, answer: task.answer },
              }}
            />
          )
        }
      >
        <div className="flex items-center gap-3">
          <ProgressBar value={index} max={tasks.length} label="Прогрес практики" />
          <span className="shrink-0 text-label text-ink-muted">
            {Math.min(index + 1, tasks.length)} / {tasks.length}
          </span>
        </div>
      </PageHeader>

      <main className="mx-auto flex max-w-2xl flex-col gap-4 px-5 pt-6">
        {task ? (
          <>
            {isDialogue && index === 0 && (
              <p className="text-body text-ink-muted">
                Ваша роль — <Hr className="font-semibold text-ink">{content.role}</Hr>. Згадайте, що сказати, вголос або подумки.
              </p>
            )}
            {task.before.map((t) => (
              <SpokenLine key={t.id} turn={t} />
            ))}
            <Card hero className="flex min-h-56 flex-col">
              <h2 className="text-label text-ink-muted">{isDialogue ? 'Ваша репліка. Як сказати хорватською?' : 'Як сказати хорватською?'}</h2>
              <p className="mt-2 font-heading text-h2">{task.prompt}</p>
              <div className="mt-6 flex-1" aria-live="polite">
                {revealed && (
                  <div className="flex animate-fade-in-up items-start gap-3 rounded-card bg-surface-muted p-4">
                    <Hr as="p" className="min-w-0 flex-1 font-heading text-h2 break-words">
                      {task.answer}
                    </Hr>
                    <AudioButton text={task.answer} />
                  </div>
                )}
              </div>
              <div className="mt-6">
                {revealed ? (
                  <div className="grid grid-cols-2 gap-2">
                    <Button variant="secondary" onClick={() => answer(false)}>
                      Ще ні
                    </Button>
                    <Button variant="success" onClick={() => answer(true)}>
                      Згадалося
                    </Button>
                  </div>
                ) : (
                  <Button onClick={() => setRevealed(true)} block>
                    Показати
                  </Button>
                )}
              </div>
            </Card>
          </>
        ) : (
          <>
            {after.map((t) => (
              <SpokenLine key={t.id} turn={t} />
            ))}
            <SessionDone
              correct={known}
              total={tasks.length}
              barLabel={isDialogue ? 'Реплік згадали самі' : 'Фраз згадали самі'}
              actions={
                <>
                  <Button href="/" block>
                    До плану
                  </Button>
                  <Button variant="tertiary" onClick={restart} block>
                    <RotateCcw className="size-5" aria-hidden="true" />
                    Ще раз
                  </Button>
                </>
              }
            >
              Згадали самі: {known} з {tasks.length}.
            </SessionDone>
          </>
        )}
      </main>
    </div>
  );
}

/** Подія йде на сервер у фоні (без мережі — з черги), тож галочку в плані ставимо одразу — за записом на телефоні. */
function rememberPractice(practice: string, at: number) {
  const uid = currentUserId();
  if (!uid) return;
  try {
    localStorage.setItem(practiceDoneKey(uid), JSON.stringify({ practice, at }));
  } catch {
    // сховище недоступне — галочка з'явиться, щойно подія дійде до сервера
  }
}

/** Репліка співрозмовника: хорватською з озвученням, переклад — дрібніше. */
function SpokenLine({ turn }: { turn: DialogueTurn }) {
  return (
    <div className="flex animate-fade-in-up items-start gap-3 rounded-card border border-line bg-surface p-4">
      <div className="min-w-0 flex-1">
        <Hr as="p" className="text-caption text-ink-subtle">
          {turn.speaker_name}
        </Hr>
        <Hr as="p" className="font-heading text-h3 break-words">
          {turn.hr_text}
        </Hr>
        {turn.ua_translation && <p className="mt-0.5 text-body text-ink-muted">{turn.ua_translation}</p>}
      </div>
      <AudioButton text={turn.hr_text} />
    </div>
  );
}

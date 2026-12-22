/**
 * Дані практики під мету з бази. Лише сервер, лише PUBLISHED. Практика — додаток до плану: збій не ламає «Сьогодні»,
 * крок просто не показуємо.
 */
import type { SupabaseClient } from '@supabase/supabase-js';
import { goalModules } from './goals.ts';
import {
  GOAL_SITUATIONS,
  buildPracticeItems,
  firstQuestion,
  ownRole,
  phraseSets,
  pickPractice,
  type DialogueRow,
  type DialogueTurn,
  type PracticeItem,
  type PracticeRecord,
  type TextRow,
} from './goal-practice.ts';
import { LEVEL_CODES } from './levels.ts';
import { moduleTrack } from './module-track.ts';
import type { LearningGoal } from './onboarding.ts';
import type { PlanPractice } from './day-plan.ts';
import { dayKey } from './progress.ts';

type One<T> = T | T[] | null | undefined;
const one = <T>(v: One<T>): T | null => (Array.isArray(v) ? (v[0] ?? null) : (v ?? null));

type ModuleRow = { order_index: number | null; track: string | null };
type UnitRow = { order_index: number | null; modules: One<ModuleRow> };
type LessonRow = { id: string; title_ua: string; order_index: number | null; units: One<UnitRow> };
type ConversationRow = { id: string; title_ua: string | null; level: string | null; lessons: One<LessonRow> };

const DIALOGUE_FIELDS = 'id, title_ua, level';
const LESSON_FIELDS = 'id, title_ua, order_index';

function dialogueRow(c: ConversationRow): DialogueRow {
  const lesson = one(c.lessons);
  const unit = one(lesson?.units);
  const mod = one(unit?.modules);
  return {
    id: c.id,
    title_ua: c.title_ua,
    level: c.level,
    lesson: lesson && {
      id: lesson.id,
      title_ua: lesson.title_ua,
      order_index: lesson.order_index ?? 0,
      unit_order: unit?.order_index ?? 0,
      module_order: mod?.order_index ?? 0,
      track: mod?.track ?? null,
    },
  };
}

/** Ситуацій «Навчання» на A0–A2 ще немає, тож беремо діалоги модулів мети. A0.2 — загальне знайомство, не навчання. */
const byModules = (goal: LearningGoal, level: string): number[] => (goal === 'study' && level !== 'A0' ? goalModules([goal], level) : []);

async function readDialogues(supabase: SupabaseClient, goal: LearningGoal, levels: readonly string[]): Promise<DialogueRow[]> {
  const queries = [
    supabase
      .from('conversations')
      .select(`${DIALOGUE_FIELDS}, lessons(${LESSON_FIELDS}, units(order_index, modules(order_index, track)))`)
      .in('situation', [...GOAL_SITUATIONS[goal]])
      .in('level', [...levels])
      .eq('status', 'PUBLISHED')
      .limit(1000),
    ...levels
      .filter((level) => byModules(goal, level).length > 0)
      .map((level) =>
        supabase
          .from('conversations')
          .select(`${DIALOGUE_FIELDS}, lessons!inner(${LESSON_FIELDS}, units!inner(order_index, modules!inner(order_index, track, level_code)))`)
          .eq('lessons.units.modules.level_code', level)
          .in('lessons.units.modules.order_index', byModules(goal, level))
          .eq('status', 'PUBLISHED')
          .limit(1000),
      ),
  ];
  const rows = new Map<string, DialogueRow>();
  for (const { data, error } of await Promise.all(queries)) {
    if (error) throw error;
    for (const c of (data ?? []) as unknown as ConversationRow[]) rows.set(c.id, dialogueRow(c));
  }
  return [...rows.values()];
}

/** Фрази ситуацій мети. Порядок — за id: сторінка практики ділить їх на ті самі набори. */
function phrasesQuery(supabase: SupabaseClient, goal: LearningGoal, levels: readonly string[]) {
  return supabase
    .from('phrases')
    .select('id, text_hr, ukrainian_translation, cefr')
    .in('situation', [...GOAL_SITUATIONS[goal]])
    .in('cefr', [...levels])
    .eq('status', 'PUBLISHED')
    .or('register.is.null,register.neq.vulgar')
    .order('id', { ascending: true })
    .limit(1000);
}

export async function readTurns(supabase: SupabaseClient, conversationId: string): Promise<DialogueTurn[]> {
  const { data, error } = await supabase
    .from('conversation_turns')
    .select('id, speaker_name, hr_text, ua_translation')
    .eq('conversation_id', conversationId)
    .order('order_index', { ascending: true });
  if (error) throw error;
  return (data ?? []) as DialogueTurn[];
}

/** Коли й що практикували: події практики під мету і прочитані тексти. */
export function practiceHistory(
  events: ReadonlyArray<{ occurred_at: string; properties: Record<string, unknown> | null }>,
  readings: ReadonlyArray<{ text_id: string; completed_at: string | null }>,
  timeZone: string,
): PracticeRecord[] {
  return [
    ...events.flatMap((e) =>
      typeof e.properties?.practice === 'string' ? [{ key: e.properties.practice, day: dayKey(new Date(e.occurred_at), timeZone) }] : [],
    ),
    ...readings.flatMap((r) => (r.completed_at ? [{ key: `txt_${r.text_id}`, day: dayKey(new Date(r.completed_at), timeZone) }] : [])),
  ];
}

export interface GoalContent {
  dialogues: DialogueRow[];
  phrases: Array<{ cefr: string | null }>;
  texts: TextRow[];
}

/** Матеріал мети до рівня людини включно. Від прогресу не залежить, тож читаємо разом з уроками. Збій — null. */
export async function readGoalContent(supabase: SupabaseClient, goal: LearningGoal, level: string): Promise<GoalContent | null> {
  try {
    const levels = LEVEL_CODES.slice(0, (LEVEL_CODES as readonly string[]).indexOf(level) + 1);
    const [dialogues, phrasesRes, textsRes] = await Promise.all([
      readDialogues(supabase, goal, levels),
      phrasesQuery(supabase, goal, levels),
      supabase
        .from('reading_texts')
        .select('id, title_ua, cefr, module_order, word_count')
        .in('situation', [...GOAL_SITUATIONS[goal]])
        .in('cefr', [...levels])
        .eq('status', 'PUBLISHED')
        .limit(500),
    ]);
    if (phrasesRes.error) throw phrasesRes.error;
    if (textsRes.error) throw textsRes.error;
    return { dialogues, phrases: phrasesRes.data ?? [], texts: (textsRes.data ?? []) as TextRow[] };
  } catch (error) {
    console.error('Практика під мету (матеріал):', error instanceof Error ? error.message : error);
    return null;
  }
}

export interface TodayPractice {
  practice: PlanPractice | null;
  done: boolean;
  /** Не вдалося прочитати: «практики немає» і «не знаємо» — різне */
  failed: boolean;
}

/** Практика на сьогодні: уже зроблена або наступна. */
export async function pickTodayPractice(
  supabase: SupabaseClient,
  content: GoalContent | null,
  input: {
    goal: LearningGoal;
    level: string;
    completedLessons: ReadonlySet<string>;
    completedModules: ReadonlySet<number>;
    history: readonly PracticeRecord[];
    today: string;
  },
): Promise<TodayPractice> {
  if (!content) return { practice: null, done: false, failed: true };
  try {
    let items = buildPracticeItems({ ...input, ...content });
    // Уже зроблене сьогодні показуємо з галочкою; мету змінили після практики — назви немає, але день зараховано
    const history = input.history.filter((r) => !r.key.startsWith('txt_') || items.some((i) => i.key === r.key)); // тексти поза метою — не практика
    const doneToday = history.find((r) => r.day === input.today);
    if (doneToday) {
      const item = items.find((i) => i.key === doneToday.key);
      // Назва — та сама, що до практики: із запитанням діалогу
      const turns = item?.kind === 'dialogue' ? await readTurns(supabase, item.key.slice('dlg_'.length)) : [];
      const role = ownRole(turns);
      return { practice: item ? toPlan(item, role && firstQuestion(turns, role)) : { key: doneToday.key, title: 'практика', question: null, meta: '', minutes: 2 }, done: true, failed: false };
    }

    // Діалог, де в «вашій ролі» замало реплік, пропускаємо (таких одиниці)
    for (let i = 0; i < 5; i++) {
      const item = pickPractice(items, history, input.today);
      if (!item || item.kind !== 'dialogue') return { practice: item && toPlan(item, null), done: false, failed: false };
      const turns = await readTurns(supabase, item.key.slice('dlg_'.length));
      const role = ownRole(turns);
      if (role) return { practice: toPlan(item, firstQuestion(turns, role)), done: false, failed: false };
      items = items.filter((x) => x !== item);
    }
    return { practice: null, done: false, failed: false };
  } catch (error) {
    console.error('Практика під мету:', error instanceof Error ? error.message : error);
    return { practice: null, done: false, failed: true };
  }
}

function toPlan(item: PracticeItem, question: string | null): PlanPractice {
  return {
    key: item.key,
    title: question ? 'відповісти на' : item.title,
    question,
    meta: item.lessonTitle ? `діалог, ${item.lessonTitle}` : '',
    minutes: item.minutes,
  };
}

// ---------------------------------------------------------------- сторінка практики
export interface PracticeDialogue {
  title: string;
  level: string | null;
  role: string;
  turns: DialogueTurn[];
}

/** Діалог для «вашої ролі»; немає, 18+ чи замало реплік — null. Збій бази — помилка. */
export async function readPracticeDialogue(supabase: SupabaseClient, id: string): Promise<PracticeDialogue | null> {
  const [convRes, turns] = await Promise.all([
    supabase
      .from('conversations')
      .select(`${DIALOGUE_FIELDS}, lessons(${LESSON_FIELDS}, units(order_index, modules(order_index, track)))`)
      .eq('id', id)
      .eq('status', 'PUBLISHED')
      .maybeSingle(),
    readTurns(supabase, id),
  ]);
  if (convRes.error) throw convRes.error;
  if (!convRes.data) return null;
  const row = dialogueRow(convRes.data as unknown as ConversationRow);
  const role = ownRole(turns);
  if (!role || moduleTrack(row.lesson?.track) === 'adult') return null;
  return { title: row.title_ua ?? 'Розмова', level: row.level, role, turns };
}

export interface PracticePhrase {
  id: string;
  text_hr: string;
  ukrainian_translation: string;
  cefr: string | null;
}

export async function readPracticePhrases(supabase: SupabaseClient, goal: LearningGoal, level: string, part: number): Promise<PracticePhrase[]> {
  const { data, error } = await phrasesQuery(supabase, goal, [level]);
  if (error) throw error;
  return phraseSets((data ?? []) as PracticePhrase[])[part] ?? [];
}

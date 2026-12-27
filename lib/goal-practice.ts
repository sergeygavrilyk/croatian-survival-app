/**
 * Практика під мету: з чого вона складається і що запропонувати сьогодні. Без бази — тести в goal-practice.test.ts.
 *
 * Матеріал — лише той, що людина вже бачила: діалоги пройдених уроків («ваша роль»), фрази ситуацій свого рівня
 * й нижчих, тексти пройдених модулів. Коли й що практикували — події `review_completed` із source = 'goal'.
 */
import { countUk } from './format.ts';
import { goalModules, goalTrack } from './goals.ts';
import { LEVEL_CODES } from './levels.ts';
import { isCoreTrack, moduleTrack } from './module-track.ts';
import type { LearningGoal } from './onboarding.ts';

/** Мета → ситуації (`conversations`, `phrases`, `reading_texts`). «Навчання» — ще й діалоги модулів мети. */
export const GOAL_SITUATIONS: Record<LearningGoal, readonly string[]> = {
  daily_life: ['shopping', 'cafe_restaurant', 'housing', 'health', 'transport', 'car_service', 'vet'],
  work: ['work', 'it_work'],
  documents: ['administration', 'bank', 'border'],
  social: ['small_talk', 'basics', 'opinions', 'culture', 'society'],
  travel: ['travel', 'border', 'transport', 'cafe_restaurant'],
  study: ['education'],
};

/** Коротка назва мети — для рядка плану. */
export const GOAL_SHORT: Record<LearningGoal, string> = {
  daily_life: 'Побут',
  work: 'Робота',
  documents: 'Документи',
  social: 'Спілкування',
  travel: 'Подорожі',
  study: 'Навчання',
};

export function isGoal(value: unknown): value is LearningGoal {
  return typeof value === 'string' && Object.hasOwn(GOAL_SITUATIONS, value);
}

/** Головна мета — перша в `profiles.learning_goals`. */
export function mainGoal(goals: ReadonlyArray<string> | null | undefined): LearningGoal | null {
  return (goals ?? []).find(isGoal) ?? null;
}

/** Обрану мету — на перше місце; решта — у тому самому порядку. Мети ще немає в переліку — додати. */
export function withMainGoal<T extends string>(goals: readonly T[], main: T): T[] {
  return [main, ...goals.filter((g) => g !== main)];
}

/** «Ситуації»: теми головної мети — окремою групою вгорі, без повторів нижче; порожні групи прибираємо. */
export function groupsForGoal<T extends { code: string }>(
  groups: ReadonlyArray<{ key: string; label: string; items: T[] }>,
  goal: LearningGoal | null,
): Array<{ key: string; label: string; items: T[] }> {
  if (!goal) return [...groups];
  const codes = GOAL_SITUATIONS[goal];
  const own = groups
    .flatMap((g) => g.items)
    .filter((s) => codes.includes(s.code))
    .sort((a, b) => codes.indexOf(a.code) - codes.indexOf(b.code));
  if (own.length === 0) return [...groups];
  return [
    { key: 'goal', label: `Для вашої мети · ${GOAL_SHORT[goal]}`, items: own },
    ...groups.map((g) => ({ ...g, items: g.items.filter((s) => !codes.includes(s.code)) })).filter((g) => g.items.length > 0),
  ];
}

// ---------------------------------------------------------------- ключі практики
/** `dlg_<uuid>` — діалог, `phr_<мета>_<рівень>_<номер>` — набір фраз, `txt_<uuid>` — текст (відкриває «Читання»). */
export type PracticeRef =
  | { kind: 'dialogue'; id: string }
  | { kind: 'phrases'; goal: LearningGoal; level: string; part: number }
  | { kind: 'text'; id: string };

const UUID = '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}';
const ID_KEY = new RegExp(`^(dlg|txt)_(${UUID})$`, 'i');
const PHRASES_KEY = /^phr_([a-z_]+)_([A-C]\d)_(\d{1,3})$/;

export function parsePracticeKey(key: unknown): PracticeRef | null {
  if (typeof key !== 'string') return null;
  const byId = ID_KEY.exec(key);
  if (byId) return { kind: byId[1].toLowerCase() === 'dlg' ? 'dialogue' : 'text', id: byId[2].toLowerCase() };
  const phrases = PHRASES_KEY.exec(key);
  if (phrases && isGoal(phrases[1]) && (LEVEL_CODES as readonly string[]).includes(phrases[2])) {
    return { kind: 'phrases', goal: phrases[1], level: phrases[2], part: Number(phrases[3]) };
  }
  return null;
}

/** Адреса практики; текст — звичайна сторінка читання. */
export function practiceHref(key: string): string {
  const ref = parsePracticeKey(key);
  return ref?.kind === 'text' ? `/reading/${ref.id}` : `/practice?item=${encodeURIComponent(key)}`;
}

// ---------------------------------------------------------------- набори фраз
/** Скільки фраз за раз. */
export const PHRASES_PER_SET = 6;

/** Фрази по 6; хвіст з 1 фрази — до попереднього набору. */
export function phraseSets<T>(phrases: readonly T[]): T[][] {
  const sets: T[][] = [];
  for (let i = 0; i < phrases.length; i += PHRASES_PER_SET) sets.push(phrases.slice(i, i + PHRASES_PER_SET));
  if (sets.length > 1 && sets[sets.length - 1].length === 1) sets[sets.length - 2].push(...sets.pop()!);
  return sets;
}

// ---------------------------------------------------------------- діалог: «ваша роль»
export interface DialogueTurn {
  id: string;
  speaker_name: string;
  hr_text: string;
  ua_translation: string | null;
}

/** Менше реплік — це не розмова. */
export const MIN_OWN_TURNS = 2;

/**
 * Чию роль грає людина: Даша / Дар'я (героїні курсу), інакше — той, кого першим запитали, інакше — другий мовець.
 * null — у ролі менше 2 реплік з перекладом (діалог для практики не беремо).
 */
export function ownRole(turns: readonly DialogueTurn[]): string | null {
  const heroine = turns.find((t) => /^(Daša|Darja)(\s|$)/u.test(t.speaker_name))?.speaker_name;
  const asked = turns.find((t, i) => i > 0 && turns[i - 1].hr_text.trim().endsWith('?') && turns[i - 1].speaker_name !== t.speaker_name)?.speaker_name;
  const second = turns.find((t) => t.speaker_name !== turns[0]?.speaker_name)?.speaker_name;
  const enough = (name: string | undefined) =>
    name !== undefined && turns.filter((t) => t.speaker_name === name && t.ua_translation?.trim()).length >= MIN_OWN_TURNS;
  return [heroine, asked, second].find(enough) ?? null;
}

/** Найдовше запитання, що вміщується в рядок плану. */
const MAX_QUESTION = 45;

/** Перше запитання до ролі («Čime se bavite?») — для назви кроку; довге чи немає — null. */
export function firstQuestion(turns: readonly DialogueTurn[], role: string): string | null {
  for (let i = 1; i < turns.length; i++) {
    if (turns[i].speaker_name !== role || turns[i - 1].speaker_name === role) continue;
    const text = turns[i - 1].hr_text.trim();
    if (!text.endsWith('?')) continue;
    const question = text.split(/(?<=[.!?…])\s+/u).at(-1)!;
    return question.length <= MAX_QUESTION ? question : null;
  }
  return null;
}

// ---------------------------------------------------------------- що запропонувати
export type PracticeKind = PracticeRef['kind'];

export interface PracticeItem {
  key: string;
  kind: PracticeKind;
  /** Свіжіше — більше: рівень, модуль, урок. Щойно вивчене практикуємо першим. */
  rank: number;
  title: string;
  /** Урок діалогу («Урок 12: …»), якщо є */
  lessonTitle?: string | null;
  minutes: number;
}

export interface PracticeRecord {
  key: string;
  /** День практики в поясі людини, YYYY-MM-DD */
  day: string;
}

/** Повторити практику можна за тиждень, далі — за три. */
const REPEAT_DAYS = [7, 21] as const;

const dayNumber = (day: string): number => Math.round(Date.parse(`${day}T00:00:00Z`) / 86_400_000);

/**
 * Практика на сьогодні. Спершу — чого ще не практикували (не того самого виду, що минулого разу, якщо є вибір;
 * свіжіше — першим), потім — що час повторити (давніше — першим). null — практика за метою закінчилась.
 * Текст пропонуємо раз: перечитати його можна в «Читанні».
 */
export function pickPractice(items: readonly PracticeItem[], history: readonly PracticeRecord[], today: string): PracticeItem | null {
  const byKey = new Map<string, { count: number; last: string }>();
  let latest: PracticeRecord | null = null;
  for (const r of history) {
    const seen = byKey.get(r.key);
    if (!seen) byKey.set(r.key, { count: 1, last: r.day });
    else if (r.day !== seen.last) byKey.set(r.key, { count: seen.count + 1, last: r.day > seen.last ? r.day : seen.last });
    if (!latest || r.day > latest.day) latest = r;
  }
  const lastKind = latest ? parsePracticeKey(latest.key)?.kind : null;

  const fresh = items.filter((i) => !byKey.has(i.key)).sort((a, b) => b.rank - a.rank || a.key.localeCompare(b.key));
  if (fresh.length > 0) return fresh.find((i) => i.kind !== lastKind) ?? fresh[0];

  const due = items
    .filter((i) => i.kind !== 'text')
    .map((item) => ({ item, ...byKey.get(item.key)! }))
    .filter((x) => dayNumber(today) - dayNumber(x.last) >= (x.count === 1 ? REPEAT_DAYS[0] : REPEAT_DAYS[1]))
    .sort((a, b) => a.last.localeCompare(b.last) || a.item.key.localeCompare(b.item.key));
  return due[0]?.item ?? null;
}

// ---------------------------------------------------------------- з рядків бази — у практику
export interface DialogueRow {
  id: string;
  title_ua: string | null;
  level: string | null;
  /** null — діалог поза уроками */
  lesson: { id: string; title_ua: string; order_index: number; unit_order: number; module_order: number; track: string | null } | null;
}

export interface TextRow {
  id: string;
  title_ua: string;
  cefr: string;
  module_order: number | null;
  word_count: number | null;
}

export interface PracticeSource {
  goal: LearningGoal;
  /** Рівень, на якому людина вчиться */
  level: string;
  dialogues: readonly DialogueRow[];
  /** Рівні фраз ситуацій мети — по рядку на фразу, у тому порядку, як їх ділить сторінка практики */
  phrases: ReadonlyArray<{ cefr: string | null }>;
  texts: readonly TextRow[];
  /** Уроки, пройдені до сьогодні: щойно пройдене практикуємо завтра, тож назва кроку протягом дня не змінюється */
  completedLessons: ReadonlySet<string>;
  /** Модулі цього рівня, пройдені повністю (до сьогодні) */
  completedModules: ReadonlySet<number>;
}

const levelIndex = (level: string | null): number => (LEVEL_CODES as readonly string[]).indexOf(level ?? '');

/** Уся практика за метою, доступна людині. Нижчі рівні — усі; свій — лише пройдене; вищі — ні. */
export function buildPracticeItems(src: PracticeSource): PracticeItem[] {
  const own = levelIndex(src.level);
  const rank = (level: string | null, module = 0, unit = 0, lesson = 0) => levelIndex(level) * 1e6 + module * 1e4 + unit * 100 + lesson;
  const known = (level: string | null) => levelIndex(level) >= 0 && levelIndex(level) <= own;
  const items: PracticeItem[] = [];

  for (const d of src.dialogues) {
    const l = d.lesson;
    if (!known(d.level)) continue;
    const core = !l || isCoreTrack(l.track);
    if (l && !core && !isGoalTrack(src.goal, d.level, l.track, l.module_order)) continue;
    // Модуль під мету могли й не проходити, тож і на нижчому рівні — лише пройдене
    if (l && (levelIndex(d.level) === own || !core) && !src.completedLessons.has(l.id)) continue;
    items.push({
      key: `dlg_${d.id}`,
      kind: 'dialogue',
      rank: l ? rank(d.level, l.module_order, l.unit_order, l.order_index) : rank(d.level),
      title: `діалог «${d.title_ua ?? 'Розмова'}»`,
      lessonTitle: l ? `${lessonNumber(l.title_ua)} · ${d.level}` : null,
      minutes: 2,
    });
  }

  for (const level of LEVEL_CODES) {
    if (!known(level)) continue;
    phraseSets(src.phrases.filter((p) => p.cefr === level)).forEach((set, part) => {
      if (set.length < 2) return;
      items.push({
        key: `phr_${src.goal}_${level}_${part}`,
        kind: 'phrases',
        rank: rank(level) - part,
        title: `пригадати ${countUk(set.length, ['фразу', 'фрази', 'фраз'])}`,
        minutes: 2,
      });
    });
  }

  for (const t of src.texts) {
    if (!known(t.cefr) || (levelIndex(t.cefr) === own && !src.completedModules.has(t.module_order ?? -1))) continue;
    items.push({
      key: `txt_${t.id}`,
      kind: 'text',
      rank: rank(t.cefr, t.module_order ?? 0, 50),
      title: `прочитати «${t.title_ua}»`,
      minutes: Math.max(2, Math.round((t.word_count ?? 40) / 40) + 1),
    });
  }
  return items;
}

/** «Урок 12: Ким ви працюєте?» → «урок 12»; урок під мету «Робота 1: Хто є хто» → «урок «Робота 1»». */
export function lessonNumber(title: string): string {
  const n = /^Урок\s+(\d+)/i.exec(title)?.[1];
  if (n) return `урок ${n}`;
  const own = /^(\p{L}+\s+\d+):/u.exec(title)?.[1];
  return own ? `урок «${own}»` : title;
}

// ---------------------------------------------------------------- короткий модуль під мету (поза рівнем)
/** Чи це модуль під цю мету: лише `extra` і лише з номером із GOAL_TRACKS. */
export function isGoalTrack(goal: LearningGoal | null, level: string | null, track: unknown, moduleOrder: number): boolean {
  return moduleTrack(track) === 'extra' && goalTrack(goal, level ?? '')?.module === moduleOrder;
}

const byProgram = (a: GoalLesson, b: GoalLesson): number =>
  a.module_order - b.module_order || a.unit_order - b.unit_order || a.order_index - b.order_index;

/** Перший непройдений урок модуля під мету, якщо його модуль рівня вже пройдено; інакше — null. */
function openGoalLesson<T extends GoalLesson>(
  after: readonly number[],
  lessons: readonly T[],
  goalLessons: readonly T[],
  completed: ReadonlySet<string>,
): T | null {
  const ordered = [...goalLessons].sort(byProgram);
  const at = ordered.findIndex((l) => !completed.has(l.id));
  const gate = after[Math.min(at, after.length - 1)];
  const before = lessons.filter((l) => l.module_order === gate);
  return at >= 0 && before.length > 0 && before.every((l) => completed.has(l.id)) ? ordered[at] : null;
}

/**
 * Наступні уроки для плану: програма, а щойно відкрився урок під мету — спершу він. Хто вже далеко в рівні,
 * відкриває кілька одразу: тоді по черзі з програмою, а не блоком (`last` — урок, пройдений останнім).
 */
export function upcomingLessons<T extends GoalLesson>(input: {
  goal: LearningGoal | null;
  level: string;
  /** Уроки рівня */
  lessons: readonly T[];
  /** Уроки модуля під мету */
  goalLessons: readonly T[];
  completed: ReadonlySet<string>;
  last: string | null;
  count: number;
}): T[] {
  const program = [...input.lessons].sort(byProgram);
  const track = goalTrack(input.goal, input.level);
  const goalIds = new Set(input.goalLessons.map((l) => l.id));
  const done = new Set(input.completed);
  let last = input.last;
  const out: T[] = [];
  while (out.length < input.count) {
    const next = program.find((l) => !done.has(l.id)) ?? null;
    const own = track && openGoalLesson(track.after, input.lessons, input.goalLessons, done);
    const pick = own && !(next && last !== null && goalIds.has(last)) ? own : next;
    if (!pick) break;
    out.push(pick);
    done.add(pick.id);
    last = pick.id;
  }
  return out;
}

// ---------------------------------------------------------------- урок за метою наперед
export interface GoalLesson {
  id: string;
  title_ua: string;
  order_index: number;
  unit_order: number;
  module_order: number;
}

/**
 * Яку частку рівня треба пройти, щоб урок з пізнішого модуля був зрозумілий (замір 2026-12-22, частка знайомих слів
 * у діалогах): A1 і A2 — 88–98 % з першого дня; A0 — до середини рівня лише 69–85 %, з 60 % — близько 90 %.
 */
export const AHEAD_FROM: Record<string, number> = { A0: 0.6 };

/** Найближчий непройдений урок модулів мети, що йде пізніше за програмний; null — немає або ще зарано. */
export function aheadLesson<T extends GoalLesson>(
  goal: LearningGoal,
  level: string,
  lessons: readonly T[],
  completed: ReadonlySet<string>,
  next: T | null,
): T | null {
  if (!next || lessons.length === 0) return null;
  const done = lessons.filter((l) => completed.has(l.id)).length;
  if (done / lessons.length < (AHEAD_FROM[level] ?? 0)) return null;
  const modules = new Set(goalModules([goal], level));
  return (
    lessons
      .filter((l) => modules.has(l.module_order) && l.module_order > next.module_order && !completed.has(l.id))
      .sort((a, b) => a.module_order - b.module_order || a.unit_order - b.unit_order || a.order_index - b.order_index)[0] ?? null
  );
}

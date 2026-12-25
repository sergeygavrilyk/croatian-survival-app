/**
 * «Ви вже вмієте» на «Сьогодні»: уміння з цілей пройдених уроків. Чиста логіка без БД; тести — lesson-skills.test.ts.
 * Частина цілей уроку — назви граматики («Минулий час: šetala sam»): під «Ви вже вмієте» вони не читаються, тож беремо лише дії.
 */

/** Скільки вмінь показуємо */
export const SKILLS_SHOWN = 3;

/** Дія: перше слово — інфінітив («Замовити каву») або прислівник та інфінітив («Ввічливо попросити»). */
const ACTION = /^(?:[\p{L}’'ʼ-]+\s)?[\p{Script=Cyrillic}’'ʼ]{2,}(?:ти|тися|тись)(?=[\s,:.;!?]|$)/iu;

export function isSkill(goal: string): boolean {
  return ACTION.test(goal);
}

/** Уміння з цілей уроку (JSON з бази), без повторів. */
export function skillsOf(objectives: unknown): string[] {
  if (!Array.isArray(objectives)) return [];
  const goals = objectives.filter((g): g is string => typeof g === 'string').map((g) => g.trim());
  return [...new Set(goals.filter(isSkill))];
}

export interface CompletedLessonGoals {
  completed_at: string | null;
  objectives: unknown;
}

export interface LearnedSkills {
  /** Останні вміння: по одному з останніх уроків; уроків мало — ще з них самих. Новіші — перші */
  recent: string[];
  /** Скільки різних умінь у всіх пройдених уроках */
  total: number;
}

export function learnedSkills(lessons: ReadonlyArray<CompletedLessonGoals>): LearnedSkills {
  const seen = new Set<string>();
  const byLesson = [...lessons]
    .sort((a, b) => (b.completed_at ?? '').localeCompare(a.completed_at ?? ''))
    .map((l) => skillsOf(l.objectives).filter((s) => !seen.has(s) && seen.add(s)))
    .filter((skills) => skills.length > 0);

  const latest = byLesson.slice(0, SKILLS_SHOWN);
  const take = latest.map(() => 0);
  for (let left = SKILLS_SHOWN; left > 0; ) {
    const before = left;
    latest.forEach((skills, i) => {
      if (left > 0 && take[i] < skills.length) {
        take[i] += 1;
        left -= 1;
      }
    });
    if (left === before) break;
  }
  return { recent: latest.flatMap((skills, i) => skills.slice(0, take[i])), total: seen.size };
}

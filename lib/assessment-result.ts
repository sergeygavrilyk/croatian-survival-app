/**
 * Екран результату перевірки рівня (§60, макет 2026-12-14): вердикт простими словами — чого саме бракує,
 * порядок навичок (слабкі першими), які уроки повторити, розбір (помилки першими).
 * Логіка без БД — тести в lib/assessment-result.test.ts.
 */
import { AREA_LABELS, AREAS, areaRatio, type Area, type AreaScore } from './assessment.ts';
import { countUk, pluralUk } from './format.ts';

const EPS = 1e-9;

/**
 * Скільки ще правильних відповідей треба, щоб частка correct / total досягла порогу (0 — уже досягнуто).
 * Загальний бал рахується з вагою завдань; поки всі ваги = 1 (так у базі), це те саме, що й за кількістю.
 */
export function correctNeeded(correct: number, total: number, ratio: number): number {
  if (!(total > 0) || !Number.isFinite(ratio)) return 0;
  return Math.max(0, Math.ceil(ratio * total - correct - EPS));
}

const NEEDED_WORDS: Record<number, string> = { 1: 'однієї', 2: 'двох', 3: 'трьох', 4: 'чотирьох' };

/** «однієї відповіді», «двох відповідей», «7 відповідей» — для «Бракує …». */
export function missingAnswers(n: number): string {
  const k = Math.max(0, Math.trunc(n));
  if (NEEDED_WORDS[k]) return `${NEEDED_WORDS[k]} ${k === 1 ? 'відповіді' : 'відповідей'}`;
  return `${k} відповідей`;
}

/** «Ще 1 правильна», «Ще 2 правильні», «Ще 5 правильних». */
export function moreCorrect(n: number): string {
  return `Ще ${countUk(n, ['правильна', 'правильні', 'правильних'])}`;
}

/** ««Кажу»», ««Кажу» і «Спілкуюся»», ««A», «B» і «C»». */
export function areaList(areas: ReadonlyArray<Area>): string {
  const names = areas.map((a) => `«${AREA_LABELS[a].title}»`);
  if (names.length <= 1) return names.join('');
  return `${names.slice(0, -1).join(', ')} і ${names[names.length - 1]}`;
}

export interface ResultInput {
  passed: boolean;
  score: number;
  correct: number;
  total: number;
  passRatio: number;
  areaMinRatio: number;
  areaScores: Record<Area, AreaScore>;
  weakAreas: ReadonlyArray<Area>;
}

export interface ResultSummary {
  /** Заголовок у хмаринці талісмана */
  headline: string;
  /** 0 — загальний поріг пройдено */
  overallNeeded: number;
  /** Слабкі навички (у порядку AREAS) і скільки правильних бракує в кожній */
  weak: Array<{ area: Area; needed: number }>;
  /** Пропущені завдання «вголос» (без мікрофона) — у бал не йдуть */
  skipped: number;
}

export function resultSummary(r: ResultInput): ResultSummary {
  const overallNeeded = r.passed ? 0 : correctNeeded(r.correct, r.total, r.passRatio);
  const weak = AREAS.filter((a) => r.weakAreas.includes(a)).map((area) => {
    const s = r.areaScores[area];
    return { area, needed: Math.max(1, correctNeeded(s.correct, s.total, r.areaMinRatio)) };
  });
  const skipped = AREAS.reduce((sum, a) => sum + (r.areaScores[a]?.skipped ?? 0), 0);

  let headline: string;
  if (r.passed) headline = 'Пройдено!';
  else if (r.total === 0) headline = 'Відповідей не зараховано — спробуйте ще раз';
  else {
    const lead = r.score + EPS >= 0.5 ? 'Майже!' : 'Крок за кроком!';
    if (weak.length === 1 && overallNeeded === 0) {
      headline = `${lead} Бракує ${missingAnswers(weak[0].needed)} в ${areaList([weak[0].area])}`;
    } else if (weak.length === 0 && overallNeeded > 0) {
      headline = `${lead} Бракує ${missingAnswers(overallNeeded)} загалом`;
    } else if (weak.length > 0) {
      headline = `${lead} Підтягніть ${areaList(weak.map((w) => w.area))}`;
    } else headline = `${lead} Ще трохи практики`;
  }
  return { headline, overallNeeded, weak, skipped };
}

/** Навички для списку: слабкі першими, далі — у звичному порядку. */
export function orderedAreas(weakAreas: ReadonlyArray<Area>): Area[] {
  return [...AREAS.filter((a) => weakAreas.includes(a)), ...AREAS.filter((a) => !weakAreas.includes(a))];
}

/** Частка рівно на порозі (без запасу) — порада «варто повторити». */
export function atThreshold(s: AreaScore, minRatio: number): boolean {
  const r = areaRatio(s);
  return r !== null && minRatio > 0 && Math.abs(r - minRatio) < 1e-6;
}

export interface ResultLesson {
  id: string;
  title_ua: string;
  /** Навички завдань, у яких були помилки з цього уроку */
  areas: Area[];
}

/** Уроки з помилками → навички цих помилок (для «Повторити для «Кажу»»). */
export function wrongLessonAreas(
  items: ReadonlyArray<{ id: string; lesson_id?: string | null }>,
  graded: ReadonlyArray<{ item_id: string; area: Area; correct: boolean; skipped: boolean }>,
): Map<string, Area[]> {
  const lessonOf = new Map(items.map((i) => [i.id, i.lesson_id ?? null]));
  const out = new Map<string, Area[]>();
  for (const g of graded) {
    if (g.correct || g.skipped) continue;
    const lesson = lessonOf.get(g.item_id);
    if (!lesson) continue;
    const areas = out.get(lesson) ?? [];
    if (!areas.includes(g.area)) areas.push(g.area);
    out.set(lesson, areas);
  }
  return out;
}

/**
 * Що повторити: уроки зі слабких навичок першими (порядок усередині — як прийшов, від найбільшої кількості помилок).
 * Заголовок — «Повторити для «Кажу»», коли слабка навичка одна й для неї є уроки.
 */
export function lessonsToShow(
  lessons: ReadonlyArray<ResultLesson>,
  weakAreas: ReadonlyArray<Area>,
): { heading: string; lessons: ResultLesson[] } {
  const isFocus = (l: ResultLesson) => l.areas.some((a) => weakAreas.includes(a));
  const focus = lessons.filter(isFocus);
  const rest = lessons.filter((l) => !isFocus(l));
  const heading = weakAreas.length === 1 && focus.length > 0 ? `Повторити для ${areaList(weakAreas)}` : 'Що повторити';
  return { heading, lessons: [...focus, ...rest] };
}

/** Тренування помилок: «Потренувати 4 помилки · ~2 хв» (≈ 30 с на фразу). */
export function practiceLabel(savedMistakes: number): string {
  const n = Math.max(0, Math.trunc(savedMistakes));
  return `Потренувати ${countUk(n, ['помилку', 'помилки', 'помилок'])} · ~${Math.max(1, Math.ceil(n / 2))} хв`;
}

/** «Ще 3 помилки й 14 правильних», «Ще 14 правильних», «Ще 2 помилки» — підпис кнопки, що розгортає решту розбору. */
export function moreReviewLabel(moreMistakes: number, others: number): string {
  const parts: string[] = [];
  if (moreMistakes > 0) parts.push(countUk(moreMistakes, ['помилка', 'помилки', 'помилок']));
  if (others > 0) parts.push(`${others} ${pluralUk(others, ['інша відповідь', 'інші відповіді', 'інших відповідей'])}`);
  return parts.length > 0 ? `Ще ${parts.join(' й ')}` : '';
}

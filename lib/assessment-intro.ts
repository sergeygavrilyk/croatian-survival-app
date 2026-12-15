/**
 * Вступ перевірки рівня (§60): що сказати людині перед стартом — перший раз, минулого разу не вийшло, уже пройдено.
 * Логіка без БД — тести в lib/assessment-intro.test.ts.
 */
import { AREAS, areaRatio, emptyAreaScores, percent, type Area, type AreaScore } from './assessment.ts';
import { areaList, correctNeeded, missingAnswers, resultSummary } from './assessment-result.ts';

/** Рядок assessment_attempts цієї перевірки. */
export interface IntroAttemptRow {
  score: number | string | null;
  passed: boolean | null;
  /** Бали за навичками (jsonb): { produce: { correct, total, skipped }, … } */
  area_scores: unknown;
  completed_at: string;
}

export interface IntroArea {
  correct: number;
  total: number;
  ok: boolean;
  /** Скільки правильних треба було для порогу */
  needed: number;
}

export type AssessmentIntro =
  | { kind: 'first' }
  | { kind: 'passed'; bestPct: number }
  | {
      kind: 'retry';
      lastPct: number;
      /** Чого бракувало минулого разу */
      note: string;
      /** Навички минулої спроби; порожньо — даних немає (стара спроба) */
      areas: Partial<Record<Area, IntroArea>>;
    };

const count = (v: unknown): number => (typeof v === 'number' && Number.isFinite(v) && v > 0 ? Math.trunc(v) : 0);

function parseAreaScores(raw: unknown): Record<Area, AreaScore> {
  const out = emptyAreaScores();
  if (!raw || typeof raw !== 'object') return out;
  for (const a of AREAS) {
    const s = (raw as Record<string, unknown>)[a];
    if (!s || typeof s !== 'object') continue;
    const { correct, total, skipped } = s as Record<string, unknown>;
    out[a] = { correct: Math.min(count(correct), count(total)), total: count(total), skipped: count(skipped) };
  }
  return out;
}

/**
 * Пройдено хоч раз → «уже пройдено» з найкращим балом (пізніша слабша спроба цього не скасовує, як і в списку перевірок);
 * інакше — остання спроба й чого в ній бракувало.
 */
export function assessmentIntro(
  rows: ReadonlyArray<IntroAttemptRow>,
  rules: { passRatio: number; areaMinRatio: number },
): AssessmentIntro {
  if (rows.length === 0) return { kind: 'first' };
  const score = (r: IntroAttemptRow) => Number(r.score) || 0;
  if (rows.some((r) => r.passed === true)) {
    return { kind: 'passed', bestPct: percent(Math.max(...rows.filter((r) => r.passed === true).map(score))) };
  }

  const last = rows.reduce((a, b) => (b.completed_at > a.completed_at ? b : a));
  const areaScores = parseAreaScores(last.area_scores);
  const total = AREAS.reduce((n, a) => n + areaScores[a].total, 0);
  const correct = AREAS.reduce((n, a) => n + areaScores[a].correct, 0);

  const areas: Partial<Record<Area, IntroArea>> = {};
  for (const a of AREAS) {
    const s = areaScores[a];
    if (areaRatio(s) === null) continue;
    const missing = correctNeeded(s.correct, s.total, rules.areaMinRatio);
    areas[a] = { correct: s.correct, total: s.total, ok: missing === 0, needed: s.correct + missing };
  }

  const { overallNeeded, weak } = resultSummary({
    passed: false,
    score: score(last),
    correct,
    total,
    passRatio: rules.passRatio,
    areaMinRatio: rules.areaMinRatio,
    areaScores,
    weakAreas: AREAS.filter((a) => areas[a]?.ok === false),
  });
  let note = 'Спробуймо ще раз';
  if (total > 0) {
    if (weak.length === 1 && overallNeeded === 0) note = `Бракувало ${missingAnswers(weak[0].needed)} в ${areaList([weak[0].area])}`;
    else if (weak.length > 0) note = `Варто підтягнути ${areaList(weak.map((w) => w.area))}`;
    else if (overallNeeded > 0) note = `Бракувало ${missingAnswers(overallNeeded)} загалом`;
  }
  return { kind: 'retry', lastPct: percent(score(last)), note, areas };
}

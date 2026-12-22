'use server';

import { createClient } from '@/utils/supabase/server';
import { readGradingItems, serverWriter } from '@/utils/supabase/server-writes';
import { trackEvent } from '@/app/actions/analytics';
import { previousLevelCode } from '@/lib/levels';
import {
  attemptMeta, isLevelAssessmentSlug, mistakesToSave, nextLevel, optionsOf, scoreAssessment, sentenceAnswers,
  type Area, type AreaScore, type GradableItem, type ItemResponse,
} from '@/lib/assessment';
import { isCoreTrack, moduleTrack } from '@/lib/module-track';
import { skillProgressRows, skillScores } from '@/lib/skill-progress';
import { wrongLessonAreas, type ResultLesson } from '@/lib/assessment-result';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const MAX_ITEMS = 60;
const MAX_TEXT = 300;

export interface AssessmentReviewItem {
  order: number;
  area: Area;
  prompt_ua: string;
  prompt_hr: string | null;
  /** Правильна відповідь (хорватською або українською — залежно від завдання) */
  correctText: string;
  /** «Складіть»: інші правильні порядки слів (M27) */
  alsoCorrect: string[];
  given: string | null;
  correct: boolean;
  skipped: boolean;
  explanation: string | null;
}

export interface AssessmentResultView {
  slug: string;
  kind: string;
  cefr: string;
  score: number;
  correct: number;
  total: number;
  passed: boolean;
  passRatio: number;
  areaMinRatio: number;
  areaScores: Record<Area, AreaScore>;
  weakAreas: Area[];
  /** Уроки з помилками (від найбільшої кількості) і навички цих помилок */
  lessons: ResultLesson[];
  review: AssessmentReviewItem[];
  /** Фінальний тест пройдено → можна перейти на цей рівень */
  nextLevel: string | null;
  savedMistakes: number;
  attemptSaved: boolean;
}

/**
 * Стан навичок (skill_progress) після перевірки: бал — останній результат, рівень — з фіналу ≥ порогу, не знижується
 * (рішення власника 2026-11-15, lib/skill-progress.ts). Збій не ламає результат перевірки.
 */
async function saveSkillProgress(
  supabase: Awaited<ReturnType<typeof createClient>>,
  userId: string,
  kind: string,
  cefr: string,
  passRatio: number,
  items: ReadonlyArray<GradableItem>,
  graded: Parameters<typeof skillScores>[1],
): Promise<void> {
  try {
    const scores = skillScores(items, graded);
    if (scores.size === 0) return;
    const { data: existing } = await supabase
      .from('skill_progress')
      .select('skill, level_estimate')
      .eq('user_id', userId)
      .in('skill', [...scores.keys()]);
    const rows = skillProgressRows(kind, cefr, scores, existing ?? [], passRatio);
    if (rows.length === 0) return;
    const now = new Date().toISOString();
    const { error } = await supabase
      .from('skill_progress')
      .upsert(rows.map((r) => ({ ...r, user_id: userId, updated_at: now })), { onConflict: 'user_id,skill' });
    if (error) console.error('skill_progress:', error.message);
  } catch (e) {
    console.error('skill_progress:', e instanceof Error ? e.message : e);
  }
}

/** Відповіді з браузера: лише очікувана форма, обрізана довжина (решту відкидаємо). */
function cleanResponses(input: unknown): ItemResponse[] {
  if (!Array.isArray(input)) return [];
  const out: ItemResponse[] = [];
  for (const r of input.slice(0, MAX_ITEMS)) {
    if (!r || typeof r !== 'object' || typeof (r as ItemResponse).item_id !== 'string' || !UUID_RE.test((r as ItemResponse).item_id)) continue;
    const x = r as ItemResponse;
    out.push({
      item_id: x.item_id,
      choice: typeof x.choice === 'number' && Number.isInteger(x.choice) ? x.choice : null,
      text: typeof x.text === 'string' ? x.text.slice(0, MAX_TEXT) : null,
      transcripts: Array.isArray(x.transcripts)
        ? x.transcripts.filter((t): t is string => typeof t === 'string').slice(0, 5).map((t) => t.slice(0, MAX_TEXT))
        : null,
      skipped: x.skipped === true,
    });
  }
  return out;
}

/**
 * Перевіряє тест (§60) на сервері: бал за навичками, «пройдено» за правилами власника,
 * спроба в assessment_attempts, помилки-фрази — у «Помилки» (user_errors), подія assessment_completed.
 */
export async function submitAssessment(
  slug: string,
  responses: unknown,
  startedAt: string | null,
): Promise<{ ok: true; result: AssessmentResultView } | { ok: false; error: string }> {
  if (!isLevelAssessmentSlug(slug)) return { ok: false, error: 'Тест не знайдено.' };
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { ok: false, error: 'Увійдіть, щоб зберегти результат.' };

  const { data: assessment } = await supabase
    .from('assessments')
    .select('id, slug, kind, cefr, module_id, pass_ratio, area_min_ratio, title_ua')
    .eq('slug', slug)
    .eq('status', 'PUBLISHED')
    .maybeSingle();
  if (!assessment) return { ok: false, error: 'Тест не знайдено.' };

  // Модуль поза рівнем (lib/module-track.ts): стан навичок рівня не змінює; фрази 18+ у «Помилки» не йдуть — їх лише впізнають
  const { data: moduleRow } = assessment.module_id
    ? await supabase.from('modules').select('track').eq('id', assessment.module_id).maybeSingle()
    : { data: null };

  // Відповіді (M32) — лише сервером; '*': answer_alternatives (M27) і skill — без помилки за будь-якої схеми
  const { data: rows, error } = await readGradingItems(supabase, assessment.id as string);
  if (error || !rows || rows.length === 0) return { ok: false, error: 'Тест недоступний. Спробуйте пізніше.' };

  const items = rows as unknown as Array<GradableItem & { order_index: number; prompt_ua: string; prompt_hr: string | null; explanation_ua: string | null }>;
  const clean = cleanResponses(responses);
  const result = scoreAssessment(items, clean, { passRatio: assessment.pass_ratio, areaMinRatio: assessment.area_min_ratio });
  const kind = assessment.kind as string;
  const cefr = assessment.cefr as string;
  const started = startedAt && !Number.isNaN(Date.parse(startedAt)) ? startedAt : null;

  // Результат оцінює й записує лише сервер (M31)
  const { error: insertError } = await serverWriter(supabase).from('assessment_attempts').insert({
    user_id: user.id,
    assessment_id: assessment.id,
    started_at: started,
    answers: result.graded.map((g) => ({ item_id: g.item_id, correct: g.correct, skipped: g.skipped, verdict: g.verdict })),
    score: result.score,
    passed: result.passed,
    area_scores: result.areaScores,
    skill_profile: Object.fromEntries(
      Object.entries(result.areaScores).map(([a, s]) => [a, s.total > 0 ? Math.round((s.correct / s.total) * 100) / 100 : null]),
    ),
    ...attemptMeta(kind, cefr, result),
  });
  if (insertError) console.error('assessment_attempts:', insertError.message);
  if (isCoreTrack(moduleRow?.track)) await saveSkillProgress(supabase, user.id, kind, cefr, Number(assessment.pass_ratio) || 0.7, items, result.graded);

  // Помилки-фрази → «Помилки» (повторення з плиток). Уже відкриті такі самі не дублюємо.
  let savedMistakes = 0;
  const toSave = moduleTrack(moduleRow?.track) === 'adult' ? [] : mistakesToSave(items, result.graded);
  if (toSave.length > 0) {
    const { data: open } = await supabase
      .from('user_errors')
      .select('corrected_text')
      .eq('user_id', user.id)
      .is('resolved_at', null)
      .in('corrected_text', toSave.map((m) => m.corrected))
      .limit(100);
    const already = new Set<string>((open ?? []).map((r: { corrected_text: string }) => r.corrected_text));
    const fresh = toSave.filter((m) => !already.has(m.corrected));
    if (fresh.length > 0) {
      const byId = new Map(items.map((i) => [i.id, i]));
      const { error: mistakesError } = await supabase.from('user_errors').insert(
        fresh.map((m) => ({
          user_id: user.id,
          source: 'exercise',
          original_text: m.original,
          corrected_text: m.corrected,
          explanation_ua: (byId.get(m.item_id)?.explanation_ua ?? `${assessment.title_ua}: правильна відповідь.`).slice(0, 300),
          error_type: m.error_type,
        })),
      );
      if (mistakesError) console.error('assessment user_errors:', mistakesError.message);
      else savedMistakes = fresh.length;
    }
  }

  await trackEvent('assessment_completed', {
    level: cefr,
    module_id: (assessment.module_id as string | null) ?? undefined,
    assessment_kind: kind,
    assessment_slug: slug,
    score: result.score,
    count: result.total,
    correct_count: result.correct,
    success: result.passed,
    duration_ms: started ? Date.now() - Date.parse(started) : undefined,
  });

  let lessons: ResultLesson[] = [];
  const lessonIds = result.lessonsToReview.slice(0, 5);
  if (lessonIds.length > 0) {
    const { data: lessonRows } = await supabase.from('lessons').select('id, title_ua').in('id', lessonIds).eq('status', 'PUBLISHED');
    const titles = new Map<string, string>((lessonRows ?? []).map((l: { id: string; title_ua: string }) => [l.id, l.title_ua]));
    const areasOf = wrongLessonAreas(items, result.graded);
    lessons = lessonIds
      .filter((id) => titles.has(id))
      .map((id) => ({ id, title_ua: titles.get(id)!, areas: areasOf.get(id) ?? [] }));
  }

  const graded = new Map(result.graded.map((g) => [g.item_id, g]));
  const review: AssessmentReviewItem[] = items.map((i) => {
    const g = graded.get(i.id)!;
    return {
      order: i.order_index,
      area: g.area,
      prompt_ua: i.prompt_ua,
      prompt_hr: i.prompt_hr,
      correctText: i.item_type === 'multiple_choice' ? optionsOf(i.options)[i.correct_index ?? -1] ?? '' : (i.answer_text ?? ''),
      alsoCorrect: i.item_type === 'sentence_builder' ? sentenceAnswers(i).slice(1) : [],
      given: g.given,
      correct: g.correct,
      skipped: g.skipped,
      explanation: i.explanation_ua,
    };
  });

  return {
    ok: true,
    result: {
      slug,
      kind,
      cefr,
      score: result.score,
      correct: result.correct,
      total: result.total,
      passed: result.passed,
      passRatio: Number(assessment.pass_ratio),
      areaMinRatio: Number(assessment.area_min_ratio),
      areaScores: result.areaScores,
      weakAreas: result.weakAreas,
      lessons,
      review,
      nextLevel: kind === 'final' && result.passed ? nextLevel(cefr) : null,
      savedMistakes,
      attemptSaved: !insertError,
    },
  };
}

/**
 * Перейти на наступний рівень після фінального тесту. Перевіряємо, що фінал попереднього рівня
 * справді пройдено (спроба в базі), і лише тоді змінюємо profiles.current_level.
 */
export async function moveToLevel(level: string): Promise<{ ok: true } | { ok: false; error: string }> {
  // Перейти можна на будь-який рівень після першого (A1…B2) — порядок з lib/levels.ts
  const prev = previousLevelCode(level);
  if (!prev) return { ok: false, error: 'Невідомий рівень.' };
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return { ok: false, error: 'Увійдіть, щоб змінити рівень.' };

  const { data: final } = await supabase.from('assessments').select('id').eq('slug', `${prev.toLowerCase()}-final`).maybeSingle();
  if (!final) return { ok: false, error: 'Спершу пройдіть фінальну перевірку рівня.' };
  const { data: passed } = await supabase
    .from('assessment_attempts')
    .select('id')
    .eq('user_id', user.id)
    .eq('assessment_id', final.id)
    .eq('passed', true)
    .limit(1)
    .maybeSingle();
  if (!passed) return { ok: false, error: 'Спершу пройдіть фінальну перевірку рівня.' };

  const { error } = await supabase
    .from('profiles')
    .update({ current_level: level, updated_at: new Date().toISOString() })
    .eq('id', user.id);
  if (error) {
    console.error('moveToLevel:', error.message);
    return { ok: false, error: 'Не вдалося змінити рівень. Перевірте інтернет.' };
  }
  return { ok: true };
}

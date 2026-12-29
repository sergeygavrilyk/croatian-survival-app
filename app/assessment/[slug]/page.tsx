import { notFound, redirect } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import AssessmentPlayer, { type PlayerItem } from '@/components/AssessmentPlayer';
import { isArea, isLevelAssessmentSlug, kindTitle, levelTestSubtitle } from '@/lib/assessment';
import { assessmentIntro, type IntroAttemptRow } from '@/lib/assessment-intro';
import { moduleTitle } from '@/lib/levels';
import { parseMascot } from '@/lib/mascot';
import { getSessionUser } from '@/lib/session-user';
import AdultLocked from '@/components/AdultLocked';
import { readAdultContent } from '@/lib/adult-content';
import { isVisibleTrack } from '@/lib/module-track';
import { tileWords } from '@/lib/tile-words';

export const metadata = { title: 'Перевірка знань · Croatia survival' };
export const dynamic = 'force-dynamic';

/** «Складіть»: плитки без великої літери й крапки — вони видавали перше й останнє слово. */
function itemOptions(type: string, raw: unknown): string[] {
  const options = Array.isArray(raw) ? raw.map(String) : [];
  return type === 'sentence_builder' ? tileWords(options) : options;
}

type Params = { params: Promise<{ slug: string }> };

/**
 * Тест модуля / середини / кінця рівня (§60). Сторінка бере опубліковані завдання
 * БЕЗ правильних відповідей (перевіряє сервер у submitAssessment), AssessmentPlayer — проводить тест.
 */
export default async function AssessmentPage({ params }: Params) {
  const { slug } = await params;
  if (!isLevelAssessmentSlug(slug)) notFound();

  const supabase = await createClient();
  const user = await getSessionUser(supabase);
  if (!user) redirect('/login');

  const { data: assessment } = await supabase
    .from('assessments')
    .select('id, slug, kind, cefr, estimated_minutes, pass_ratio, area_min_ratio, module_id')
    .eq('slug', slug)
    .eq('status', 'PUBLISHED')
    .maybeSingle();
  if (!assessment) notFound();

  const [itemsRes, moduleRes, attemptsRes, profileRes, adult] = await Promise.all([
    supabase
      .from('assessment_items')
      .select('id, order_index, area, skill, item_type, prompt_ua, prompt_hr, options, audio_hr, passage_hr')
      .eq('assessment_id', assessment.id)
      .eq('status', 'PUBLISHED')
      .order('order_index', { ascending: true }),
    assessment.module_id
      ? supabase.from('modules').select('title_ua, order_index, track').eq('id', assessment.module_id).maybeSingle()
      : Promise.resolve({ data: null }),
    supabase
      .from('assessment_attempts')
      .select('score, passed, area_scores, completed_at')
      .eq('user_id', user.id)
      .eq('assessment_id', assessment.id)
      .order('completed_at', { ascending: false })
      .limit(100),
    supabase.from('profiles').select('mascot').eq('id', user.id).maybeSingle(),
    readAdultContent(supabase, user.id),
  ]);
  // Минулі спроби — підказка: не завантажилися — вступ як для першого разу, перевірку пройти можна
  if (attemptsRes.error) console.error('assessment intro attempts:', attemptsRes.error.message);

  const items: PlayerItem[] = (itemsRes.data ?? [])
    .filter((i) => isArea(i.area))
    .map((i) => ({
      id: i.id as string,
      area: i.area as PlayerItem['area'],
      skill: i.skill as string,
      item_type: i.item_type as string,
      prompt_ua: i.prompt_ua as string,
      prompt_hr: (i.prompt_hr as string | null) ?? null,
      options: itemOptions(i.item_type as string, i.options),
      audio_hr: (i.audio_hr as string | null) ?? null,
      passage_hr: (i.passage_hr as string | null) ?? null,
    }));

  const moduleData = moduleRes.data as { title_ua: string; order_index: number; track: string } | null;
  if (!isVisibleTrack(moduleData?.track, adult)) return <AdultLocked what="перевірка" />;
  const title = kindTitle(assessment.kind as string, assessment.cefr as string, moduleData?.order_index);

  return (
    <AssessmentPlayer
      slug={slug}
      kind={assessment.kind as string}
      cefr={assessment.cefr as string}
      title={title}
      topic={moduleTitle(moduleData?.title_ua) ?? levelTestSubtitle(assessment.kind as string, assessment.cefr as string, 0)}
      moduleOrder={moduleData?.order_index ?? null}
      minutes={(assessment.estimated_minutes as number | null) ?? null}
      passRatio={Number(assessment.pass_ratio)}
      areaMinRatio={Number(assessment.area_min_ratio)}
      items={items}
      loadError={Boolean(itemsRes.error) || items.length === 0}
      intro={assessmentIntro((attemptsRes.data ?? []) as IntroAttemptRow[], {
        passRatio: Number(assessment.pass_ratio),
        areaMinRatio: Number(assessment.area_min_ratio),
      })}
      mascot={parseMascot((profileRes.data as { mascot?: string | null } | null)?.mascot)}
    />
  );
}

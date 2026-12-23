import { headers } from 'next/headers';
import { notFound } from 'next/navigation';
import { createClient } from '@/utils/supabase/server';
import { isSituationCode, situationInfo } from '@/lib/situations';
import { getScenario } from '@/lib/roleplay';
import { isDialogueId } from '@/lib/dialogue-lines';
import { readDialogueTurns } from '@/lib/dialogue-lines-repo-supabase';
import { newSeed } from '@/lib/random';
import { PREFETCH_HEADER, isPrefetchRequest } from '@/lib/offline-prefetch';
import SituationView, { type SituationDialogue, type SituationPhrase } from '@/components/SituationView';

type Params = { params: Promise<{ code: string }>; searchParams: Promise<{ d?: string | string[] }> };

export async function generateMetadata({ params }: Pick<Params, 'params'>) {
  const { code } = await params;
  return { title: `${isSituationCode(code) ? situationInfo(code).label : 'Ситуація'} · Croatia survival` };
}

/**
 * Ситуація: фрази й назви діалогів однієї теми (docs/DESIGN_SYSTEM.md §9.4). Лише PUBLISHED.
 * Репліки сторінка не вантажить: вони приходять, коли діалог відкрили (/api/dialogues/<id>); відкрито одразу за
 * посиланням (`?d=<id>`) — репліки цього діалогу вже на сторінці.
 * Збереження наперед для офлайну (§76, рішення власника 2026-11-16: «всі фрази всіх ситуацій»): запит із
 * заголовком X-Offline-Prefetch отримує сторінку лише з фразами, а діалоги — числом (вони лише з інтернетом).
 * Відкрита онлайн сторінка — з назвами діалогів і в кеші замінює цю копію.
 */
export default async function SituationPage({ params, searchParams }: Params) {
  const { code } = await params;
  const { d } = await searchParams;
  if (!isSituationCode(code)) notFound();
  if (isPrefetchRequest((await headers()).get(PREFETCH_HEADER))) return phrasesOnlyPage(code);

  const supabase = await createClient();
  const [phrasesRes, convRes, openedTurns] = await Promise.all([
    supabase
      .from('phrases')
      .select('id, text_hr, ukrainian_translation, cefr')
      .eq('situation', code)
      .eq('status', 'PUBLISHED')
      .order('cefr', { ascending: true, nullsFirst: false })
      .order('text_hr', { ascending: true }),
    supabase
      .from('conversations')
      .select('id, title_ua, title_hr, level')
      .eq('situation', code)
      .eq('status', 'PUBLISHED')
      // спершу простіші (A0 → A1), а в межах рівня — за порядком уроків
      .order('level', { ascending: true, nullsFirst: false })
      .order('order_index', { ascending: true }),
    // Необов'язково: збій — екран сам спробує ще раз через /api/dialogues
    isDialogueId(d) ? readDialogueTurns(supabase, d).then((turns) => turns && { id: d, turns }, () => null) : null,
  ]);

  const loadError = Boolean(phrasesRes.error || convRes.error);
  const phrases: SituationPhrase[] = phrasesRes.data ?? [];
  const dialogues: SituationDialogue[] = convRes.data ?? [];

  if (!loadError && phrases.length === 0 && dialogues.length === 0) notFound();

  const scenario = getScenario(code);
  return (
    <SituationView
      situation={situationInfo(code)}
      phrases={phrases}
      dialogues={dialogues}
      openedTurns={openedTurns}
      loadError={loadError}
      roleplay={scenario ? { goalUa: scenario.goalUa } : null}
      seed={newSeed()}
    />
  );
}

/** Копія для офлайну: фрази ситуації і кількість діалогів (без реплік — вони важать у десятки разів більше). */
async function phrasesOnlyPage(code: string) {
  const supabase = await createClient();
  const [phrasesRes, convRes] = await Promise.all([
    supabase
      .from('phrases')
      .select('id, text_hr, ukrainian_translation, cefr')
      .eq('situation', code)
      .eq('status', 'PUBLISHED')
      .order('cefr', { ascending: true, nullsFirst: false })
      .order('text_hr', { ascending: true }),
    supabase.from('conversations').select('id', { count: 'exact', head: true }).eq('situation', code).eq('status', 'PUBLISHED'),
  ]);
  const phrases: SituationPhrase[] = phrasesRes.data ?? [];
  // збій чи порожньо → 404: у кеш потрапляє лише відповідь 200 (lib/pwa-cache.ts), тож нічого зламаного не збережемо
  if (phrasesRes.error || phrases.length === 0) notFound();
  const scenario = getScenario(code);
  return (
    <SituationView
      situation={situationInfo(code)}
      phrases={phrases}
      dialogues={[]}
      dialoguesOnline={convRes.error ? 0 : (convRes.count ?? 0)}
      roleplay={scenario ? { goalUa: scenario.goalUa } : null}
      seed={newSeed()}
    />
  );
}

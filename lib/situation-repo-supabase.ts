/** Фрази й назви діалогів однієї ситуації. Лише PUBLISHED; клієнта Supabase дає сторінка. */
import type { SupabaseClient } from '@supabase/supabase-js';
import { moduleTopic, type DialogueTopic } from './dialogue-topics.ts';
import { isVisibleTrack } from './module-track.ts';

export interface SituationPhraseRow {
  id: string;
  text_hr: string;
  ukrainian_translation: string;
  cefr: string | null;
  purpose?: string | null;
}

export interface SituationDialogueRow {
  id: string;
  title_ua: string | null;
  title_hr: string | null;
  level: string | null;
  /** Ключ теми в `topics`; null — діалог без уроку */
  topic: string | null;
}

/** Колонки ще немає: код вийшов раніше, ніж міграція M43 */
const UNDEFINED_COLUMN = '42703';

export async function readSituationPhrases(supabase: SupabaseClient, code: string): Promise<{ phrases: SituationPhraseRow[]; failed: boolean }> {
  const read = (columns: string) =>
    supabase
      .from('phrases')
      .select(columns)
      .eq('situation', code)
      .eq('status', 'PUBLISHED')
      .order('cefr', { ascending: true, nullsFirst: false })
      .order('text_hr', { ascending: true });
  let res = await read('id, text_hr, ukrainian_translation, cefr, purpose');
  if (res.error?.code === UNDEFINED_COLUMN) res = await read('id, text_hr, ukrainian_translation, cefr');
  return { phrases: (res.data ?? []) as unknown as SituationPhraseRow[], failed: Boolean(res.error) };
}

interface Nested {
  id: string;
  title_ua: string | null;
  title_hr: string | null;
  level: string | null;
  order_index: number | null;
  lessons: {
    order_index: number | null;
    units: { order_index: number | null; modules: { level_code: string; order_index: number; title_ua: string; track: string } | null } | null;
  } | null;
}

/** Від простіших рівнів, у межах рівня — за програмою (модуль → урок); діалоги без уроку — останніми. */
export async function readSituationDialogues(
  supabase: SupabaseClient,
  code: string,
): Promise<{ dialogues: SituationDialogueRow[]; topics: Record<string, DialogueTopic>; failed: boolean }> {
  const { data, error } = await supabase
    .from('conversations')
    .select('id, title_ua, title_hr, level, order_index, lessons(order_index, units(order_index, modules(level_code, order_index, title_ua, track)))')
    .eq('situation', code)
    .eq('status', 'PUBLISHED');
  // Діалоги «18+» коду ситуації не мають; якщо він з'явиться помилково — тут їх однаково не показуємо
  const rows = ((data ?? []) as unknown as Nested[]).filter((r) => isVisibleTrack(r.lessons?.units?.modules?.track ?? 'core', false));
  const last = Number.MAX_SAFE_INTEGER;
  const place = (r: Nested) => [
    r.lessons?.units?.modules?.order_index ?? last,
    r.lessons?.units?.order_index ?? last,
    r.lessons?.order_index ?? last,
    r.order_index ?? last,
  ];
  rows.sort((a, b) => {
    const level = (a.level ?? '~').localeCompare(b.level ?? '~');
    if (level !== 0) return level;
    const [x, y] = [place(a), place(b)];
    const i = x.findIndex((v, n) => v !== y[n]);
    return i < 0 ? a.id.localeCompare(b.id) : x[i] - y[i];
  });
  const topics: Record<string, DialogueTopic> = {};
  const dialogues = rows.map((r) => {
    const m = r.lessons?.units?.modules;
    const topic = m ? moduleTopic(m.level_code, m.order_index, m.title_ua) : null;
    if (topic) topics[topic.key] = topic;
    return { id: r.id, title_ua: r.title_ua, title_hr: r.title_hr, level: r.level, topic: topic?.key ?? null };
  });
  return { dialogues, topics, failed: Boolean(error) };
}

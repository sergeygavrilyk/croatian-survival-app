import { preload } from 'react-dom';
import { createClient } from '@/utils/supabase/server';
import LessonScreen from '@/components/lesson/LessonScreen';
import AdultLocked from '@/components/AdultLocked';
import { readAdultContent } from '@/lib/adult-content';
import { moduleTrack } from '@/lib/module-track';
import { buildLessonContent, lessonItemIds, pitfallsFilter, type LessonContent, type LessonRows } from '@/lib/lesson-content';

export const metadata = { title: 'Урок · Croatia survival' };
export const dynamic = 'force-dynamic';

const STORY_COLUMNS = 'id, title_ua, title_hr, body_hr, body_ua, glossary, word_count, images';
const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * Урок (§75, з 2026-10-21 — Server Component): сторінка бере дані з бази на сервері,
 * LessonScreen (client) — показує урок, зберігає офлайн-копію (§76) і завершення.
 * Онлайн урок завжди свіжий, тож ручна версія кешу (LESSON_CACHE_VERSION) більше не потрібна.
 */
export default async function LessonPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const content = UUID_RE.test(id) ? await loadLesson(id) : { content: null, notFound: true, adultLocked: false };
  if (content.adultLocked) return <AdultLocked what="урок" />;
  // Фото історії — одразу з уроком: до вправ людина може дійти вже без інтернету (§76)
  for (const p of content.content?.story?.pictures ?? []) if (!p.src.endsWith('.svg')) preload(p.src, { as: 'image', fetchPriority: 'low' });
  return <LessonScreen lessonId={id} initial={content.content} notFound={content.notFound} />;
}

/** null + notFound — уроку немає (або він не опублікований); null без notFound — збій бази чи мережі. */
async function loadLesson(lessonId: string): Promise<{ content: LessonContent | null; notFound: boolean; adultLocked?: boolean }> {
  try {
    const supabase = await createClient();
    const [lessonRes, itemsRes, conversationsRes, linksRes, storyRes] = await Promise.all([
      supabase
        .from('lessons')
        .select('id, title_ua, title_hr, level_code, objectives, estimated_minutes, unit_id')
        .eq('id', lessonId)
        .eq('status', 'PUBLISHED')
        .maybeSingle(),
      supabase.from('lesson_items').select('item_type, item_id, target_skill').eq('lesson_id', lessonId).order('order_index', { ascending: true }),
      supabase
        .from('conversations')
        .select('id, title_ua, title_hr, situation')
        .eq('lesson_id', lessonId)
        .eq('status', 'PUBLISHED')
        .order('order_index', { ascending: true }),
      // «Послухати носія» (M35) — окремим запитом: немає колонки чи збій — урок відкривається без картки
      supabase.from('lessons').select('external_links').eq('id', lessonId).eq('status', 'PUBLISHED').maybeSingle(),
      // Історія уроку (M37) — теж окремо: немає колонки чи збій — урок починається зі слів
      supabase.from('reading_texts').select(STORY_COLUMNS).eq('lesson_id', lessonId).eq('status', 'PUBLISHED').maybeSingle(),
    ]);
    for (const r of [lessonRes, itemsRes, conversationsRes]) if (r.error) throw r.error;
    if (!lessonRes.data) return { content: null, notFound: true };
    if (storyRes.error) console.warn('Історія уроку не завантажилась:', storyRes.error.message);
    if (linksRes.error) console.warn('Посилання на записи не завантажились:', linksRes.error.message);

    const items = (itemsRes.data ?? []) as LessonRows['items'];
    const conversations = (conversationsRes.data ?? []) as LessonRows['conversations'];
    const { lexemeIds, exerciseIds, grammarIds } = lessonItemIds(items);
    const errorsFilter = pitfallsFilter({ grammarIds, lexemeIds });
    const none = Promise.resolve({ data: [], error: null });

    const unitId = (lessonRes.data as { unit_id?: string | null }).unit_id ?? null;

    const [lexemesRes, exercisesRes, grammarRes, turnsRes, errorsRes, moduleRes] = await Promise.all([
      lexemeIds.length
        ? supabase
            .from('lexemes')
            .select('id, lemma, ukrainian_translation, register, regionality, usage_tags, standard_lexeme_id, base_level')
            .in('id', lexemeIds)
            .eq('status', 'PUBLISHED')
        : none,
      exerciseIds.length
        ? supabase
            .from('exercises')
            .select('id, exercise_type, question_text, correct_answer, options, task, lexeme_id')
            .in('id', exerciseIds)
            .eq('status', 'PUBLISHED')
            .then(async (res) =>
              // колонка task — з міграції M19 (письмо й переказ); без неї урок працює як раніше
              res.error?.code === '42703'
                ? supabase
                    .from('exercises')
                    .select('id, exercise_type, question_text, correct_answer, options, lexeme_id')
                    .in('id', exerciseIds)
                    .eq('status', 'PUBLISHED')
                : res,
            )
        : none,
      grammarIds.length
        ? supabase
            .from('grammar_topics')
            .select('id, title_ua, title_hr, description, rules:grammar_rules(id, title_ua, explanation_ua, pattern_hr, examples, order_index)')
            .in('id', grammarIds)
            .eq('status', 'PUBLISHED')
        : none,
      conversations.length
        ? supabase
            .from('conversation_turns')
            .select('id, conversation_id, speaker_name, hr_text, ua_translation')
            .in('conversation_id', conversations.map((c) => c.id))
            .order('order_index', { ascending: true })
        : none,
      // Типові помилки українців (§19) — необов'язкові: збій не ламає урок
      errorsFilter
        ? supabase
            .from('linguistic_errors')
            .select('id, code, category, cefr, title_ua, incorrect_text, correct_text, explanation_ua, examples, grammar_topic_id, lexeme_id')
            .eq('status', 'PUBLISHED')
            .or(errorsFilter)
        : none,
      // Модуль уроку — для емодзі теми на вступі (DESIGN_SYSTEM §3.4); необов'язковий
      unitId
        ? supabase.from('units').select('module:modules(order_index, title_ua, title_hr, track)').eq('id', unitId).maybeSingle()
        : Promise.resolve({ data: null, error: null }),
    ]);
    for (const r of [lexemesRes, exercisesRes, grammarRes, turnsRes]) if (r.error) throw r.error;
    if (errorsRes.error) console.warn('Типові помилки не завантажились:', errorsRes.error.message);
    if (moduleRes.error) console.warn('Модуль уроку не завантажився:', moduleRes.error.message);
    const moduleRaw = moduleRes.error ? null : (moduleRes.data as { module?: unknown } | null)?.module;
    const moduleRow = (Array.isArray(moduleRaw) ? moduleRaw[0] : moduleRaw) as (NonNullable<LessonRows['module']> & { track?: string }) | undefined;

    // Модуль 18+ — лише з перемикачем у «Профілі», також за прямим посиланням (lib/module-track.ts)
    if (moduleTrack(moduleRow?.track) === 'adult') {
      const { data: { user } } = await supabase.auth.getUser();
      if (!(await readAdultContent(supabase, user?.id))) return { content: null, notFound: false, adultLocked: true };
    }

    // Стандартні відповідники слів уроку («стандартно: razumjeti», DESIGN_SYSTEM §3.4) — необов'язкові
    const lexemes = (lexemesRes.data ?? []) as LessonRows['lexemes'];
    const standardIds = [...new Set(lexemes.map((l) => l.standard_lexeme_id).filter((id): id is string => !!id))];
    let standardLemmas: LessonRows['standardLemmas'] = [];
    if (standardIds.length) {
      const res = await supabase.from('lexemes').select('id, lemma').in('id', standardIds).eq('status', 'PUBLISHED');
      if (res.error) console.warn('Стандартні відповідники не завантажились:', res.error.message);
      else standardLemmas = (res.data ?? []) as { id: string; lemma: string }[];
    }

    const content = buildLessonContent({
      lesson: lessonRes.data as LessonRows['lesson'],
      items,
      lexemes,
      standardLemmas,
      exercises: (exercisesRes.data ?? []) as LessonRows['exercises'],
      conversations,
      turns: (turnsRes.data ?? []) as LessonRows['turns'],
      grammar: (grammarRes.data ?? []) as unknown as LessonRows['grammar'],
      errors: errorsRes.error ? [] : ((errorsRes.data ?? []) as LessonRows['errors']),
      module: moduleRow ?? null,
      externalLinks: linksRes.error ? null : (linksRes.data as { external_links?: unknown } | null)?.external_links,
      story: storyRes.error ? null : storyRes.data,
    });
    return { content, notFound: false };
  } catch (err) {
    console.error('Помилка завантаження уроку:', err instanceof Error ? err.message : err);
    return { content: null, notFound: false };
  }
}

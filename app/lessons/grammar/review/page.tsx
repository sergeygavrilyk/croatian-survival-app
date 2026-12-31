import { createClient } from '@/utils/supabase/server';
import GrammarReview from '@/components/grammar/GrammarReview';
import { assessmentSlug } from '@/lib/assessment';
import { pickLessonsLevel } from '@/lib/curriculum';
import type { PracticeExercise, ReviewTopic } from '@/lib/grammar';
import { pickTopicExercises, topicPool } from '@/lib/grammar-exercises';
import { loadLessonExercises, loadLevelGrammar, loadTaggedExercises } from '@/lib/grammar-repo-supabase';
import { newSeed } from '@/lib/random';
import { getSessionUser } from '@/lib/session-user';

export const metadata = { title: 'Підсумок граматики · Croatia survival' };
export const dynamic = 'force-dynamic';

/** Скільки вправ кожної теми віддаємо в браузер (з них крок 2 бере до 15 разом). */
const PER_TOPIC = 8;

/**
 * «Підсумок граматики» рівня (рішення власника 2026-10-27, з варіанта Б) — перед фінальною перевіркою:
 * 1) згадати: «Вмію / Треба повторити» для кожної теми; 2) потренувати слабке; 3) фінальна перевірка рівня.
 */
export default async function GrammarReviewPage({ searchParams }: { searchParams: Promise<{ level?: string }> }) {
  const { level: requested } = await searchParams;
  const level = pickLessonsLevel(requested);
  const seed = newSeed();

  let topics: ReviewTopic[] | null = null;
  let exercisesByTopic: Record<string, PracticeExercise[]> = {};
  let finalHref: string | null = null;
  try {
    const supabase = await createClient();
    const finalSlug = assessmentSlug(level, 'final');
    const [user, finalRes] = await Promise.all([
      getSessionUser(supabase),
      // Кнопка фіналу — якщо фінальну перевірку рівня опубліковано (з бази, а не з переліку рівнів; ARCH-03)
      supabase.from('assessments').select('slug').eq('slug', finalSlug).eq('status', 'PUBLISHED').maybeSingle(),
    ]);
    if (finalRes.data) finalHref = `/assessment/${finalSlug}`;
    const data = await loadLevelGrammar(supabase, level, user?.id ?? null);
    topics = data.reviewTopics;
    const lessonIds = [...new Set(Object.values(data.lessonsOfTopic).flat())];
    const [byLesson, tagged] = await Promise.all([loadLessonExercises(supabase, lessonIds), loadTaggedExercises(supabase, topics.map((t) => t.id))]);
    exercisesByTopic = Object.fromEntries(
      topics.map((t) => [
        t.id,
        pickTopicExercises(topicPool(tagged[t.id], (data.lessonsOfTopic[t.id] ?? []).flatMap((id) => byLesson[id] ?? [])), `${seed}:${t.id}`, PER_TOPIC),
      ]),
    );
  } catch (err) {
    console.error('Помилка завантаження підсумку граматики:', err instanceof Error ? err.message : err);
  }

  return <GrammarReview key={level} level={level} topics={topics} exercisesByTopic={exercisesByTopic} seed={seed} finalHref={finalHref} />;
}

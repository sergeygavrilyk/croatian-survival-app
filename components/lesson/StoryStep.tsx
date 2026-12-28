'use client';

import { useEffect, useMemo } from 'react';
import GlossaryText from '@/components/reading/GlossaryText';
import StoryPeople from '@/components/story/StoryPeople';
import StoryPictureCard from '@/components/story/StoryPictureCard';
import AudioButton from '@/components/ui/AudioButton';
import Hr from '@/components/ui/Hr';
import { track } from '@/lib/analytics-client';
import type { LessonWord } from '@/lib/lesson-content';
import type { LevelStyle } from '@/lib/levels';
import type { LessonStory } from '@/lib/story';
import { cn } from '@/lib/ui';

/**
 * Етап «Історія» (DESIGN_SYSTEM §4): екран 1 — малюнок, назва й текст, у якому виділено слова уроку; екран 2 — «Хто є хто».
 * Слова уроку потрапляють у повторення після уроку, тож «Зберегти в тренажер» тут немає.
 */
export default function StoryStep({
  story,
  screen,
  words,
  lessonId,
  levelCode,
  lv,
}: {
  story: LessonStory;
  screen: number;
  words: readonly LessonWord[];
  lessonId: string;
  levelCode: string | null;
  lv: LevelStyle;
}) {
  const highlight = useMemo(() => new Set(words.map((w) => w.hr_text.toLowerCase())), [words]);
  useEffect(() => {
    track('reading_started', { source: 'lesson', lesson_id: lessonId, level: levelCode ?? undefined, count: story.word_count, skill: 'reading' });
  }, [lessonId, levelCode, story.word_count]);

  if (screen > 0)
    return (
      <div className="flex flex-col gap-4 animate-fade-in-up">
        <div>
          <h2 className="font-heading text-h2">Хто є хто</h2>
          <p className="mt-1 text-body text-ink-muted">Люди з цієї історії: фах, роки й чим відомі.</p>
        </div>
        <StoryPeople people={story.people} level={lv} />
      </div>
    );

  const [picture, ...more] = story.pictures;
  // Без анімації появи: transform на предку прив'язав би до нього нижній лист із перекладом слова (position: fixed)
  return (
    <div className="flex flex-col gap-4 lg:grid lg:grid-cols-2 lg:grid-rows-[auto_1fr] lg:items-start lg:gap-x-6">
      {picture && <StoryPictureCard picture={picture} />}
      <div className="flex min-w-0 flex-col gap-4 lg:col-start-2 lg:row-span-2 lg:row-start-1">
        <div className="flex items-center justify-between gap-3">
          <div className="min-w-0">
            <Hr as="h2" className="font-heading text-h2 break-words">
              {story.title_hr}
            </Hr>
            <p className="text-body text-ink-muted">{story.title_ua}</p>
          </div>
          <AudioButton text={story.title_hr} label={`Прослухати назву «${story.title_hr}»`} />
        </div>
        <div>
          <GlossaryText bodyHr={story.body_hr} bodyUa={story.body_ua} glossary={story.glossary} highlight={highlight} sheetClassName="wide:bottom-24" />
        </div>
      </div>
      {more.length > 0 && (
        <div className={cn('flex flex-col gap-4', more.length > 1 && 'sm:grid sm:grid-cols-2 sm:items-start lg:col-span-2')}>
          {more.map((p) => (
            <StoryPictureCard key={p.src} picture={p} />
          ))}
        </div>
      )}
    </div>
  );
}

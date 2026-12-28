/**
 * Урок з історією й картинами (M37): історія → «Хто є хто» → слова → діалоги → граматика → вправи, зокрема про картину.
 * Історія — текст із «Читання» (reading_texts.lesson_id), малюнки й люди — reading_texts.images. Без бази; тести — story.test.ts.
 * Розбір рядків бази — story-data.ts (окремо, щоб не вантажити його в браузер разом із кожним уроком).
 */
import type { GlossaryEntry } from './reading.ts';

export interface StoryPicture {
  src: string;
  title_ua: string;
  title_hr?: string;
  alt: string;
  /** «Автор · джерело · ліцензія» — підпис під малюнком */
  credit: string;
  /** Сторінка файлу й текст ліцензії (Creative Commons вимагає посилань) */
  source_url?: string;
  license_url?: string;
  /** Розмір файлу, пікселі: місце під картину відоме до завантаження */
  width?: number;
  height?: number;
  /** Вправа, над якою показуємо той самий малюнок */
  exercise?: string;
}

export interface StoryPerson {
  name: string;
  role_hr: string;
  role_ua: string;
  years: string;
  work_hr?: string;
  work_ua: string;
}

export interface StoryImages {
  pictures: StoryPicture[];
  people: StoryPerson[];
}

export interface LessonStory extends StoryImages {
  id: string;
  title_ua: string;
  title_hr: string;
  body_hr: string;
  body_ua: string;
  glossary: GlossaryEntry[];
  word_count: number;
}

/** Чи схожий запис офлайн-копії на історію. */
export function isLessonStory(v: unknown): v is LessonStory {
  if (!v || typeof v !== 'object') return false;
  const s = v as Partial<Record<keyof LessonStory, unknown>>;
  return typeof s.id === 'string' && typeof s.body_hr === 'string' && Array.isArray(s.glossary) && Array.isArray(s.pictures) && Array.isArray(s.people);
}

/** Екранів на етапі «Історія»: текст і, якщо є люди, «Хто є хто». */
export function storyScreens(story: Pick<LessonStory, 'people'> | null | undefined): number {
  if (!story) return 0;
  return story.people.length > 0 ? 2 : 1;
}

/** Малюнок над вправою; немає — null. */
export function pictureForExercise(story: Pick<LessonStory, 'pictures'> | null | undefined, exerciseId: string): StoryPicture | null {
  return story?.pictures.find((p) => p.exercise === exerciseId) ?? null;
}

/** Ініціали для картки «Хто є хто»: «Alcide De Gasperi» → «AG». */
export function initials(name: string): string {
  const parts = name.split(/\s+/).filter(Boolean);
  const first = parts[0]?.[0] ?? '';
  const last = parts.length > 1 ? parts[parts.length - 1][0] : '';
  return (first + last).toUpperCase();
}

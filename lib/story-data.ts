/**
 * Історія уроку (lib/story.ts): рядок reading_texts → дані екрана. Викликають сторінки-сервери уроку й тексту.
 * Картинка без автора, джерела чи ліцензії не показується (як і в CHECK бази). Тести — story.test.ts.
 */
import { glossaryIndex } from './reading.ts';
import type { LessonStory, StoryImages } from './story.ts';

/** Папка малюнків: файли проєкту. SVG — у кеші застосунку наперед; фото — разом з уроком (lib/pwa-cache.ts, §76). */
export const LESSON_IMAGES_PATH = '/lesson-images/';
const FILE = /^[a-z0-9-]+\.(svg|webp|jpg)$/;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Посилання в підписі — лише сторінка файлу на Commons і текст ліцензії Creative Commons. */
const SOURCE_URL = /^https:\/\/commons\.wikimedia\.org\/wiki\/File:[^\s"'<>]+$/;
const LICENSE_URL = /^https:\/\/creativecommons\.org\/(licenses|publicdomain)\/[a-z0-9./-]+$/;

const size = (v: unknown): number => (typeof v === 'number' && Number.isInteger(v) && v > 0 && v <= 4000 ? v : 0);
const text = (v: unknown): string => (typeof v === 'string' ? v.trim() : '');

/** reading_texts.images (сирий jsonb) → малюнки й люди; неповні записи пропускаємо. */
export function parseStoryImages(raw: unknown): StoryImages {
  const out: StoryImages = { pictures: [], people: [] };
  if (!Array.isArray(raw)) return out;
  for (const x of raw) {
    if (!x || typeof x !== 'object') continue;
    const r = x as Record<string, unknown>;
    if (r.kind === 'picture') {
      const [file, title_ua, alt, author, source, license] = [r.file, r.title_ua, r.alt_ua, r.author, r.source, r.license].map(text);
      if (!FILE.test(file) || !title_ua || !alt || !author || !source || !license) continue;
      const title_hr = text(r.title_hr);
      const exercise = text(r.exercise);
      const [source_url, license_url] = [r.source_url, r.license_url].map(text);
      const [width, height] = [r.width, r.height].map(size);
      out.pictures.push({
        src: `${LESSON_IMAGES_PATH}${file}`, title_ua, alt, credit: [author, source, license].join(' · '),
        ...(title_hr ? { title_hr } : {}),
        ...(UUID.test(exercise) ? { exercise } : {}),
        ...(SOURCE_URL.test(source_url) ? { source_url } : {}),
        ...(LICENSE_URL.test(license_url) ? { license_url } : {}),
        ...(width && height ? { width, height } : {}),
      });
    } else if (r.kind === 'person') {
      const [name, role_hr, role_ua, years, work_ua, work_hr] = [r.name, r.role_hr, r.role_ua, r.years, r.work_ua, r.work_hr].map(text);
      if (!name || !role_hr || !role_ua || !years || !work_ua) continue;
      out.people.push({ name, role_hr, role_ua, years, work_ua, ...(work_hr ? { work_hr } : {}) });
    }
  }
  return out;
}

/** Рядок reading_texts → історія уроку; null — тексту немає чи він порожній (урок іде як звичайний). */
export function storyFrom(row: unknown): LessonStory | null {
  if (!row || typeof row !== 'object') return null;
  const r = row as Record<string, unknown>;
  const [id, title_ua, title_hr, body_hr, body_ua] = [r.id, r.title_ua, r.title_hr, r.body_hr, r.body_ua].map(text);
  if (!id || !title_hr || !body_hr) return null;
  return {
    id, title_ua, title_hr, body_hr, body_ua,
    glossary: [...glossaryIndex(r.glossary).values()],
    word_count: typeof r.word_count === 'number' ? r.word_count : 0,
    ...parseStoryImages(r.images),
  };
}

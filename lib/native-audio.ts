/**
 * «Послухати носія»: посилання на записи місцевих мовців на сторінці правовласника (lessons.external_links, M35).
 * Чужий звук не копіюємо й не вбудовуємо — лише відкриваємо сайт у новому вікні.
 *
 * Дані йдуть у `href`, тому кожне посилання перевіряємо тут, а не лише в базі: тільки https, лише сайти з переліку,
 * без логіна й порту в адресі. Хибне посилання просто не показуємо — урок працює далі.
 */
import type { KeyValueStorage } from './offline-copy.ts';

/** Сайти, на які можна посилатися. Новий сайт — лише після перевірки ліцензії й сторінки. */
export const NATIVE_AUDIO_HOSTS: readonly string[] = ['hrvatski-zvucni-atlas.com'];
export const MAX_NATIVE_AUDIO_LINKS = 6;

export interface NativeAudioLink {
  /** Наріччя українською: «Кайкавська» */
  title_ua: string;
  /** Де говорять: «Krapina, Загор’є» */
  place: string;
  /** Речення запису стандартною хорватською і його переклад */
  hr: string;
  ua: string;
  url: string;
  /** Назва сайту — показуємо біля кнопок */
  source: string;
  /** Умови використання — для редакторів, на екрані не показуємо */
  license: string;
}

const FIELDS = ['title_ua', 'place', 'hr', 'ua', 'url', 'source', 'license'] as const;

export function isAllowedAudioUrl(value: unknown): value is string {
  if (typeof value !== 'string') return false;
  try {
    const url = new URL(value);
    return url.protocol === 'https:' && !url.username && !url.password && !url.port && NATIVE_AUDIO_HOSTS.includes(url.hostname);
  } catch {
    return false;
  }
}

/** lessons.external_links → перевірені посилання; усе хибне відкидаємо (не масив — порожньо). */
export function parseNativeAudio(raw: unknown): NativeAudioLink[] {
  if (!Array.isArray(raw)) return [];
  const links: NativeAudioLink[] = [];
  for (const item of raw) {
    if (!item || typeof item !== 'object') continue;
    const row = item as Record<string, unknown>;
    if (!FIELDS.every((f) => typeof row[f] === 'string' && (row[f] as string).trim() !== '')) continue;
    if (!isAllowedAudioUrl(row.url)) continue;
    links.push(Object.fromEntries(FIELDS.map((f) => [f, (row[f] as string).trim()])) as unknown as NativeAudioLink);
    if (links.length === MAX_NATIVE_AUDIO_LINKS) break;
  }
  return links;
}

/** Записи того самого речення — разом: речення показуємо один раз, під ним — кнопки за наріччями. */
export function groupBySentence(links: readonly NativeAudioLink[]): Array<{ hr: string; ua: string; links: NativeAudioLink[] }> {
  const groups = new Map<string, { hr: string; ua: string; links: NativeAudioLink[] }>();
  for (const link of links) {
    const group = groups.get(link.hr);
    if (group) group.links.push(link);
    else groups.set(link.hr, { hr: link.hr, ua: link.ua, links: [link] });
  }
  return [...groups.values()];
}

// ---------------------------------------------------------------- повернення до уроку
// Поки відкрито чужий сайт, телефон може вивантажити сторінку уроку з пам'яті. Перед переходом лишаємо позначку —
// і після перезавантаження урок відкривається на діалозі з записами, а не зі вступу.

const RETURN_KEY = 'cs_lesson_return';
export const RETURN_TTL_MS = 12 * 60 * 60 * 1000;

export function markLessonReturn(storage: KeyValueStorage | null, lessonId: string, now: number): void {
  try {
    storage?.setItem(RETURN_KEY, JSON.stringify({ lesson: lessonId, at: now }));
  } catch {
    // сховище заборонене чи переповнене — урок відкриється зі вступу, як раніше
  }
}

export function hasLessonReturn(storage: KeyValueStorage | null, lessonId: string, now: number): boolean {
  try {
    const mark = JSON.parse(storage?.getItem(RETURN_KEY) ?? 'null') as { lesson?: unknown; at?: unknown } | null;
    return !!mark && mark.lesson === lessonId && typeof mark.at === 'number' && now >= mark.at && now - mark.at <= RETURN_TTL_MS;
  } catch {
    return false;
  }
}

export function clearLessonReturn(storage: KeyValueStorage | null): void {
  try {
    storage?.removeItem(RETURN_KEY);
  } catch {
    // немає сховища — немає й позначки
  }
}

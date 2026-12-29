/**
 * Малюнки тем замість емодзі (docs/DESIGN_SYSTEM.md §3.4): системні емодзі різні на Windows, Android та iPhone.
 * Ключ — емодзі теми (`moduleIcon()` у lib/levels.ts): воно ж збережене в колоді тренажера на телефонах, тож стара
 * колода показує нові малюнки без оновлення. Файли — `public/topics/<назва>.svg`.
 */
const TOPIC_ART: Readonly<Record<string, string>> = {
  '👋': 'greeting',
  '🙋': 'about-me',
  '🔢': 'numbers',
  '🕒': 'time',
  '👨‍👩‍👧': 'family',
  '🐾': 'pets',
  '🏠': 'home',
  '🍽️': 'food',
  '🛒': 'shopping',
  '🏙️': 'city',
  '🆘': 'sos',
  '💼': 'work',
  '🎓': 'study',
  '📄': 'documents',
};

/** Рівні, де намальовано всі теми. Поки рівня тут немає, усі його теми лишаються емодзі, а не впереміш із малюнками. */
export const TOPIC_ART_LEVELS: readonly string[] = ['A0'];

/** Малюнок теми або null — тоді показуємо саме емодзі (🏆, 🚩, рівень ще без малюнків). */
export function topicArt(level: string | null | undefined, icon: string): string | null {
  if (!TOPIC_ART_LEVELS.includes((level ?? '').trim().toUpperCase())) return null;
  const name = TOPIC_ART[icon];
  return name ? `/topics/${name}.svg` : null;
}

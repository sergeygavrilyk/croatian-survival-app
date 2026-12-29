import { isLevelAtMost, type LevelCode } from './levels.ts';

/**
 * Малюнки тем замість емодзі (docs/DESIGN_SYSTEM.md §3.4): системні емодзі різні на Windows, Android та iPhone.
 * Файл — код першого знака емодзі теми (`moduleIcon()` у lib/levels.ts): 🏠 → `public/topics/1f3e0.svg`. Так не потрібна таблиця
 * назв у коді сторінок (lib/js-budget.ts), а колода тренажера, збережена на телефоні з емодзі, показує малюнки без оновлення.
 */
const DRAWN = '👋🙋🔢🕒👨‍👩‍👧🐾🏠🍽️🛒🏙️🆘💼🎓📄☀️🍝🛍️🚌🔑💻🩺🥂🏝️🏛️🎒🏆✈️📸🤝🏦💊🚗♻️🎬🗺️🌻💭🌍';

/** До якого рівня намальовано всі теми. Вище — усі теми лишаються емодзі, а не впереміш із малюнками. */
export const TOPIC_ART_UP_TO: LevelCode = 'A2';

/** Малюнок теми або null — тоді показуємо саме емодзі (🚩, 📚, рівень ще без малюнків). */
export function topicArt(level: string | null | undefined, icon: string): string | null {
  if (!icon || !DRAWN.includes(icon) || !isLevelAtMost((level ?? '').trim().toUpperCase(), TOPIC_ART_UP_TO)) return null;
  return `/topics/${icon.codePointAt(0)!.toString(16)}.svg`;
}

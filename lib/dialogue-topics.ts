/** Діалоги ситуації за темами: тема — модуль, у якому діалог вчать (docs/DESIGN_SYSTEM.md §9.4). Чиста логіка. */
import { moduleIcon, moduleTitle } from './levels.ts';

export interface DialogueTopic {
  key: string;
  label: string;
  icon: string;
}

/** Модулі A0, у назві яких немає українського підпису в дужках. */
const PLAIN_LABELS: Record<string, string> = { 'Pozdrav!': 'Привітання', 'Ja sam…': 'Знайомство' };

/** «Модуль A0.5 — Obitelj (сім’я)» → «Сім’я»; українська назва лишається як є. */
export function topicLabel(rawTitle: string): string {
  const title = moduleTitle(rawTitle) ?? rawTitle;
  const label = PLAIN_LABELS[title] ?? title.match(/\(([^()]+)\)$/)?.[1] ?? title;
  return label.charAt(0).toUpperCase() + label.slice(1);
}

export function moduleTopic(level: string, order: number, rawTitle: string): DialogueTopic {
  return { key: `${level}.${order}`, label: topicLabel(rawTitle), icon: moduleIcon(level, order, rawTitle) };
}

/** Коротший список показуємо цілком, без тем. */
export const TOPICS_FROM = 9;
export const STARTERS = 3;

export interface DialogueSections<T> {
  /** «Почніть із цих»: перший діалог кожної з найбільших тем — вони й найближчі до самої ситуації */
  starters: T[];
  topics: Array<{ topic: DialogueTopic; items: T[] }>;
}

export const OTHER_TOPIC: DialogueTopic = { key: 'other', label: 'Інші діалоги', icon: '💬' };

/** Розклад діалогів одного рівня; порядок тем і діалогів — як у списку (за програмою). null — показати простим списком. */
export function dialogueSections<T extends { topic: string | null }>(
  items: readonly T[],
  topics: Readonly<Record<string, DialogueTopic>>,
): DialogueSections<T> | null {
  if (items.length < TOPICS_FROM) return null;
  const byKey = new Map<string, T[]>();
  for (const d of items) {
    const key = d.topic && topics[d.topic] ? d.topic : OTHER_TOPIC.key;
    byKey.set(key, [...(byKey.get(key) ?? []), d]);
  }
  if (byKey.size < 2) return null;
  const list = [...byKey].map(([key, group]) => ({ topic: topics[key] ?? OTHER_TOPIC, items: group }));
  const biggest = new Set([...list].sort((a, b) => b.items.length - a.items.length).slice(0, STARTERS));
  return { starters: list.filter((t) => biggest.has(t)).map((t) => t.items[0]), topics: list };
}

/** Ключ теми діалогу — як у dialogueSections. */
export function topicOf(d: { topic: string | null }, topics: Readonly<Record<string, DialogueTopic>>): string {
  return d.topic && topics[d.topic] ? d.topic : OTHER_TOPIC.key;
}

/** Рівень, з якого відкрити діалоги: рівень людини, а якщо діалогів на ньому немає — найближчий нижчий, далі перший. */
export function startLevel(present: readonly string[], mine: string | null | undefined, order: readonly string[]): string | null {
  const at = order.indexOf(mine ?? '');
  const lower = present.filter((l) => at >= 0 && order.indexOf(l) <= at && order.indexOf(l) >= 0);
  return lower[lower.length - 1] ?? present[0] ?? null;
}

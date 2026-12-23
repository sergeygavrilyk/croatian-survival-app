import { levelStyle } from './levels.ts';

export interface LevelTab {
  href: string;
  label: string;
  /** Колір вибраного рівня */
  activeClassName: string;
}

/** Пункти перемикача рівня для SegmentedLinks — однакові на всіх сторінках (DESIGN_SYSTEM §3.4, §7.2). */
export function levelTabs(levels: readonly string[], hrefOf: (level: string) => string): LevelTab[] {
  return levels.map((level) => ({ href: hrefOf(level), label: level, activeClassName: levelStyle(level).solid }));
}

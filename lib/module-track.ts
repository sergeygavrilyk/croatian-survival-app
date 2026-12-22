/**
 * Вид модуля (`modules.track`, M36) — одне правило для всіх екранів:
 * - `core`  — модуль рівня;
 * - `extra` — додатковий («Поза рівнем»): видно всім, але в прогрес рівня, «Сьогодні» й умову фіналу не входить;
 * - `adult` — 18+: лише з перемикачем у «Профілі» (`profiles.adult_content`), у прогрес рівня теж не входить.
 *
 * Новий файл, що читає модулі, уроки чи перевірки, має врахувати вид модуля — інакше впаде lib/module-track-guard.test.ts.
 * Це вибір людини, а не захист: база віддає опубліковані уроки всім.
 */
export type ModuleTrack = 'core' | 'extra' | 'adult';

/** Немає значення (стара копія, вкладення не завантажилось) — `core`; невідоме — `adult`: краще сховати. */
export function moduleTrack(value: unknown): ModuleTrack {
  if (value === null || value === undefined || value === 'core') return 'core';
  return value === 'extra' ? 'extra' : 'adult';
}

/** Чи входить модуль у рівень (прогрес, «Сьогодні», середина, фінал). */
export function isCoreTrack(value: unknown): boolean {
  return moduleTrack(value) === 'core';
}

/** Чи показувати модуль, його уроки й перевірку цій людині. */
export function isVisibleTrack(value: unknown, adultContent: boolean): boolean {
  return adultContent || moduleTrack(value) !== 'adult';
}

/** Видимі модулі: спершу модулі рівня, окремо — «Поза рівнем» (порядок у кожній групі — як прийшов). */
export function splitByTrack<T extends { track?: unknown }>(modules: readonly T[], adultContent: boolean): { core: T[]; beyond: T[] } {
  const visible = modules.filter((m) => isVisibleTrack(m.track, adultContent));
  return { core: visible.filter((m) => isCoreTrack(m.track)), beyond: visible.filter((m) => !isCoreTrack(m.track)) };
}

/**
 * Талісман-далматинець (рішення власника 2026-10-20): користувач обирає одного з трьох мультяшних далматинців —
 * Pjegica, Šime або Točka (ескізи з полотна «Талісман-далматинець»).
 * Вибір — у профілі (`profiles.mascot`, міграція M18); копія в браузері — для екранів, які працюють офлайн
 * (святковий екран після уроку). Логіка без БД — тести в lib/mascot.test.ts.
 */

import { DEFAULT_MASCOT, MASCOT_STORAGE_KEY, parseMascot, type MascotKind } from './mascot-scenes.ts';

export * from './mascot-scenes.ts';

export interface MascotInfo {
  kind: MascotKind;
  /** Ім'я хорватською (у вибір — з lang="hr") */
  name: string;
  /** Що означає ім'я / хто це */
  gloss: string;
  /** Коротко, чим особливий */
  details: string;
  /** Малюнок SVG 200×200 (public/mascot) */
  src: string;
}

export const MASCOTS: Record<MascotKind, MascotInfo> = {
  pjegica: {
    kind: 'pjegica',
    name: 'Pjegica',
    gloss: '«Плямочка»',
    details: 'червона краватка, махає лапою',
    src: '/mascot/pjegica.svg',
  },
  sime: {
    kind: 'sime',
    name: 'Šime',
    gloss: 'далматинське ім’я',
    details: 'моряк у тільняшці',
    src: '/mascot/sime.svg',
  },
  tocka: {
    kind: 'tocka',
    name: 'Točka',
    gloss: '«Крапка»',
    details: 'простий значок із жетоном',
    src: '/mascot/tocka.svg',
  },
};

/** Талісман для показу: обраний або типовий. */
export function mascotInfo(value: unknown): MascotInfo {
  return MASCOTS[parseMascot(value) ?? DEFAULT_MASCOT];
}

/** Зберегти вибір у браузері; помилки сховища не ламають екран. */
export function storeMascot(storage: Pick<Storage, 'setItem'> | null | undefined, kind: MascotKind | null): void {
  if (!kind) return;
  try {
    storage?.setItem(MASCOT_STORAGE_KEY, kind);
  } catch {
    /* сховище недоступне — не страшно, покажемо типовий варіант */
  }
}

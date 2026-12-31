/**
 * Групи фраз на сторінці ситуації: що людина хоче сказати (docs/DESIGN_SYSTEM.md §9.4). Код — `phrases.purpose` (M43),
 * порядок тут — порядок на екрані. Той самий перелік у CHECK бази стереже lib/phrase-groups.test.ts.
 */
export const PHRASE_PURPOSES = [
  { code: 'fillers', label: 'Слівця, щоб виграти час' },
  { code: 'understand', label: 'Перепитати й зрозуміти' },
  { code: 'problem', label: 'Сказати про проблему' },
  { code: 'need', label: 'Попросити те, що треба' },
  { code: 'where', label: 'Спитати, де це' },
  { code: 'queue', label: 'Запис і черга' },
  { code: 'ask', label: 'Дізнатися потрібне' },
  { code: 'pay', label: 'Гроші й оплата' },
  { code: 'papers', label: 'Про себе й документи' },
  { code: 'opinion', label: 'Сказати думку' },
  { code: 'arrange', label: 'Домовитися' },
  { code: 'polite', label: 'Привітати, подякувати, вибачитися' },
  { code: 'about', label: 'Розповісти про себе' },
] as const;

export type PhrasePurpose = (typeof PHRASE_PURPOSES)[number]['code'];

/** Від скількох фраз ділимо на групи: коротший список видно й так. */
export const GROUPS_FROM = 8;
/** Від скількох фраз лишаємо фільтр за рівнем: менше — вистачає груп. */
export const LEVEL_FILTER_FROM = 25;

export interface PhraseGroup<T> {
  code: PhrasePurpose | 'other' | 'all';
  /** null — один список без заголовка */
  label: string | null;
  items: T[];
}

/**
 * Фрази за групами. Група з однієї фрази, фрази без групи — разом в «Інші фрази» наприкінці.
 * Мало фраз або групи нічого не розділяють — один список без заголовка.
 */
export function groupPhrases<T extends { purpose?: string | null }>(phrases: readonly T[]): PhraseGroup<T>[] {
  const all: PhraseGroup<T>[] = phrases.length > 0 ? [{ code: 'all', label: null, items: [...phrases] }] : [];
  if (phrases.length < GROUPS_FROM) return all;
  const groups: PhraseGroup<T>[] = PHRASE_PURPOSES.map((p) => ({ ...p, items: phrases.filter((x) => x.purpose === p.code) })).filter(
    (g) => g.items.length > 1,
  );
  const placed = new Set(groups.flatMap((g) => g.items));
  const rest = phrases.filter((x) => !placed.has(x));
  if (rest.length > 0) groups.push({ code: 'other', label: 'Інші фрази', items: rest });
  return groups.length > 1 ? groups : all;
}

/** Перше значення перекладу для короткої плитки: «Як його... / Як це називається...» → «Як його...». */
export function shortTranslation(ua: string): string {
  return ua.split(' / ')[0].trim();
}

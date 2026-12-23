/** Склеює CSS-класи, пропускаючи порожні значення: cn('a', cond && 'b'). */
export function cn(...classes: Array<string | false | null | undefined>): string {
  return classes.filter(Boolean).join(' ');
}

/** Чи має рядок класів власний відступ з усіх боків (`p-4`, `p-0`): тоді типовий не додаємо — інакше перемагає більший. */
export function hasOwnPadding(className: string | undefined): boolean {
  return /(^|\s)p-\S/.test(className ?? '');
}

/** Перемішує копію масиву (Фішер — Єйтс). */
export function shuffle<T>(items: readonly T[], random: () => number = Math.random): T[] {
  const out = [...items];
  for (let i = out.length - 1; i > 0; i--) {
    const j = Math.floor(random() * (i + 1));
    [out[i], out[j]] = [out[j], out[i]];
  }
  return out;
}

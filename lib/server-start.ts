let started = false;

/** Чи це перший запит до щойно запущеного сервера («холодний старт»): на Vercel він додає до відкриття секунди. */
export function isFirstRequest(): boolean {
  const first = !started;
  started = true;
  return first;
}

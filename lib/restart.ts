/**
 * «Почати з початку» і повернення після перерви. Чиста логіка без БД і браузера; тести — restart.test.ts.
 * Прогрес прибирає й повертає база однією транзакцією (M33): restart_progress(), undo_progress_restart().
 */
import { isLevelCode, levelsPresent, type LevelCode } from './levels.ts';

/** Увесь курс або один рівень */
export type RestartScope = 'ALL' | LevelCode;

export function isRestartScope(v: unknown): v is RestartScope {
  return v === 'ALL' || isLevelCode(v);
}

export interface RestartOption {
  scope: RestartScope;
  title: string;
  /** Що почнеться заново */
  text: string;
}

/**
 * Що можна почати заново. levels — рівні, де є пройдені уроки; окремий рівень пропонуємо, лише коли їх кілька
 * (з одним рівнем це те саме, що й увесь курс). first — перший рівень програми.
 */
export function restartOptions(levels: Iterable<string | null | undefined>, first: string): RestartOption[] {
  const present = levelsPresent(levels);
  const options: RestartOption[] = [
    { scope: 'ALL', title: `Увесь курс — з ${first}`, text: 'Уроки, слова в повтореннях, тексти, перевірки й помилки — усе заново.' },
  ];
  if (present.length < 2) return options;
  for (const level of present) {
    options.push({
      scope: level,
      title: `Лише рівень ${level}`,
      text: `Уроки, слова, тексти й перевірки ${level} — заново. Інші рівні й список помилок лишаються.`,
    });
  }
  return options;
}

/** Попередній прогрес, який ще можна повернути */
export interface RestorableProgress {
  scope: RestartScope;
  lessons: number;
  words: number;
  expiresAt: string;
}

/** Відповідь progress_restart_info(); будь-що незрозуміле → null (пропозиції немає) */
export function parseRestorable(data: unknown): RestorableProgress | null {
  if (!data || typeof data !== 'object') return null;
  const d = data as Record<string, unknown>;
  if (!isRestartScope(d.scope) || typeof d.expires_at !== 'string' || Number.isNaN(Date.parse(d.expires_at))) return null;
  const num = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) ? v : 0);
  return { scope: d.scope, lessons: num(d.lessons), words: num(d.words), expiresAt: d.expires_at };
}

/** Функції чи таблиці ще немає в базі (код уже на сайті, міграцію ще не запущено) */
export function isMissingInDb(error: { code?: string } | null | undefined): boolean {
  return ['PGRST202', 'PGRST205', '42883', '42P01'].includes(error?.code ?? '');
}

// ---------------------------------------------------------------- повернення після перерви

/** Після стількох днів без навчання пропонуємо вибір: продовжити, пригадати чи почати з початку */
export const COMEBACK_DAYS = 30;

/**
 * Скільки повних днів минуло від останнього навчання, якщо їх ≥ COMEBACK_DAYS; інакше null (картку не показуємо).
 * activity — час занять за останні windowDays днів (і час «Почати з початку»); порожньо — перерва довша за вікно.
 * hasProgress — є пройдені уроки або слова: новій людині картка не потрібна.
 */
export function comebackDays(activity: Iterable<string>, now: Date, hasProgress: boolean, windowDays: number): number | null {
  if (!hasProgress) return null;
  let last = -Infinity;
  for (const iso of activity) {
    const t = Date.parse(iso);
    if (!Number.isNaN(t)) last = Math.max(last, t);
  }
  const days = last === -Infinity ? windowDays : Math.floor((now.getTime() - last) / 86_400_000);
  return days >= COMEBACK_DAYS ? days : null;
}

// ---------------------------------------------------------------- офлайн-черга з іншого телефона

/**
 * Дію зроблено без мережі ДО «Почати з початку», а прийшла вона після: прогрес не повертаємо частинами.
 * Увесь курс — будь-яка дія; один рівень — лише уроки й тексти цього рівня (у слів рівня в черзі немає).
 * Події (kind 'event') — історія занять, повідомлення про помилку — не прогрес: їх приймаємо завжди.
 */
export function droppedByRestart(
  op: { kind: string; level?: string },
  at: Date,
  restart: { scope: string; created_at: string } | null,
): boolean {
  if (!restart || op.kind === 'event' || op.kind === 'content_report') return false;
  const restartedAt = Date.parse(restart.created_at);
  if (Number.isNaN(restartedAt) || at.getTime() >= restartedAt) return false;
  return restart.scope === 'ALL' || (op.level !== undefined && op.level === restart.scope);
}

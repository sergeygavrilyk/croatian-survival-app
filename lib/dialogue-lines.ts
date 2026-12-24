/**
 * Репліки одного діалогу для «Ситуацій» (docs/DESIGN_SYSTEM.md §9.4): список показує лише назви, а репліки
 * приходять, коли людина відкрила діалог (GET /api/dialogues/<id>).
 *
 * Головне правило — обрізаного діалогу не буває: сервер надсилає разом із репліками їхню кількість у базі
 * (`total`); не збіглося — це збій із кнопкою «Спробувати ще раз», а не діалог без останніх реплік.
 *
 * Уроки цим не користуються: у них репліки — частина сторінки й копії на телефоні (§76), окремого запиту немає.
 * Логіка без браузера й бази; тести — lib/dialogue-lines.test.ts.
 */
import type { DialogueTurn } from './goal-practice.ts';

export type { DialogueTurn };

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function isDialogueId(id: unknown): id is string {
  return typeof id === 'string' && UUID_RE.test(id);
}

export const dialogueUrl = (id: string) => `/api/dialogues/${id}`;

function isTurn(value: unknown): value is DialogueTurn {
  if (!value || typeof value !== 'object') return false;
  const t = value as Record<string, unknown>;
  return (
    typeof t.id === 'string' &&
    typeof t.speaker_name === 'string' &&
    typeof t.hr_text === 'string' &&
    (t.ua_translation === null || typeof t.ua_translation === 'string')
  );
}

/** Усі репліки діалогу — або null, коли їх немає, бракує хоча б однієї чи формат чужий. */
export function completeTurns(value: unknown): DialogueTurn[] | null {
  if (!value || typeof value !== 'object') return null;
  const { total, turns } = value as { total?: unknown; turns?: unknown };
  if (!Array.isArray(turns) || turns.length === 0 || turns.length !== total) return null;
  return turns.every(isTurn) ? turns : null;
}

export interface DialogueStore {
  /** Уже завантажений діалог; ще ні — undefined */
  peek(id: string): DialogueTurn[] | undefined;
  /** Завантажити; той самий діалог двічі одночасно не просимо, збій не запам'ятовуємо */
  get(id: string): Promise<DialogueTurn[]>;
  /** Наперед (дотик до рядка, наступний діалог): збій мовчки — його покаже відкриття */
  preload(id: string): void;
}

/** Діалоги, відкриті за цей візит, — у пам'яті сторінки: повернутися до них можна без запиту. */
export function createDialogueStore(load: (id: string) => Promise<unknown>): DialogueStore {
  const ready = new Map<string, DialogueTurn[]>();
  const pending = new Map<string, Promise<DialogueTurn[]>>();

  const get = (id: string): Promise<DialogueTurn[]> => {
    const done = ready.get(id);
    if (done) return Promise.resolve(done);
    const running = pending.get(id);
    if (running) return running;
    const request = (async () => {
      const turns = completeTurns(await load(id));
      if (!turns) throw new Error('Діалог прийшов неповним');
      ready.set(id, turns);
      return turns;
    })().finally(() => pending.delete(id));
    pending.set(id, request);
    return request;
  };

  return {
    peek: (id) => ready.get(id),
    get,
    preload: (id) => void get(id).catch(() => {}),
  };
}

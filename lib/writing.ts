/**
 * Письмо й переказ в уроці (§57, §58): «Напишіть повідомлення» (write_message) і «Перекажіть другу» (mediation).
 * Перевірка БЕЗ AI (рішення власника 2026-11-05): чи є в тексті кожен пункт завдання — за ключами-основами слів,
 * без урахування регістру, розділових знаків і (для хорватської) діакритик; плюс підказки «doci → doći».
 * Чиста логіка без БД і браузера; тести — writing.test.ts.
 *
 * Ключ пункту — список основ слів, які мають бути в тексті (у будь-якому порядку); пункт виконано, якщо збігся хоч один ключ.
 * Основа збігається з початком слова («termin» → termin, termina, terminom); «=» в кінці — лише ціле слово («ne=»).
 */
import { countUk } from './format.ts';
import { normalizeCroatian } from './srs.ts';

export const WRITING_TYPES = ['write_message', 'mediation'] as const;
export type WritingType = (typeof WRITING_TYPES)[number];
export type MediationDirection = 'hr_ua' | 'ua_hr';
export type WritingLang = 'hr' | 'ua';

export interface WritingPoint {
  /** Що має бути в тексті — українською («що не прийдете завтра») */
  ua: string;
  /** Варіанти: кожен — основи слів, які всі мають бути в тексті */
  keys: string[][];
}

/** Довгий текст (B1): лист, біографія, скарга на 100–150 слів. Граматику не перевіряємо — людина звіряє себе за чек-листом. */
export interface LongText {
  minWords: number;
  maxWords: number;
  /** Що людина перевіряє сама; хорватські слова — у «лапках» */
  checklist: string[];
}

export interface WritingTask {
  type: WritingType;
  /** Є — вправа «Напишіть текст» (лише write_message) */
  long?: LongText;
  /** Ситуація українською (write_message) або коротка інструкція */
  situation_ua: string;
  /** Хорватський текст, який треба переказати (mediation hr_ua): вивіска, SMS, оголошення */
  source_hr?: string;
  /** Що питає / просить друг українською (mediation) */
  friend_ua?: string;
  direction?: MediationDirection;
  /** Початок відповіді в полі для переказу hr_ua («Вона пише, що »); немає — «Там написано, що » */
  starter_ua?: string;
  points: WritingPoint[];
  /** Слова уроку плитками (хорватською) */
  hints: string[];
  /** Зразкові відповіді: хорватською, а для переказу hr_ua — українською */
  models: string[];
}

export function isWritingType(t: string): t is WritingType {
  return (WRITING_TYPES as readonly string[]).includes(t);
}

/** Мова відповіді: переказ хорватського українською — 'ua', решта — хорватською. */
export function answerLang(task: Pick<WritingTask, 'type' | 'direction'>): WritingLang {
  return task.type === 'mediation' && task.direction === 'hr_ua' ? 'ua' : 'hr';
}

/** Чек-лист самоперевірки, якщо в завданні немає свого. */
export const DEFAULT_CHECKLIST: readonly string[] = [
  'Є вступ і кінець',
  'Думки зв’язано: «jer», «zato», «ali»',
  'Часи правильні: що було, що є, що буде',
  'Звертання ввічливе й однакове всюди: «ti» або «Vi»',
  'Текст перечитано вголос',
];

const isCount = (v: unknown): v is number => typeof v === 'number' && Number.isInteger(v) && v > 0;

function parseLong(raw: unknown): LongText | null {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  if (!isCount(r.min_words) || !isCount(r.max_words) || r.min_words > r.max_words) return null;
  const own = strings(r.checklist);
  return { minWords: r.min_words, maxWords: r.max_words, checklist: own.length ? own : [...DEFAULT_CHECKLIST] };
}

/** Чи це довгий текст — без повного розбору завдання (для аналітики). */
export function isLongWriting(type: string, raw: unknown): boolean {
  return type === 'write_message' && parseLong((raw as { long?: unknown } | null | undefined)?.long) !== null;
}

const strings = (v: unknown): string[] =>
  Array.isArray(v) ? v.filter((s): s is string => typeof s === 'string' && s.trim() !== '').map((s) => s.trim()) : [];

/** Завдання з колонки exercises.task; некоректне — null (вправу тоді пропускаємо, урок не ламається). */
export function parseWritingTask(type: string, raw: unknown): WritingTask | null {
  if (!isWritingType(type) || !raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const r = raw as Record<string, unknown>;
  const points: WritingPoint[] = Array.isArray(r.points)
    ? r.points.flatMap((p) => {
        if (!p || typeof p !== 'object') return [];
        const o = p as Record<string, unknown>;
        const keys = Array.isArray(o.keys) ? o.keys.map(strings).filter((k) => k.length > 0) : [];
        return typeof o.ua === 'string' && o.ua.trim() && keys.length ? [{ ua: o.ua.trim(), keys }] : [];
      })
    : [];
  const models = strings(r.models);
  const situation = typeof r.situation_ua === 'string' ? r.situation_ua.trim() : '';
  const direction = r.direction === 'hr_ua' || r.direction === 'ua_hr' ? r.direction : undefined;
  if (!points.length || !models.length || !situation) return null;
  if (type === 'mediation' && !direction) return null;
  if (type === 'mediation' && direction === 'hr_ua' && typeof r.source_hr !== 'string') return null;
  // «long» є, але зіпсоване — пропускаємо вправу, а не видаємо її за коротке повідомлення
  const long = r.long === undefined ? undefined : type === 'write_message' ? parseLong(r.long) : null;
  if (long === null) return null;
  return {
    type,
    ...(long ? { long } : {}),
    situation_ua: situation,
    ...(typeof r.source_hr === 'string' && r.source_hr.trim() ? { source_hr: r.source_hr.trim() } : {}),
    ...(typeof r.friend_ua === 'string' && r.friend_ua.trim() ? { friend_ua: r.friend_ua.trim() } : {}),
    ...(direction ? { direction } : {}),
    ...(typeof r.starter_ua === 'string' && r.starter_ua.trim() ? { starter_ua: r.starter_ua.trim() + ' ' } : {}),
    points,
    hints: strings(r.hints),
    models,
  };
}

/** Слова тексту для порівняння: малі літери; хорватська — без діакритик; український апостроф — один. */
export function wordsOf(text: string, lang: WritingLang): string[] {
  let t = text.toLowerCase().replace(/[’ʼ`]/g, "'");
  if (lang === 'hr') t = normalizeCroatian(t);
  return t.split(/[^\p{L}\p{N}']+/u).map((w) => w.replace(/^'+|'+$/g, '')).filter(Boolean);
}

function stemMatches(words: readonly string[], stem: string, lang: WritingLang): boolean {
  const exact = stem.endsWith('=');
  const s = wordsOf(exact ? stem.slice(0, -1) : stem, lang).join(' ');
  if (!s) return false;
  // основа з кількох слів («ne mog») — послідовність слів
  const parts = s.split(' ');
  for (let i = 0; i + parts.length <= words.length; i++) {
    // усі слова, крім останнього, — цілі; останнє — початок слова (або ціле, якщо «=»)
    const ok = parts.every((p, j) => (j === parts.length - 1 && !exact ? words[i + j].startsWith(p) : words[i + j] === p));
    if (ok) return true;
  }
  return false;
}

/** Чи є в тексті пункт: збігся хоч один ключ (усі його основи). */
export function pointDone(words: readonly string[], point: WritingPoint, lang: WritingLang): boolean {
  return point.keys.some((key) => key.every((stem) => stemMatches(words, stem, lang)));
}

/** Скільки слів у тексті, як рахує людина: «10.30» і «e-mail» — по одному, тире — не слово. */
export function countWords(text: string): number {
  return text.split(/\s+/).filter((w) => /[\p{L}\p{N}]/u.test(w)).length;
}

/** Підпис лічильника під полем довгого тексту. */
export function wordCountLabel(long: Pick<LongText, 'minWords' | 'maxWords'>, count: number): string {
  const words = countUk(count, ['слово', 'слова', 'слів']);
  if (count < long.minWords) return `${words} з ${long.minWords}`;
  if (count <= long.maxWords) return `${words} — достатньо`;
  return `${words} — більше за ${long.maxWords}, спробуйте скоротити`;
}

/** Справжні слова без діакритик, які легко сплутати з іншими («vas» і «vaš»): їх не виправляємо. */
const REAL_WITHOUT_MARKS: ReadonlySet<string> = new Set(['nas', 'vas', 'sto', 'zao', 'reci', 'posto', 'suma']);

export interface DiacriticHint {
  written: string;
  correct: string;
}

/**
 * «doci → doći»: слова відповіді без діакритик, які є в підказках чи зразках з діакритиками.
 * Лише для хорватської відповіді; до 5 підказок, без повторів.
 */
export function diacriticHints(text: string, vocabulary: readonly string[]): DiacriticHint[] {
  const known = new Map<string, string>();
  for (const phrase of vocabulary) {
    for (const w of phrase.toLowerCase().split(/[^\p{L}]+/u)) {
      if (w && /[čćđšž]/.test(w)) known.set(normalizeCroatian(w), w);
    }
  }
  const out: DiacriticHint[] = [];
  const seen = new Set<string>();
  for (const raw of text.split(/[^\p{L}]+/u)) {
    const w = raw.toLowerCase();
    if (!w || seen.has(w) || REAL_WITHOUT_MARKS.has(w)) continue;
    seen.add(w);
    const correct = known.get(normalizeCroatian(w));
    if (correct && correct !== w) out.push({ written: raw, correct });
    if (out.length >= 5) break;
  }
  return out;
}

export interface WritingCheck {
  points: Array<{ ua: string; done: boolean }>;
  done: number;
  total: number;
  /** Слів у відповіді; для довгого тексту має бути не менше minWords */
  words: number;
  enoughWords: boolean;
  /** Усі пункти є (і досить слів) — вправу зараховано */
  correct: boolean;
  diacritics: DiacriticHint[];
  /** Майже порожньо — просимо дописати, не оцінюємо */
  tooShort: boolean;
}

/* ---------- Вигляд переказу (рішення власника 2026-12-08): переписка, пункти після спроби, початок речення ---------- */

/** Переказ хорватського тексту українською: «головне» — це і є відповідь, тож до спроби його не показуємо. */
export function pointsHiddenUntilCheck(task: Pick<WritingTask, 'type' | 'direction'>): boolean {
  return task.type === 'mediation' && task.direction === 'hr_ua';
}

/** Короткий заголовок переказу замість довгої інструкції з бази; для «Напишіть повідомлення» — null (лишається ситуація). */
export function mediationHeading(task: Pick<WritingTask, 'type' | 'direction'>): string | null {
  if (task.type !== 'mediation') return null;
  return task.direction === 'hr_ua' ? 'Поясніть українською' : 'Скажіть хорватською';
}

/** Початок відповіді в полі (переказ hr → ua): людина лише продовжує речення. Перевірку не зачіпає. */
export const DEFAULT_STARTER = 'Там написано, що ';

export function answerStarter(task: Pick<WritingTask, 'type' | 'direction' | 'starter_ua'>): string {
  if (!pointsHiddenUntilCheck(task)) return '';
  return task.starter_ua?.trim() ? task.starter_ua.trim() + ' ' : DEFAULT_STARTER;
}

/** «Передайте 2 думки»: 1 думку, 2–4 думки, 5+ думок. */
export function pointsCountLabel(n: number): string {
  const d10 = n % 10;
  const d100 = n % 100;
  const word = d10 === 1 && d100 !== 11 ? 'думку' : d10 >= 2 && d10 <= 4 && (d100 < 12 || d100 > 14) ? 'думки' : 'думок';
  return `Передайте ${n} ${word}`;
}

/** Відповідь друга після перевірки переказу hr → ua (без роду: друг у даних — і він, і вона). */
export function friendReply(check: Pick<WritingCheck, 'correct'>): string {
  return check.correct ? 'Ясно, дякую!' : 'А що ще там написано?';
}

/** Текст без початку речення, який підставив застосунок (щоб «Там написано, що» не рахувалося відповіддю). */
export function withoutStarter(task: Pick<WritingTask, 'type' | 'direction' | 'starter_ua'>, text: string): string {
  const starter = answerStarter(task).trim();
  if (!starter) return text;
  const t = text.trimStart();
  return t.toLowerCase().startsWith(starter.toLowerCase()) ? t.slice(starter.length) : text;
}

/** Перевірка відповіді без AI. */
export function checkWriting(task: WritingTask, text: string): WritingCheck {
  const lang = answerLang(task);
  const words = wordsOf(withoutStarter(task, text), lang);
  const tooShort = words.length < 2;
  const points = task.points.map((p) => ({ ua: p.ua, done: !tooShort && pointDone(words, p, lang) }));
  const done = points.filter((p) => p.done).length;
  const count = countWords(text);
  const enoughWords = !task.long || count >= task.long.minWords;
  return {
    points,
    done,
    total: points.length,
    words: count,
    enoughWords,
    correct: !tooShort && enoughWords && done === points.length,
    diacritics: lang === 'hr' ? diacriticHints(text, [...task.hints, ...task.models]) : [],
    tooShort,
  };
}

/** Межа довжини відповіді, знаків. У базі: writing_attempts.text ≤ 1500 (M37), mediation_attempts.text ≤ 1000. */
export const MAX_ANSWER = 1000;
export const MAX_LONG_ANSWER = 1500;

export function maxAnswer(task: Pick<WritingTask, 'long'>): number {
  return task.long ? MAX_LONG_ANSWER : MAX_ANSWER;
}

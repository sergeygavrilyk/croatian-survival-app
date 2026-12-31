/**
 * Перевірка вправ до запису в SQL — тим самим кодом, що й на екрані уроку. Застосунок некоректну вправу мовчки
 * пропускає, а неповну показує без підсвічування чи порядку слів; тут кожен такий випадок — помилка.
 * Викликає генератор уроків через scripts/dev/check_exercises.mts; сторінки цей файл не імпортують. Тести — content-check.test.ts.
 */
import { CHANGE_FORM_TYPE, checkForm, parseFormTask } from './change-form.ts';
import { exerciseReady } from './exercise-ready.ts';
import { checkFix, FIX_ERROR_TYPE, parseFixTask } from './fix-error.ts';
import { checkStep, LETTER_TYPE, letterText, MAX_LETTER, parseLetterTask } from './letter.ts';
import { checkShortAnswer, estimateSeconds, LISTENING_TYPE, parseListeningTask, type ListeningTask } from './listening.ts';
import { sameTiles, sentenceOrders } from './sentence.ts';
import { answerLang, checkWriting, isWritingType, parseWritingTask } from './writing.ts';

export interface CheckedExercise {
  exercise_type: string;
  question_text: string;
  correct_answer: string;
  options?: unknown;
  task?: unknown;
  /** Відповіді для перевірки (у базу не йдуть): лист — AnswerSet на крок, довге слухання — на запитання (вибір — null) */
  answers?: unknown;
}

export interface AnswerSet {
  /** Природні відповіді, які мають бути зараховані */
  good: string[];
  /** Відповіді без головного: [текст, чого бракує]; у слуханні — [неправильна відповідь] */
  gaps: string[][];
}

/** Скільки різних природних відповідей має прийняти крок листа, крім зразка. */
export const LETTER_MIN_GOOD = 5;
/** Коротка відповідь своїми словами в довгому слуханні. */
export const LISTENING_MIN_GOOD = 3;
/** Довгий запис — 1–2 хвилини (оцінка estimateSeconds). */
export const LONG_SECONDS = { min: 60, max: 120 } as const;

const CYRILLIC = /[Ѐ-ӿ]/;
/** «bila sam», «sam čekala» / «bio sam», «sam čekao»: чоловіча форма має перед -o голосну, прислівники (dugo, kako) — ні. */
const FEMININE = /\p{L}la\s+(?:sam|bih)(?!\p{L})|(?<!\p{L})(?:sam|nisam|bih)\s+(?:\p{L}+\s+)?\p{L}+la(?!\p{L})/iu;
const MASCULINE = /[aeiu]o\s+(?:sam|bih)(?!\p{L})|(?<!\p{L})(?:sam|nisam|bih)\s+(?:\p{L}+\s+)?\p{L}*[aeiu]o(?!\p{L})/iu;

const list = (v: unknown): unknown[] => (Array.isArray(v) ? v : []);
const texts = (v: unknown): string[] => list(v).filter((x): x is string => typeof x === 'string' && x.trim() !== '');

function answerSet(raw: unknown): AnswerSet {
  const r = (raw && typeof raw === 'object' ? raw : {}) as Record<string, unknown>;
  return { good: texts(r.good), gaps: list(r.gaps).map(texts).filter((g) => g.length > 0) };
}

const distinct = (answers: readonly string[]): number =>
  new Set(answers.map((a) => a.toLowerCase().replace(/[^\p{L}\p{N}]+/gu, ' ').trim())).size;

function fixProblems(e: CheckedExercise): string[] {
  const task = parseFixTask(e.question_text, e.correct_answer, e.task);
  if (!task) return ['різниця між реченнями — рівно одне слово (правильно — 1–2 слова), пояснення — обов’язкове, хорватське — без кирилиці'];
  const out: string[] = [];
  for (const s of [e.question_text, e.correct_answer]) {
    if (!/^[„"«]?\p{Lu}.*[.!?]["”»]?$/u.test(s) || /\s{2}/.test(s) || s !== s.trim()) out.push(`речення з великої літери й зі знаком у кінці, без зайвих пробілів: «${s}»`);
  }
  if (!CYRILLIC.test(task.why_ua) || !/«[^«»]*\p{Script=Latin}[^«»]*»/u.test(task.why_ua)) out.push('пояснення — українською, хорватське слово — в «лапках»');
  if (checkFix(task, task.wrong) !== 'wrong') out.push(`хибне слово «${task.wrong}» зараховується як правильне`);
  for (const a of task.accept) {
    if (CYRILLIC.test(a)) out.push(`accept «${a}» — кирилиця`);
    if (checkFix({ ...task, accept: [] }, a) !== 'wrong') out.push(`accept «${a}» зайвий: зараховується й так`);
  }
  return out;
}

function formProblems(e: CheckedExercise): string[] {
  const task = parseFormTask(e.question_text, e.correct_answer, e.task);
  if (!task) return ['речення з одним пропуском «___», словникова форма (інша, ніж відповідь), переклад і правило; хорватське — без кирилиці'];
  const out: string[] = [];
  if (!/^[„"«]?\p{Lu}.*[.!?]["”»]?$/u.test(task.sentence) || /\s{2}/.test(task.sentence)) {
    out.push(`речення з великої літери й зі знаком у кінці, без зайвих пробілів: «${task.sentence}»`);
  }
  if (!/^[«„]?[Ѐ-ӿ].*[.!?][»“]?$/u.test(task.ua) || /\p{Script=Latin}/u.test(task.ua)) out.push(`переклад — ціле речення українською: «${task.ua}»`);
  if (!CYRILLIC.test(task.rule_ua) || !/«[^«»]*\p{Script=Latin}[^«»]*»/u.test(task.rule_ua)) out.push('правило — українською, хорватське — в «лапках»');
  if (new RegExp(`(?<!\\p{L})${task.right}(?!\\p{L})`, 'iu').test(task.rule_ua)) out.push(`правило видає відповідь «${task.right}» (його показує «Підказка»)`);
  if (checkForm(task, task.base) !== 'wrong') out.push(`словникова форма «${task.base}» зараховується як правильна`);
  for (const a of task.accept) {
    if (CYRILLIC.test(a)) out.push(`accept «${a}» — кирилиця`);
    if (checkForm({ ...task, accept: [] }, a) !== 'wrong') out.push(`accept «${a}» зайвий: зараховується й так`);
  }
  return out;
}

function letterProblems(e: CheckedExercise): string[] {
  const task = parseLetterTask(e.task);
  if (!task) return ['лист: 3–8 кроків, у кожному — назва, запитання, пункти з ключами й зразок хорватською; порада — з текстом і ключами'];
  const out: string[] = [];
  const total = letterText(task.steps.map((s) => s.example)).length;
  if (total > MAX_LETTER) out.push(`увесь лист зі зразків — ${total} знаків (до ${MAX_LETTER})`);
  const sets = list(e.answers).map(answerSet);
  if (sets.length !== task.steps.length) out.push(`відповіді для перевірки: кроків ${sets.length} з ${task.steps.length}`);
  task.steps.forEach((step, i) => {
    const at = `крок ${i + 1}`;
    const missing = (a: string) => checkStep(step, a).points.filter((p) => !p.done).map((p) => p.ua);
    if (missing(step.example).length) out.push(`${at}: зразок не має «${missing(step.example).join('», «')}»`);
    for (const s of [...step.starters, ...step.hints]) if (CYRILLIC.test(s)) out.push(`${at}: кирилиця в підказці «${s}»`);
    for (const p of step.points) if (!p.tip_ua) out.push(`${at}: пункт «${p.ua}» без підказки, що дописати`);
    const { good, gaps } = sets[i] ?? { good: [], gaps: [] };
    if (distinct([...good, step.example]) - 1 < LETTER_MIN_GOOD) {
      out.push(`${at}: потрібно щонайменше ${LETTER_MIN_GOOD} різних природних відповідей, крім зразка`);
    }
    for (const a of good) {
      if (CYRILLIC.test(a)) out.push(`${at}: кирилиця у відповіді «${a}»`);
      if (missing(a).length) out.push(`${at}: правильну відповідь «${a}» не зараховано — бракує «${missing(a).join('», «')}»`);
    }
    const [she, he] = [good.some((a) => FEMININE.test(a)), good.some((a) => MASCULINE.test(a))];
    if (she !== he) out.push(`${at}: відповіді лише від ${she ? 'жінки' : 'чоловіка'} — додайте й від ${she ? 'чоловіка' : 'жінки'}`);
    for (const [a, gap] of gaps) {
      const got = missing(a);
      if (got.length !== 1 || got[0] !== gap) out.push(`${at}: у «${a}» має бракувати «${gap ?? '—'}», а бракує «${got.join('», «') || 'нічого'}»`);
    }
    for (const p of step.points) {
      if (!gaps.some(([, gap]) => gap === p.ua)) out.push(`${at}: немає відповіді, де бракує «${p.ua}»`);
      if (p.advice && !good.some((a) => checkStep(step, a).points.some((c) => c.ua === p.ua && c.advice_ua))) {
        out.push(`${at}: порада до «${p.ua}» не з’являється в жодній відповіді`);
      }
    }
  });
  return out;
}

function longListeningProblems(task: ListeningTask, answers: unknown): string[] {
  const out: string[] = [];
  const seconds = estimateSeconds(task.script);
  if (seconds < LONG_SECONDS.min || seconds > LONG_SECONDS.max) out.push(`запис ≈ ${seconds} с (має бути ${LONG_SECONDS.min}–${LONG_SECONDS.max})`);
  if (task.kind === 'dialogue' || task.script.some((l) => l.speaker)) out.push('довгий запис говорить одна людина: не dialogue і без speaker');
  const own = task.questions.filter((q) => q.kind === 'short');
  if (own.length !== 2) out.push(`запитань своїми словами ${own.length} (має бути 2 з 4)`);
  const sets = list(answers).map(answerSet);
  task.questions.forEach((q, i) => {
    const at = `запитання ${i + 1}`;
    if (!q.answer_hr) out.push(`${at}: answer_hr немає в названій репліці — відповідь не підсвітиться`);
    if (q.kind !== 'short') return;
    if (!q.keys) out.push(`${at}: немає ключів для відповіді своїми словами`);
    const { good, gaps } = sets[i] ?? { good: [], gaps: [] };
    if (distinct(good) < LISTENING_MIN_GOOD || !good.some((a) => CYRILLIC.test(a)) || good.every((a) => CYRILLIC.test(a))) {
      out.push(`${at}: потрібно щонайменше ${LISTENING_MIN_GOOD} різних правильних відповідей, хорватською й українською`);
    }
    for (const a of good) if (!checkShortAnswer(a, q)) out.push(`${at}: правильну відповідь «${a}» не зараховано`);
    if (gaps.length === 0) out.push(`${at}: немає неправильної відповіді для перевірки`);
    for (const [a] of gaps) if (checkShortAnswer(a, q)) out.push(`${at}: неправильну відповідь «${a}» зараховано`);
  });
  return out;
}

function listeningProblems(e: CheckedExercise): string[] {
  const task = parseListeningTask(e.task);
  if (!task) return ['слухання: вид, ситуація, репліки до 180 знаків з перекладом, запитання; довге — 8–12 реплік і 4 запитання'];
  const out = task.questions.flatMap((q, i) => (q.answer_turn === undefined ? [`запитання ${i + 1}: answer_turn поза записом`] : []));
  return task.long ? [...out, ...longListeningProblems(task, e.answers)] : out;
}

function writingProblems(e: CheckedExercise): string[] {
  const task = parseWritingTask(e.exercise_type, e.task);
  if (!task) return ['письмо чи переказ: ситуація, пункти з ключами, зразок; у переказі — напрям і текст'];
  const lang = answerLang(task);
  const out: string[] = [];
  for (const m of task.models) {
    if (CYRILLIC.test(m) !== (lang === 'ua')) out.push(`зразок не тією мовою: «${m}»`);
    const missing = checkWriting(task, m).points.filter((p) => !p.done).map((p) => p.ua);
    if (missing.length) out.push(`зразок «${m}» не має «${missing.join('», «')}»`);
  }
  if (task.points.length > 5) out.push(`пунктів ${task.points.length} (до 5)`);
  if (checkWriting(task, lang === 'hr' ? 'Da, ne.' : 'Так, ні.').correct) out.push('порожню відповідь зараховано');
  for (const h of task.hints) if (CYRILLIC.test(h)) out.push(`кирилиця в підказці «${h}»`);
  if (task.source_hr && CYRILLIC.test(task.source_hr)) out.push('текст для переказу — кирилиця в хорватському');
  return out;
}

function sentenceProblems(e: CheckedExercise): string[] {
  const t = (e.task && typeof e.task === 'object' ? e.task : {}) as { tiles?: unknown; orders?: unknown };
  const out: string[] = [];
  if (!sameTiles(texts(t.tiles).join(' '), e.correct_answer)) out.push(`плитки — не слова відповіді «${e.correct_answer}»`);
  if (sentenceOrders(e.correct_answer, t.orders).length !== list(t.orders).length + 1) out.push('інший порядок: інші слова або повтор');
  return out;
}

/** Що не так із вправою; порожньо — застосунок покаже й оцінить її саме так, як задумано. */
export function exerciseProblems(e: CheckedExercise): string[] {
  if (e.exercise_type === FIX_ERROR_TYPE) return fixProblems(e);
  if (e.exercise_type === CHANGE_FORM_TYPE) return formProblems(e);
  if (e.exercise_type === LETTER_TYPE) return letterProblems(e);
  if (e.exercise_type === LISTENING_TYPE) return listeningProblems(e);
  if (isWritingType(e.exercise_type)) return writingProblems(e);
  if (e.exercise_type === 'sentence_builder') return sentenceProblems(e);
  if (e.exercise_type === 'multiple_choice' || e.exercise_type === 'fill_in_the_blank') {
    const options = texts(e.options);
    const ok = options.length === 4 && new Set(options).size === 4 && options.includes(e.correct_answer);
    return ok ? [] : ['потрібно 4 різні варіанти, серед них — правильний'];
  }
  return exerciseReady(e) ? [] : ['застосунок пропустить цю вправу'];
}

/**
 * Слова уроку порціями: до 7 слів на екрані → 4 запитання «Що означає?». Чиста логіка; тести — word-portions.test.ts.
 *
 * Навіщо: у списку на 20–25 слів людина нічого не пригадує, а вправи прямо питають лише частину слів. Тому спершу
 * питаємо слова, яких у вправах немає, а з другої порції одне запитання — про слово з попередніх (пауза між
 * показом і пригадуванням допомагає більше, ніж сам розмір порції).
 *
 * Екрани етапу «Слова» (LessonPlace.scene): парний — список порції, непарний — запитання до неї.
 */
import type { LessonWord } from './lesson-content.ts';
import { isLevelAtMost } from './levels.ts';
import { shuffled } from './random.ts';

export const PORTION_SIZE = 7;
export const PORTION_QUESTIONS = 4;
const PORTION_OPTIONS = 4;

/** До цього рівня слова йдуть порціями; вище — одним списком. Новий рівень: спершу доповнити SYNONYM_GROUPS. */
const PORTIONS_UP_TO = 'A2';

type Word = Pick<LessonWord, 'id' | 'hr_text' | 'ua_translation'>;

/** Порції майже однакові: 25 → 7, 6, 6, 6 (а не 7, 7, 7, 4). Порядок слів — як в уроці. */
export function splitPortions<T>(words: readonly T[], size = PORTION_SIZE): T[][] {
  const count = Math.ceil(words.length / size);
  const out: T[][] = [];
  let from = 0;
  for (let i = 0; i < count; i++) {
    const length = Math.ceil((words.length - from) / (count - i));
    out.push(words.slice(from, from + length));
    from += length;
  }
  return out;
}

/** Порції уроку; порожньо — слова одним списком (інший рівень або слів небагато). */
export function lessonPortions<T>(level: string | null | undefined, words: readonly T[]): T[][] {
  return isLevelAtMost(level, PORTIONS_UP_TO) && words.length > PORTION_SIZE ? splitPortions(words) : [];
}

/** Скільки екранів на етапі «Слова». */
export const wordScreens = (portions: readonly unknown[]): number => Math.max(portions.length * 2, 1);
export const portionOf = (scene: number): number => Math.floor(scene / 2);
export const isPortionCheck = (scene: number): boolean => scene % 2 === 1;

// ---------------------------------------------------------------- схожі слова
/** Слова, які нічого не кажуть про значення: через них різні переклади здавалися б схожими */
const STOP = new Set(['але', 'або', 'для', 'від', 'під', 'над', 'при', 'про', 'без', 'його', 'мені', 'мене', 'тебе', 'вас', 'вам', 'ваш', 'ваша', 'мій', 'моя', 'кому', 'чого', 'бути']);

/**
 * Синоніми з уроків A0–A2, яких не видно за коренем (перші 5 літер): обидва варіанти були б правильними. Зайва пара
 * нічого не псує — ці слова лише не стоять поруч у варіантах, тому в групах є й просто дуже близькі слова.
 */
export const SYNONYM_GROUPS: readonly string[] = [
  'мати мама', 'батьк тато', 'поруч біля близь околи', 'знижк зниже', 'гарни краси', 'будів будин', 'знерв схвил знепо стурб турбу заваж',
  // час і частота
  'інкол іноді часу колис тоді часи', 'регул пості завжд', 'кожен щодня щораз', 'відкл перен заоща ощадн',
  // рух і дорога
  'рушит вируш відїж йти піти', 'вийти виход спуск', 'встав встат', 'вихід виїзд зїзд повор', 'зіткн наїха вдари дтп аварі', 'затор затри',
  'поїзд екску прогу подор', 'колія рейки заліз', 'прист порт', 'прока оренд', 'валіз багаж',
  // дім і речі
  'прибр приби чисти', 'зібра монту встан склас склад', 'стела полиц', 'піч камін', 'радіа обігр', 'екран моніт диспл', 'папка реєст',
  'конте бак', 'сорту відок', 'вазон росли квіти', 'намис ланцю', 'капат текти', 'затяг закрі', 'пошко неспр брако дефек зіпсу зіпсо функц розби',
  'закли зачин', 'змія гадюк',
  // люди, розмова, почуття
  'начал керів дирек шеф', 'нарад зустр збори', 'співб розмо бесід', 'надіс відпр надси перес', 'зверн звяза обізв озвис пиши',
  'щиро щирі щирий чесни поваг серде', 'думка ідея точка', 'балак комун', 'впора раду', 'образ скрив', 'вибач проба переп', 'приві дружн вітаю',
  'харак вдача', 'вперт напол', 'напру стрес', 'розсл відпо ніжит насол заспо', 'повед етике', 'приго припр', 'хлопе хлопч', 'обоє обидв двоє',
  'єдніс гармо', 'предс симво', 'немов новон',
  // здоров'я
  'симпт скарг рекла оголо', 'амбул кабін', 'запам непри', 'озноб тремт', 'лікув терап вилік одужа', 'захво засту', 'травм рана поран',
  'обсте огляд медог', 'щепле вакци', 'натще їжею', 'нудит поган', 'забру сміти',
  // навчання й робота
  'занят лекці урок', 'тест іспит екзам', 'навич квалі', 'попер колиш', 'викон завер закін', 'перек фах довес', 'доказ аргум', 'додат допов',
  'серти свідо довід посві засві дозві', 'засну створ виник', 'винах відкр', 'славе відом', 'висту виста конце', 'публі гляда', 'карна маска',
  // гроші й решта
  'коміс плата', 'відсо проце', 'забор борг', 'дохід прибу', 'вигід дешев недор', 'самий схожи однак подіб', 'довго витри зносо',
  'замов покуп', 'стежи відст', 'благо гуман', 'бензи палив дизел', 'покри зона сигна сирен триво', 'парол код', 'голос автов', 'ціль мета', 'новор новог',
  'суп бульй', 'елега вишук', 'справ наспр', 'чарів чари', 'злий зло', 'життє життя', 'рівни рівно', 'лягти лягат', 'умови разі якщо', 'хоча попри',
  'посер особл', 'відхи відмо', 'зникн існує', 'навко прибл', 'страш пробл', 
];
const SYNONYMS = new Map(SYNONYM_GROUPS.flatMap((group) => group.split(' ').map((r) => [r, group] as const)));

/** Префікс дієслова: «пекти — спекти», «прибирати — забирати» поруч плутають */
const VERB_PREFIX = /^(?:роз|пере|при|про|під|від|за|на|по|до|ви|об|зі|з|с|у|в|о)(?=\p{L}{2,}ти(?:ся)?$)/u;

const root = (word: string): string => SYNONYMS.get(word.slice(0, 5)) ?? word.slice(0, 5);

const roots = (text: string): Set<string> =>
  new Set(
    text
      .toLowerCase()
      .replace(/\([^()]*\)/g, ' ')
      .replace(/[’']/g, '')
      .replace(/(\p{L}+)-небудь|будь-(\p{L}+)/gu, '$1$2сь') // хто-небудь, будь-хто → хтось
      .split(/[^\p{L}]+/u)
      .filter((w) => w.length >= 3 && !STOP.has(w))
      .flatMap((w) => [root(w), root(w.replace(VERB_PREFIX, ''))]),
  );

const overlap = (a: Set<string>, b: Set<string>): boolean => [...a].some((x) => b.has(x));

const bare = (text: string): string => text.toLowerCase().replace(/\([^()]*\)/g, ' ').replace(/[^\p{L}]+/gu, ' ').trim();

/** Переклади схожі («щиро дякую» і «дуже дякую»): поруч у варіантах обидва були б правильними. */
export function similarMeaning(a: Word, b: Word): boolean {
  return bare(a.ua_translation) === bare(b.ua_translation) || overlap(roots(a.ua_translation), roots(b.ua_translation));
}

const similarForm = (a: Word, b: Word): boolean => overlap(roots(a.hr_text), roots(b.hr_text));

// ---------------------------------------------------------------- запитання
export interface PortionHistory {
  /** Слова, про які вправи уроку питають самі (exercises.lexeme_id) */
  inExercises: ReadonlySet<string>;
  /** Слова, про які вже питали після порцій */
  asked: ReadonlySet<string>;
  /** …і людина помилилася */
  missed: ReadonlySet<string>;
}

/** Запитання — звичайна вправа «Оберіть» (LessonExercise): той самий вигляд, клавіші й відгук. */
export interface PortionQuestion {
  id: string;
  exercise_type: 'multiple_choice';
  question_text: string;
  correct_answer: string;
  options: string[];
  lexeme_id: string;
}

function questionFor(word: Word, seen: readonly Word[], later: readonly Word[], random: () => number): PortionQuestion | null {
  if (!word.hr_text.trim() || !word.ua_translation.trim() || /[«»]/.test(word.hr_text)) return null;
  const wrong: Word[] = [];
  const take = (pool: readonly Word[], fits: (w: Word) => boolean) => {
    for (const w of shuffled(pool, random)) {
      if (wrong.length === PORTION_OPTIONS - 1) return;
      if (w.id === word.id || !w.ua_translation.trim() || !fits(w) || similarMeaning(w, word) || wrong.some((x) => similarMeaning(x, w))) continue;
      wrong.push(w);
    }
  };
  take(seen, (w) => !similarForm(w, word));
  take(seen, () => true);
  take(later, () => true); // у порції самі схожі слова — беремо з наступних
  if (wrong.length < 2) return null;
  return {
    id: `word-${word.id}`,
    exercise_type: 'multiple_choice',
    question_text: `Що означає «${word.hr_text}»?`,
    correct_answer: word.ua_translation,
    options: shuffled([word, ...wrong], random).map((w) => w.ua_translation),
    lexeme_id: word.id,
  };
}

/**
 * 4 запитання після порції `index`: слова цієї порції, спершу ті, яких немає у вправах уроку; з другої порції одне —
 * про попередні: спершу там, де людина помилилася, далі — про яке ще не питали.
 */
export function portionQuestions(portions: readonly (readonly Word[])[], index: number, history: PortionHistory, random: () => number): PortionQuestion[] {
  const current = portions[index] ?? [];
  const before = portions.slice(0, index).flat();
  const later = portions.slice(index + 1).flat();
  const seen = [...before, ...current];
  const { inExercises, asked, missed } = history;
  const rank = (w: Word) => (missed.has(w.id) ? 0 : asked.has(w.id) ? 3 : inExercises.has(w.id) ? 2 : 1);
  const pick = (pool: readonly Word[], count: number): PortionQuestion[] => {
    const out: PortionQuestion[] = [];
    for (const w of shuffled(pool, random).sort((a, b) => rank(a) - rank(b))) {
      if (out.length === count) break;
      const q = questionFor(w, seen, later, random);
      if (q) out.push(q);
    }
    return out;
  };
  const old = pick(before, 1);
  return shuffled([...pick(current, PORTION_QUESTIONS - old.length), ...old], random);
}

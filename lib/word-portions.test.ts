import { test } from 'node:test';
import assert from 'node:assert/strict';
import { seededRandom } from './random.ts';
import {
  isPortionCheck, lessonPortions, PORTION_QUESTIONS, PORTION_SIZE, portionOf, portionQuestions, similarMeaning, splitPortions, SYNONYM_GROUPS, wordScreens,
  type PortionHistory,
} from './word-portions.ts';

const word = (hr: string, ua: string) => ({ id: hr, hr_text: hr, ua_translation: ua });
// Урок 1: багато схожих перекладів — найважчий випадок для варіантів
const WORDS = [
  word('bok', 'привіт / бувай'), word('zdravo', 'привіт (у Хорватії частіше кажуть «bok»)'), word('dobro došli', 'ласкаво просимо'),
  word('hvala', 'Дякую.'), word('hvala lijepa', 'щиро дякую'), word('puno hvala', 'дуже дякую'), word('molim', 'Прошу / Будь ласка / Що (ви сказали)?'),
  word('nema na čemu', 'нема за що'), word('kako si', 'як ти?; як справи? (до друга)'), word('kako ste', 'як ви?; як справи? (ввічливо)'),
  word('dobro', 'добре'), word('odlično', 'відмінно'), word('super', 'супер'), word('loše', 'погано'), word('umoran', 'втомлений'),
  word('da', 'так / що'), word('ne', 'ні'), word('žao mi je', 'мені шкода'), word('puno', 'багато'), word('tako', 'так, таким чином'),
];
const none: PortionHistory = { inExercises: new Set(), asked: new Set(), missed: new Set() };

test('порції: до 7 слів, майже однакові, порядок уроку збережено, жодне слово не губиться', () => {
  assert.deepEqual([12, 20, 22, 25, 8].map((n) => splitPortions(Array.from({ length: n }, (_, i) => i)).map((p) => p.length)), [
    [6, 6], [7, 7, 6], [6, 6, 5, 5], [7, 6, 6, 6], [4, 4],
  ]);
  for (let n = 1; n <= 40; n++) {
    const all = Array.from({ length: n }, (_, i) => i);
    const portions = splitPortions(all);
    assert.deepEqual(portions.flat(), all);
    assert.ok(portions.every((p) => p.length > 0 && p.length <= PORTION_SIZE));
  }
});

test('порції — A0, A1, A2 і лише коли слів більше, ніж уміщує один екран', () => {
  for (const level of ['A0', 'A1', 'A2']) assert.equal(lessonPortions(level, WORDS).length, 3);
  assert.deepEqual(lessonPortions('A0', WORDS.slice(0, 7)), []);
  for (const level of ['B1', null, undefined]) assert.deepEqual(lessonPortions(level, WORDS), []);
  assert.equal(wordScreens([]), 1);
  assert.equal(wordScreens([1, 2, 3]), 6);
  assert.deepEqual([0, 1, 2, 5].map((s) => [portionOf(s), isPortionCheck(s)]), [[0, false], [0, true], [1, false], [2, true]]);
});

test('запитання: 4 після кожної порції, з другої — рівно одне про попередні слова', () => {
  const portions = splitPortions(WORDS);
  for (let seed = 0; seed < 100; seed++) {
    portions.forEach((portion, i) => {
      const q = portionQuestions(portions, i, none, seededRandom(`${seed}:${i}`));
      const ids = new Set(portion.map((w) => w.id));
      assert.equal(q.length, PORTION_QUESTIONS);
      assert.equal(new Set(q.map((x) => x.lexeme_id)).size, PORTION_QUESTIONS, 'слова не повторюються');
      assert.equal(q.filter((x) => !ids.has(x.lexeme_id)).length, i === 0 ? 0 : 1);
    });
  }
});

test('запитання: правильна відповідь серед варіантів, схожих перекладів поруч немає', () => {
  const portions = splitPortions(WORDS);
  const byUa = new Map(WORDS.map((w) => [w.ua_translation, w]));
  for (let seed = 0; seed < 200; seed++) {
    portions.forEach((_, i) => {
      for (const q of portionQuestions(portions, i, none, seededRandom(`v${seed}:${i}`))) {
        assert.equal(q.options.length, 4);
        assert.ok(q.options.includes(q.correct_answer));
        assert.match(q.question_text, /^Що означає «[^«»]+»\?$/);
        const words = q.options.map((o) => byUa.get(o)!);
        words.forEach((a, x) => words.forEach((b, y) => x < y && assert.ok(!similarMeaning(a, b), `${a.hr_text} і ${b.hr_text}`)));
      }
    });
  }
});

test('спершу питаємо слова, яких немає у вправах; далі — де помилилися', () => {
  const portions = splitPortions(WORDS);
  const inExercises = new Set(['bok', 'zdravo', 'hvala']);
  for (let seed = 0; seed < 50; seed++) {
    const first = portionQuestions(portions, 0, { ...none, inExercises }, seededRandom(`a${seed}`)).map((q) => q.lexeme_id);
    assert.deepEqual([...first].sort(), ['dobro došli', 'hvala lijepa', 'molim', 'puno hvala']);
    const second = portionQuestions(portions, 1, { inExercises, asked: new Set(first), missed: new Set(['molim']) }, seededRandom(`b${seed}`));
    assert.ok(second.some((q) => q.lexeme_id === 'molim'), 'помилка повертається з наступною порцією');
  }
});

test('схожі переклади: спільний корінь, однаковий переклад і синоніми', () => {
  const same = (a: string, b: string) => similarMeaning(word('a', a), word('b', b));
  assert.ok(same('щиро дякую', 'Дякую.'));
  assert.ok(same('мати', 'мама'));
  assert.ok(same('поруч із', 'біля, при; уздовж'));
  assert.ok(same("ім'я", 'ім’я'));
  assert.ok(!same('кава', 'чай'));
  assert.ok(!same('привіт (розмовне слово)', 'слово'), 'пояснення в дужках не рахуємо');
  for (const [a, b] of [
    ['помити', 'мити / прати'], ['спекти; засмажити', 'пекти; запікати'], ['запакувати', 'розпакувати'], ['хтось', 'хто-небудь'], ['будь-що', 'щось'],
    ['обшукати', 'шукати'], ['колія', 'рейки'], ['попередній', 'колишній'], ['лікування', 'терапія'], ['характер', 'вдача, натура'], ['за умови, що', 'у разі, якщо'],
  ]) assert.ok(same(a, b), `${a} — ${b}`);
  for (const [a, b] of [['хтось', 'ніхто'], ['куди', 'звідси'], ['дозволено', 'заборонено'], ['перевага', 'недолік; нестача'], ['увімкнути', 'зарядити; наповнити']])
    assert.ok(!same(a, b), `${a} — ${b}`);
  assert.ok(!same('чинний; дійсний', 'недійсний'), 'протилежне — не схоже');
});

test('групи синонімів: корінь — до 5 літер і лише в одній групі, інакше він не спрацює', () => {
  const all = SYNONYM_GROUPS.flatMap((g) => g.split(' '));
  assert.deepEqual(all.filter((r) => !/^\p{Ll}{3,5}$/u.test(r)), []);
  assert.deepEqual(all.filter((r, i) => all.indexOf(r) !== i), []);
});

test('слово без перекладу чи без варіантів не питаємо', () => {
  assert.deepEqual(portionQuestions([[word('a', ''), word('b', 'кава'), word('c', 'кава')]], 0, none, seededRandom('x')), []);
});

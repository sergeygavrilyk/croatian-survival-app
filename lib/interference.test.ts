import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  canPractiseAsSentence, categoryLabel, categoryWithItems, countByCategory, errorTypeFor, examplesFrom, groupByCategory, INTERFERENCE_CATEGORIES,
  isSpoken, lessonPitfalls, pickQuiz, quizOptions, quizQuestion, shortExplanation, spokenSample, typicalHref, upToLevel,
} from './interference.ts';

const seq = (...xs: number[]) => {
  let i = 0;
  return () => xs[i++ % xs.length];
};

test('12 категорій ТЗ з українськими назвами', () => {
  assert.equal(INTERFERENCE_CATEGORIES.length, 12);
  assert.equal(categoryLabel('false_friends'), 'Оманливі слова');
  assert.equal(categoryLabel('щось'), 'Інше');
});

test('вимова й наголос — окреме питання і без плиток', () => {
  assert.equal(isSpoken('stress'), true);
  assert.equal(quizQuestion('stress'), 'Як правильно вимовляти?');
  assert.equal(quizQuestion('cases'), 'Яке речення правильне?');
  assert.equal(canPractiseAsSentence({ category: 'pronunciation', correct_text: 'Hrvatska — «Хрватська»' }), false);
  assert.equal(canPractiseAsSentence({ category: 'cases', correct_text: 'Idem u školu.' }), true);
  assert.equal(canPractiseAsSentence({ category: 'cases', correct_text: 'Bobice.' }), false);
});

test('вимова: хорватське слово з підказки — для кнопки 🔊', () => {
  assert.equal(spokenSample({ category: 'pronunciation', correct_text: 'kuća — м’якше «ч» (між «ч» і «ть»)' }), 'kuća');
  assert.equal(spokenSample({ category: 'stress', correct_text: 'Ukrajina — «У́країна»' }), 'Ukrajina');
  assert.equal(spokenSample({ category: 'pronunciation', correct_text: 'grad — «ґрад» (як «ґанок»)' }), 'grad');
  // не підказка вимови, без « — » або кирилиця перед « — » — нічого не озвучуємо
  assert.equal(spokenSample({ category: 'cases', correct_text: 'Idem u školu — sutra.' }), '');
  assert.equal(spokenSample({ category: 'pronunciation', correct_text: 'Hrvatska' }), '');
  assert.equal(spokenSample({ category: 'pronunciation', correct_text: '«Хрватська» — Hrvatska' }), '');
  assert.equal(spokenSample({ category: 'pronunciation', correct_text: ' — «ц»' }), '');
});

test('тип особистої помилки за категорією', () => {
  assert.equal(errorTypeFor('word_order'), 'word_order');
  assert.equal(errorTypeFor('false_friends'), 'vocabulary');
  assert.equal(errorTypeFor('collocations'), 'vocabulary');
  assert.equal(errorTypeFor('stress'), 'pronunciation');
  assert.equal(errorTypeFor('gender'), 'grammar');
});

test('пояснення для «Моїх помилок» — не довше 300 символів', () => {
  const s = shortExplanation({ title_ua: 'Назва', explanation_ua: 'x'.repeat(400) });
  assert.equal(s.length, 300);
  assert.ok(s.endsWith('…'));
  assert.equal(shortExplanation({ title_ua: 'Рід', explanation_ua: 'Коротко.' }), 'Рід. Коротко.');
});

test('два варіанти: правильний і неправильний', () => {
  const opts = quizOptions({ incorrect_text: 'Idem u školi.', correct_text: 'Idem u školu.' }, seq(0.9));
  assert.equal(opts.length, 2);
  assert.equal(opts.filter((o) => o.correct).length, 1);
  assert.equal(opts.find((o) => o.correct)?.text, 'Idem u školu.');
});

test('рівень: A0 бачить лише A0, A1 — A0 і A1, невідомий — до A1', () => {
  const items = [{ cefr: 'A0' }, { cefr: 'A1' }, { cefr: 'A2' }];
  assert.equal(upToLevel(items, 'A0').length, 1);
  assert.equal(upToLevel(items, 'A1').length, 2);
  assert.equal(upToLevel(items, null).length, 2);
  assert.equal(upToLevel(items, 'B2').length, 3);
});

test('вправа: спершу нові помилки, потім уже знайомі; фільтр категорії', () => {
  const items = [
    { id: 'a', category: 'cases' }, { id: 'b', category: 'cases' }, { id: 'c', category: 'gender' }, { id: 'd', category: 'cases' },
  ];
  const quiz = pickQuiz(items, { exclude: new Set(['a']), size: 3, random: seq(0.1) });
  assert.equal(quiz.length, 3);
  assert.ok(!quiz.some((e) => e.id === 'a'));
  const onlyCases = pickQuiz(items, { category: 'cases', exclude: new Set(['a', 'b', 'd']), size: 5 });
  assert.deepEqual(onlyCases.map((e) => e.id).sort(), ['a', 'b', 'd']);
});

test('лічильник категорій — лише непорожні, у порядку ТЗ', () => {
  assert.deepEqual(countByCategory([{ category: 'gender' }, { category: 'cases' }, { category: 'gender' }]), [
    { category: 'cases', count: 1 },
    { category: 'gender', count: 2 },
  ]);
});

test('картки уроку: спершу слова, потім граматика, без повторів, не більше трьох', () => {
  const items = [
    { id: '1', code: 'UKR-HR-0001', grammar_topic_id: 'g1', lexeme_id: null },
    { id: '2', code: 'UKR-HR-0002', grammar_topic_id: 'g1', lexeme_id: 'w1' },
    { id: '3', code: 'UKR-HR-0003', grammar_topic_id: 'g2', lexeme_id: null },
    { id: '4', code: 'UKR-HR-0004', grammar_topic_id: 'g1', lexeme_id: null },
    { id: '5', code: 'UKR-HR-0005', grammar_topic_id: 'g1', lexeme_id: null },
  ];
  assert.deepEqual(lessonPitfalls(items, ['g1'], ['w1']).map((e) => e.id), ['2', '1', '4']);
  assert.deepEqual(lessonPitfalls(items, ['g9'], []).map((e) => e.id), []);
});

test('приклади з БД: лише пари hr / ua', () => {
  assert.deepEqual(examplesFrom([{ hr: 'Da.', ua: 'Так.' }, { hr: 1 }, null, 'x']), [{ hr: 'Da.', ua: 'Так.' }]);
  assert.deepEqual(examplesFrom(null), []);
});

test('categoryIcon: у кожної категорії свій емодзі, невідома — 💡', async () => {
  const { CATEGORY_ICON, INTERFERENCE_CATEGORIES, categoryIcon } = await import('./interference.ts');
  const icons = INTERFERENCE_CATEGORIES.map((c) => categoryIcon(c));
  assert.equal(new Set(icons).size, INTERFERENCE_CATEGORIES.length);
  assert.equal(Object.keys(CATEGORY_ICON).length, INTERFERENCE_CATEGORIES.length);
  assert.equal(categoryIcon('cases'), '🧩');
  assert.equal(categoryIcon('щось'), '💡');
  assert.equal(categoryIcon(null), '💡');
});

test('список за категоріями: порядок ТЗ, по 2 картки, решта — «Показати ще»', () => {
  const items = [...Array(5).fill('plural'), ...Array(3).fill('gender'), 'cases'].map((category: string, i) => ({ id: String(i), category }));
  const shape = (opts: Parameters<typeof groupByCategory>[1]) => groupByCategory(items, opts).map((g) => [g.category, g.total, g.items.length, g.hidden]);
  // три картки показуємо всі: одну не ховаємо
  assert.deepEqual(shape({}), [['cases', 1, 1, 0], ['gender', 3, 3, 0], ['plural', 5, 2, 3]]);
  assert.deepEqual(shape({ full: new Set(['plural']) }), [['cases', 1, 1, 0], ['gender', 3, 3, 0], ['plural', 5, 5, 0]]);
  assert.deepEqual(shape({ only: 'plural' }), [['plural', 5, 5, 0]]);
  assert.deepEqual(groupByCategory([], {}), []);
});

test('категорія в адресі: лише відома й непорожня', () => {
  const items = [{ category: 'gender' }];
  assert.equal(categoryWithItems(items, 'gender'), 'gender');
  assert.equal(categoryWithItems(items, 'cases'), null);
  assert.equal(categoryWithItems(items, 'x&y'), null);
  assert.equal(categoryWithItems(items, ['gender']), null);
  assert.equal(typicalHref('list', null), '/mistakes/typical');
  assert.equal(typicalHref('list', 'gender'), '/mistakes/typical?category=gender');
  assert.equal(typicalHref('quiz', 'gender'), '/mistakes/typical/quiz?category=gender');
});

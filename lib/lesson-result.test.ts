import { test } from 'node:test';
import assert from 'node:assert/strict';
import { EXERCISE_TYPES, answerCurrent, startPractice } from './lesson-flow.ts';
import { trainedInLesson } from './lesson-result.ts';

const ex = (id: string, exercise_type: string) => ({ id, exercise_type });

test('підсумок уроку: види вправ, лише з першої спроби, порожні види не показуємо', () => {
  const list = [ex('a', 'multiple_choice'), ex('b', 'type_answer'), ex('c', 'listening'), ex('d', 'write_message')];
  let s = startPractice(list.map((e) => e.id));
  s = answerCurrent(s, 'correct'); // a
  s = answerCurrent(s, 'wrong'); // b — повернеться
  s = answerCurrent(s, 'correct'); // c
  s = answerCurrent(s, 'correct', false); // d
  s = answerCurrent(s, 'correct'); // b — з другої спроби
  const rows = trainedInLesson(list, s);
  assert.deepEqual(rows.map((r) => [r.label, r.correct, r.total]), [['Слова', 1, 2], ['Слухання', 1, 1], ['Письмо й переказ', 1, 1]]);
  assert.equal(rows.reduce((n, r) => n + r.correct, 0), s.firstTry.length, 'сума рядків = «З першої спроби»');
});

test('підсумок уроку: усе говоріння пропустили — «пропущено», частину — рахунок', () => {
  const list = [ex('a', 'speaking'), ex('b', 'speaking')];
  assert.equal(trainedInLesson(list, { firstTry: [], skipped: ['a', 'b'] })[0].skipped, true);
  assert.equal(trainedInLesson(list, { firstTry: ['a'], skipped: ['b'] })[0].skipped, false);
});

test('підсумок уроку: кожен тип вправи належить рівно одному виду', () => {
  const rows = trainedInLesson(EXERCISE_TYPES.map((t) => ex(t, t)), { firstTry: [], skipped: [] });
  assert.equal(rows.reduce((n, r) => n + r.total, 0), EXERCISE_TYPES.length);
});

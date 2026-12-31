// Що йде в повторення саме (lib/base-review.ts). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { isBaseWord, optionalWordIds, reviewsBaseOnly } from './base-review.ts';

const words = [
  { id: 'krevet', base_level: 'A0' },
  { id: 'vješalica', base_level: null },
  { id: 'pokrivač' },
  { id: 'zrak', base_level: 'A1' },
];

test('Правило «лише база» діє тільки в модулі проби', () => {
  assert.equal(reviewsBaseOnly('A0', 7), true);
  for (const [level, order] of [['A0', 6], ['A1', 7], ['A0', null], [null, 7], ['', 7]] as const) assert.equal(reviewsBaseOnly(level, order), false, `${level}.${order}`);
});

test('Слово бази — цього рівня або нижчого; вищого рівня чи без бази — ні', () => {
  assert.equal(isBaseWord('A0', 'A0'), true);
  assert.equal(isBaseWord('A0', 'A1'), true);
  assert.equal(isBaseWord('A1', 'A0'), false);
  assert.equal(isBaseWord(null, 'A0'), false);
  assert.equal(isBaseWord('A0', null), false);
});

test('У модулі проби за вибором — усе, крім бази; в інших модулях — нічого', () => {
  assert.deepEqual(optionalWordIds(words, 'A0', 7), ['vješalica', 'pokrivač', 'zrak']);
  assert.deepEqual(optionalWordIds(words, 'A0', 8), []);
});

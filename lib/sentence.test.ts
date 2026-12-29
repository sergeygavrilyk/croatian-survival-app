import test from 'node:test';
import assert from 'node:assert/strict';
import { shuffledTiles } from './lesson-flow.ts';
import { seededRandom } from './random.ts';
import { matchSentence, parseSentenceTask, sentenceOrders } from './sentence.ts';

const zub = {
  correct_answer: 'Boli me zub.',
  options: ['zub.', 'Boli', 'me'],
  task: { tiles: ['boli', 'me', 'zub'], orders: ['Zub me boli.'] },
};

test('плитки без підказок і інші правильні порядки — із завдання вправи', () => {
  assert.deepEqual(parseSentenceTask(zub), { tiles: ['boli', 'me', 'zub'], answers: ['Boli me zub.', 'Zub me boli.'] });
});

test('немає завдання чи воно зіпсоване — як раніше: плитки з бази й один порядок', () => {
  const old = { tiles: zub.options, answers: ['Boli me zub.'] };
  for (const task of [undefined, null, 'x', [], {}, { tiles: [] }, { tiles: ['boli', 'zub'], orders: ['Zub me boli.'] }, { tiles: ['boli', 'te', 'zub'] }, { orders: ['Zub me boli.'] }])
    assert.deepEqual(parseSentenceTask({ ...zub, task }), old, JSON.stringify(task));
});

test('порядок з іншими словами, повтор і порожнє — не беруться', () => {
  assert.deepEqual(sentenceOrders('Sutra idem u Split.', ['U Split idem sutra.', 'Sutra idem u Zagreb.', 'sutra idem u split', '', 5]), ['Sutra idem u Split.', 'U Split idem sutra.']);
  assert.deepEqual(sentenceOrders(' ', ['x']), []);
});

test('складене речення: який саме порядок збігся', () => {
  const { answers } = parseSentenceTask(zub);
  assert.deepEqual(matchSentence('boli me zub', answers), { verdict: 'exact', answer: 'Boli me zub.' });
  assert.deepEqual(matchSentence('zub me boli', answers), { verdict: 'exact', answer: 'Zub me boli.' });
  assert.deepEqual(matchSentence('me boli zub', answers), { verdict: 'wrong', answer: null });
  assert.deepEqual(matchSentence('', answers), { verdict: 'wrong', answer: null });
});

test('чисті плитки теж ніколи не стоять готовою відповіддю — жодною з правильних', () => {
  const { tiles, answers } = parseSentenceTask(zub);
  for (let i = 0; i < 100; i++) {
    const shown = shuffledTiles(tiles, answers, seededRandom(`зуб:${i}`)).map((t) => t.text).join(' ');
    assert.equal(matchSentence(shown, answers).verdict, 'wrong', shown);
  }
});

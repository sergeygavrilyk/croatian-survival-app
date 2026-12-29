// Відповіді перевірки рівня на пристрої: не докінчена й не перевірена (§60, §76). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { clearAllUnsent, clearUnsent, readUnfinished, readUnsent, RESUME_TTL_MS, saveUnsent, unsentKey } from './assessment-unsent.ts';
import { isBackedUp } from './phone-backup.ts';

const U = '11111111-1111-4111-8111-111111111111';
const NOW = Date.parse('2026-12-29T10:00:00Z');
const DAY = 24 * 60 * 60 * 1000;
const ANSWERS = { responses: [{ item_id: 'a', choice: 1 }, { item_id: 'b', text: 'kava' }, { item_id: 'c', skipped: true }], spentMs: 60_000 };
const IDS = ['a', 'b', 'c'];

function phone(initial: Record<string, string> = {}) {
  const map = new Map(Object.entries(initial));
  return {
    map,
    get length() { return map.size; },
    key: (i: number) => [...map.keys()][i] ?? null,
    getItem: (k: string) => map.get(k) ?? null,
    setItem: (k: string, v: string) => void map.set(k, v),
    removeItem: (k: string) => void map.delete(k),
  };
}
const read = (s: ReturnType<typeof phone>, slug = 'a1-m01', ids = IDS, now = NOW) => readUnsent(s.getItem(unsentKey(U)), slug, ids, now);

test('відповіді повертаються 14 днів, лише до своєї перевірки, і мають другу копію', () => {
  const s = phone();
  assert.equal(saveUnsent(s, U, 'a1-m01', ANSWERS, NOW), true);
  assert.deepEqual(read(s), ANSWERS);
  assert.equal(read(s, 'a1-m02'), null);
  assert.ok(read(s, 'a1-m01', IDS, NOW + 14 * DAY));
  assert.equal(read(s, 'a1-m01', IDS, NOW + 14 * DAY + 1), null);
  assert.equal(isBackedUp(unsentKey(U)), true);
});

test('завдання перевірки змінилися — старі відповіді не підставляємо', () => {
  const s = phone();
  saveUnsent(s, U, 'a1-m01', ANSWERS, NOW);
  assert.equal(read(s, 'a1-m01', ['a', 'b']), null);
  assert.equal(read(s, 'a1-m01', ['a', 'b', 'd']), null);
  assert.equal(read(s, 'a1-m01', []), null);
});

test('перевірено або «спочатку» — відповідей немає; збій сховища — false, а не помилка', () => {
  const s = phone();
  saveUnsent(s, U, 'a1-m01', ANSWERS, NOW);
  saveUnsent(s, U, 'a1-m02', ANSWERS, NOW);
  clearUnsent(s, U, 'a1-m01');
  assert.equal(read(s), null);
  assert.ok(read(s, 'a1-m02'));
  clearAllUnsent(s, U);
  assert.equal(s.map.size, 0);

  const full = { ...phone(), length: 0, setItem: () => { throw new Error('full'); } };
  assert.equal(saveUnsent(full, U, 'a1-m01', ANSWERS, NOW), false);
  assert.equal(saveUnsent(null, U, 'a1-m01', ANSWERS, NOW), false);
  assert.equal(saveUnsent(phone(), null, 'a1-m01', ANSWERS, NOW), false);
  for (const raw of ['{', '[]', '{"a1-m01":{"at":1}}', `{"a1-m01":{"at":${NOW},"responses":[null,1,2]}}`]) assert.equal(readUnsent(raw, 'a1-m01', IDS, NOW), null);
});

test('не докінчили — продовжити протягом доби після останньої відповіді; закінчена й порожня — не «недокінчені»', () => {
  const s = phone();
  const partly = { responses: ANSWERS.responses.slice(0, 2), spentMs: 45_000 };
  const unfinished = (now = NOW, ids = IDS) => readUnfinished(s.getItem(unsentKey(U)), 'a1-m01', ids, now);
  saveUnsent(s, U, 'a1-m01', partly, NOW);
  assert.deepEqual(unfinished(), partly);
  assert.equal(read(s), null, 'не закінчена — перевіряти ще рано');
  assert.equal(RESUME_TTL_MS, DAY);
  assert.ok(unfinished(NOW + DAY));
  assert.equal(unfinished(NOW + DAY + 1), null);

  saveUnsent(s, U, 'a1-m01', ANSWERS, NOW);
  assert.equal(unfinished(), null);
  saveUnsent(s, U, 'a1-m01', { responses: [], spentMs: 0 }, NOW);
  assert.equal(unfinished(), null);
});

test('продовжуємо лише з початку черги: відповіді — за порядком завдань, інший порядок чи нове завдання — спочатку', () => {
  const s = phone();
  saveUnsent(s, U, 'a1-m01', { responses: [ANSWERS.responses[1], ANSWERS.responses[0]], spentMs: -5 }, NOW);
  const unfinished = (ids: string[]) => readUnfinished(s.getItem(unsentKey(U)), 'a1-m01', ids, NOW);
  assert.deepEqual(unfinished(IDS), { responses: ANSWERS.responses.slice(0, 2), spentMs: 0 });
  assert.equal(unfinished(['a', 'c', 'b']), null);
  assert.equal(unfinished(['new', 'a', 'b', 'c']), null);
});

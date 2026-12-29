// saveOrQueue (lib/offline-client.ts): зберегти відповідь онлайн або покласти в чергу (§76). Запуск: npm test
import { test, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { saveOrQueue } from './offline-client.ts';
import { queueKey, readQueue } from './offline-queue.ts';

const USER = 'a0000000-0000-4000-8000-0000000000a1';
const map = new Map<string, string>();
let full = false;
const localStorage = {
  get length() { return map.size; },
  key: (i: number) => [...map.keys()][i] ?? null,
  getItem: (k: string) => map.get(k) ?? null,
  setItem: (k: string, v: string) => { if (full) throw new Error('full'); map.set(k, v); },
  removeItem: (k: string) => void map.delete(k),
};
const browser = (online: boolean) => {
  Object.defineProperty(globalThis, 'navigator', { value: { onLine: online }, configurable: true });
  Object.assign(globalThis, { document: { cookie: `cs_uid=${USER}` }, window: Object.assign(new EventTarget(), { localStorage }) });
};
const queued = () => readQueue(localStorage, USER).ops.filter((op) => op.kind !== 'event');
const save = (result: boolean | Error, seen: string[] = []) =>
  saveOrQueue('writing_attempt', { text: 'Bok!' }, async (id) => {
    seen.push(id);
    if (result instanceof Error) throw result;
    return result;
  });

beforeEach(() => { map.clear(); full = false; browser(true); });

test('збережено онлайн — черга порожня', async () => {
  assert.equal(await save(true), true);
  assert.equal(map.has(queueKey(USER)), false);
});

test('сервер відмовив чи не відповів — у чергу з тим самим номером, з яким пробували', async () => {
  for (const result of [false, new TypeError('Failed to fetch'), new Error('500')]) {
    map.clear();
    const seen: string[] = [];
    assert.equal(await save(result, seen), true);
    assert.deepEqual(queued().map((op) => [op.op_id, op.payload.text]), [[seen[0], 'Bok!']]);
  }
});

test('мережі немає — одразу в чергу, без спроби; сховище переповнене — чесне false', async () => {
  browser(false);
  const seen: string[] = [];
  assert.equal(await save(true, seen), true);
  assert.equal(seen.length, 0);
  assert.equal(queued().length, 1);

  browser(true);
  full = true;
  assert.equal(await save(false), false);
});

// Репліки діалогу «Ситуацій» (lib/dialogue-lines.ts): обрізаного діалогу не буває. Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import type { SupabaseClient } from '@supabase/supabase-js';
import { completeTurns, createDialogueStore, dialogueUrl, isDialogueId } from './dialogue-lines.ts';
import { readDialogueTurns } from './dialogue-lines-repo-supabase.ts';

const ID = 'c0000000-0000-0000-0000-000000000001';
const turn = (n: number) => ({ id: `t${n}`, speaker_name: n % 2 ? 'Daša' : 'Konobar', hr_text: `Izvolite ${n}.`, ua_translation: `Прошу ${n}.` });
const turns = (n: number) => Array.from({ length: n }, (_, i) => turn(i + 1));

test('адреса діалогу — лише для справжнього id', () => {
  assert.equal(dialogueUrl(ID), `/api/dialogues/${ID}`);
  assert.equal(isDialogueId(ID), true);
  for (const bad of [undefined, null, '', 'abc', `${ID}/..`, [ID], `${ID}x`]) assert.equal(isDialogueId(bad), false);
});

test('completeTurns: лише повний діалог — бракує репліки, порожньо чи чужий формат → null', () => {
  assert.deepEqual(completeTurns({ total: 6, turns: turns(6) }), turns(6));
  assert.equal(completeTurns({ total: 7, turns: turns(6) }), null, 'база має 7, прийшло 6');
  assert.equal(completeTurns({ total: 5, turns: turns(6) }), null);
  assert.equal(completeTurns({ turns: turns(6) }), null, 'кількість невідома');
  assert.equal(completeTurns({ total: 0, turns: [] }), null);
  assert.equal(completeTurns({ total: 1, turns: [{ ...turn(1), hr_text: undefined }] }), null);
  assert.equal(completeTurns({ total: 1, turns: [{ ...turn(1), ua_translation: null }] })?.length, 1, 'без перекладу — можна');
  for (const bad of [null, undefined, 'x', [], { error: 'failed' }]) assert.equal(completeTurns(bad), null);
});

test('сховище: один запит на діалог, повторно — з пам’яті', async () => {
  const asked: string[] = [];
  const store = createDialogueStore(async (id) => {
    asked.push(id);
    return { total: 2, turns: turns(2) };
  });
  assert.equal(store.peek('a'), undefined);
  store.preload('a');
  const [first, second] = await Promise.all([store.get('a'), store.get('a')]);
  assert.equal(first, second);
  assert.deepEqual(await store.get('a'), turns(2));
  assert.deepEqual(store.peek('a'), turns(2));
  assert.deepEqual(asked, ['a']);
});

test('сховище: збій і неповний діалог не запам’ятовуємо — наступна спроба питає знову', async () => {
  const answers: unknown[] = [new Error('мережа'), { total: 8, turns: turns(7) }, { total: 8, turns: turns(8) }];
  const store = createDialogueStore(async () => {
    const a = answers.shift();
    if (a instanceof Error) throw a;
    return a;
  });
  await assert.rejects(store.get('a'), /мережа/);
  await assert.rejects(store.get('a'), /неповним/);
  assert.equal(store.peek('a'), undefined);
  assert.equal((await store.get('a')).length, 8);
});

/** Підставний клієнт: ланцюжок запиту повертає задану відповідь і запам'ятовує умови. */
function fakeSupabase(answer: { data: unknown[] | null; error: unknown; count: number | null }) {
  const calls: unknown[][] = [];
  const q: Record<string, unknown> = {};
  for (const m of ['from', 'select', 'eq']) q[m] = (...a: unknown[]) => (calls.push([m, ...a]), q);
  q.order = async (...a: unknown[]) => (calls.push(['order', ...a]), answer);
  return { client: q as unknown as SupabaseClient, calls };
}

test('readDialogueTurns: лише опублікований діалог, за порядком, з кількістю від бази', async () => {
  const { client, calls } = fakeSupabase({ data: turns(3).map((t) => ({ ...t, conversations: { status: 'PUBLISHED' } })), error: null, count: 3 });
  assert.deepEqual(await readDialogueTurns(client, ID), turns(3), 'зайві поля не віддаємо');
  assert.deepEqual(calls.filter((c) => c[0] !== 'select'), [
    ['from', 'conversation_turns'],
    ['eq', 'conversation_id', ID],
    ['eq', 'conversations.status', 'PUBLISHED'],
    ['order', 'order_index', { ascending: true }],
  ]);
  assert.deepEqual(calls.find((c) => c[0] === 'select')?.[2], { count: 'exact' });
});

test('readDialogueTurns: межа API обрізала відповідь → помилка, а не короткий діалог; немає діалогу → null', async () => {
  await assert.rejects(readDialogueTurns(fakeSupabase({ data: turns(1000), error: null, count: 1001 }).client, ID), /1000 реплік із 1001/);
  await assert.rejects(readDialogueTurns(fakeSupabase({ data: turns(3), error: null, count: null }).client, ID));
  await assert.rejects(readDialogueTurns(fakeSupabase({ data: null, error: new Error('база'), count: null }).client, ID), /база/);
  assert.equal(await readDialogueTurns(fakeSupabase({ data: [], error: null, count: 0 }).client, ID), null);
});

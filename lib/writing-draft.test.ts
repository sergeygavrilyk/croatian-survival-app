import { test } from 'node:test';
import assert from 'node:assert/strict';
import { clearDrafts, DRAFT_KEEP, DRAFT_TTL_MS, draftKey, readDraft, saveDraft } from './writing-draft.ts';

function memory(initial: Record<string, string> = {}) {
  const data = new Map(Object.entries(initial));
  return {
    data,
    getItem: (k: string) => data.get(k) ?? null,
    setItem: (k: string, v: string) => void data.set(k, v),
    removeItem: (k: string) => void data.delete(k),
  };
}
const NOW = Date.UTC(2026, 11, 23);

test('чернетка: записати, прочитати, порожній текст — прибрати', () => {
  const s = memory();
  saveDraft(s, 'u1', 'e1', 'Draga Dašo,\n\nhvala', NOW);
  assert.equal(readDraft(s, 'u1', 'e1', NOW), 'Draga Dašo,\n\nhvala');
  assert.equal(readDraft(s, 'u1', 'e2', NOW), '');
  saveDraft(s, 'u1', 'e1', '  ', NOW);
  assert.equal(readDraft(s, 'u1', 'e1', NOW), '');
  assert.equal(s.data.size, 0);
});

test('чернетка — лише свого користувача; гість і заборонене сховище — без збою', () => {
  const s = memory();
  saveDraft(s, 'u1', 'e1', 'moje', NOW);
  assert.equal(readDraft(s, 'u2', 'e1', NOW), '');
  saveDraft(s, null, 'e1', 'x', NOW);
  assert.equal(s.data.size, 1);
  assert.equal(readDraft(null, 'u1', 'e1', NOW), '');
  const broken = { getItem: () => { throw new Error('no'); }, setItem: () => { throw new Error('no'); }, removeItem: () => { throw new Error('no'); } };
  saveDraft(broken, 'u1', 'e1', 'x', NOW);
  clearDrafts(broken, 'u1');
  assert.equal(readDraft(broken, 'u1', 'e1', NOW), '');
});

test('чернетка: 30 днів, не більше 20, зіпсований запис — порожньо', () => {
  const s = memory();
  saveDraft(s, 'u1', 'old', 'staro', NOW - DRAFT_TTL_MS - 1);
  assert.equal(readDraft(s, 'u1', 'old', NOW), '');
  for (let i = 0; i < DRAFT_KEEP + 3; i++) saveDraft(s, 'u1', `e${i}`, `t${i}`, NOW + i);
  assert.equal(Object.keys(JSON.parse(s.data.get(draftKey('u1'))!)).length, DRAFT_KEEP);
  assert.equal(readDraft(s, 'u1', 'e0', NOW + 30), '');
  assert.equal(readDraft(s, 'u1', `e${DRAFT_KEEP + 2}`, NOW + 30), `t${DRAFT_KEEP + 2}`);
  for (const raw of ['{', '[]', '{"e1":null}', '{"e1":{"text":5,"at":1}}']) assert.equal(readDraft(memory({ [draftKey('u1')]: raw }), 'u1', 'e1', NOW), '');
  clearDrafts(s, 'u1');
  assert.equal(s.data.size, 0);
});

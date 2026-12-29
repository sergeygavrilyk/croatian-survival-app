// Чернетка «Листа по кроках» (§76). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  clearLetterDraft, clearLetterDrafts, DRAFT_KEEP, DRAFT_TTL_MS, draftKey, readLetterDraft, saveLetterDraft, type LetterDraft,
} from './letter-draft.ts';

const U = 'user-1';
const NOW = Date.parse('2026-12-29T10:00:00Z');
const STEPS = 5;
const draft = (over: Partial<LetterDraft> = {}): LetterDraft => ({ parts: ['Draga Ana,', 'Bila sam u Ninu.', '', '', ''], step: 2, reached: 2, helped: true, ...over });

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
const read = (s: ReturnType<typeof phone>, id = 'e1', now = NOW, user = U) => readLetterDraft(s.getItem(draftKey(user)), id, STEPS, now);

test('записали — повертається той самий текст і крок; інша вправа й інша людина його не бачать', () => {
  const s = phone();
  saveLetterDraft(s, U, 'e1', draft(), NOW);
  assert.deepEqual(read(s), draft());
  assert.equal(read(s, 'e2'), null);
  assert.equal(read(s, 'e1', NOW, 'user-2'), null);
});

test('готовий лист і правка кроку в ньому теж повертаються', () => {
  const s = phone();
  saveLetterDraft(s, U, 'e1', draft({ step: STEPS, reached: STEPS }), NOW);
  assert.equal(read(s)?.step, STEPS);
  saveLetterDraft(s, U, 'e1', draft({ step: 1, reached: STEPS }), NOW);
  assert.deepEqual([read(s)?.step, read(s)?.reached], [1, STEPS]);
});

test('порожній лист не зберігаємо, а стертий — прибираємо', () => {
  const s = phone();
  const empty = draft({ parts: ['', ' ', '', '', ''], step: 0, reached: 0 });
  saveLetterDraft(s, U, 'e1', empty, NOW);
  assert.equal(s.map.size, 0);
  saveLetterDraft(s, U, 'e1', draft(), NOW);
  saveLetterDraft(s, U, 'e1', empty, NOW + 1);
  assert.equal(s.map.size, 0);
});

test('через 14 днів чернетки немає; пам’ятаємо 10 найсвіжіших', () => {
  const s = phone();
  saveLetterDraft(s, U, 'e1', draft(), NOW);
  assert.ok(read(s, 'e1', NOW + DRAFT_TTL_MS));
  assert.equal(read(s, 'e1', NOW + DRAFT_TTL_MS + 1), null);
  for (let i = 0; i < DRAFT_KEEP; i++) saveLetterDraft(s, U, `n${i}`, draft(), NOW + 1 + i);
  assert.equal(read(s, 'e1'), null);
  assert.ok(read(s, 'n0'));
});

test('лист збережено — чернетки немає; новіша за збережений лист — лишається', () => {
  const s = phone();
  saveLetterDraft(s, U, 'e1', draft(), NOW);
  saveLetterDraft(s, U, 'e2', draft(), NOW);
  clearLetterDraft(s, U, 'e1', NOW - 1);
  assert.ok(read(s), 'записано після того листа');
  clearLetterDraft(s, U, 'e1', NOW);
  assert.equal(read(s), null);
  assert.ok(read(s, 'e2'));
  clearLetterDrafts(s, U);
  assert.equal(s.map.size, 0);
});

test('зіпсований запис або інша кількість кроків — чернетки немає', () => {
  for (const raw of [null, '', '{', '[]', '{"e1":null}', '{"e1":{"at":"x"}}']) assert.equal(readLetterDraft(raw, 'e1', STEPS, NOW), null, String(raw));
  const bad = (over: object) => JSON.stringify({ e1: { ...draft(), at: NOW, ...over } });
  for (const over of [{ parts: ['a'] }, { parts: [1, 2, 3, 4, 5] }, { step: 3 }, { step: -1 }, { reached: 9, step: 9 }, { step: 1.5 }]) {
    assert.equal(readLetterDraft(bad(over), 'e1', STEPS, NOW), null, JSON.stringify(over));
  }
});

test('сховище заборонене, переповнене або людина не ввійшла — без помилок', () => {
  const broken = { ...phone(), length: 0, getItem: () => { throw new Error('no'); }, setItem: () => { throw new Error('full'); }, removeItem: () => { throw new Error('no'); } };
  for (const [storage, user] of [[broken, U], [null, U], [phone(), null]] as const) {
    saveLetterDraft(storage, user, 'e1', draft(), NOW);
    clearLetterDraft(storage, user, 'e1', NOW);
    clearLetterDrafts(storage, user);
  }
});

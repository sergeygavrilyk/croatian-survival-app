import { test } from 'node:test';
import assert from 'node:assert/strict';
import { answerCurrent, startPractice, type LessonStage } from './lesson-flow.ts';
import {
  clearLessonPlace, clearLessonPlaces, PLACE_KEEP, PLACE_TTL_MS, placeKey, readLessonPlace, saveLessonPlace, type LessonPlace,
} from './lesson-place.ts';

const U = 'user-1';
const NOW = 1_800_000_000_000;
const stages: LessonStage[] = ['intro', 'words', 'dialogue', 'practice', 'summary'];
const lesson = { stages, dialogues: 2, exerciseIds: ['a', 'b', 'c'] };

function storage() {
  const map = new Map<string, string>();
  return {
    get length() { return map.size; },
    key: (i: number) => [...map.keys()][i] ?? null,
    getItem: (k: string) => map.get(k) ?? null,
    setItem: (k: string, v: string) => void map.set(k, v),
    removeItem: (k: string) => void map.delete(k),
  };
}
const place = (over: Partial<LessonPlace> = {}): LessonPlace => ({ stage: 'practice', scene: 1, practice: startPractice(['a', 'b', 'c']), streak: 0, ...over });
const roundTrip = (p: LessonPlace, l = lesson, now = NOW) => {
  const s = storage();
  saveLessonPlace(s, U, 'l1', p, NOW);
  return readLessonPlace(s.getItem(placeKey(U)), 'l1', l, now);
};

test('місце в уроці: після кожної відповіді черга вправ відновлюється точно', () => {
  let practice = startPractice(['a', 'b', 'c']);
  for (const outcome of ['correct', 'wrong', 'skipped', 'wrong'] as const) {
    const p = place({ practice, streak: 1 });
    assert.deepEqual(roundTrip(p), p);
    practice = answerCurrent(practice, outcome);
  }
  // b двічі неправильно — лише в retried; черга порожня → підсумок, а не вправи
  assert.equal(practice.queue.length, 0);
  assert.equal(roundTrip(place({ practice })), null);
  assert.deepEqual(roundTrip(place({ stage: 'summary', practice })), place({ stage: 'summary', practice }));
});

test('місце в уроці: слова й діалог до початку вправ', () => {
  assert.equal(roundTrip(place({ stage: 'words', scene: 0 }))?.stage, 'words');
  assert.equal(roundTrip(place({ stage: 'dialogue', scene: 1 }))?.scene, 1);
});

test('місце в уроці: порція слів, на якій зупинилися', () => {
  const portions = { ...lesson, wordScreens: 8 };
  assert.equal(roundTrip(place({ stage: 'words', scene: 7 }), portions)?.scene, 7);
  assert.equal(roundTrip(place({ stage: 'words', scene: 8 }), portions), null);
  assert.equal(roundTrip(place({ stage: 'words', scene: 1 })), null); // урок без порцій — один екран слів
});

test('урок змінився — починаємо зі вступу', () => {
  assert.equal(roundTrip(place(), { ...lesson, exerciseIds: ['a', 'b'] }), null);
  assert.equal(roundTrip(place(), { ...lesson, exerciseIds: ['a', 'b', 'd'] }), null);
  assert.equal(roundTrip(place(), { ...lesson, exerciseIds: ['a', 'b', 'c', 'd'] }), null);
  assert.equal(roundTrip(place(), { ...lesson, dialogues: 1 }), null);
  assert.equal(roundTrip(place({ stage: 'grammar' })), null);
  assert.equal(roundTrip(place({ stage: 'summary' })), null); // вправи не пройдено
});

test('строк — 14 днів; інший урок і інший користувач місця не бачать', () => {
  assert.notEqual(roundTrip(place(), lesson, NOW + PLACE_TTL_MS), null);
  assert.equal(roundTrip(place(), lesson, NOW + PLACE_TTL_MS + 1), null);
  const s = storage();
  saveLessonPlace(s, U, 'l1', place(), NOW);
  assert.equal(readLessonPlace(s.getItem(placeKey(U)), 'l2', lesson, NOW), null);
  assert.equal(readLessonPlace(s.getItem(placeKey('user-2')), 'l1', lesson, NOW), null);
});

test('пам’ятаємо 20 найсвіжіших уроків, старі прибираємо', () => {
  const s = storage();
  saveLessonPlace(s, U, 'old', place(), NOW - PLACE_TTL_MS - 1);
  for (let i = 0; i < PLACE_KEEP + 5; i++) saveLessonPlace(s, U, `l${i}`, place(), NOW + i);
  const ids = Object.keys(JSON.parse(s.getItem(placeKey(U)) ?? '{}'));
  assert.equal(ids.length, PLACE_KEEP);
  assert.equal(ids.includes('old') || ids.includes('l0'), false);
  assert.equal(ids.includes(`l${PLACE_KEEP + 4}`), true);
});

test('урок завершено — забуваємо лише його; «Почати з початку» — усі', () => {
  const s = storage();
  saveLessonPlace(s, U, 'l1', place(), NOW);
  saveLessonPlace(s, U, 'l2', place(), NOW);
  clearLessonPlace(s, U, 'l1');
  assert.equal(readLessonPlace(s.getItem(placeKey(U)), 'l1', lesson, NOW), null);
  assert.notEqual(readLessonPlace(s.getItem(placeKey(U)), 'l2', lesson, NOW), null);
  clearLessonPlaces(s, U);
  assert.equal(s.length, 0);
});

test('зіпсований запис, гість чи недоступне сховище — без помилок', () => {
  for (const raw of [null, undefined, '', '{', '[]', '5', '{"l1":null}', '{"l1":5}', `{"l1":{"at":${NOW},"stage":"practice","scene":0}}`,
    `{"l1":{"at":${NOW},"stage":"practice","scene":-1,"practice":{}}}`]) assert.equal(readLessonPlace(raw, 'l1', lesson, NOW), null, String(raw));
  const boom = () => { throw new Error('x'); };
  const broken = { length: 0, key: () => null, getItem: boom, setItem: boom, removeItem: boom };
  for (const [s, u] of [[broken, U], [null, U], [storage(), null]] as const) {
    saveLessonPlace(s, u, 'l1', place(), NOW);
    clearLessonPlace(s, u, 'l1');
    clearLessonPlaces(s, u);
  }
});

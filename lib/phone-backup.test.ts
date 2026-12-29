// Друга копія черги й місця в уроці (§76, рішення 2026-12-28). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { isBackedUp, reconcile, type BackupRecord } from './phone-backup.ts';
import { placeKey } from './lesson-place.ts';
import { clearLetterDraft, draftKey, readLetterDraft, saveLetterDraft } from './letter-draft.ts';
import { newOp, newOpId, parseOps, QUEUE_MAX_OPS, queueKey, stringifyOps, type OfflineOp } from './offline-queue.ts';

const USER = '11111111-1111-4111-8111-111111111111';
const OTHER = '22222222-2222-4222-8222-222222222222';
const NOW = Date.parse('2026-12-28T20:00:00Z');
const QUEUE = queueKey(USER);
const PLACES = placeKey(USER);

function phone(initial: Record<string, string> = {}) {
  const map = new Map(Object.entries(initial));
  return {
    get length() { return map.size; },
    key: (i: number) => [...map.keys()][i] ?? null,
    getItem: (k: string) => map.get(k) ?? null,
    setItem: (k: string, v: string) => void map.set(k, v),
    removeItem: (k: string) => void map.delete(k),
  };
}
function copies(initial: Record<string, BackupRecord> = {}) {
  const map = new Map(Object.entries(initial));
  let writes = 0;
  return {
    map,
    writes: () => writes,
    readAll: async () => new Map(map),
    write: async (key: string, record: BackupRecord) => { writes++; map.set(key, record); },
  };
}
const op = (kind: OfflineOp['kind'], minute: number, user = USER) =>
  newOp(kind, user, { lesson_id: 'x' }, new Date(NOW - 60 * 60_000 + minute * 60_000), newOpId());
const ids = (raw: string | null, user = USER) => parseOps(raw, user).ops.map((o) => o.op_id);
const at = (time: number, stage = 'practice') => ({ stage, at: time });

test('копію мають лише черга, місця в уроках і чернетки листів', () => {
  assert.equal(isBackedUp(QUEUE), true);
  assert.equal(isBackedUp(PLACES), true);
  assert.equal(isBackedUp(draftKey(USER)), true);
  assert.equal(isBackedUp(`cs_queue_expired_${USER}`), false);
  assert.equal(isBackedUp(`cs_offline_lesson_${USER}`), false);
  assert.equal(isBackedUp('cs_queue_'), false);
});

test('урок завершено, телефон зупинився до запису на диск: дія повертається в чергу, порядок — за часом', async () => {
  const [first, lesson] = [op('event', 1), op('lesson_completed', 2)];
  const storage = phone({ [QUEUE]: stringifyOps([first]) });
  const store = copies({ [QUEUE]: { raw: stringifyOps([first, lesson]), savedAt: NOW } });
  assert.deepEqual(await reconcile(storage, store, NOW), [QUEUE]);
  assert.deepEqual(ids(storage.getItem(QUEUE)), [first.op_id, lesson.op_id]);
});

test('localStorage зник повністю — черга відновлюється з копії', async () => {
  const lesson = op('lesson_completed', 1);
  const storage = phone();
  await reconcile(storage, copies({ [QUEUE]: { raw: stringifyOps([lesson]), savedAt: NOW } }), NOW);
  assert.deepEqual(ids(storage.getItem(QUEUE)), [lesson.op_id]);
});

test('дія є лише в localStorage — лишається там і з’являється в копії', async () => {
  const [old, fresh] = [op('word_saved', 1), op('srs_rating', 2)];
  const storage = phone({ [QUEUE]: stringifyOps([fresh]) });
  const store = copies({ [QUEUE]: { raw: stringifyOps([old]), savedAt: NOW } });
  await reconcile(storage, store, NOW);
  assert.deepEqual(ids(storage.getItem(QUEUE)), [old.op_id, fresh.op_id]);
  assert.deepEqual(ids(store.map.get(QUEUE)!.raw), [old.op_id, fresh.op_id]);
});

test('перше відкриття після оновлення: копії ще немає — створюється, localStorage не змінюється', async () => {
  const raw = stringifyOps([op('lesson_completed', 1)]);
  const storage = phone({ [QUEUE]: raw, cs_mascot: 'sime' });
  const store = copies();
  assert.deepEqual(await reconcile(storage, store, NOW), []);
  assert.equal(storage.getItem(QUEUE), raw);
  assert.deepEqual([...store.map.keys()], [QUEUE]);
});

test('звичайне відкриття: обидві копії однакові — жодного запису', async () => {
  const raw = stringifyOps([op('lesson_completed', 1)]);
  const store = copies({ [QUEUE]: { raw, savedAt: NOW }, [PLACES]: { raw: null, savedAt: NOW } });
  assert.deepEqual(await reconcile(phone({ [QUEUE]: raw }), store, NOW), []);
  assert.equal(store.writes(), 0);
});

test('понад 200 дій після об’єднання — межа та сама, прогрес не відкидаємо', async () => {
  const lesson = op('lesson_completed', 0);
  const events = Array.from({ length: QUEUE_MAX_OPS }, (_, i) => op('event', 1 + i / 10));
  const storage = phone({ [QUEUE]: stringifyOps(events) });
  await reconcile(storage, copies({ [QUEUE]: { raw: stringifyOps([lesson]), savedAt: NOW } }), NOW);
  const kept = ids(storage.getItem(QUEUE));
  assert.equal(kept.length, QUEUE_MAX_OPS);
  assert.ok(kept.includes(lesson.op_id));
});

test('чужі дії в чергу не потрапляють', async () => {
  const mine = stringifyOps([op('event', 1)]);
  const storage = phone({ [QUEUE]: mine });
  await reconcile(storage, copies({ [QUEUE]: { raw: stringifyOps([op('lesson_completed', 2, OTHER)]), savedAt: NOW } }), NOW);
  assert.equal(storage.getItem(QUEUE), mine);
});

test('місце в уроці: у кожному уроці — новіше', async () => {
  const storage = phone({ [PLACES]: JSON.stringify({ a: at(NOW - 5000), b: at(NOW - 1000) }) });
  const copy = JSON.stringify({ a: at(NOW - 4000, 'summary'), b: at(NOW - 9000) });
  assert.deepEqual(await reconcile(storage, copies({ [PLACES]: { raw: copy, savedAt: NOW - 4000 } }), NOW), [PLACES]);
  assert.deepEqual(JSON.parse(storage.getItem(PLACES)!), { a: at(NOW - 4000, 'summary'), b: at(NOW - 1000) });
});

test('урок завершено, а старе місце лишилось у localStorage — «Продовжити» не повертається', async () => {
  const storage = phone({ [PLACES]: JSON.stringify({ a: at(NOW - 5000) }) });
  await reconcile(storage, copies({ [PLACES]: { raw: null, savedAt: NOW - 1000 } }), NOW);
  assert.equal(storage.getItem(PLACES), null);
});

test('місце записано після останньої копії — лишається', async () => {
  const raw = JSON.stringify({ a: at(NOW - 500) });
  const storage = phone({ [PLACES]: raw });
  await reconcile(storage, copies({ [PLACES]: { raw: null, savedAt: NOW - 1000 } }), NOW);
  assert.equal(storage.getItem(PLACES), raw);
});

test('пошкоджена копія — localStorage не чіпаємо', async () => {
  const queue = stringifyOps([op('event', 1)]);
  const places = JSON.stringify({ a: at(NOW) });
  const storage = phone({ [QUEUE]: queue, [PLACES]: places });
  await reconcile(storage, copies({ [QUEUE]: { raw: '{', savedAt: NOW - 1 }, [PLACES]: { raw: '[1', savedAt: NOW - 1 } }), NOW);
  assert.equal(storage.getItem(QUEUE), queue);
  assert.equal(storage.getItem(PLACES), places);
});

test('чернетка листа: зникла з localStorage — повертається з копії; лист уже збережено — ні', async () => {
  const key = draftKey(USER);
  const draft = { parts: ['Draga Ana,', '', ''], step: 1, reached: 1, helped: false };
  const before = phone();
  saveLetterDraft(before, USER, 'e1', draft, NOW - 1000);
  const raw = before.getItem(key);

  const lost = phone();
  assert.deepEqual(await reconcile(lost, copies({ [key]: { raw, savedAt: NOW - 1000 } }), NOW), [key]);
  assert.deepEqual(readLetterDraft(lost.getItem(key), 'e1', 3, NOW), draft);

  const done = phone({ [key]: raw! });
  await reconcile(done, copies({ [key]: { raw: null, savedAt: NOW - 500 } }), NOW);
  assert.equal(done.getItem(key), null);
  clearLetterDraft(before, USER, 'e1', NOW);
  assert.equal(before.getItem(key), null);
});

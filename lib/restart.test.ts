import { test } from 'node:test';
import assert from 'node:assert/strict';
import { COMEBACK_DAYS, comebackDays, droppedByRestart, isMissingInDb, isRestartScope, parseRestorable, restartOptions } from './restart.ts';

const NOW = new Date('2026-12-15T12:00:00Z');
const daysAgo = (n: number) => new Date(NOW.getTime() - n * 86_400_000).toISOString();

test('що почати заново: один рівень — лише «увесь курс», кілька — ще й кожен рівень окремо', () => {
  assert.deepEqual(restartOptions(['A0'], 'A0').map((o) => o.scope), ['ALL']);
  assert.deepEqual(restartOptions([], 'A0').map((o) => o.scope), ['ALL']);
  assert.deepEqual(restartOptions(['A1', 'A0', 'A1', null, 'щось'], 'A0').map((o) => o.scope), ['ALL', 'A0', 'A1']);
  assert.match(restartOptions(['A0'], 'A0')[0].title, /з A0/);
});

test('обсяг: лише ALL або рівень', () => {
  for (const ok of ['ALL', 'A0', 'A2']) assert.ok(isRestartScope(ok));
  for (const bad of ['', 'all', 'Z9', null, undefined, 1]) assert.ok(!isRestartScope(bad));
});

test('попередній прогрес: відповідь бази або null', () => {
  assert.deepEqual(parseRestorable({ scope: 'ALL', lessons: 8, words: 109, expires_at: '2027-01-14T12:00:00Z' }), {
    scope: 'ALL', lessons: 8, words: 109, expiresAt: '2027-01-14T12:00:00Z',
  });
  for (const bad of [null, undefined, 'x', {}, { scope: 'ALL' }, { scope: 'Z', expires_at: '2027-01-14' }, { scope: 'A1', expires_at: 'колись' }]) {
    assert.equal(parseRestorable(bad), null);
  }
});

test('перерва: картка — з 30-го дня, рахуємо від найсвіжішого заняття', () => {
  assert.equal(comebackDays([daysAgo(90), daysAgo(COMEBACK_DAYS - 1)], NOW, true, 120), null);
  assert.equal(comebackDays([daysAgo(90), daysAgo(COMEBACK_DAYS)], NOW, true, 120), 30);
  assert.equal(comebackDays([daysAgo(55), 'не дата'], NOW, true, 120), 55);
});

test('перерва: занять у вікні немає — перерва щонайменше у вікно; нова людина — без картки', () => {
  assert.equal(comebackDays([], NOW, true, 120), 120);
  assert.equal(comebackDays([], NOW, false, 120), null);
});

test('щойно почали з початку один рівень — картку не показуємо', () => {
  assert.equal(comebackDays([daysAgo(60), daysAgo(0)], NOW, true, 120), null);
});

test('офлайн-черга: дії до «Почати з початку» не повертають старий прогрес', () => {
  const all = { scope: 'ALL', created_at: daysAgo(1) };
  const a1 = { scope: 'A1', created_at: daysAgo(1) };
  const before = new Date(daysAgo(2));
  const after = new Date(daysAgo(0));
  assert.equal(droppedByRestart({ kind: 'lesson_completed', level: 'A0' }, before, all), true);
  assert.equal(droppedByRestart({ kind: 'srs_rating' }, before, all), true);
  assert.equal(droppedByRestart({ kind: 'lesson_completed', level: 'A0' }, after, all), false);
  assert.equal(droppedByRestart({ kind: 'event' }, before, all), false);
  assert.equal(droppedByRestart({ kind: 'content_report' }, before, all), false);
  assert.equal(droppedByRestart({ kind: 'lesson_completed', level: 'A1' }, before, a1), true);
  assert.equal(droppedByRestart({ kind: 'lesson_completed', level: 'A0' }, before, a1), false);
  assert.equal(droppedByRestart({ kind: 'word_saved' }, before, a1), false);
  assert.equal(droppedByRestart({ kind: 'lesson_completed' }, before, null), false);
});

test('міграцію ще не запущено — впізнаємо за кодом', () => {
  assert.ok(isMissingInDb({ code: 'PGRST202' }));
  assert.ok(isMissingInDb({ code: 'PGRST205' }));
  assert.ok(!isMissingInDb({ code: '42501' }));
  assert.ok(!isMissingInDb(null));
});

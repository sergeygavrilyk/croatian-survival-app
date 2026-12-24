// Поля профілю з онбордингу й панелей «Навчання» (lib/onboarding.ts). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseDailyGoal, parseGoals, parseLevel, validateOnboarding } from './onboarding.ts';

test('цілі: без повторів; порожньо, невідома чи не масив — null', () => {
  assert.deepEqual(parseGoals(['work', 'travel', 'work']), ['work', 'travel']);
  for (const bad of [[], ['work', 'xxx'], [1], 'work', null]) assert.equal(parseGoals(bad), null, JSON.stringify(bad));
});

test('хвилини й рівень — лише відомі', () => {
  assert.equal(parseDailyGoal(15), 15);
  for (const bad of [0, 16, '15', null, undefined]) assert.equal(parseDailyGoal(bad), null, String(bad));
  assert.equal(parseLevel('A1'), 'A1');
  for (const bad of ['a1', 'C1', '', null]) assert.equal(parseLevel(bad), null, String(bad));
});

test('онбординг: ті самі перевірки й ті самі тексти помилок', () => {
  const ok = { goals: ['work'], dailyGoalMinutes: 15, level: 'A0', timezone: 'Europe/Zagreb' };
  assert.deepEqual(validateOnboarding(ok), {
    ok: true,
    data: { learning_goals: ['work'], daily_goal_minutes: 15, current_level: 'A0', timezone: 'Europe/Zagreb' },
  });
  assert.deepEqual(validateOnboarding({ ...ok, goals: [] }), { ok: false, error: 'Оберіть хоча б одну мету.' });
  assert.deepEqual(validateOnboarding({ ...ok, goals: ['x'] }), { ok: false, error: 'Невідома мета.' });
  assert.deepEqual(validateOnboarding({ ...ok, dailyGoalMinutes: 7 }), { ok: false, error: 'Оберіть щоденну ціль.' });
  assert.deepEqual(validateOnboarding({ ...ok, level: 'Z' }), { ok: false, error: 'Невідомий рівень.' });
});

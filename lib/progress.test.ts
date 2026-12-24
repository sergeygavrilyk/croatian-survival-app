import { test } from 'node:test';
import assert from 'node:assert/strict';
import { activityLevel, activityWeek, dayKey, learningStreak } from './progress.ts';

const NOW = new Date('2026-10-20T09:00:00Z'); // вівторок, 11:00 у Варшаві

test('тиждень: Пн–Нд з сьогоднішнім днем, підписи українською (Вт, не Вв)', () => {
  const week = activityWeek([], NOW, 'Europe/Warsaw');
  assert.deepEqual(week.map((d) => d.label), ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд']);
  assert.equal(week[0].date, '2026-10-19');
  assert.equal(week[1].date, '2026-10-20');
  assert.equal(week[6].date, '2026-10-25');
  assert.deepEqual(week.map((d) => d.when), ['past', 'today', 'future', 'future', 'future', 'future', 'future']);
  assert.ok(week.every((d) => d.count === 0 && d.level === 0));
});

test('тиждень: у неділю — той самий, що почався в понеділок; у понеділок — новий, минула неділя вже не рахується', () => {
  const sunday = activityWeek(['2026-10-19T10:00:00Z', '2026-10-18T10:00:00Z'], new Date('2026-10-25T10:00:00Z'), 'Europe/Zagreb');
  assert.deepEqual([sunday[0].date, sunday[6].date, sunday[6].when], ['2026-10-19', '2026-10-25', 'today']);
  assert.deepEqual(sunday.map((d) => d.count), [1, 0, 0, 0, 0, 0, 0]);
  // неділя 23:30 UTC — у Загребі вже понеділок
  const monday = activityWeek(['2026-10-25T10:00:00Z', '2026-10-25T23:20:00Z'], new Date('2026-10-25T23:30:00Z'), 'Europe/Zagreb');
  assert.deepEqual([monday[0].date, monday[0].when, monday[6].date], ['2026-10-26', 'today', '2026-11-01']);
  assert.deepEqual(monday.map((d) => d.count), [1, 0, 0, 0, 0, 0, 0]);
});

test('заняття о 00:30 за Варшавою — сьогоднішній день, а не вчорашній (UTC)', () => {
  const week = activityWeek(['2026-10-19T22:30:00Z'], NOW, 'Europe/Warsaw');
  assert.equal(week[1].count, 1);
  assert.equal(week[0].count, 0);
  const utc = activityWeek(['2026-10-19T22:30:00Z'], NOW, 'UTC');
  assert.equal(utc[0].count, 1);
});

test('рівні насиченості', () => {
  assert.deepEqual([0, 1, 5, 6, 15, 16, 30, 31].map(activityLevel), [0, 1, 1, 2, 2, 3, 3, 4]);
  const week = activityWeek(Array.from({ length: 7 }, () => '2026-10-20T08:00:00Z'), NOW, 'Europe/Warsaw');
  assert.equal(week[1].level, 2);
});

test('серія: дні поспіль; сьогодні ще не вчилися — рахуємо від учора', () => {
  const ts = ['2026-10-19T10:00:00Z', '2026-10-18T10:00:00Z', '2026-10-18T11:00:00Z', '2026-10-16T10:00:00Z'];
  assert.equal(learningStreak(ts, NOW, 'Europe/Warsaw'), 2);
  assert.equal(learningStreak([...ts, '2026-10-20T07:00:00Z'], NOW, 'Europe/Warsaw'), 3);
  assert.equal(learningStreak(['2026-10-17T10:00:00Z'], NOW, 'Europe/Warsaw'), 0);
  assert.equal(learningStreak([], NOW, 'Europe/Warsaw'), 0);
  assert.equal(learningStreak(['не дата'], NOW, 'Europe/Warsaw'), 0);
});

test('дата в поясі: різні пояси не змішуються, невідомий пояс → UTC', () => {
  const at = new Date('2026-10-19T22:30:00Z');
  for (let i = 0; i < 2; i += 1) {
    assert.equal(dayKey(at, 'Europe/Zagreb'), '2026-10-20');
    assert.equal(dayKey(at, 'America/New_York'), '2026-10-19');
    assert.equal(dayKey(at, 'Немає/Такого'), '2026-10-19');
    assert.equal(dayKey(at, null), '2026-10-19');
  }
});

test('перехід на зимовий час: 25 жовтня 2026 дні не зсуваються', () => {
  assert.equal(dayKey(new Date('2026-10-24T22:30:00Z'), 'Europe/Zagreb'), '2026-10-25'); // ще літній час, 00:30
  assert.equal(dayKey(new Date('2026-10-25T22:30:00Z'), 'Europe/Zagreb'), '2026-10-25'); // уже зимовий, 23:30
});

test('форматер дати створюється один раз на пояс, а не на кожну подію', (t) => {
  const Real = Intl.DateTimeFormat;
  let created = 0;
  t.mock.method(Intl, 'DateTimeFormat', function (...args: ConstructorParameters<typeof Real>) {
    created += 1;
    return new Real(...args);
  } as unknown as typeof Real);
  const ts = Array.from({ length: 1000 }, (_, i) => new Date(NOW.getTime() - i * 900_000).toISOString());
  assert.equal(learningStreak(ts, NOW, 'Europe/Lisbon'), 11);
  activityWeek(ts, NOW, 'Europe/Lisbon');
  assert.ok(created <= 1, `створено ${created}`);
});

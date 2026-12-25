// Дні навчання для серії 🔥: підсумки з бази (learning_days, M34) і запасний шлях, поки міграцію не запущено
import { test } from 'node:test';
import assert from 'node:assert/strict';
import type { SupabaseClient } from '@supabase/supabase-js';
import { parseLearningDays, readLearningDays } from './learning-days.ts';
import { LEARNING_EVENTS, learningStreak, summarizeProgress, type LearningMoment } from './progress.ts';

const NOW = new Date('2026-12-15T18:00:00Z');
const SINCE = new Date(NOW.getTime() - 120 * 86_400_000);
const ZONE = 'Europe/Zagreb';
const USER = '11111111-1111-1111-1111-111111111111';

/** Дії за днями тижня так, як їх рахують «Профіль» і «Мій прогрес». */
const weekCounts = (moments: readonly LearningMoment[]) =>
  summarizeProgress({ now: NOW, timeZone: ZONE, cards: [], reviews: moments.map((m) => ({ created_at: m.at, actions: m.actions })), lessonsCompleted: 0 })
    .activity.map((d) => d.count);

type Result = { data: unknown; error: { code?: string; message: string } | null };

/** Підставний клієнт: rpc — задана відповідь; таблиці — не більше limit і не більше 1 000 рядків, як API Supabase. */
function fakeClient(rpc: Result, tables: Record<string, Result> = {}) {
  const calls: string[] = [];
  const client = {
    rpc(name: string, args: unknown) {
      calls.push(`rpc:${name}:${JSON.stringify(args)}`);
      return Promise.resolve(rpc);
    },
    from(table: string) {
      calls.push(`from:${table}`);
      const res = tables[table] ?? { data: [], error: null };
      const query = {
        select: () => query, eq: () => query, in: () => query, gte: () => query, order: () => query,
        limit: (n: number) => Promise.resolve({ ...res, data: Array.isArray(res.data) ? res.data.slice(0, Math.min(n, 1000)) : res.data }),
      };
      return query;
    },
  };
  return { client: client as unknown as SupabaseClient, calls };
}

const missing: Result = { data: null, error: { code: 'PGRST202', message: 'Could not find the function' } };

/** 100 днів поспіль по 24 дії (2 400 подій), найновіші — першими */
const dayStart = (n: number) => Date.parse('2026-12-15T10:00:00Z') - n * 86_400_000;
const rawEvents = Array.from({ length: 2400 }, (_, i) => ({
  occurred_at: new Date(dayStart(Math.floor(i / 24)) - (i % 24) * 60_000).toISOString(),
}));
const dayRows = Array.from({ length: 100 }, (_, n) => ({ day: 'x', actions: 24, last_at: new Date(dayStart(n)).toISOString() }));

test('підсумки з бази: один запит, серія 100 днів не обрізається, графік рахує дії, а не рядки', async () => {
  const { client, calls } = fakeClient({ data: dayRows, error: null });
  const res = await readLearningDays(client, USER, SINCE);
  assert.equal(res.error, null);
  assert.deepEqual(calls, [`rpc:learning_days:${JSON.stringify({ p_since: SINCE.toISOString(), p_events: LEARNING_EVENTS })}`]);
  assert.equal(learningStreak(res.moments.map((m) => m.at), NOW, ZONE), 100);
  assert.deepEqual(weekCounts(res.moments), [24, 24, 0, 0, 0, 0, 0]);
});

test('функції в базі ще немає → сирі події, як раніше (на них і видно обрізання на 1 000 рядків)', async () => {
  const { client, calls } = fakeClient(missing, {
    analytics_events: { data: rawEvents, error: null },
    srs_reviews: { data: [{ created_at: '2026-12-15T11:00:00Z' }], error: null },
  });
  const res = await readLearningDays(client, USER, SINCE);
  assert.equal(res.error, null);
  assert.deepEqual(calls.slice(1), ['from:analytics_events', 'from:srs_reviews']);
  assert.equal(learningStreak(res.moments.map((m) => m.at), NOW, ZONE), 42);
  assert.equal(weekCounts(res.moments)[1], 25);
});

test('інша помилка бази — повертаємо її, сирі події не читаємо', async () => {
  const { client, calls } = fakeClient({ data: null, error: { code: '57014', message: 'timeout' } });
  const res = await readLearningDays(client, USER, SINCE);
  assert.deepEqual(res, { moments: [], error: { code: '57014', message: 'timeout' } });
  assert.equal(calls.length, 1);
});

test('запасний шлях: збій одного із запитів — помилка видна (про перерву не говоримо)', async () => {
  const { client } = fakeClient(missing, { srs_reviews: { data: null, error: { message: 'boom' } } });
  assert.equal((await readLearningDays(client, USER, SINCE)).error?.message, 'boom');
});

test('час із бази (мікросекунди, +00:00) читається; некоректні рядки пропускаємо', () => {
  const at = '2026-12-14T23:30:00.123456+00:00';
  assert.deepEqual(
    parseLearningDays([{ day: '2026-12-15', actions: 3, last_at: at }, null, { last_at: 'не дата', actions: 1 }, { last_at: at, actions: 0 }, { actions: 2 }]),
    [{ at, actions: 3 }],
  );
  assert.deepEqual(parseLearningDays(null), []);
  // 23:30 UTC — у Загребі вже 15 грудня
  assert.equal(weekCounts([{ at, actions: 3 }])[1], 3);
});

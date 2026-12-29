// Запис повідомлення про помилку й лічильник адміністратора — на підставній базі. Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import type { SupabaseClient } from '@supabase/supabase-js';
import { parseReport } from './content-reports.ts';
import { countNewReports, REPORT_LIMIT, writeReport } from './content-reports-repo-supabase.ts';

const USER = 'a0000000-0000-4000-8000-0000000000a1';
const NUMBER = 'e0000000-0000-4000-8000-000000000001';
const report = parseReport({ target: 'exercise', reason: 'also_correct', context: { given: 'boli me zub' } })!;

function insertDb(answer: { data?: unknown; error?: { code: string; message: string } }) {
  const rows: Record<string, unknown>[] = [];
  const client = {
    from: () => ({
      insert(row: Record<string, unknown>) {
        rows.push(row);
        return { select: () => ({ single: async () => ({ data: answer.data ?? null, error: answer.error ?? null }) }) };
      },
    }),
  } as unknown as SupabaseClient;
  return { client, rows };
}

test('writeReport: номер з телефону стає id рядка; адміністратора сповіщаємо, крім автотестів', async () => {
  const real = insertDb({ data: { is_test: false } });
  assert.deepEqual(await writeReport(real.client, USER, report, NUMBER), { ok: true, notify: true });
  assert.equal(real.rows[0].id, NUMBER);
  assert.equal(real.rows[0].user_id, USER);
  assert.deepEqual(await writeReport(insertDb({ data: { is_test: true } }).client, USER, report), { ok: true, notify: false });
});

test('writeReport: збої — що повторити, а що ні', async () => {
  const log = console.error;
  console.error = () => {};
  try {
    const failing = (code: string) => writeReport(insertDb({ error: { code, message: code } }).client, USER, report, NUMBER);
    assert.deepEqual(await failing('23505'), { ok: true, notify: false }); // уже записано
    assert.deepEqual(await failing('PT429'), { ok: false, error: REPORT_LIMIT, permanent: true });
    assert.deepEqual(await failing('23514'), { ok: false, error: 'write', permanent: true });
    assert.deepEqual(await failing('PGRST205'), { ok: false, error: 'write', permanent: false }); // таблиці ще немає — почекає в черзі
  } finally {
    console.error = log;
  }
});

test('countNewReports: число — лише адміністраторові й лише коли таблиця є', async () => {
  const db = (admin: boolean, count: number | null, error: { message: string } | null = null) => {
    const query = { select: () => query, eq: () => query, then: (done: (v: unknown) => void) => done({ count, error }) };
    return { rpc: async () => ({ data: admin, error: null }), from: () => query } as unknown as SupabaseClient;
  };
  assert.equal(await countNewReports(db(true, 3)), 3);
  assert.equal(await countNewReports(db(true, null)), 0);
  assert.equal(await countNewReports(db(false, 1)), null);
  assert.equal(await countNewReports(db(true, null, { message: 'no table' })), null);
});

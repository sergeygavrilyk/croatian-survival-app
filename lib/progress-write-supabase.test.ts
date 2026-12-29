// Тести запису прогресу з офлайн-черги на підставній базі: повтор тієї самої дії нічого не змінює. Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import type { SupabaseClient } from '@supabase/supabase-js';
import { writeMistakeRating, writeReadingCompleted, writeTypicalAnswer } from './progress-write-supabase.ts';

const USER = 'a0000000-0000-4000-8000-0000000000a1';
const ID = 'd0000000-0000-4000-8000-000000000001';
const at = new Date('2026-12-28T10:00:00.250Z');

type Row = Record<string, unknown>;

/** Таблиці в пам'яті: лише те, чим користуються ці дві функції (select … maybeSingle, insert, update … eq). */
function fakeDb(tables: Record<string, Row[]>) {
  let writes = 0;
  const from = (table: string) => {
    const filters: [string, unknown][] = [];
    let patch: Row | null = null;
    const rows = () => (tables[table] ??= []).filter((r) => filters.every(([k, v]) => r[k] === v));
    const query = {
      select: () => query,
      eq(k: string, v: unknown) { filters.push([k, v]); return query; },
      async maybeSingle() { const row = rows()[0]; return { data: row ? { ...row } : null, error: null }; },
      update(p: Row) { patch = p; return query; },
      async insert(row: Row) { writes++; (tables[table] ??= []).push({ id: ID, read_count: 1, ...row }); return { error: null }; },
      // PostgREST повертає час зі зсувом, а не «Z»: порівнювати треба мить, а не рядок
      then(done: (r: { error: null }) => unknown) {
        writes++;
        for (const r of rows()) Object.assign(r, patch);
        return Promise.resolve({ error: null }).then(done);
      },
    };
    return query;
  };
  return { client: { from } as unknown as SupabaseClient, tables, writes: () => writes };
}

test('«Помилки»: та сама відповідь двічі — серія правильних росте один раз', async () => {
  const db = fakeDb({ user_errors: [{ id: ID, user_id: USER, correct_streak: 0, review_count: 2, resolved_at: null, last_reviewed_at: '2026-12-20T10:00:00+00:00' }] });
  const first = await writeMistakeRating(db.client, USER, ID, true, at, { keepNewer: true });
  assert.ok(first.ok && first.changed);
  db.tables.user_errors[0].last_reviewed_at = '2026-12-28T10:00:00.25+00:00';
  const saved = { ...db.tables.user_errors[0] };
  const second = await writeMistakeRating(db.client, USER, ID, true, at, { keepNewer: true });
  assert.ok(second.ok && !second.changed);
  assert.deepEqual(db.tables.user_errors[0], saved);
  // наступна справжня відповідь — застосовується
  const next = await writeMistakeRating(db.client, USER, ID, true, new Date(at.getTime() + 1000), { keepNewer: true });
  assert.ok(next.ok && next.changed);
});

test('читання: той самий результат двічі — лічильник прочитань росте один раз', async () => {
  const db = fakeDb({ reading_texts: [{ id: ID, cefr: 'A1', status: 'PUBLISHED' }], reading_progress: [] });
  const input = { textId: ID, correct: 2, total: 3 };
  const first = await writeReadingCompleted(db.client, USER, input, at);
  assert.ok(first.ok && !first.repeated);
  db.tables.reading_progress[0].completed_at = '2026-12-28T10:00:00.25+00:00';
  const second = await writeReadingCompleted(db.client, USER, input, at);
  assert.ok(second.ok && second.repeated);
  assert.equal(db.tables.reading_progress[0].read_count, 1);
  assert.equal(db.writes(), 1);
  // прочитали ще раз пізніше — рахуємо
  const again = await writeReadingCompleted(db.client, USER, input, new Date(at.getTime() + 60_000));
  assert.ok(again.ok && !again.repeated);
  assert.equal(db.tables.reading_progress[0].read_count, 2);
});

test('«Типові помилки»: неправильна — у «Мої помилки» один раз; повторену пізніше відповідь із черги не скидає', async () => {
  const typical = { id: ID, status: 'PUBLISHED', category: 'gender', title_ua: 'Рід', incorrect_text: 'moj kava', correct_text: 'moja kava', explanation_ua: 'Kava — жіночий рід.' };
  const db = fakeDb({ linguistic_errors: [typical], user_errors: [] });
  const right = await writeTypicalAnswer(db.client, USER, ID, true, at);
  assert.ok(right.ok && !right.savedToMistakes);
  assert.equal(db.writes(), 0);

  const wrong = await writeTypicalAnswer(db.client, USER, ID, false, at, { keepNewer: true });
  assert.ok(wrong.ok && wrong.savedToMistakes);
  assert.equal((await writeTypicalAnswer(db.client, USER, ID, false, at, { keepNewer: true })).ok, true);
  assert.equal(db.tables.user_errors.length, 1);

  Object.assign(db.tables.user_errors[0], { correct_streak: 2, last_reviewed_at: new Date(at.getTime() + 60_000).toISOString() });
  await writeTypicalAnswer(db.client, USER, ID, false, at, { keepNewer: true });
  assert.equal(db.tables.user_errors[0].correct_streak, 2);

  const gone = await writeTypicalAnswer(fakeDb({ linguistic_errors: [] }).client, USER, ID, false, at);
  assert.ok(!gone.ok && gone.permanent);
});

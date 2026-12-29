// Запис говоріння — онлайн і з офлайн-черги — на підставній базі. Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import type { SupabaseClient } from '@supabase/supabase-js';
import { writeSpeakingAttempt, type SpeakingAttemptInput } from './speaking-repo-supabase.ts';

const USER = 'a0000000-0000-4000-8000-0000000000a1';
const SESSION = 'b0000000-0000-4000-8000-000000000001';
const ATTEMPT = 'e0000000-0000-4000-8000-000000000001';
const at = new Date('2026-12-29T10:00:00Z');
type Row = Record<string, unknown>;

/** `errors` — відповіді бази по черзі; закінчилися — вставка вдала */
function fakeDb(...errors: string[]) {
  const rows: Row[] = [];
  const from = () => ({
    async insert(row: Row) {
      const code = errors.shift();
      if (code) return { error: { code, message: code } };
      if (rows.some((r) => r.id && r.id === row.id)) return { error: { code: '23505', message: 'duplicate' } };
      rows.push(row);
      return { error: null };
    },
  });
  return { client: { from } as unknown as SupabaseClient, rows };
}
const attempt = (over: Partial<SpeakingAttemptInput> = {}): SpeakingAttemptInput => ({
  sessionId: SESSION, phraseId: null, targetText: 'Dobar dan', mode: 'produce', transcripts: ['dobar dan'], retryNumber: 0, durationMs: 1200, attemptId: ATTEMPT, ...over,
});

test('спроба з черги: номер — id рядка, час — коли говорили, оцінку рахує сервер; двічі — один рядок', async () => {
  const db = fakeDb();
  assert.equal((await writeSpeakingAttempt(db.client, USER, attempt(), at)).ok, true);
  assert.equal((await writeSpeakingAttempt(db.client, USER, attempt(), at)).ok, true);
  assert.equal(db.rows.length, 1);
  const [row] = db.rows;
  assert.deepEqual([row.id, row.created_at, row.session_id, row.verdict, row.provider], [ATTEMPT, at.toISOString(), SESSION, 'great', 'web_speech']);
});

test('заняття вже немає або воно не своє — спроба зберігається без нього', async () => {
  for (const code of ['23503', '42501']) {
    const db = fakeDb(code);
    assert.equal((await writeSpeakingAttempt(db.client, USER, attempt(), at)).ok, true);
    assert.equal(db.rows[0].session_id, null);
  }
});

test('збій бази — пізніше; порожня фраза чи невідомий режим — прибрати з черги', async () => {
  const permanent = async (db: ReturnType<typeof fakeDb>, input = attempt()) => {
    const res = await writeSpeakingAttempt(db.client, USER, input, at);
    assert.equal(res.ok, false);
    return !res.ok && res.permanent;
  };
  assert.equal(await permanent(fakeDb('57014')), false);
  assert.equal(await permanent(fakeDb('42501', '42501')), false);
  assert.equal(await permanent(fakeDb(), attempt({ targetText: ' ' })), true);
  assert.equal(await permanent(fakeDb(), attempt({ mode: 'free' as never })), true);
});

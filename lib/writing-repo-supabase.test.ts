// Запис письма й листа — онлайн і з офлайн-черги — на підставній базі. Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import type { SupabaseClient } from '@supabase/supabase-js';
import { EXERCISE_SAMPLES } from './exercise-samples.ts';
import { parseLetterTask } from './letter.ts';
import { writeWritingAttempt, type WritingInput } from './writing-repo-supabase.ts';

const USER = 'a0000000-0000-4000-8000-0000000000a1';
const EX = 'd0000000-0000-4000-8000-000000000001';
const LESSON = 'c0000000-0000-0000-0000-000000000001';
const ATTEMPT = 'e0000000-0000-4000-8000-000000000001';
const at = new Date('2026-12-29T10:00:00Z');
const TASK = EXERCISE_SAMPLES.find((e) => e.exercise_type === 'letter')!.task;
const STEPS = parseLetterTask(TASK)!.steps.map((s) => s.example);

type Row = Record<string, unknown>;

function fakeDb(over: { exercise?: Row | null; readError?: string; writeError?: string; mistakesFail?: boolean } = {}) {
  const tables: Record<string, Row[]> = { writing_attempts: [], mediation_attempts: [], user_errors: [] };
  const exercise = over.exercise === undefined ? { id: EX, exercise_type: 'letter', task: TASK } : over.exercise;
  const from = (table: string) => {
    if (table === 'user_errors' && over.mistakesFail) throw new Error('mistakes down');
    const query = {
      select: () => query, eq: () => query, is: () => query, in: () => query,
      limit: async () => ({ data: [], error: null }),
      maybeSingle: async () => (over.readError ? { data: null, error: { message: over.readError } } : { data: exercise, error: null }),
      async insert(input: Row | Row[]) {
        const rows = Array.isArray(input) ? input : [input];
        if (over.writeError && table !== 'user_errors') return { error: { code: '57014', message: over.writeError } };
        if (rows.some((r) => r.id && tables[table].some((t) => t.id === r.id))) return { error: { code: '23505', message: 'duplicate key' } };
        tables[table].push(...rows);
        return { error: null };
      },
    };
    return query;
  };
  return { client: { from } as unknown as SupabaseClient, tables };
}
const letter = (over: Partial<WritingInput> = {}): WritingInput => ({ exerciseId: EX, lessonId: LESSON, text: '', steps: STEPS, outcome: 'correct', inputMode: 'typed', attemptId: ATTEMPT, ...over });

test('лист із черги: номер дії — id рядка, час — коли людина його закінчила', async () => {
  const db = fakeDb();
  assert.deepEqual(await writeWritingAttempt(db.client, USER, letter(), at), { ok: true });
  const [row] = db.tables.writing_attempts;
  assert.deepEqual(
    [row.id, row.created_at, row.user_id, row.lesson_id, row.outcome, row.points_ok, row.points_total],
    [ATTEMPT, at.toISOString(), USER, LESSON, 'correct', STEPS.length, STEPS.length],
  );
  assert.equal(row.text, STEPS.join('\n'));
});

test('той самий лист двічі (відповідь сервера загубилась) — один рядок, і телефон прибирає його з черги', async () => {
  const db = fakeDb();
  await writeWritingAttempt(db.client, USER, letter());
  assert.deepEqual(await writeWritingAttempt(db.client, USER, letter(), at), { ok: true });
  assert.equal(db.tables.writing_attempts.length, 1);
});

test('сторінка, відкрита до оновлення: без номера й часу — їх ставить база', async () => {
  const db = fakeDb();
  assert.equal((await writeWritingAttempt(db.client, USER, letter({ attemptId: undefined }))).ok, true);
  assert.equal('id' in db.tables.writing_attempts[0], false);
  assert.equal('created_at' in db.tables.writing_attempts[0], false);
});

test('збій бази — спробувати пізніше; вправи вже немає чи лист порожній — прибрати з черги', async () => {
  const permanent = async (db: ReturnType<typeof fakeDb>, input = letter()) => {
    const res = await writeWritingAttempt(db.client, USER, input, at);
    assert.equal(res.ok, false);
    return !res.ok && res.permanent;
  };
  assert.equal(await permanent(fakeDb({ readError: 'timeout' })), false);
  assert.equal(await permanent(fakeDb({ writeError: 'timeout' })), false);
  assert.equal(await permanent(fakeDb({ exercise: null })), true);
  assert.equal(await permanent(fakeDb(), letter({ steps: ['', ' '] })), true);
  assert.equal(await permanent(fakeDb(), letter({ exerciseId: 'не uuid' })), true);
});

test('«правильно» вирішує сервер; слова без діакритики — у «Мої помилки», їхній збій лист не повертає', async () => {
  const weak = STEPS.map((s, i) => (i === 1 ? 'Prosli vikend.' : s));
  const db = fakeDb();
  assert.equal((await writeWritingAttempt(db.client, USER, letter({ steps: weak }), at)).ok, true);
  assert.equal(db.tables.writing_attempts[0].outcome, 'wrong');
  assert.ok(db.tables.user_errors.some((r) => r.source === 'writing' && r.user_id === USER));

  const broken = fakeDb({ mistakesFail: true });
  assert.equal((await writeWritingAttempt(broken.client, USER, letter({ steps: weak }), at)).ok, true);
  assert.equal(broken.tables.writing_attempts.length, 1);
});

test('повідомлення з черги: текст, спосіб уведення й номер — у writing_attempts', async () => {
  const task = { situation_ua: 'Привітайтеся з Аною.', points: [{ ua: 'привітання', keys: [['bok']] }], models: ['Bok, Ana!'], hints: [] };
  const db = fakeDb({ exercise: { id: EX, exercise_type: 'write_message', task } });
  const input: WritingInput = { exerciseId: EX, lessonId: LESSON, text: ' Bok, Ana! ', outcome: 'correct', inputMode: 'voice', attemptId: ATTEMPT };
  assert.equal((await writeWritingAttempt(db.client, USER, input, at)).ok, true);
  const [row] = db.tables.writing_attempts;
  assert.deepEqual([row.id, row.text, row.input_mode, row.created_at], [ATTEMPT, 'Bok, Ana!', 'voice', at.toISOString()]);
});

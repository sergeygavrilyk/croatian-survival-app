import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import {
  commentRequired, groupReports, isAppPath, parseReport, REASON_LABELS, REPORT_COMMENT_MAX, REPORT_REASONS, REPORT_TARGETS, reportContext, reportReasons, TARGET_LABELS,
  type ReportRow,
} from './content-reports.ts';
import { aboutExercise } from './report-about.ts';

const ID = '11111111-1111-4111-8111-111111111111';
const LESSON = '22222222-2222-4222-8222-222222222222';
const GOOD = { target: 'exercise', targetId: ID, lessonId: LESSON, reason: 'also_correct', comment: '  Можна й так  ', context: { given: 'boli me zub', path: '/lesson/x?d=1' }, appVersion: 'abc123' };

test('переліки збігаються з CHECK у міграції M40', () => {
  const sql = readFileSync(join(import.meta.dirname, '..', 'supabase/migrations/20261230100000_m40_content_reports.sql'), 'utf8');
  const list = (column: string) => [...sql.match(new RegExp(`check \\(${column} in \\(([^)]*)\\)`))![1].matchAll(/'([^']+)'/g)].map((m) => m[1]);
  assert.deepEqual(list('target'), [...REPORT_TARGETS]);
  assert.deepEqual(list('reason'), [...REPORT_REASONS]);
  assert.match(sql, new RegExp(`char_length\\(comment\\) between 1 and ${REPORT_COMMENT_MAX}\\b`));
});

test('у кожного виду є причини з назвою, без повторів, «Інше» — остання; кожну причину десь можна вибрати', () => {
  const used = new Set<string>();
  for (const target of REPORT_TARGETS) {
    const reasons = reportReasons(target);
    assert.ok(TARGET_LABELS[target], target);
    assert.equal(new Set(reasons).size, reasons.length, target);
    assert.equal(reasons.at(-1), 'other', target);
    for (const r of reasons) {
      assert.ok(REASON_LABELS[r], r);
      used.add(r);
    }
  }
  assert.deepEqual([...used].sort(), [...REPORT_REASONS].sort());
});

test('parseReport: правильне повідомлення — з обрізаними полями', () => {
  assert.deepEqual(parseReport(GOOD), { ...GOOD, comment: 'Можна й так' });
  const long = parseReport({ ...GOOD, comment: 'а'.repeat(900), context: { shown: 'б'.repeat(9000), more: 'x', title: 5 } });
  assert.equal(long?.comment?.length, REPORT_COMMENT_MAX);
  assert.deepEqual(Object.keys(long!.context), ['shown']);
  // Найбільший можливий context вміщується в межу бази (8000 байтів)
  const full = reportContext(Object.fromEntries(['title', 'shown', 'answer', 'given'].map((k) => [k, 'ї'.repeat(9000)])));
  assert.ok(Buffer.byteLength(JSON.stringify(full)) < 8000);
});

test('parseReport: некоректне — null, чужі номери — без них', () => {
  for (const bad of [null, 'x', [], {}, { ...GOOD, target: 'lesson' }, { ...GOOD, reason: 'spam' }, { ...GOOD, reason: 'idea' }, { ...GOOD, target: 'word' }]) {
    assert.equal(parseReport(bad), null, JSON.stringify(bad));
  }
  const loose = parseReport({ ...GOOD, targetId: 'word-1', lessonId: 7, comment: ' ', context: 'x', appVersion: null });
  assert.deepEqual(loose, { target: 'exercise', targetId: null, lessonId: null, reason: 'also_correct', comment: null, context: {}, appVersion: null });
});

test('«Інше», «Маю ідею» й лист про застосунок — лише зі словами людини', () => {
  assert.equal(commentRequired('exercise', 'other'), true);
  assert.equal(commentRequired('app', 'broken'), true);
  assert.equal(commentRequired('exercise', 'broken'), false);
  assert.equal(parseReport({ target: 'app', reason: 'broken' }), null);
  assert.equal(parseReport({ target: 'app', reason: 'broken', comment: 'Не грає звук' })?.comment, 'Не грає звук');
});

test('адреса — лише сторінка нашого сайту', () => {
  for (const ok of ['/', '/lesson/1?d=2#x']) assert.equal(isAppPath(ok), true, ok);
  for (const bad of ['//evil.example', '/\\evil.example', 'https://evil.example', 'javascript:alert(1)', '', '/a b']) assert.equal(isAppPath(bad), false, bad);
  assert.deepEqual(reportContext({ path: 'javascript:alert(1)', given: 'da' }), { given: 'da' });
});

test('aboutExercise: завдання, правильна відповідь і відповідь людини', () => {
  const about = aboutExercise({ id: ID, question_text: 'Складіть', correct_answer: 'Zub me boli.' }, 'boli me zub', 'У лікаря', LESSON);
  assert.deepEqual(about, { target: 'exercise', id: ID, lessonId: LESSON, context: { title: 'У лікаря', shown: 'Складіть', answer: 'Zub me boli.', given: 'boli me zub' } });
});

test('groupReports: про те саме — разом, найновіші — вгорі; листи про застосунок — окремо', () => {
  const row = (id: string, createdAt: string, patch: Partial<ReportRow> = {}): ReportRow => ({
    id, createdAt, status: 'new', target: 'exercise', targetId: ID, lessonId: null, reason: 'also_correct', comment: null, context: { shown: 'Складіть' }, appVersion: null, ...patch,
  });
  const groups = groupReports([
    row('a', '2026-12-01T10:00:00Z'),
    row('b', '2026-12-02T10:00:00Z', { target: 'app', targetId: null, context: { path: '/profile' } }),
    row('c', '2026-12-03T10:00:00Z'),
    row('d', '2026-12-01T09:00:00Z', { target: 'app', targetId: null, context: { path: '/profile' } }),
    row('e', '2026-11-01T09:00:00Z', { target: 'word', targetId: null, context: { shown: 'kruh — хліб' } }),
    row('f', '2026-11-02T09:00:00Z', { target: 'word', targetId: null, context: { shown: 'sir — сир' } }),
  ]);
  assert.deepEqual(groups.map((g) => g.reports.map((r) => r.id)), [['c', 'a'], ['b'], ['d'], ['f'], ['e']]);
});

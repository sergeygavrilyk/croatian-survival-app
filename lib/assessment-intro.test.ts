import { test } from 'node:test';
import assert from 'node:assert/strict';
import { assessmentIntro, type IntroAttemptRow } from './assessment-intro.ts';

const RULES = { passRatio: 0.7, areaMinRatio: 0.5 };
const s = (correct: number, total: number, skipped = 0) => ({ correct, total, skipped });
const row = (over: Partial<IntroAttemptRow> = {}): IntroAttemptRow => ({
  score: '0.737',
  passed: false,
  area_scores: { understand: s(5, 5), produce: s(2, 5, 1), interact: s(2, 4), mediate: s(5, 5) },
  completed_at: '2026-12-14T10:00:00Z',
  ...over,
});

test('вступ перевірки: спроб немає — перший раз', () => {
  assert.deepEqual(assessmentIntro([], RULES), { kind: 'first' });
});

test('вступ перевірки: не пройдено — бал, чого бракувало, навички з порогом', () => {
  const r = assessmentIntro([row()], RULES);
  assert.equal(r.kind, 'retry');
  if (r.kind !== 'retry') return;
  assert.equal(r.lastPct, 74);
  assert.equal(r.note, 'Бракувало однієї відповіді в «Кажу»');
  assert.deepEqual(r.areas.produce, { correct: 2, total: 5, ok: false, needed: 3 });
  assert.deepEqual(r.areas.interact, { correct: 2, total: 4, ok: true, needed: 2 }); // рівно на порозі
});

test('вступ перевірки: говорить остання спроба, хоч рядки й не за часом', () => {
  const low = row({ score: 0.6, completed_at: '2026-12-15T10:00:00Z', area_scores: { understand: s(3, 5), produce: s(3, 5), interact: s(3, 5), mediate: s(3, 5) } });
  const r = assessmentIntro([row(), low, row({ score: 0.1, completed_at: '2026-12-01T10:00:00Z' })], RULES);
  assert.ok(r.kind === 'retry');
  assert.equal(r.lastPct, 60);
  assert.equal(r.note, 'Бракувало двох відповідей загалом');
});

test('вступ перевірки: слабкі кілька навичок або навичка й бал разом', () => {
  const r = assessmentIntro([row({ score: 0.35, area_scores: { understand: s(4, 5), produce: s(1, 5), interact: s(1, 5), mediate: s(3, 5) } })], RULES);
  assert.ok(r.kind === 'retry');
  assert.equal(r.note, 'Варто підтягнути «Кажу» і «Спілкуюся»');
  const one = assessmentIntro([row({ score: 0.6, area_scores: { understand: s(4, 5), produce: s(1, 5), interact: s(3, 5), mediate: s(4, 5) } })], RULES);
  assert.ok(one.kind === 'retry');
  assert.equal(one.note, 'Варто підтягнути «Кажу»');
});

test('вступ перевірки: пройдено хоч раз — найкращий пройдений бал, пізніша невдала спроба не скасовує', () => {
  const rows = [
    row({ score: 1, passed: true, completed_at: '2026-10-17T10:00:00Z' }),
    row({ score: 0.75, completed_at: '2026-12-15T10:00:00Z' }),
  ];
  assert.deepEqual(assessmentIntro(rows, RULES), { kind: 'passed', bestPct: 100 });
  // Бал вищий, але навичка нижче порогу (не пройдено) — показуємо бал пройденої спроби
  assert.deepEqual(assessmentIntro([row({ score: 0.72, passed: true }), row({ score: 0.9 })], RULES), { kind: 'passed', bestPct: 72 });
});

test('вступ перевірки: стара чи зіпсована спроба без балів за навичками — без вигаданих причин', () => {
  for (const area_scores of [null, {}, 'x', { produce: null }, { produce: { correct: 'a', total: -2 } }]) {
    const r = assessmentIntro([row({ score: null, area_scores })], RULES);
    assert.deepEqual(r, { kind: 'retry', lastPct: 0, note: 'Спробуймо ще раз', areas: {} });
  }
});

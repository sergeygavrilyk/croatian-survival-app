import { test } from 'node:test';
import assert from 'node:assert/strict';
import { higherLevel, skillProgressRows, skillScores, skillsOverview } from './skill-progress.ts';

const items = [
  { id: 'l1', skill: 'listening' }, { id: 'l2', skill: 'listening' }, { id: 'l3', skill: 'listening' },
  { id: 'w1', skill: 'writing' }, { id: 's1', skill: 'speaking' }, { id: 'x', skill: 'unknown' },
];
const graded = [
  { item_id: 'l1', correct: true, skipped: false }, { item_id: 'l2', correct: true, skipped: false },
  { item_id: 'l3', correct: false, skipped: false }, { item_id: 'w1', correct: true, skipped: false },
  { item_id: 's1', correct: false, skipped: true }, { item_id: 'x', correct: true, skipped: false },
];

test('skillScores: правильні / усього за навичкою; пропущене говоріння й невідома навичка — не рахуються', () => {
  const s = skillScores(items, graded);
  assert.deepEqual(s.get('listening'), { correct: 2, total: 3 });
  assert.deepEqual(s.get('writing'), { correct: 1, total: 1 });
  assert.equal(s.has('speaking'), false);
  assert.equal(s.size, 2);
});

test('skillProgressRows: бал — останній результат; рівень — лише з фіналу ≥ 70 %', () => {
  const s = skillScores(items, graded);
  assert.deepEqual(skillProgressRows('final', 'A1', s, []), [
    { skill: 'listening', level_estimate: null, xp_or_score: 67 },
    { skill: 'writing', level_estimate: 'A1', xp_or_score: 100 },
  ]);
  // перевірка модуля чи середини рівня не ставить
  assert.deepEqual(skillProgressRows('mid', 'A1', s, []).map((r) => r.level_estimate), [null, null]);
  assert.deepEqual(skillProgressRows('module', 'A1', s, []).map((r) => r.level_estimate), [null, null]);
});

test('skillProgressRows: рівень не знижується', () => {
  const s = skillScores(items, graded);
  const rows = skillProgressRows('final', 'A0', s, [{ skill: 'listening', level_estimate: 'A1' }, { skill: 'writing', level_estimate: 'A1' }]);
  assert.deepEqual(rows.map((r) => r.level_estimate), ['A1', 'A1']);
  const up = skillProgressRows('final', 'A2', s, [{ skill: 'writing', level_estimate: 'A1' }]);
  assert.equal(up.find((r) => r.skill === 'writing')?.level_estimate, 'A2');
});

test('higherLevel: порядок рівнів, невідомий ігнорується', () => {
  assert.equal(higherLevel('A0', 'A2'), 'A2');
  assert.equal(higherLevel('B1', 'A2'), 'B1');
  assert.equal(higherLevel(null, 'A1'), 'A1');
  assert.equal(higherLevel('X', null), null);
});

const row = (skill: string, xp_or_score: number | null, updated_at = '2026-12-14T10:00:00Z', level_estimate: string | null = null) => ({ skill, xp_or_score, updated_at, level_estimate });

test('«Навички»: шість навичок перевірок по порядку; без балу — «ще не перевіряли»; поріг 70 %', () => {
  const o = skillsOverview([row('writing', 40), row('listening', 100), row('reading', 70), row('interaction', 69), row('unknown', 100)], null);
  assert.deepEqual(o.checks?.skills.map((s) => [s.skill, s.percent, s.ok]), [
    ['listening', 100, true], ['reading', 70, true], ['speaking', null, false], ['writing', 40, false], ['interaction', 69, false], ['mediation', null, false],
  ]);
  assert.equal(o.checks?.at, '2026-12-14T10:00:00Z');
  assert.equal(o.placement, null);
});

test('«Навички»: рівень — лише відомий код; давніша навичка має свою дату', () => {
  const o = skillsOverview([row('listening', 90, '2026-12-14T10:00:00Z', 'A1'), row('reading', 80, '2026-12-14T09:00:00+00:00', 'Z9'), row('speaking', 0, '2026-11-02T10:00:00Z')], null);
  assert.deepEqual(o.checks?.skills.slice(0, 3).map((s) => [s.level, s.earlier, s.percent]), [
    ['A1', null, 90], [null, null, 80], [null, '2026-11-02T10:00:00Z', 0],
  ]);
});

test('«Навички»: тест рівня — слова й граматика; читання — лише поки його не міряла перевірка', () => {
  const t = { completed_at: '2026-10-13T10:00:00Z', skill_profile: { grammar: { total: 10, correct: 7 }, reading: { total: 6, correct: 5 }, vocabulary: { total: 8, correct: 7 } } };
  assert.deepEqual(skillsOverview([row('reading', 100)], t).placement?.skills.map((s) => [s.skill, s.percent, s.ok]), [['vocabulary', 88, true], ['grammar', 70, true]]);

  const noReading = skillsOverview([row('writing', 40)], t);
  assert.deepEqual(noReading.placement?.skills.map((s) => s.skill), ['vocabulary', 'grammar', 'reading']);
  assert.equal(noReading.checks?.skills.some((s) => s.skill === 'reading'), false);

  assert.equal(skillsOverview([], t).checks, null);
  for (const bad of [null, {}, { grammar: 0.5 }, { grammar: { total: 0, correct: 0 } }]) assert.equal(skillsOverview([], { ...t, skill_profile: bad }).placement, null);
});

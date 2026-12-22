import { test } from 'node:test';
import assert from 'node:assert/strict';
import { buildDayPlan, lessonPart, parsePartRecord, parsePracticeDone, type DayPlanInput, type PlanLesson, type PlanPractice } from './day-plan.ts';
import { DAILY_GOALS } from './onboarding.ts';
import { REVIEW_CAP } from './day-plan.ts';

const lesson = (id: string, minutes = 15): PlanLesson => ({ id, title: `Урок ${id}`, moduleOrder: 3, minutes });
const practice: PlanPractice = { key: 'phr_work_A0_0', title: 'пригадати 6 фраз', question: null, meta: '', minutes: 2 };
const input = (over: Partial<DayPlanInput>): DayPlanInput => ({
  dailyMinutes: 15,
  due: 12,
  reviewedToday: 0,
  completedToday: [],
  upcoming: [lesson('22'), lesson('23')],
  ahead: null,
  practice,
  practiceDone: false,
  practicedYesterday: false,
  ...over,
});
const brief = (i: Partial<DayPlanInput>) =>
  buildDayPlan(input(i)).map((s) => `${s.kind}${s.kind === 'lesson' ? ` ${s.lesson.id}` : ''}${s.done ? ' ✓' : ''} ${s.minutes}${s.kind === 'lesson' && s.partial ? ' частина' : ''}`);

test('для кожної щоденної цілі є норма повторення', () => {
  assert.deepEqual(Object.keys(REVIEW_CAP).map(Number), DAILY_GOALS.map((d) => d.minutes));
});

test('15 хвилин: повторення, частина уроку, практика — разом 15', () => {
  assert.deepEqual(brief({}), ['review 3', 'lesson 22 10 частина', 'practice 2']);
  assert.deepEqual(brief({ due: 0, practice: null }), ['lesson 22 15']);
  assert.deepEqual(brief({ dailyMinutes: null }), brief({}));
});

test('слів багато — лише норма дня; повторене сьогодні зараховано', () => {
  const words = (i: Partial<DayPlanInput>) => {
    const s = buildDayPlan(input(i))[0];
    return s.kind === 'review' ? [s.words, s.done] : null;
  };
  assert.deepEqual(words({ due: 150 }), [20, false]);
  assert.deepEqual(words({ due: 140, reviewedToday: 10 }), [10, false]);
  assert.deepEqual(words({ due: 130, reviewedToday: 20 }), [20, true]);
  assert.deepEqual(words({ due: 0, reviewedToday: 7 }), [7, true]);
  assert.equal(words({ due: 0 }), null);
});

test('30 і 60 хвилин: урок цілий, на 60 — два уроки, якщо другий вміщується', () => {
  assert.deepEqual(brief({ dailyMinutes: 30 }), ['review 3', 'lesson 22 15', 'practice 2']);
  assert.deepEqual(brief({ dailyMinutes: 60 }), ['review 3', 'lesson 22 15', 'lesson 23 15', 'practice 2']);
  assert.deepEqual(brief({ dailyMinutes: 60, due: 300, upcoming: [lesson('22', 30), lesson('23', 30)] }), ['review 15', 'lesson 22 30', 'practice 2']);
});

test('5 хвилин: по черзі — день практика, день частина уроку', () => {
  assert.deepEqual(brief({ dailyMinutes: 5 }), ['review 3', 'practice 2']);
  assert.deepEqual(brief({ dailyMinutes: 5, practicedYesterday: true }), ['review 3', 'lesson 22 5 частина']);
  assert.deepEqual(brief({ dailyMinutes: 5, practiceDone: true }), ['review 3', 'practice ✓ 2']);
  assert.deepEqual(brief({ dailyMinutes: 5, practice: null }), ['review 3', 'lesson 22 5 частина']);
  assert.deepEqual(brief({ dailyMinutes: 5, upcoming: [] }), ['review 3', 'practice 2']);
});

test('пройдений сьогодні урок — з галочкою, нового того ж дня не додаємо', () => {
  assert.deepEqual(brief({ completedToday: [lesson('22')], upcoming: [lesson('23')], practiceDone: true }), ['review 3', 'lesson 22 ✓ 15', 'practice ✓ 2']);
});

test('практика закінчилась — урок за метою наперед замість програмного', () => {
  const steps = buildDayPlan(input({ practice: null, ahead: lesson('50') }));
  const l = steps.find((s) => s.kind === 'lesson');
  assert.ok(l?.kind === 'lesson' && l.ahead && l.lesson.id === '50');
  assert.equal(steps.filter((s) => s.kind === 'lesson').length, 1);
});

test('рівень пройдено, слів і практики немає — плану немає', () => {
  assert.deepEqual(brief({ due: 0, upcoming: [], practice: null }), []);
});

test('урок на два дні: дійшли до вправ сьогодні — частину зроблено, завтра — лишилися вправи', () => {
  const at = (stage: string, day: string) => ({ stage, day });
  assert.equal(lessonPart('22', null, null, '2026-12-22'), 'none');
  assert.equal(lessonPart('22', at('dialogue', '2026-12-22'), null, '2026-12-22'), 'none');
  assert.equal(lessonPart('22', at('practice', '2026-12-22'), null, '2026-12-22'), 'today');
  assert.equal(lessonPart('22', at('practice', '2026-12-21'), null, '2026-12-22'), 'earlier');
  // наступного дня відкрили той самий урок: місце — вже сьогоднішнє, а запис пам'ятає вчора
  assert.equal(lessonPart('22', at('practice', '2026-12-22'), { lessonId: '22', day: '2026-12-21' }, '2026-12-22'), 'earlier');
  assert.equal(lessonPart('23', at('practice', '2026-12-22'), { lessonId: '22', day: '2026-12-21' }, '2026-12-22'), 'today');
});

test('записи на телефоні: зіпсоване — null', () => {
  assert.deepEqual(parsePartRecord('{"lessonId":"22","day":"2026-12-22"}'), { lessonId: '22', day: '2026-12-22' });
  assert.deepEqual(parsePracticeDone('{"practice":"phr_work_A0_0","at":5}'), { practice: 'phr_work_A0_0', at: 5 });
  for (const bad of [null, '', '{', '[]', '5', '{"day":1}']) {
    assert.equal(parsePartRecord(bad), null);
    assert.equal(parsePracticeDone(bad), null);
  }
});

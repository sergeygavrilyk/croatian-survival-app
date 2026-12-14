import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  areaList,
  atThreshold,
  correctNeeded,
  lessonsToShow,
  missingAnswers,
  moreCorrect,
  moreReviewLabel,
  orderedAreas,
  practiceLabel,
  resultSummary,
  wrongLessonAreas,
  type ResultInput,
} from './assessment-result.ts';
import { emptyAreaScores } from './assessment.ts';

function input(over: Partial<ResultInput> = {}): ResultInput {
  const areaScores = emptyAreaScores();
  areaScores.understand = { correct: 5, total: 5, skipped: 0 };
  areaScores.produce = { correct: 2, total: 5, skipped: 1 };
  areaScores.interact = { correct: 2, total: 4, skipped: 0 };
  areaScores.mediate = { correct: 5, total: 5, skipped: 0 };
  return {
    passed: false,
    score: 14 / 19,
    correct: 14,
    total: 19,
    passRatio: 0.7,
    areaMinRatio: 0.5,
    areaScores,
    weakAreas: ['produce'],
    ...over,
  };
}

test('correctNeeded: скільки правильних до порогу', () => {
  assert.equal(correctNeeded(2, 5, 0.5), 1); // 2,5 → 3
  assert.equal(correctNeeded(2, 4, 0.5), 0); // рівно на порозі
  assert.equal(correctNeeded(14, 19, 0.7), 0);
  assert.equal(correctNeeded(12, 19, 0.7), 2); // 13,3 → 14
  assert.equal(correctNeeded(14, 20, 0.7), 0); // 0,7 × 20 = 14 без похибки
  assert.equal(correctNeeded(0, 0, 0.7), 0);
  assert.equal(correctNeeded(1, 3, Number.NaN), 0);
});

test('missingAnswers і moreCorrect: слова й відмінки', () => {
  assert.equal(missingAnswers(1), 'однієї відповіді');
  assert.equal(missingAnswers(2), 'двох відповідей');
  assert.equal(missingAnswers(4), 'чотирьох відповідей');
  assert.equal(missingAnswers(7), '7 відповідей');
  assert.equal(moreCorrect(1), 'Ще 1 правильна');
  assert.equal(moreCorrect(3), 'Ще 3 правильні');
  assert.equal(moreCorrect(5), 'Ще 5 правильних');
});

test('areaList: одна, дві, три навички', () => {
  assert.equal(areaList(['produce']), '«Кажу»');
  assert.equal(areaList(['produce', 'interact']), '«Кажу» і «Спілкуюся»');
  assert.equal(areaList(['understand', 'produce', 'interact']), '«Розумію», «Кажу» і «Спілкуюся»');
});

test('resultSummary: загалом пройдено, бракує однієї в «Кажу» (випадок зі скриншота)', () => {
  const s = resultSummary(input());
  assert.equal(s.headline, 'Майже! Бракує однієї відповіді в «Кажу»');
  assert.equal(s.overallNeeded, 0);
  assert.deepEqual(s.weak, [{ area: 'produce', needed: 1 }]);
  assert.equal(s.skipped, 1);
});

test('resultSummary: бракує загалом, навички в нормі', () => {
  const s = resultSummary(input({ correct: 12, score: 12 / 19, weakAreas: [] }));
  assert.equal(s.headline, 'Майже! Бракує двох відповідей загалом');
  assert.equal(s.overallNeeded, 2);
  assert.deepEqual(s.weak, []);
});

test('resultSummary: кілька слабких навичок і низький бал', () => {
  const s = resultSummary(input({ correct: 7, score: 7 / 19, weakAreas: ['interact', 'produce'] }));
  assert.equal(s.headline, 'Крок за кроком! Підтягніть «Кажу» і «Спілкуюся»');
  assert.deepEqual(
    s.weak.map((w) => w.area),
    ['produce', 'interact'],
  );
});

test('resultSummary: пройдено і нічого не зараховано', () => {
  assert.equal(resultSummary(input({ passed: true, weakAreas: [] })).headline, 'Пройдено!');
  assert.equal(resultSummary(input({ passed: true, weakAreas: [] })).overallNeeded, 0);
  assert.equal(
    resultSummary(input({ correct: 0, total: 0, score: 0, weakAreas: [] })).headline,
    'Відповідей не зараховано — спробуйте ще раз',
  );
});

test('orderedAreas і atThreshold', () => {
  assert.deepEqual(orderedAreas(['interact']), ['interact', 'understand', 'produce', 'mediate']);
  assert.deepEqual(orderedAreas([]), ['understand', 'produce', 'interact', 'mediate']);
  assert.equal(atThreshold({ correct: 2, total: 4, skipped: 0 }, 0.5), true);
  assert.equal(atThreshold({ correct: 3, total: 4, skipped: 0 }, 0.5), false);
  assert.equal(atThreshold({ correct: 0, total: 0, skipped: 1 }, 0.5), false);
});

test('wrongLessonAreas: лише помилки (не пропуски) з уроком', () => {
  const items = [
    { id: 'i1', lesson_id: 'L1' },
    { id: 'i2', lesson_id: 'L1' },
    { id: 'i3', lesson_id: 'L5' },
    { id: 'i4', lesson_id: null },
    { id: 'i5', lesson_id: 'L9' },
  ];
  const graded = [
    { item_id: 'i1', area: 'produce' as const, correct: false, skipped: false },
    { item_id: 'i2', area: 'interact' as const, correct: false, skipped: false },
    { item_id: 'i3', area: 'produce' as const, correct: true, skipped: false },
    { item_id: 'i4', area: 'produce' as const, correct: false, skipped: false },
    { item_id: 'i5', area: 'produce' as const, correct: false, skipped: true },
  ];
  assert.deepEqual([...wrongLessonAreas(items, graded)], [['L1', ['produce', 'interact']]]);
});

test('lessonsToShow: уроки слабкої навички першими, заголовок під неї', () => {
  const lessons = [
    { id: 'L5', title_ua: 'Урок 5', areas: ['understand' as const] },
    { id: 'L1', title_ua: 'Урок 1', areas: ['produce' as const] },
    { id: 'L9', title_ua: 'Урок 9', areas: ['interact' as const, 'produce' as const] },
  ];
  const one = lessonsToShow(lessons, ['produce']);
  assert.equal(one.heading, 'Повторити для «Кажу»');
  assert.deepEqual(one.lessons.map((l) => l.id), ['L1', 'L9', 'L5']);
  assert.equal(lessonsToShow(lessons, ['mediate']).heading, 'Що повторити');
  assert.equal(lessonsToShow(lessons, ['produce', 'interact']).heading, 'Що повторити');
  assert.equal(lessonsToShow(lessons, []).heading, 'Що повторити');
});

test('practiceLabel і moreReviewLabel', () => {
  assert.equal(practiceLabel(4), 'Потренувати 4 помилки · ~2 хв');
  assert.equal(practiceLabel(1), 'Потренувати 1 помилку · ~1 хв');
  assert.equal(practiceLabel(5), 'Потренувати 5 помилок · ~3 хв');
  assert.equal(moreReviewLabel(3, 14), 'Ще 3 помилки й 14 інших відповідей');
  assert.equal(moreReviewLabel(0, 1), 'Ще 1 інша відповідь');
  assert.equal(moreReviewLabel(1, 0), 'Ще 1 помилка');
  assert.equal(moreReviewLabel(0, 0), '');
});

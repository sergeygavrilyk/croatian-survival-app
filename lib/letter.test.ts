import { test } from 'node:test';
import assert from 'node:assert/strict';
import { checkLetter, checkStep, letterSentences, letterText, letterWords, MAX_LETTER, parseLetterTask, roomForStep } from './letter.ts';

const STEP = {
  title_ua: 'Враження', q_ua: 'Що сподобалося і чому?', starters: ['Najviše mi se svidjelo…'], hints: ['jer'],
  points: [
    { ua: 'що сподобалося', keys: [['svid']] },
    { ua: 'причина', keys: [['jer='], ['zato sto=']], tip_ua: 'Додайте «jer»' },
  ],
  example: 'Najviše mi se svidjelo more jer je bilo toplo.',
};
const RAW = { reread_ua: 'Чи всюди минулий час?', steps: [STEP, STEP, STEP] };

test('завдання: коректне розбирається, підказка — у своєму пункті', () => {
  const t = parseLetterTask(RAW)!;
  assert.equal(t.steps.length, 3);
  assert.equal(t.reread_ua, 'Чи всюди минулий час?');
  assert.equal(t.steps[0].points[0].tip_ua, undefined);
  assert.equal(t.steps[0].points[1].tip_ua, 'Додайте «jer»');
});

test('завдання: некоректне — null (урок не ламається)', () => {
  const broken = (patch: object) => parseLetterTask({ steps: [STEP, STEP, { ...STEP, ...patch }] });
  assert.equal(parseLetterTask(null), null);
  assert.equal(parseLetterTask({ steps: [STEP, STEP] }), null, 'менше 3 кроків');
  assert.equal(parseLetterTask({ steps: Array(9).fill(STEP) }), null, 'понад 8 кроків');
  assert.equal(broken({ points: [] }), null);
  assert.equal(broken({ points: [STEP.points[0], { ua: 'без ключів' }] }), null, 'пункт без ключів не губимо мовчки');
  assert.equal(broken({ example: '' }), null);
  assert.equal(broken({ example: 'Приклад українською' }), null);
  assert.equal(broken({ q_ua: ' ' }), null);
});

test('крок: чого бракує, діакритики зі зразка, порожнє — не оцінюємо', () => {
  const step = parseLetterTask(RAW)!.steps[0];
  const half = checkStep(step, 'Najvise mi se svidjelo more.');
  assert.deepEqual(half.points.map((p) => p.done), [true, false]);
  assert.equal(half.correct, false);
  assert.deepEqual(half.diacritics, [{ written: 'Najvise', correct: 'najviše' }]);
  assert.equal(checkStep(step, 'Svidjelo mi se more jer je toplo.').correct, true);
  assert.equal(checkStep(step, 'jer').tooShort, true);
});

test('порада: пункт зараховано, але поруч — як пишуть частіше; звичайна відповідь — без поради', () => {
  const point = { ua: 'привітання', keys: [['drag'], ['bok=']], advice: { keys: [['dobar dan=']], ua: 'Частіше — «Bok»' } };
  const task = (p: object) => parseLetterTask({ steps: [{ ...STEP, points: [p] }, STEP, STEP] });
  const step = task(point)!.steps[0];
  assert.deepEqual(checkStep(step, 'Dobar dan, Ana!').points, [{ ua: 'привітання', done: true, advice_ua: 'Частіше — «Bok»' }]);
  assert.equal(checkStep(step, 'Dobar dan, Ana!').correct, true);
  assert.deepEqual(checkStep(step, 'Draga Ana, dobar dan!').points, [{ ua: 'привітання', done: true }]);
  assert.deepEqual(checkStep(step, 'Kako si, Ana?').points, [{ ua: 'привітання', done: false }]);
  assert.equal(task({ ...point, advice: { keys: [['dobar dan=']] } }), null, 'порада без тексту');
  assert.equal(task({ ...point, advice: { ua: 'Частіше — «Bok»', keys: [] } }), null, 'порада без ключів');
});

test('лист: зараховано, лише коли головне є в кожному кроці; діакритики — без повторів', () => {
  const t = parseLetterTask(RAW)!;
  const good = 'Najvise mi se svidio grad jer je lijep.';
  assert.deepEqual(checkLetter(t, [good, good, good]), {
    steps: [true, true, true], done: 3, total: 3, correct: true, diacritics: [{ written: 'Najvise', correct: 'najviše' }],
  });
  const gap = checkLetter(t, [good, 'Lijepo je bilo.']);
  assert.deepEqual([gap.steps, gap.correct], [[true, false, false], false]);
});

test('увесь лист уміщується в один запис бази', () => {
  const parts = ['a'.repeat(400), 'b'.repeat(300), ''];
  const room = roomForStep(parts, 2);
  assert.equal(letterText([parts[0], parts[1], 'c'.repeat(room)]).length, MAX_LETTER);
  assert.equal(roomForStep(['a'.repeat(1000), ''], 1), 0);
});

test('слова й речення для озвучення', () => {
  assert.equal(letterWords(['Draga Ana, kako si?', ' ', 'Dobro.']), 5);
  assert.deepEqual(letterSentences(['Draga Ana, kako si? Dobro sam!', '', 'Bok']), ['Draga Ana, kako si?', 'Dobro sam!', 'Bok']);
  const long = letterSentences(['riječ '.repeat(80)]);
  assert.ok(long.length > 1 && long.every((s) => s.length <= 180));
  assert.equal(long.join(' ').split(' ').length, 80, 'жодного слова не загублено');
});

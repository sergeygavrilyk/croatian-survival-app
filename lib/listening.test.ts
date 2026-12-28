import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  allAnswered, answerTurns, checkShortAnswer, DEFAULT_MAX_PLAYS, durationLabel, estimateSeconds, LISTENING_MAX_LINE, markedLine, normalizeShortAnswer, parseListeningTask, playsLeft,
  scoreListening, withShuffledOptions,
} from './listening.ts';
import { seededRandom } from './random.ts';

const FERRY = {
  kind: 'announcement',
  situation_ua: 'Ви в порту в Спліті. Слухайте оголошення.',
  script: [
    { hr: 'Poštovani putnici, trajekt za Supetar kasni trideset minuta zbog jakog vjetra.', ua: 'Шановні пасажири, пором до Супетара запізнюється на тридцять хвилин через сильний вітер.' },
    { hr: 'Novo vrijeme polaska je jedanaest i trideset.', ua: 'Новий час відправлення — одинадцята тридцять.' },
  ],
  questions: [
    { q_ua: 'Чому пором запізнюється?', options: ['через сильний вітер', 'через ремонт', 'через страйк'], correct: 0, answer_turn: 0 },
    { q_ua: 'Коли новий час відправлення?', answer_text: '11.30', accept: ['11:30', 'пів на дванадцяту'], answer_turn: 1 },
  ],
};

test('завдання: коректне розбирається, max_plays за замовчуванням 3', () => {
  const t = parseListeningTask(FERRY);
  assert.ok(t);
  assert.equal(t.kind, 'announcement');
  assert.equal(t.script.length, 2);
  assert.equal(t.script[0].speaker, undefined);
  assert.equal(t.max_plays, DEFAULT_MAX_PLAYS);
  assert.equal(t.questions[0].kind, 'choice');
  assert.equal(t.questions[1].kind, 'short');
  assert.deepEqual([...answerTurns(t)], [0, 1]);
});

test('завдання: некоректне — null (урок не ламається)', () => {
  assert.equal(parseListeningTask(null), null);
  assert.equal(parseListeningTask([]), null);
  assert.equal(parseListeningTask({ ...FERRY, kind: 'song' }), null);
  assert.equal(parseListeningTask({ ...FERRY, situation_ua: ' ' }), null);
  assert.equal(parseListeningTask({ ...FERRY, script: [] }), null);
  assert.equal(parseListeningTask({ ...FERRY, script: [{ hr: 'x'.repeat(LISTENING_MAX_LINE + 1), ua: 'щось' }] }), null);
  assert.equal(parseListeningTask({ ...FERRY, script: [{ hr: 'Добрий день.', ua: 'Добрий день.' }] }), null, 'кирилиця в хорватському');
  assert.equal(parseListeningTask({ ...FERRY, script: [{ hr: 'Dobar dan.', ua: '' }] }), null);
  assert.equal(parseListeningTask({ ...FERRY, questions: [] }), null);
  assert.equal(parseListeningTask({ ...FERRY, questions: [{ q_ua: 'Що?', options: ['a', 'a'], correct: 0 }] }), null, 'повтор варіанта');
  assert.equal(parseListeningTask({ ...FERRY, questions: [{ q_ua: 'Що?', options: ['a', 'b'], correct: 2 }] }), null);
  assert.equal(parseListeningTask({ ...FERRY, questions: [{ q_ua: 'Що?', options: ['a'], correct: 0 }] }), null);
  assert.equal(parseListeningTask({ ...FERRY, questions: [{ q_ua: 'Що?' }] }), null, 'ні варіантів, ні відповіді');
});

test('завдання: max_plays у межах 1–5, хибний answer_turn відкидається', () => {
  assert.equal(parseListeningTask({ ...FERRY, max_plays: 9 })!.max_plays, 5);
  assert.equal(parseListeningTask({ ...FERRY, max_plays: 0 })!.max_plays, 1);
  const t = parseListeningTask({ ...FERRY, questions: [{ q_ua: 'Що?', options: ['a', 'b'], correct: 1, answer_turn: 7 }] })!;
  assert.equal(t.questions[0].answer_turn, undefined);
});

test('коротка відповідь: час, діакритика, регістр', () => {
  assert.equal(normalizeShortAnswer(' 11.30 '), '11:30');
  assert.equal(normalizeShortAnswer('11 i 30'), '11:30');
  assert.equal(normalizeShortAnswer('11h30'), '11:30');
  assert.equal(normalizeShortAnswer('Šibenik.'), 'sibenik');
  const q = { answer_text: '11.30', accept: ['пів на дванадцяту'] };
  assert.equal(checkShortAnswer('11:30', q), true);
  assert.equal(checkShortAnswer('11,30', q), true);
  assert.equal(checkShortAnswer('Пів на дванадцяту', q), true);
  assert.equal(checkShortAnswer('11.00', q), false);
  assert.equal(checkShortAnswer('  ', q), false);
  assert.equal(checkShortAnswer('supetar', { answer_text: 'Supetar', accept: [] }), true);
});

test('оцінка: усі правильні — correct, інакше wrong', () => {
  const t = parseListeningTask(FERRY)!;
  assert.deepEqual(scoreListening(t, [0, '11:30']), { results: [true, true], correct: 2, total: 2, outcome: 'correct' });
  assert.deepEqual(scoreListening(t, [1, '11:30']), { results: [false, true], correct: 1, total: 2, outcome: 'wrong' });
  assert.deepEqual(scoreListening(t, [null, null]), { results: [false, false], correct: 0, total: 2, outcome: 'wrong' });
  assert.equal(allAnswered(t, [0, '11:30']), true);
  assert.equal(allAnswered(t, [0, ' ']), false);
  assert.equal(allAnswered(t, [null, '11:30']), false);
});

test('прослуховування: лишилось не менше нуля', () => {
  assert.equal(playsLeft(0, 3), 3);
  assert.equal(playsLeft(3, 3), 0);
  assert.equal(playsLeft(5, 3), 0);
});

test('варіанти в питаннях перемішано: правильний лишається правильним, коротка відповідь — без змін', () => {
  const task = parseListeningTask(FERRY)!;
  const places = new Set<number>();
  for (let i = 0; i < 40; i++) {
    const [choice, short] = withShuffledOptions(task, seededRandom(`пором:${i}`)).questions;
    assert.ok(choice.kind === 'choice');
    assert.equal(choice.options[choice.correct], 'через сильний вітер');
    assert.equal(choice.options.length, 3);
    assert.deepEqual(short, task.questions[1]);
    places.add(choice.correct);
  }
  assert.equal(places.size, 3);
  assert.deepEqual(task.questions[0], parseListeningTask(FERRY)!.questions[0], 'саме завдання не змінюється');
});

// ---------------------------------------------------------------- довге слухання (B1)
const LINES = ['Dobro jutro.', 'Nova linija povezuje kolodvor i bolnicu.', 'Polazi svakih dvadeset minuta.', 'Bok.', 'Bok.', 'Bok.', 'Bok.', 'Bok.'];
const LONG = {
  kind: 'news', long: true, situation_ua: 'Новини на радіо.',
  script: LINES.map((hr) => ({ hr, ua: 'переклад' })),
  questions: [
    { q_ua: 'Що з’єднує?', options: ['вокзал', 'порт'], correct: 0, answer_turn: 1, answer_hr: 'kolodvor i bolnicu' },
    { q_ua: 'Як часто?', answer_text: '20 хвилин', keys: [['20='], ['dvadeset=']], answer_turn: 2 },
    { q_ua: 'Що?', options: ['a', 'b'], correct: 0 },
    { q_ua: 'Де?', options: ['a', 'b'], correct: 1 },
  ],
};

test('довге слухання: 8–12 реплік і рівно 4 запитання, інакше — null; звичайне — без змін', () => {
  assert.equal(parseListeningTask(LONG)!.long, true);
  assert.equal(parseListeningTask(FERRY)!.long, false);
  assert.equal(parseListeningTask({ ...LONG, script: LONG.script.slice(0, 7) }), null);
  assert.equal(parseListeningTask({ ...LONG, questions: LONG.questions.slice(0, 3) }), null);
});

test('своїми словами: зараховуємо за ключем, цілим числом', () => {
  const q = parseListeningTask(LONG)!.questions[1];
  assert.ok(q.kind === 'short');
  for (const ok of ['20', 'svakih dvadeset minuta', 'кожні 20 хвилин', 'Svakih 20 min.']) assert.equal(checkShortAnswer(ok, q), true, ok);
  for (const no of ['200', 'svaki sat', '']) assert.equal(checkShortAnswer(no, q), false, no);
  assert.equal(checkShortAnswer('o 11.30 polazi', { answer_text: '11.30', accept: [] }), false, 'без ключів — лише збіг цілком');
});

test('підсвічування: слова-відповідь, а без них — уся репліка; чужого фрагмента не приймаємо', () => {
  const t = parseListeningTask(LONG)!;
  assert.deepEqual(markedLine(t, 1), [
    { text: 'Nova linija povezuje ', mark: false }, { text: 'kolodvor i bolnicu', mark: true }, { text: '.', mark: false },
  ]);
  assert.deepEqual(markedLine(t, 2), [{ text: LINES[2], mark: true }]);
  assert.deepEqual(markedLine(t, 0), [{ text: LINES[0], mark: false }]);
  const odd = parseListeningTask({ ...LONG, questions: [{ ...LONG.questions[0], answer_hr: 'nema toga' }, ...LONG.questions.slice(1)] })!;
  assert.equal(odd.questions[0].answer_hr, undefined);
});

test('тривалість — приблизна', () => {
  assert.equal(durationLabel(30), 'менше хвилини');
  assert.equal(durationLabel(60), 'приблизно хвилина');
  assert.equal(durationLabel(80), 'трохи більше хвилини');
  assert.equal(durationLabel(115), 'приблизно 2 хвилини');
  assert.ok(estimateSeconds([{ hr: 'a'.repeat(130) }, { hr: 'a'.repeat(130) }]) >= 20);
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { exerciseProblems, type CheckedExercise } from './content-check.ts';

const problems = (e: CheckedExercise) => exerciseProblems(e);
/** Є помилка з таким текстом — і лише вона */
const only = (e: CheckedExercise, needle: RegExp) => {
  const got = problems(e);
  assert.equal(got.length, 1, JSON.stringify(got));
  assert.match(got[0], needle);
};

const FIX: CheckedExercise = {
  exercise_type: 'fix_error',
  question_text: 'Jučer sam dva sata napisala zadaću.',
  correct_answer: 'Jučer sam dva sata pisala zadaću.',
  task: { why_ua: '«Dva sata» — скільки тривало, тому недоконаний вид: «pisala».' },
};

const FORM = {
  exercise_type: 'change_form',
  question_text: 'Trebam ___ za Zadar.',
  correct_answer: 'kartu',
  task: { base: 'karta', ua: 'Мені потрібен квиток до Задара.', rule_ua: 'Кого? що? — жіночий рід: «-a» → «-u».' },
};

test('«Змініть форму слова»: правильна вправа — без зауважень, кожна помилка в даних — видна', () => {
  assert.deepEqual(problems(FORM), []);
  const withTask = (extra: object) => ({ ...FORM, task: { ...FORM.task, ...extra } });
  only({ ...FORM, question_text: 'Trebam kartu.' }, /одним пропуском/);
  only({ ...FORM, question_text: 'Trebam ___ za Zadar' }, /знаком у кінці/);
  only(withTask({ ua: 'квиток' }), /ціле речення/);
  only(withTask({ rule_ua: 'Тут знахідний відмінок.' }), /«лапках»/);
  only(withTask({ rule_ua: 'Правильно — «kartu».' }), /видає відповідь/);
  only(withTask({ accept: ['kartu'] }), /зайвий/);
});

test('«Виправте помилку»: правильна вправа — без зауважень, кожна помилка в даних — видна', () => {
  assert.deepEqual(problems(FIX), []);
  only({ ...FIX, correct_answer: 'Jučer sam dva sata zadaću pisala.' }, /рівно одне слово/);
  only({ ...FIX, correct_answer: FIX.question_text }, /рівно одне слово/);
  only({ ...FIX, task: {} }, /рівно одне слово/);
  only({ ...FIX, task: { why_ua: 'Тут недоконаний вид.' } }, /«лапках»/);
  only({ ...FIX, question_text: 'Jučer sam dva sata napisala zadaću' }, /знаком у кінці/);
  only({ ...FIX, task: { ...(FIX.task as object), accept: ['pisala'] } }, /зайвий/);
  only({ ...FIX, task: { ...(FIX.task as object), accept: ['napisala'] } }, /хибне слово «napisala»/);
});

const STEP = {
  title_ua: 'Де ви були', q_ua: 'Де ви були й чому?', starters: ['Bila sam…'], hints: ['na moru'],
  points: [
    { ua: 'де були', keys: [['bila='], ['bio='], ['bili='], ['isl'], ['isao=']], tip_ua: 'Почніть так: «Bila sam»' },
    { ua: 'причина', keys: [['jer='], ['zato sto=']], tip_ua: 'Додайте «jer»' },
  ],
  example: 'Bila sam na moru jer je bilo toplo.',
};
const GOOD = ['Bio sam u Splitu jer volim more.', 'Išli smo u Zadar jer je blizu.', 'Bili smo doma zato što je padala kiša.',
  'Bila sam kod mame jer je bolesna.', 'Išao sam na planinu jer volim mir.'];
const GAPS = [['Bila sam na moru.', 'причина'], ['Jer je toplo.', 'де були']];
const letter = (step: object = {}, answers: object = {}): CheckedExercise => ({
  exercise_type: 'letter', question_text: 'Лист', correct_answer: 'x',
  task: { steps: [{ ...STEP, ...step }, STEP, STEP] },
  answers: [{ good: GOOD, gaps: GAPS, ...answers }, { good: GOOD, gaps: GAPS }, { good: GOOD, gaps: GAPS }],
});

test('лист: приймає природні відповіді, бачить відповідь без головного', () => {
  assert.deepEqual(problems(letter()), []);
  only({ ...letter(), task: { steps: [STEP] } }, /3–8 кроків/);
  only({ ...letter(), answers: letter().answers && (letter().answers as unknown[]).slice(0, 2).concat({ good: GOOD, gaps: GAPS }, {}) }, /кроків 4 з 3/);
  only(letter({}, { good: GOOD.slice(0, 4) }), /щонайменше 5 різних/);
  only(letter({}, { good: [...GOOD.slice(0, 4), STEP.example] }), /крім зразка/);
  only(letter({}, { good: [...GOOD, 'Sjedila sam u kafiću jer sam umorna.'] }), /«Sjedila sam u kafiću jer sam umorna.» не зараховано — бракує «де були»/);
  only(letter({}, { good: GOOD.map((a) => a.replace('Bio sam', 'Bila sam').replace('Išao sam', 'Išla sam')) }), /лише від жінки/);
  only(letter({}, { good: GOOD.map((a) => a.replace('Bila sam', 'Bio sam')) }), /лише від чоловіка/);
  only(letter({}, { gaps: [GAPS[0]] }), /немає відповіді, де бракує «де були»/);
  only(letter({}, { gaps: [...GAPS, ['Bio sam u Splitu jer volim more.', 'причина']] }), /а бракує «нічого»/);
  only(letter({ points: [{ ...STEP.points[0], tip_ua: '' }, STEP.points[1]] }), /без підказки/);
  only(letter({ hints: ['море'] }), /кирилиця в підказці/);
});

test('лист: порада має з’являтися хоч в одній відповіді; увесь лист — до 1000 знаків', () => {
  const advice = { keys: [['sjedi']], ua: 'Частіше кажуть «bila sam»' };
  const points = [{ ...STEP.points[0], advice }, STEP.points[1]];
  only(letter({ points }), /порада до «де були»/);
  assert.deepEqual(problems(letter({ points }, { good: [...GOOD, 'Sjedila sam doma jer sam umorna.'] })), []);
  only(letter({ example: `Bila sam na moru jer je bilo toplo. ${'Bilo je lijepo. '.repeat(60)}` }), /знаків \(до 1000\)/);
});

const LINE = { hr: 'Od ponedjeljka u našem gradu vozi nova autobusna linija koja povezuje kolodvor i bolnicu.', ua: 'Від понеділка їздить новий автобус.' };
const LONG_TASK = {
  kind: 'news', long: true, situation_ua: 'Радіо', script: [...Array(9).fill(LINE), { hr: 'Karta stoji dva eura.', ua: 'Квиток коштує два євро.' }],
  questions: [
    { q_ua: 'Що нового?', options: ['автобус', 'трамвай', 'міст'], correct: 0, answer_turn: 0, answer_hr: 'nova autobusna linija' },
    { q_ua: 'Відколи?', answer_text: 'від понеділка', accept: [], keys: [['ponedjelj'], ['понеділ']], answer_turn: 0, answer_hr: 'Od ponedjeljka' },
    { q_ua: 'Скільки коштує квиток?', answer_text: '2 євро (dva eura)', accept: ['2'], keys: [['2='], ['dva='], ['два=']], answer_turn: 9, answer_hr: 'dva eura' },
    { q_ua: 'Що з’єднує?', options: ['порт і ринок', 'вокзал і лікарню', 'школи'], correct: 1, answer_turn: 1, answer_hr: 'kolodvor i bolnicu' },
  ],
};
const ANSWERS = [null, { good: ['od ponedjeljka', 'З понеділка', 'u ponedjeljak'], gaps: [['od petka']] },
  { good: ['dva eura', 'два євро', '2 eura'], gaps: [['20 eura']] }, null];
const long = (task: object = {}, answers: unknown = ANSWERS): CheckedExercise => ({
  exercise_type: 'listening_dialogue', question_text: 'Новий автобус', correct_answer: 'x', task: { ...LONG_TASK, ...task }, answers,
});
const withQuestion = (i: number, change: object) => long({ questions: LONG_TASK.questions.map((q, j) => (j === i ? { ...q, ...change } : q)) });

test('довге слухання: 1–2 хвилини, одна людина, 2 запитання своїми словами, відповідь підсвічено', () => {
  assert.deepEqual(problems(long()), []);
  only(long({ script: LONG_TASK.script.map((l) => ({ ...l, hr: l.hr.slice(0, 60) })), questions: LONG_TASK.questions.map((q) => ({ ...q, answer_turn: 0, answer_hr: 'Od ponedjeljka' })) }), /запис ≈ \d+ с/);
  only(long({ kind: 'dialogue' }), /одна людина/);
  only(withQuestion(0, { answer_hr: 'novi tramvaj' }), /запитання 1: answer_hr/);
  assert.ok(problems(withQuestion(0, { answer_turn: 40 })).some((p) => /answer_turn поза записом/.test(p)));
  only(withQuestion(2, { keys: undefined, accept: ['2', 'dva eura', 'два євро', '2 eura'] }), /немає ключів/);
  only(long({}, [null, ANSWERS[1], { good: ['dva eura', 'два євро', 'jeftino, 2'], gaps: [['dva eura']] }, null]), /неправильну відповідь «dva eura» зараховано/);
  only(long({}, [null, ANSWERS[1], { good: ['dva eura', '2 eura', 'samo 2 eura'], gaps: [['20 eura']] }, null]), /хорватською й українською/);
  only(long({}, [null, { good: ['od ponedjeljka', 'з понеділка', 'od početka tjedna'], gaps: [['od petka']] }, ANSWERS[2], null]), /«od početka tjedna» не зараховано/);
});

test('звичайні вправи: зразок письма, порядок слів, чотири варіанти', () => {
  const write: CheckedExercise = {
    exercise_type: 'write_message', question_text: 'x', correct_answer: 'x',
    task: { situation_ua: 'Напишіть', points: [{ ua: 'коли', keys: [['sutra=']] }], hints: ['sutra'], models: ['Dolazim sutra.'] },
  };
  assert.deepEqual(problems(write), []);
  only({ ...write, task: { ...(write.task as object), models: ['Dolazim u petak.'] } }, /не має «коли»/);
  const build: CheckedExercise = {
    exercise_type: 'sentence_builder', question_text: 'x', correct_answer: 'Boli me zub.', task: { tiles: ['boli', 'me', 'zub'], orders: ['Zub me boli.'] },
  };
  assert.deepEqual(problems(build), []);
  only({ ...build, task: { tiles: ['boli', 'zub'], orders: [] } }, /плитки/);
  only({ ...build, task: { tiles: ['boli', 'me', 'zub'], orders: ['Boli me glava.'] } }, /інший порядок/);
  const choice: CheckedExercise = { exercise_type: 'multiple_choice', question_text: 'x', correct_answer: 'a', options: ['a', 'b', 'c', 'd'] };
  assert.deepEqual(problems(choice), []);
  only({ ...choice, options: ['a', 'b', 'c', 'c'] }, /4 різні варіанти/);
  assert.deepEqual(problems({ exercise_type: 'speaking', question_text: 'x', correct_answer: 'x' }), []);
});

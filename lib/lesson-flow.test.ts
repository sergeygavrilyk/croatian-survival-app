import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  answerCurrent, choiceLabels, choicesFrom, DOUBLE_TAP_MS, estimateMinutes, isDoubleTap, isRetry, isUkrainian, lessonProgress, lessonStages, NO_RETRY_TYPES, orderExercises, practiceDone, practiceOrder, practiceShare, practiceStep,
  exerciseHeading, explainAnswer, shuffledChoices, shuffledTiles, splitQuestion, startPractice, tilesFrom,
} from './lesson-flow.ts';
import { seededRandom } from './random.ts';

test('урок: етапи без порожніх частин', () => {
  assert.deepEqual(lessonStages({ words: 10, dialogues: 2, grammar: 1, exercises: 12 }),
    ['intro', 'words', 'dialogue', 'grammar', 'practice', 'summary']);
  assert.deepEqual(lessonStages({ words: 3, dialogues: 1, grammar: 0, exercises: 0 }),
    ['intro', 'words', 'dialogue', 'summary']);
  assert.deepEqual(lessonStages({ story: true, words: 10, dialogues: 2, grammar: 1, exercises: 12 }),
    ['intro', 'story', 'words', 'dialogue', 'grammar', 'practice', 'summary']);
});

test('урок: вправи від упізнавання до мовлення, невідомі типи пропускаємо', () => {
  const ex = [
    { id: 'a', exercise_type: 'speaking' },
    { id: 'b', exercise_type: 'multiple_choice' },
    { id: 'c', exercise_type: 'sentence_builder' },
    { id: 'd', exercise_type: 'essay' },
    { id: 'e', exercise_type: 'multiple_choice' },
    { id: 'f', exercise_type: 'type_answer' },
    { id: 'g', exercise_type: 'fill_in_the_blank' },
    { id: 'h', exercise_type: 'listening' },
  ];
  assert.deepEqual(orderExercises(ex).map((e) => e.id), ['b', 'e', 'g', 'f', 'c', 'h', 'a']);
});

test('урок: неправильна вправа повторюється один раз у кінці', () => {
  let s = startPractice(['a', 'b', 'c']);
  s = answerCurrent(s, 'wrong');
  assert.deepEqual(s.queue, ['b', 'c', 'a']);
  assert.equal(practiceDone(s), 0);
  s = answerCurrent(s, 'correct');
  s = answerCurrent(s, 'skipped');
  assert.equal(isRetry(s), true);
  assert.equal(practiceDone(s), 2);
  s = answerCurrent(s, 'wrong'); // вдруге неправильно — не повторюємо
  assert.deepEqual(s.queue, []);
  assert.deepEqual(s.firstTry, ['b']);
  assert.deepEqual(s.solved, ['b']);
  assert.deepEqual(s.skipped, ['c']);
  assert.equal(practiceDone(s), 3);
  assert.equal(answerCurrent(s, 'correct'), s, 'порожня черга не змінюється');
});

test('урок: правильно з другої спроби — розв’язано, але не з першої', () => {
  let s = startPractice(['a', 'a']);
  assert.equal(s.total, 1, 'повтори id не дублюють вправу');
  s = answerCurrent(s, 'wrong');
  s = answerCurrent(s, 'correct');
  assert.deepEqual(s.solved, ['a']);
  assert.deepEqual(s.firstTry, []);
});

test('урок: лічильник рухається й після помилки, повтори — окремо', () => {
  let s = startPractice(['a', 'b', 'c']);
  assert.deepEqual(practiceStep(s), { retry: false, number: 1, of: 3 });
  s = answerCurrent(s, 'wrong');
  assert.deepEqual(practiceStep(s), { retry: false, number: 2, of: 3 });
  s = answerCurrent(s, 'wrong');
  s = answerCurrent(s, 'correct');
  assert.deepEqual(practiceStep(s), { retry: true, number: 1, of: 2 });
  s = answerCurrent(s, 'wrong');
  assert.deepEqual(practiceStep(s), { retry: true, number: 2, of: 2 });
});

test('урок: смуга — за часом етапів, перша вправа — близько половини', () => {
  const ids = Array.from({ length: 17 }, (_, i) => String(i));
  const size = { words: 20, turns: [6, 6], rules: 4, exercises: 17 };
  const start = startPractice(ids);
  const at = (stage: Parameters<typeof lessonProgress>[1]['stage'], scene = 0, practice = start) => lessonProgress(size, { stage, scene, practice });
  assert.deepEqual([at('intro'), at('words'), at('dialogue'), at('dialogue', 1), at('grammar'), at('practice'), at('summary')], [0, 3, 30, 36, 43, 54, 100]);
  // історія — перед словами; урок без неї — як був
  const story = (stage: Parameters<typeof lessonProgress>[1]['stage']) => lessonProgress({ ...size, story: 130 }, { stage, scene: 0, practice: start });
  assert.deepEqual([story('intro'), story('story'), story('words')], [0, 2, 15]);
  // без граматики — теж не «майже кінець»
  assert.equal(lessonProgress({ ...size, rules: 0 }, { stage: 'practice', scene: 0, practice: start }), 48);
  assert.equal(lessonProgress({ words: 0, turns: [], rules: 0, exercises: 0 }, { stage: 'intro', scene: 0, practice: startPractice([]) }), 0);
});

test('урок: смуга росте після кожної відповіді й ніколи не йде назад', () => {
  const random = seededRandom(7);
  for (let run = 0; run < 50; run++) {
    let s = startPractice(Array.from({ length: 17 }, (_, i) => String(i)));
    let last = practiceShare(s);
    assert.equal(last, 0);
    while (s.queue.length > 0) {
      const r = random();
      s = answerCurrent(s, r < 0.5 ? 'wrong' : r < 0.9 ? 'correct' : 'skipped');
      const share = practiceShare(s);
      assert.ok(share > last, `${last} → ${share}`);
      last = share;
    }
    assert.equal(last, 1);
  }
  assert.equal(practiceShare(startPractice([])), 1);
});

test('урок: варіанти, плитки й мова варіанта', () => {
  assert.deepEqual(choicesFrom(['kava', 'kava', '', 3, 'čaj']), ['kava', 'čaj']);
  assert.deepEqual(choicesFrom(null), []);
  assert.deepEqual(tilesFrom(['Da,', 'da']).map((t) => t.key), ['0:Da,', '1:da']);
  assert.equal(isUkrainian('кава'), true);
  assert.equal(isUkrainian('Dobar dan'), false);
  assert.equal(estimateMinutes({ words: 0, turns: 0, exercises: 1 }), 5);
  assert.equal(estimateMinutes({ words: 12, turns: 10, exercises: 12 }), 11);
});

test('письмо й переказ: у кінці черги, після помилки не повертаються', () => {
  const ordered = orderExercises([
    { id: 'm', exercise_type: 'mediation' },
    { id: 'w', exercise_type: 'write_message' },
    { id: 's', exercise_type: 'speaking' },
    { id: 'c', exercise_type: 'multiple_choice' },
  ]);
  assert.deepEqual(ordered.map((e) => e.id), ['c', 's', 'w', 'm']);
  let s = startPractice(['w', 'm']);
  s = answerCurrent(s, 'wrong', !NO_RETRY_TYPES.has('write_message'));
  assert.deepEqual(s.queue, ['m'], 'неправильне письмо не повертається');
  s = answerCurrent(s, 'skipped', false);
  assert.deepEqual(s.skipped, ['m']);
  assert.equal(s.queue.length, 0);
});

test('«прослухайте діалог»: після «складіть на слух», до «скажіть уголос»; після помилки не повертається', () => {
  const ordered = orderExercises([
    { id: 's', exercise_type: 'speaking' },
    { id: 'd', exercise_type: 'listening_dialogue' },
    { id: 'l', exercise_type: 'listening' },
  ]);
  assert.deepEqual(ordered.map((e) => e.id), ['l', 'd', 's']);
  assert.equal(NO_RETRY_TYPES.has('listening_dialogue'), true);
  const s = answerCurrent(startPractice(['d', 's']), 'wrong', !NO_RETRY_TYPES.has('listening_dialogue'));
  assert.deepEqual(s.queue, ['s']);
});

test('варіанти відповіді: перше значення без пояснення в дужках', () => {
  assert.deepEqual(choiceLabels(['як ви?; як справи? (ввічливо)', 'дякую', 'добрий день (вітання)']), ['як ви?', 'дякую', 'добрий день']);
  // хорватські варіанти не чіпаємо
  assert.deepEqual(choiceLabels(['Kako ste? (formalno)', 'sam; si']), ['Kako ste? (formalno)', 'sam; si']);
  // однаковий короткий підпис — обидва варіанти лишаються повними
  assert.deepEqual(choiceLabels(['ви (ввічливо)', 'ви (множина)', 'ти']), ['ви (ввічливо)', 'ви (множина)', 'ти']);
  assert.deepEqual(choiceLabels(['(ввічливо)']), ['(ввічливо)']);
  // «; » усередині дужок не ділить переклад: раніше виходило «у нас (удома»
  assert.deepEqual(choiceLabels(['у нас (удома; у нашій країні)', 'біля (при; уздовж); поруч']), ['у нас', 'біля']);
  assert.deepEqual(choiceLabels([]), []);
});

test('питання «Що означає «…»?»: хорватське окремо', () => {
  assert.deepEqual(splitQuestion('Що означає «hvala lijepa»?'), { prompt: 'Що означає?', hr: 'hvala lijepa' });
  assert.deepEqual(splitQuestion('Що означає «Dobro jutro, Dašo!»?'), { prompt: 'Що означає?', hr: 'Dobro jutro, Dašo!' });
  assert.deepEqual(splitQuestion('Перекладіть «kuća»'), { prompt: 'Перекладіть:', hr: 'kuća' });
  // у лапках українське, лапки посеред речення, кілька фрагментів, хорватське речення — без змін
  assert.equal(splitQuestion('Як хорватською «дякую»?'), null);
  assert.equal(splitQuestion('Напишіть хорватською: «добрий день»'), null);
  assert.equal(splitQuestion('Як відповісти на «Kako si?» ввічливо?'), null);
  assert.equal(splitQuestion('«Bok» чи «Dobar dan»?'), null);
  assert.equal(splitQuestion('Ja ___ student.'), null);
  assert.equal(splitQuestion('Što znači «kuća»?'), null);
});

test('подвійний дотик: другий одразу після зміни кроку не рахується, перший і повільний — рахуються', () => {
  assert.equal(isDoubleTap(0, 1_000), false); // кроку ще не змінювали
  assert.equal(isDoubleTap(1_000, 1_000), true);
  assert.equal(isDoubleTap(1_000, 1_000 + DOUBLE_TAP_MS - 1), true);
  assert.equal(isDoubleTap(1_000, 1_000 + DOUBLE_TAP_MS), false);
  assert.equal(isDoubleTap(1_000, 900), false); // годинник телефона перевели назад — кнопка працює
});

test('нове проходження: порядок вправ змінюється лише в межах типу, жодна не губиться', () => {
  const ex = [
    { id: 's1', exercise_type: 'speaking' },
    ...Array.from({ length: 6 }, (_, i) => ({ id: `m${i}`, exercise_type: 'multiple_choice' })),
    { id: 'w1', exercise_type: 'write_message' },
  ];
  const orders = Array.from({ length: 20 }, (_, i) => practiceOrder(ex, seededRandom(`урок:${i}`)).map((e) => e.id));
  for (const ids of orders) {
    assert.deepEqual([...ids].sort(), ex.map((e) => e.id).sort());
    assert.deepEqual(ids.slice(6), ['s1', 'w1']); // від упізнавання до мовлення — як і було
  }
  assert.ok(new Set(orders.map((ids) => ids.join())).size > 10);
});

test('варіанти перемішано: ті самі, а правильний буває на кожному місці', () => {
  const options = ['dobro došli', 'a vi', 'žao mi je', 'tako-tako', 'a vi'];
  const places = new Set<number>();
  for (let i = 0; i < 60; i++) {
    const list = shuffledChoices(options, seededRandom(`вибір:${i}`));
    assert.deepEqual([...list].sort(), ['a vi', 'dobro došli', 'tako-tako', 'žao mi je']);
    places.add(list.indexOf('žao mi je'));
  }
  assert.deepEqual([...places].sort(), [0, 1, 2, 3]);
  assert.deepEqual(shuffledChoices(null, seededRandom('x')), []);
});

test('плитки перемішано: ключі різні, готової відповіді немає навіть для двох слів', () => {
  for (let i = 0; i < 60; i++) {
    const two = shuffledTiles(['Kako', 'si?'], 'Kako si?', seededRandom(`дві:${i}`));
    assert.deepEqual(two.map((t) => t.text), ['si?', 'Kako']);
    const same = shuffledTiles(['da,', 'da', 'da,'], 'da, da, da', seededRandom(`однакові:${i}`));
    assert.equal(new Set(same.map((t) => t.key)).size, 3);
    assert.notEqual(same.map((t) => t.text).join(' '), 'da, da, da');
  }
  assert.deepEqual(shuffledTiles(['Bok!'], 'Bok!', seededRandom('одна')).map((t) => t.text), ['Bok!']); // переставити нічого
  assert.deepEqual(shuffledTiles(undefined, 'Bok!', seededRandom('порожньо')), []);
});

test('урок: смуга рухається й між порціями слів', () => {
  const size = { words: 24, wordScreens: 8, turns: [6], rules: 0, exercises: 17 };
  const practice = startPractice(['a']);
  const values = Array.from({ length: 8 }, (_, scene) => lessonProgress(size, { stage: 'words', scene, practice }));
  assert.deepEqual([...values].sort((a, b) => a - b), values);
  assert.equal(new Set(values).size, 8);
  assert.ok(values[7] < lessonProgress(size, { stage: 'dialogue', scene: 0, practice }));
});

test('заголовок вправи: що зробити і саме слово — без повторів', () => {
  const h = (type: string, q: string) => exerciseHeading(type, 'НАЗВА', q);
  assert.deepEqual(h('multiple_choice', 'Що означає «nema na čemu»?'), { prompt: 'Що означає?', main: 'nema na čemu' });
  assert.deepEqual(h('multiple_choice', 'Як хорватською «учителька»?'), { prompt: 'Як хорватською?', main: 'учителька' });
  assert.deepEqual(h('type_answer', 'Напишіть хорватською: «погано»'), { prompt: 'Напишіть хорватською', main: 'погано' });
  assert.deepEqual(h('sentence_builder', 'Складіть: «Добре, дякую. А ти?»'), { prompt: 'НАЗВА', main: 'Добре, дякую. А ти?' });
  assert.deepEqual(h('fill_in_the_blank', 'Ja ___ student.'), { prompt: 'НАЗВА', main: 'Ja ___ student.' });
  assert.deepEqual(h('listening', 'Прослухайте і складіть фразу'), { prompt: 'НАЗВА', main: null });
  // питання з лапками посередині чи без них — цілим
  assert.deepEqual(h('multiple_choice', 'Хто на картині?'), { prompt: 'НАЗВА', main: 'Хто на картині?' });
  assert.deepEqual(h('multiple_choice', '«Bok» чи «Dobar dan»?'), { prompt: 'НАЗВА', main: '«Bok» чи «Dobar dan»?' });
});

test('відгук: правильна пара — завжди перша, помилковий варіант пояснюємо словом уроку', () => {
  const words = [
    { hr_text: 'nema na čemu', ua_translation: 'нема за що' },
    { hr_text: 'žao mi je', ua_translation: 'мені шкода' },
    { hr_text: 'dobro', ua_translation: 'добре' },
    { hr_text: 'loše', ua_translation: 'погано' },
  ];
  const mc = { exercise_type: 'multiple_choice', question_text: 'Що означає «nema na čemu»?', correct_answer: 'нема за що' };
  assert.deepEqual(explainAnswer(mc, 'мені шкода', words), { right: 'nema na čemu', pair: 'нема за що', mistake: { from: 'мені шкода', to: 'žao mi je' } });
  assert.equal(explainAnswer(mc, 'нема за що', words).mistake, null);
  assert.equal(explainAnswer(mc, 'чогось немає в уроці', words).mistake, null);
  const type = { exercise_type: 'type_answer', question_text: 'Напишіть хорватською: «погано»', correct_answer: 'loše' };
  assert.deepEqual(explainAnswer(type, ' Dobro ', words), { right: 'loše', pair: 'погано', mistake: { from: 'dobro', to: 'добре' } });
  assert.deepEqual(explainAnswer(type, null, words), { right: 'loše', pair: 'погано', mistake: null });
  const fill = { exercise_type: 'fill_in_the_blank', question_text: 'Ja ___ student.', correct_answer: 'sam' };
  assert.deepEqual(explainAnswer(fill, 'si', words), { right: 'Ja sam student.', pair: null, mistake: null });
  const tiles = { exercise_type: 'sentence_builder', question_text: 'Складіть: «Добре.»', correct_answer: 'Dobro.' };
  assert.deepEqual(explainAnswer(tiles, null, words), { right: 'Dobro.', pair: null, mistake: null });
});

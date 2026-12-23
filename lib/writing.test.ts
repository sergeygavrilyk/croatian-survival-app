import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  answerLang,
  answerStarter,
  checkWriting,
  countWords,
  DEFAULT_CHECKLIST,
  diacriticHints,
  friendReply,
  isLongWriting,
  maxAnswer,
  mediationHeading,
  parseWritingTask,
  pointDone,
  pointsCountLabel,
  pointsHiddenUntilCheck,
  withoutStarter,
  wordCountLabel,
  wordsOf,
  type WritingTask,
} from './writing.ts';

const doctor: WritingTask = parseWritingTask('write_message', {
  situation_ua: 'Ви не можете прийти до лікаря завтра. Напишіть SMS у поліклініку.',
  points: [
    { ua: 'хто ви', keys: [['zovem'], ['ja sam'], ['ovdje']] },
    { ua: 'що не прийдете завтра', keys: [['sutra', 'ne mog'], ['sutra', 'ne=', 'doć']] },
    { ua: 'попросіть інший термін', keys: [['termin']] },
  ],
  hints: ['termin', 'sutra', 'ne mogu doći', 'molim Vas'],
  models: ['Dobar dan, ovdje Olena Kovalenko. Sutra ne mogu doći na pregled. Molim Vas drugi termin. Hvala!'],
})!;

test('parseWritingTask: коректне завдання, некоректне — null', () => {
  assert.ok(doctor);
  assert.equal(doctor.points.length, 3);
  assert.equal(parseWritingTask('write_message', { situation_ua: 'x', points: [], models: ['a'] }), null);
  assert.equal(parseWritingTask('mediation', { situation_ua: 'x', points: [{ ua: 'a', keys: [['b']] }], models: ['a'] }), null, 'переказ без напряму');
  assert.equal(parseWritingTask('mediation', { situation_ua: 'x', direction: 'hr_ua', points: [{ ua: 'a', keys: [['b']] }], models: ['a'] }), null,
    'hr_ua без хорватського тексту');
  assert.equal(parseWritingTask('speaking', {}), null);
  assert.equal(parseWritingTask('write_message', null), null);
});

test('wordsOf: регістр, розділові знаки, діакритики (hr), апостроф (ua)', () => {
  assert.deepEqual(wordsOf('Sutra NE mogu doći!', 'hr'), ['sutra', 'ne', 'mogu', 'doci']);
  assert.deepEqual(wordsOf('Обов’язково, о 14:00', 'ua'), ["обов'язково", 'о', '14', '00']);
});

test('pointDone: основа, кілька слів, ціле слово', () => {
  const w = wordsOf('Mogu li dobiti drugi termin? Sutra ne mogu.', 'hr');
  assert.ok(pointDone(w, { ua: 'термін', keys: [['termin']] }, 'hr'));
  assert.ok(pointDone(w, { ua: 'не можу', keys: [['ne mog']] }, 'hr'));
  assert.ok(!pointDone(wordsOf('Nemam vremena', 'hr'), { ua: 'не', keys: [['ne=']] }, 'hr'), '«ne=» не збігається з «nemam»');
  assert.ok(!pointDone(w, { ua: 'ім’я', keys: [['zovem']] }, 'hr'));
});

test('checkWriting: усі пункти без діакритик — зараховано, з підказкою doci → doći', () => {
  const r = checkWriting(doctor, 'Dobar dan, ja sam Olena. Sutra ne mogu doci. Mogu li dobiti drugi termin?');
  assert.equal(r.correct, true);
  assert.equal(r.done, 3);
  assert.deepEqual(r.diacritics, [{ written: 'doci', correct: 'doći' }]);
});

test('checkWriting: бракує пункту — не зараховано, видно який', () => {
  const r = checkWriting(doctor, 'Dobar dan, ovdje Olena. Sutra ne mogu doći.');
  assert.equal(r.correct, false);
  assert.deepEqual(r.points.map((p) => p.done), [true, true, false]);
});

test('checkWriting: одне слово — «замало», нічого не зараховано', () => {
  const r = checkWriting(doctor, 'termin');
  assert.equal(r.tooShort, true);
  assert.equal(r.correct, false);
  assert.equal(r.done, 0);
});

const sign = parseWritingTask('mediation', {
  situation_ua: 'Друг не знає хорватської. Перекажіть йому головне з вивіски.',
  source_hr: 'RADNO VRIJEME\npon – pet 8 – 20\nsub 8 – 14\nned ZATVORENO',
  friend_ua: 'Слухай, вони в неділю працюють? А в суботу до котрої?',
  direction: 'hr_ua',
  points: [
    { ua: 'неділя — зачинено', keys: [['зачин'], ['не працю'], ['вихідн']] },
    { ua: 'субота — до 14:00', keys: [['14'], ['другої']] },
  ],
  hints: [],
  models: ['У неділю зачинено, а в суботу — до 14:00.'],
})!;

test('переказ hr → ua: перевірка українською, без підказок діакритик', () => {
  assert.equal(answerLang(sign), 'ua');
  const r = checkWriting(sign, 'Ні, в неділю зачинено. А в суботу до 14.');
  assert.equal(r.correct, true);
  assert.deepEqual(r.diacritics, []);
  assert.equal(checkWriting(sign, 'У суботу до другої.').correct, false);
});

test('переказ ua → hr: відповідь хорватською', () => {
  const t = parseWritingTask('mediation', {
    situation_ua: 'Ви в аптеці з подругою.', friend_ua: 'Скажи їй, що в мене болить горло і треба щось без рецепта.',
    direction: 'ua_hr', points: [{ ua: 'болить горло', keys: [['boli', 'grlo']] }, { ua: 'без рецепта', keys: [['bez recept']] }],
    hints: ['grlo', 'bez recepta'], models: ['Moju prijateljicu boli grlo. Treba joj nešto bez recepta.'],
  })!;
  assert.equal(answerLang(t), 'hr');
  assert.equal(checkWriting(t, 'Nju boli grlo, treba nesto bez recepta.').correct, true);
  assert.deepEqual(checkWriting(t, 'Nju boli grlo, treba nesto bez recepta.').diacritics, [{ written: 'nesto', correct: 'nešto' }]);
});

test('diacriticHints: без повторів, не більше 5, правильне слово не чіпаємо', () => {
  assert.deepEqual(diacriticHints('kuca kuca kuća', ['Kuća je velika.']), [{ written: 'kuca', correct: 'kuća' }]);
  assert.deepEqual(diacriticHints('doći', ['doći']), []);
});

test('переказ hr → ua: «головне» ховаємо до спроби, короткий заголовок, початок речення', () => {
  assert.equal(pointsHiddenUntilCheck(sign), true);
  assert.equal(mediationHeading(sign), 'Поясніть українською');
  assert.equal(answerStarter(sign), 'Там написано, що ');
  const uaHr = { type: 'mediation' as const, direction: 'ua_hr' as const };
  assert.equal(pointsHiddenUntilCheck(uaHr), false);
  assert.equal(mediationHeading(uaHr), 'Скажіть хорватською');
  assert.equal(answerStarter(uaHr), '');
  const msg = { type: 'write_message' as const };
  assert.equal(pointsHiddenUntilCheck(msg), false);
  assert.equal(mediationHeading(msg), null);
  assert.equal(answerStarter(msg), '');
});

test('початок речення не рахується відповіддю', () => {
  assert.equal(checkWriting(sign, 'Там написано, що ').tooShort, true);
  assert.equal(checkWriting(sign, '  там написано, що  ').tooShort, true);
  assert.equal(checkWriting(sign, 'Там написано, що в неділю зачинено, а в суботу до 14.').correct, true);
  // людина стерла початок і написала своє — теж перевіряємо
  assert.equal(checkWriting(sign, 'Неділя — вихідний, субота до 14.').correct, true);
  assert.equal(withoutStarter(sign, 'Там написано, що все'), ' все');
});

test('свій початок речення з даних: «Вона пише, що»', () => {
  const raw = { situation_ua: 'Друг не знає хорватської.', source_hr: 'Opet kasnim, oprosti!', friend_ua: 'Даша тобі пише?',
    direction: 'hr_ua', starter_ua: '  Вона пише, що ', points: [{ ua: 'знову запізнюється', keys: [['запізн']] }], models: ['Пише, що знову запізнюється.'] };
  const t = parseWritingTask('mediation', raw)!;
  assert.equal(t.starter_ua, 'Вона пише, що ');
  assert.equal(answerStarter(t), 'Вона пише, що ');
  assert.equal(checkWriting(t, 'Вона пише, що ').tooShort, true);
  assert.equal(checkWriting(t, 'Вона пише, що знову запізнюється.').correct, true);
  assert.equal(withoutStarter(t, 'вона пише, що все'), ' все');
  // порожній — як без поля
  assert.equal(answerStarter(parseWritingTask('mediation', { ...raw, starter_ua: ' ' })!), 'Там написано, що ');
  // для ua_hr поле не діє
  assert.equal(answerStarter({ type: 'mediation', direction: 'ua_hr', starter_ua: 'Вона пише, що ' }), '');
});

test('pointsCountLabel: відмінки', () => {
  assert.equal(pointsCountLabel(1), 'Передайте 1 думку');
  assert.equal(pointsCountLabel(2), 'Передайте 2 думки');
  assert.equal(pointsCountLabel(4), 'Передайте 4 думки');
  assert.equal(pointsCountLabel(5), 'Передайте 5 думок');
  assert.equal(pointsCountLabel(11), 'Передайте 11 думок');
  assert.equal(pointsCountLabel(21), 'Передайте 21 думку');
});

test('friendReply: усе передали / чогось бракує', () => {
  assert.equal(friendReply({ correct: true }), 'Ясно, дякую!');
  assert.equal(friendReply({ correct: false }), 'А що ще там написано?');
});

// Зразок довгого тексту — спільний із правилами генератора (scripts/writing_long.py)
const sample = JSON.parse(readFileSync(new URL('../scripts/writing_long_sample.json', import.meta.url), 'utf8')) as {
  situation: string; points: Array<[string, string[][]]>; hints: string[]; models: string[];
};
const longRaw = {
  situation_ua: sample.situation,
  points: sample.points.map(([ua, keys]) => ({ ua, keys })),
  hints: sample.hints,
  models: sample.models,
  long: { min_words: 100, max_words: 150 },
};
const letter = parseWritingTask('write_message', longRaw)!;

test('довгий текст: розбір, типовий і свій чек-лист, зіпсований формат — null', () => {
  assert.deepEqual(letter.long, { minWords: 100, maxWords: 150, checklist: [...DEFAULT_CHECKLIST] });
  assert.deepEqual(parseWritingTask('write_message', { ...longRaw, long: { ...longRaw.long, checklist: ['Дати по порядку'] } })!.long!.checklist, ['Дати по порядку']);
  assert.equal(doctor.long, undefined);
  for (const long of [null, 'так', {}, { min_words: 150, max_words: 100 }, { min_words: 0, max_words: 100 }, { min_words: 99.5, max_words: 150 }]) {
    assert.equal(parseWritingTask('write_message', { ...longRaw, long }), null, JSON.stringify(long));
  }
  assert.equal(parseWritingTask('mediation', { ...longRaw, direction: 'ua_hr' }), null, 'переказ довгим не буває');
  assert.equal(isLongWriting('write_message', longRaw), true);
  assert.equal(isLongWriting('mediation', longRaw), false);
  assert.equal(isLongWriting('write_message', null), false);
});

test('довгий текст: зразок зараховано; усі пункти, але мало слів — ні', () => {
  const r = checkWriting(letter, sample.models[0]);
  assert.equal(r.correct, true);
  assert.ok(r.words >= 100 && r.words <= 150, `слів ${r.words}`);
  assert.deepEqual(r.diacritics, []);
  const short = checkWriting(letter, 'Hvala! U pravu si, ali se ne slažem. Prvo, skupo je. Drugo, daleko je. Predlažem Zadar.');
  assert.equal(short.done, short.total);
  assert.equal(short.enoughWords, false);
  assert.equal(short.correct, false);
  const offTopic = checkWriting(letter, 'more '.repeat(120));
  assert.equal(offTopic.enoughWords, true);
  assert.equal(offTopic.correct, false);
});

test('коротке повідомлення: кількість слів на результат не впливає', () => {
  assert.equal(checkWriting(doctor, 'Ja sam Olena, sutra ne mogu doći, drugi termin?').enoughWords, true);
});

test('countWords і підпис лічильника', () => {
  assert.equal(countWords('  Dobar dan — u 10.30, e-mail:\n\nda!  '), 6);
  assert.equal(countWords(' — … '), 0);
  assert.equal(wordCountLabel(letter.long!, 87), '87 слів з 100');
  assert.equal(wordCountLabel(letter.long!, 121), '121 слово — достатньо');
  assert.equal(wordCountLabel(letter.long!, 162), '162 слова — більше за 150, спробуйте скоротити');
});

test('межа довжини: 1000 знаків, для довгого тексту — 1500', () => {
  assert.equal(maxAnswer(doctor), 1000);
  assert.equal(maxAnswer(letter), 1500);
});

test('diacriticHints: «vas», «nas», «sto» — справжні слова, їх не виправляємо', () => {
  assert.deepEqual(diacriticHints('Vidimo vas, čeka nas sto ljudi', ['vaš', 'naš', 'što']), []);
  assert.deepEqual(diacriticHints('vasa kuca', ['vaša kuća']).map((d) => d.correct), ['vaša', 'kuća']);
});

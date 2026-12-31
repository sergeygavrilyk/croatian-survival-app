import { test } from 'node:test';
import assert from 'node:assert/strict';
import { changedPart, checkForm, parseFormTask } from './change-form.ts';

const KARTA = { base: 'karta', ua: 'Мені потрібен квиток до Задара.', rule_ua: 'Кого? що? — жіночий рід: «-a» → «-u».' };
const task = (extra: object = {}, question = 'Trebam ___ za Zadar.', answer = 'kartu') => parseFormTask(question, answer, { ...KARTA, ...extra });

test('завдання: речення з одним пропуском, словникова форма, переклад і правило', () => {
  const t = task()!;
  assert.deepEqual([t.before, t.after, t.base, t.right], ['Trebam ', ' za Zadar.', 'karta', 'kartu']);
  assert.equal(t.sentence, 'Trebam kartu za Zadar.');
});

test('некоректне завдання — null', () => {
  assert.equal(task({}, 'Trebam kartu za Zadar.'), null, 'немає пропуску');
  assert.equal(task({}, 'Trebam ___ za ___.'), null, 'два пропуски');
  for (const key of ['base', 'ua', 'rule_ua']) assert.equal(task({ [key]: ' ' }), null, key);
  assert.equal(task({ base: 'kartu' }), null, 'форма не змінюється');
  assert.equal(task({}, 'Мені треба ___.'), null, 'кирилиця');
  assert.equal(parseFormTask('Trebam ___.', 'kartu', null), null);
});

test('перевірка: одна літера — це помилка, а не одруківка', () => {
  const t = task()!;
  assert.equal(checkForm(t, 'kartu'), 'exact');
  assert.equal(checkForm(t, ' Kartu. '), 'exact');
  assert.equal(checkForm(t, 'Trebam kartu za Zadar'), 'exact', 'можна написати й речення');
  for (const wrong of ['karte', 'karta', 'kartom', 'karti']) assert.equal(checkForm(t, wrong), 'wrong', wrong);
  assert.equal(checkForm(t, '  '), 'empty');
  assert.equal(checkForm(task({ accept: ['karte'] })!, 'karte'), 'exact', 'друга правильна форма');
});

test('діакритики: пропущені пробачаємо, крім випадку, коли форми відрізняються лише ними', () => {
  const pise = task({ base: 'pisati' }, 'Daša ___ popis.', 'piše')!;
  assert.equal(checkForm(pise, 'pise'), 'diacritics');
  assert.equal(checkForm(pise, 'pisa'), 'wrong');
  const marks = task({ base: 'kuca' }, 'Ovo je ___.', 'kuća')!;
  assert.equal(checkForm(marks, 'kuca'), 'wrong');
});

test('що змінилося в слові', () => {
  assert.deepEqual(changedPart('karta', 'kartu'), { same: 'kart', changed: 'u' });
  assert.deepEqual(changedPart('hladan', 'hladno'), { same: 'hlad', changed: 'no' });
  assert.deepEqual(changedPart('pisati', 'piše'), { same: 'pi', changed: 'še' });
  assert.deepEqual(changedPart('ići', 'ideš'), { same: '', changed: 'ideš' });
  assert.deepEqual(changedPart('živjeti', 'živi'), { same: 'živ', changed: 'i' });
  assert.deepEqual(changedPart('kolača', 'kolač'), { same: 'kola', changed: 'č' }, 'форма коротша — щось усе одно виділяємо');
});

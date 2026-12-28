import { test } from 'node:test';
import assert from 'node:assert/strict';
import { checkFix, parseFixTask } from './fix-error.ts';

const WHY = { why_ua: 'Хорватською «čestitati» — кому.' };
const task = (bad: string, good: string, extra: object = {}) => parseFixTask(bad, good, { ...WHY, ...extra });

test('хибне слово видно з різниці двох речень; розділові знаки — окремо від слова', () => {
  const t = task('Čestitam te, Ana!', 'Čestitam ti, Ana!')!;
  assert.deepEqual([t.index, t.wrong, t.right], [1, 'te', 'ti']);
  assert.deepEqual(t.words.map((w) => w.word), ['Čestitam', 'te', 'Ana']);
  assert.equal(t.words[1].after, ',');
  assert.equal(task('Idem na liječnika.', 'Idem kod liječnika.')!.right, 'kod');
  assert.equal(task('Pričam ju.', 'Pričam s njom.')!.right, 's njom', 'правильно — два слова');
  assert.equal(task('Ana je je vidjela', 'Ana ju je vidjela')!.index, 1, 'однакові слова поруч');
});

test('некоректне завдання — null: немає різниці, різниця більша за слово, немає пояснення, кирилиця', () => {
  assert.equal(task('Dobar dan.', 'Dobar dan.'), null);
  assert.equal(task('Ja idem kući.', 'Ti ideš kući.'), null);
  assert.equal(task('Idem kući.', 'Idem ja sad brzo kući.'), null, 'пропущене слово — інша вправа');
  assert.equal(task('Dobar dan sam.', 'Dobar dan.'), null, 'зайве слово — теж');
  assert.equal(parseFixTask('Čestitam te.', 'Čestitam ti.', { why_ua: ' ' }), null);
  assert.equal(parseFixTask('Čestitam te.', 'Čestitam ti.', null), null);
  assert.equal(task('Вітаю te.', 'Вітаю ti.'), null);
});

test('перевірка: одна літера — це помилка, а не одруківка', () => {
  const t = task('Vidim prijatelj.', 'Vidim prijatelja.', { accept: ['prijateljicu'] })!;
  assert.equal(checkFix(t, 'prijatelja'), 'exact');
  assert.equal(checkFix(t, ' Prijatelja. '), 'exact');
  assert.equal(checkFix(t, 'prijateljicu'), 'exact');
  assert.equal(checkFix(t, 'Vidim prijatelja'), 'exact', 'можна написати й речення');
  assert.equal(checkFix(t, 'prijatelj'), 'wrong');
  assert.equal(checkFix(t, 'prijatelju'), 'wrong');
  assert.equal(checkFix(t, ' '), 'empty');
});

test('діакритики: пропущені пробачаємо, крім випадку, коли помилка саме в них', () => {
  const verb = task('Sutra ću idem.', 'Sutra ću ići.')!;
  assert.equal(checkFix(verb, 'ici'), 'diacritics');
  const marks = task('Ovo je moja kuca.', 'Ovo je moja kuća.')!;
  assert.equal(checkFix(marks, 'kuća'), 'exact');
  assert.equal(checkFix(marks, 'kuca'), 'wrong');
  assert.equal(checkFix(marks, 'kuča'), 'wrong');
});

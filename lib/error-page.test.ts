import assert from 'node:assert/strict';
import { test } from 'node:test';
import { GLOBAL_ERROR_COPY, NOT_FOUND_COPY, errorPageCopy } from './error-page.ts';

const ALL = [errorPageCopy(true), errorPageCopy(false), GLOBAL_ERROR_COPY, NOT_FOUND_COPY];

test('з мережею — «Щось пішло не так» і порада спробувати ще раз', () => {
  const copy = errorPageCopy(true);
  assert.equal(copy.title, 'Щось пішло не так');
  assert.match(copy.text, /Спробуйте ще раз/);
  assert.doesNotMatch(copy.text, /інтернет/);
});

test('без мережі — «Немає інтернету» і порада перевірити інтернет', () => {
  const copy = errorPageCopy(false);
  assert.equal(copy.title, 'Немає інтернету');
  assert.match(copy.text, /Перевірте інтернет/);
});

test('кожна сторінка помилки каже, що прогрес збережено', () => {
  for (const copy of ALL) assert.match(copy.text, /прогрес збережено/i, copy.title);
});

test('тексти українською, без технічних кодів і англійських слів', () => {
  for (const copy of ALL) {
    const both = `${copy.title} ${copy.text}`;
    assert.match(both, /[а-яіїєґ]/i, copy.title);
    assert.doesNotMatch(both, /\b(404|500|error|internal|server|not found)\b/i, copy.title);
    assert.doesNotMatch(both, /[a-z]/i, `латиниця в «${copy.title}»`);
  }
});

test('404 — «Сторінку не знайдено»', () => {
  assert.equal(NOT_FOUND_COPY.title, 'Сторінку не знайдено');
});

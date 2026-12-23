import { test } from 'node:test';
import assert from 'node:assert/strict';
import { MIN_PASSWORD_LENGTH, authErrorUk, googleRedirectUrl, loginErrorUk, newPasswordProblem, safeNextPath } from './auth.ts';

test('authErrorUk: типові помилки Supabase — українською', () => {
  assert.equal(authErrorUk('Invalid login credentials'), 'Неправильний email або пароль.');
  assert.match(authErrorUk('Email not confirmed'), /не підтверджено/);
  assert.match(authErrorUk('User already registered'), /уже є/);
  assert.match(authErrorUk('Password should be at least 10 characters.'), /не коротший за 10/);
  assert.match(authErrorUk('New password should be different from the old password.'), /відрізнятися/);
  assert.match(authErrorUk('For security purposes, you can only request this after 42 seconds.'), /Забагато спроб/);
  assert.match(authErrorUk('Failed to fetch'), /інтернет/);
});

test('authErrorUk: невідома помилка — без англійської', () => {
  const text = authErrorUk('Something unexpected happened');
  assert.doesNotMatch(text, /[A-Za-z]/);
  assert.equal(authErrorUk(undefined), text);
});

test('newPasswordProblem: довжина й збіг паролів', () => {
  assert.equal(MIN_PASSWORD_LENGTH, 10);
  assert.match(newPasswordProblem('short1') ?? '', /10 символів/);
  assert.equal(newPasswordProblem('dovoljno-dug'), null);
  assert.equal(newPasswordProblem('dovoljno-dug', 'drugi-pass1'), 'Паролі не збігаються.');
  assert.equal(newPasswordProblem('dovoljno-dug', 'dovoljno-dug'), null);
});

test('safeNextPath: лише сторінки цього ж сайту', () => {
  const origin = 'https://app.example';
  assert.equal(safeNextPath('/reset-password', origin), '/reset-password');
  assert.equal(safeNextPath('/lessons?level=A1#top', origin), '/lessons?level=A1#top');
  assert.equal(safeNextPath('/lessons', origin, '/x'), '/lessons');
  for (const bad of [null, undefined, '', 'lessons', '//evil.example', '/\\evil.example', '/\tevil', '/\t/evil.example',
    '/\n/evil.example', 'https://evil.example/', 'javascript:alert(1)', '/\u0000x']) {
    assert.equal(safeNextPath(bad, origin), '/', String(bad));
  }
  assert.equal(safeNextPath('//evil.example', origin, '/reset-password'), '/reset-password');
});

test('вхід через Google: повертаємось на цей самий сайт; причина повернення на вхід — українською', () => {
  assert.equal(googleRedirectUrl('http://localhost:3000'), 'http://localhost:3000/auth/confirm?via=google');
  assert.match(loginErrorUk('google') ?? '', /Google не завершено/);
  assert.match(loginErrorUk('link') ?? '', /Посилання з листа/);
  for (const other of [null, undefined, '', 'x', '<b>']) assert.equal(loginErrorUk(other), null);
});

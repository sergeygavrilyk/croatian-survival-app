// Клавіші тренажера (lib/trainer-keys.ts). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { trainerKeyAction } from './trainer-keys.ts';

test('← не знаю, → знаю, пробіл — переклад; решта клавіш — нічого', () => {
  assert.equal(trainerKeyAction({ key: 'ArrowLeft' }, 'page'), 'unknown');
  assert.equal(trainerKeyAction({ key: 'ArrowRight' }, 'page'), 'known');
  assert.equal(trainerKeyAction({ key: ' ' }, 'page'), 'flip');
  for (const key of ['ArrowUp', 'ArrowDown', 'Enter', 'Tab', 'a', '1', 'Escape']) assert.equal(trainerKeyAction({ key }, 'page'), null, key);
});

test('утримана клавіша й сполучення не відповідають: Alt + ← — «Назад» браузера', () => {
  assert.equal(trainerKeyAction({ key: 'ArrowRight', repeat: true }, 'page'), null);
  assert.equal(trainerKeyAction({ key: 'ArrowRight', defaultPrevented: true }, 'page'), null);
  for (const mod of ['altKey', 'ctrlKey', 'metaKey', 'shiftKey'] as const) assert.equal(trainerKeyAction({ key: 'ArrowLeft', [mod]: true }, 'page'), null, mod);
});

test('у полі введення клавіші — поля; пробіл на кнопці — кнопки, стрілки працюють', () => {
  for (const key of ['ArrowLeft', 'ArrowRight', ' ']) assert.equal(trainerKeyAction({ key }, 'field'), null, key);
  assert.equal(trainerKeyAction({ key: ' ' }, 'control'), null);
  assert.equal(trainerKeyAction({ key: 'ArrowRight' }, 'control'), 'known');
});

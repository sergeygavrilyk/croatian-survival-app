// Тести офлайн-черги в браузері (без браузера: navigator підставний). Запуск: npm test
import { afterEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { queuedQuietly } from './offline-client.ts';

const original = Object.getOwnPropertyDescriptor(globalThis, 'navigator');
const setOnline = (onLine: boolean) => Object.defineProperty(globalThis, 'navigator', { value: { onLine }, configurable: true });
afterEach(() => {
  if (original) Object.defineProperty(globalThis, 'navigator', original);
});

test('збій сервера, коли інтернет є: про інтернет не пишемо; без мережі — пишемо', () => {
  setOnline(true);
  assert.equal(queuedQuietly(new Error('An unexpected response was received from the server.')), true);
  assert.equal(queuedQuietly(new Error('Server Action "4005d9" was not found on the server.')), true, 'сайт оновився');
  assert.equal(queuedQuietly(new TypeError('Failed to fetch')), false, 'зв’язку немає');
  setOnline(false);
  assert.equal(queuedQuietly(new Error('An unexpected response was received from the server.')), false);
});

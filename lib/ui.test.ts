// Допоміжні функції вигляду (lib/ui.ts). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { hasOwnPadding } from './ui.ts';

test('Card: свій відступ з усіх боків замінює типовий, решта — ні', () => {
  for (const own of ['p-4', 'flex gap-3 p-0', 'p-4 sm:p-6', 'p-[3px]']) assert.equal(hasOwnPadding(own), true, own);
  for (const none of [undefined, '', 'px-4 py-2', 'pt-4', 'sm:p-4', 'gap-4', 'group-4']) assert.equal(hasOwnPadding(none), false, String(none));
});

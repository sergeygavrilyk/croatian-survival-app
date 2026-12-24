import { test } from 'node:test';
import assert from 'node:assert/strict';
import { WIDE_CONTAINER, WIDE_QUERY } from './wide.ts';

test('дві колонки: ширина в JavaScript — та сама, що й `xl:` у класах (Tailwind, 80rem = 1280 px)', () => {
  assert.equal(WIDE_QUERY, '(min-width: 1280px)');
  assert.ok(WIDE_CONTAINER.split(' ').every((c) => c.startsWith('xl:')));
});

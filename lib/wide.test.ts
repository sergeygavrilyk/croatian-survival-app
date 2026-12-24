import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { WIDE_QUERY } from './wide.ts';

test('дві колонки: межа в JavaScript — та сама, що й `wide:` у класах', () => {
  const css = readFileSync(new URL('../app/globals.css', import.meta.url), 'utf8');
  const breakpoint = css.match(/--breakpoint-wide:\s*([^;]+);/)?.[1];
  assert.equal(breakpoint, '70rem');
  assert.equal(WIDE_QUERY, `(min-width: ${breakpoint})`);
});

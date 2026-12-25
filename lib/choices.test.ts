import { test } from 'node:test';
import assert from 'node:assert/strict';
import { choiceKeyIndex, COMPACT_CHOICE_CHARS, compactChoices } from './choices.ts';

test('варіанти: короткі й парні — у два стовпчики, довгі чи непарні — в один', () => {
  assert.equal(compactChoices(['dobro došli', 'a vi', 'žao mi je', 'tako-tako']), true);
  assert.equal(compactChoices(['Два', 'Три', 'Одне']), false);
  assert.equal(compactChoices(['a', 'b', 'c', 'x'.repeat(COMPACT_CHOICE_CHARS + 1)]), false);
  assert.equal(compactChoices([]), false);
});

test('варіанти: клавіші 1–9 лише в межах кількості, без Ctrl / ⌘ і без затискання', () => {
  assert.equal(choiceKeyIndex({ key: '1' }, 4), 0);
  assert.equal(choiceKeyIndex({ key: '4' }, 4), 3);
  assert.equal(choiceKeyIndex({ key: '5' }, 4), null);
  assert.equal(choiceKeyIndex({ key: '0' }, 4), null);
  assert.equal(choiceKeyIndex({ key: 'a' }, 4), null);
  assert.equal(choiceKeyIndex({ key: '1', ctrlKey: true }, 4), null);
  assert.equal(choiceKeyIndex({ key: '1', metaKey: true }, 4), null);
  assert.equal(choiceKeyIndex({ key: '1', repeat: true }, 4), null);
});

// Перемикач рівня (lib/level-tabs.ts). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { lessonsHref } from './curriculum.ts';
import { levelTabs } from './level-tabs.ts';
import { levelStyle } from './levels.ts';

test('перемикач рівня: лише передані рівні, кожен зі своєю адресою й кольором', () => {
  const tabs = levelTabs(['A0', 'A1', 'A2'], lessonsHref);
  assert.deepEqual(tabs.map((t) => t.label), ['A0', 'A1', 'A2']);
  assert.deepEqual(tabs.map((t) => t.href), ['/lessons', '/lessons?level=A1', '/lessons?level=A2']);
  for (const t of tabs) assert.equal(t.activeClassName, levelStyle(t.label).solid);
  assert.deepEqual(levelTabs([], lessonsHref), []);
});

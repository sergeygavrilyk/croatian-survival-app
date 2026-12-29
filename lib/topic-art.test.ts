// Малюнки тем замість емодзі (lib/topic-art.ts). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
import { LEVEL_CODES, assessmentIcon, isLevelAtMost, moduleIcon } from './levels.ts';
import { TOPIC_ART_UP_TO, topicArt } from './topic-art.ts';

const TOPIC_ART_LEVELS = LEVEL_CODES.filter((l) => isLevelAtMost(l, TOPIC_ART_UP_TO));
const PUBLIC = join(import.meta.dirname, '../public');
const MODULES: Record<string, number> = { A0: 14, A1: 13, A2: 15 };

test('Малюнки тем: на рівні з малюнками — у кожного модуля свій файл', () => {
  for (const level of TOPIC_ART_LEVELS) {
    const used = Array.from({ length: MODULES[level] }, (_, i) => topicArt(level, moduleIcon(level, i + 1)) ?? `${level}.${i + 1} без малюнка`);
    for (const src of used) {
      assert.match(src, /^\/topics\/[0-9a-f]+\.svg$/);
      assert.ok(existsSync(join(PUBLIC, src)), src);
    }
    assert.equal(new Set(used).size, MODULES[level], level);
  }
});

test('Малюнки тем: зайвих файлів немає', () => {
  const used = new Set(TOPIC_ART_LEVELS.flatMap((l) => Array.from({ length: MODULES[l] }, (_, i) => topicArt(l, moduleIcon(l, i + 1)))));
  for (const file of readdirSync(join(PUBLIC, 'topics'))) assert.ok(used.has(`/topics/${file}`), file);
});

test('Малюнки тем: фінал — намальований кубок; рівень без малюнків, 🚩, 📚 і невідоме — емодзі', () => {
  assert.equal(topicArt('a0', '🏠'), '/topics/1f3e0.svg');
  assert.equal(topicArt('A0', assessmentIcon('final', 'A0')), topicArt('A1', moduleIcon('A1', 13)));
  assert.equal(topicArt('B1', '🏠'), null);
  assert.equal(topicArt('A0', assessmentIcon('mid', 'A0')), null);
  assert.equal(topicArt('A1', moduleIcon('A1', 99, 'Щось нове')), null);
  assert.equal(topicArt('A1', moduleIcon('A1', 99, 'Далмація')), null);
  assert.equal(topicArt(null, '🏠'), null);
  assert.equal(topicArt('A0', ''), null);
});

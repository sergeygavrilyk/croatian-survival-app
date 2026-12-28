// Тести повідомлень про чергу на телефоні (офлайн без втрат, 2026-12-28). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { queueNearlyFull, QUEUE_WARN_OPS } from './offline-notice.ts';
import { QUEUE_MAX_OPS } from './offline-queue.ts';

test('місце в черзі закінчується: попереджаємо раніше, ніж почнемо відкидати', () => {
  assert.ok(QUEUE_WARN_OPS < QUEUE_MAX_OPS, 'попередження — до першої втрати');
  assert.equal(queueNearlyFull(0), false);
  assert.equal(queueNearlyFull(QUEUE_WARN_OPS - 1), false);
  assert.equal(queueNearlyFull(QUEUE_WARN_OPS), true);
  assert.equal(queueNearlyFull(QUEUE_MAX_OPS), true);
});

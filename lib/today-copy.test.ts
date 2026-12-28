// Копія «Сьогодні» на телефоні (§76, 2026-12-28). Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { renderedAtOf, todayCopyAction, TODAY_COPY_SLACK_MS } from './today-copy.ts';

const T = 1_798_500_000_000;

test('час копії — з позначки сервера в сторінці', () => {
  assert.equal(renderedAtOf(`<i hidden="" data-rendered="${T}" data-ms="420"></i>`), T);
  assert.equal(renderedAtOf('<html>stara verzija</html>'), 0);
  assert.equal(renderedAtOf(''), 0);
  assert.equal(renderedAtOf(null), 0);
});

test('щойно відкрита сторінка й копія — ті самі: зайвого запиту немає', () => {
  assert.equal(todayCopyAction(T, T), 'keep');
  assert.equal(todayCopyAction(T + TODAY_COPY_SLACK_MS, T), 'keep', 'різниця до хвилини — не оновлюємо');
});

test('на екрані новіше, ніж у копії, або копії немає — оновити копію', () => {
  assert.equal(todayCopyAction(T + TODAY_COPY_SLACK_MS + 1, T), 'save');
  assert.equal(todayCopyAction(T, 0), 'save');
});

test('у копії новіше, ніж на екрані, — показати свіже', () => {
  assert.equal(todayCopyAction(T, T + 1), 'show');
});

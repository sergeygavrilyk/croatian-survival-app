import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

// WebKit на iPhone (перевірено 18.4–26.4; у 27.2 виправлено) не перемальовує правило «:has(… :empty)», коли порожній елемент наповнився:
// панель уроку лишалась схованою разом із «Далі». Найновіший WebKit у CI цієї помилки вже не має, тож стережемо сам код.
// Замість «сховати, якщо порожньо» — «показати, якщо щось є»: `hidden has-[>div>*]:block`.
const ROOT = join(import.meta.dirname, '..');
const HAS_EMPTY = /has-\[[^\]\s]*:empty|:has\([^{};]*:empty/;

function sources(): Map<string, string> {
  const files = new Map<string, string>();
  const walk = (dir: string) => {
    for (const name of readdirSync(dir)) {
      const full = join(dir, name);
      if (statSync(full).isDirectory()) walk(full);
      else if (/\.(ts|tsx|css)$/.test(name) && !/\.test\.ts$/.test(name)) {
        files.set(relative(ROOT, full).split('\\').join('/'), readFileSync(full, 'utf8'));
      }
    }
  };
  for (const d of ['app', 'components', 'lib', 'utils']) walk(join(ROOT, d));
  return files;
}

test('запобіжник впізнає заборонене правило і пропускає дозволені', () => {
  for (const bad of ['has-[>div:empty]:hidden', 'has-[:empty]:hidden', 'group-has-[p:empty]:hidden', 'footer:has(> div:empty) {', '.a:has(:is(p:empty)) {']) {
    assert.match(bad, HAS_EMPTY);
  }
  for (const good of ['hidden has-[>div>*]:block', 'has-[[role=switch]]:flex', 'empty:hidden', 'p:empty {', '.a:has(> p) { } .b:empty {']) {
    assert.doesNotMatch(good, HAS_EMPTY);
  }
});

test('жодне правило не ховає й не показує елемент через :has(… :empty)', () => {
  const files = sources();
  assert.ok(files.has('components/lesson/ActionBar.tsx') && files.has('app/globals.css'), 'запобіжник читає компоненти й стилі');
  assert.deepEqual([...files].filter(([, src]) => HAS_EMPTY.test(src)).map(([f]) => f), []);
});

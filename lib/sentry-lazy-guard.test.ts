import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

// Код Sentry (~70 КБ стиснених) не має повернутися в перше завантаження сторінок: у браузер він приходить лише через
// import('@/lib/sentry-browser') у lib/sentry-lazy.ts.
const ROOT = join(import.meta.dirname, '..');
const SERVER_ONLY = ['utils/supabase/admin.ts', 'utils/supabase/server-writes.ts'];

function sources(): Map<string, string> {
  const files = new Map<string, string>([
    ['instrumentation-client.ts', readFileSync(join(ROOT, 'instrumentation-client.ts'), 'utf8')],
  ]);
  const walk = (dir: string) => {
    for (const name of readdirSync(dir)) {
      const full = join(dir, name);
      if (statSync(full).isDirectory()) walk(full);
      else if (/\.(ts|tsx)$/.test(name) && !/\.test\.ts$/.test(name)) {
        files.set(relative(ROOT, full).split('\\').join('/'), readFileSync(full, 'utf8'));
      }
    }
  };
  for (const d of ['app', 'components', 'lib', 'utils']) walk(join(ROOT, d));
  return files;
}

test('@sentry/nextjs імпортують лише lib/sentry-browser.ts і серверні модулі', () => {
  const importers = [...sources()].filter(([, src]) => /['"]@sentry\//.test(src)).map(([f]) => f).sort();
  assert.deepEqual(importers, ['lib/sentry-browser.ts', ...SERVER_ONLY].sort());
});

test('lib/sentry-browser.ts — лише через import(), ніколи статично', () => {
  for (const [file, src] of sources()) {
    assert.doesNotMatch(src, /^\s*(import|export)\s[^;(]*from\s+['"][^'"]*sentry-browser(\.ts)?['"]/m, file);
  }
  const dynamic = [...sources()].filter(([, src]) => /await import\(['"]@\/lib\/sentry-browser['"]\)/.test(src)).map(([f]) => f);
  assert.deepEqual(dynamic, ['lib/sentry-lazy.ts']);
});

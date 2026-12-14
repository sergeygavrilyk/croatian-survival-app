import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

// Службовий ключ Supabase обходить RLS: він має жити лише в одному серверному файлі (utils/supabase/admin.ts),
// а клієнт з ним — бути доступним лише через utils/supabase/server-writes.ts і ніколи не потрапляти в браузер.
const ROOT = join(import.meta.dirname, '..');
const DIRS = ['app', 'components', 'lib', 'utils'];
const ADMIN = 'utils/supabase/admin.ts';
const WRITES = 'utils/supabase/server-writes.ts';

function sources(): Map<string, string> {
  const files = new Map<string, string>();
  const walk = (dir: string) => {
    for (const name of readdirSync(dir)) {
      const full = join(dir, name);
      if (statSync(full).isDirectory()) walk(full);
      else if (/\.(ts|tsx)$/.test(name) && !/\.test\.ts$/.test(name)) {
        files.set(relative(ROOT, full).split('\\').join('/'), readFileSync(full, 'utf8'));
      }
    }
  };
  for (const d of DIRS) walk(join(ROOT, d));
  for (const f of ['proxy.ts', 'next.config.ts', 'instrumentation.ts', 'instrumentation-client.ts']) {
    try { files.set(f, readFileSync(join(ROOT, f), 'utf8')); } catch { /* файла немає */ }
  }
  return files;
}

const isClient = (src: string) => /^\s*['"]use client['"]/.test(src);
const isServerAction = (src: string) => /^\s*['"]use server['"]/.test(src);
const imports = (src: string, mod: string) =>
  new RegExp(`from\\s+['"](@/${mod}|\\./${mod.split('/').pop()})['"]`).test(src);

test('службовий ключ читає лише utils/supabase/admin.ts', () => {
  const withKey = [...sources()].filter(([, src]) => /process\.env(\.|\[['"])SUPABASE_SERVICE_ROLE_KEY/.test(src)).map(([f]) => f);
  assert.deepEqual(withKey, [ADMIN]);
  for (const [f, src] of sources()) assert.doesNotMatch(src, /NEXT_PUBLIC_SUPABASE_SERVICE/, f);
});

test('admin-клієнт імпортує лише server-writes.ts', () => {
  const importers = [...sources()].filter(([, src]) => imports(src, 'utils/supabase/admin')).map(([f]) => f);
  assert.deepEqual(importers, [WRITES]);
});

test('server-writes.ts — не дія для браузера і не в клієнтських компонентах', () => {
  const all = sources();
  assert.ok(!isServerAction(all.get(WRITES) ?? ''), 'server-writes.ts не має бути "use server"');
  assert.ok(!isServerAction(all.get(ADMIN) ?? ''), 'admin.ts не має бути "use server"');
  for (const [f, src] of all) {
    if (isClient(src)) {
      assert.ok(!imports(src, 'utils/supabase/server-writes') && !imports(src, 'utils/supabase/admin'), f);
    }
  }
});

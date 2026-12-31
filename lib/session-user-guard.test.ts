import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

// Швидка перевірка входу (lib/session-user.ts) не бачить примусово закритого сеансу до кінця токена (≤ 1 год).
// Тому вона — лише там, де людина читає своє або слухає звук. Новий файл у переліку — свідоме рішення.
const ROOT = join(import.meta.dirname, '..');
const ALLOWED = [
  'app/api/tts/route.ts',
  'app/assessment/[slug]/page.tsx',
  'app/lessons/grammar/[id]/page.tsx',
  'app/lessons/grammar/page.tsx',
  'app/lessons/grammar/review/page.tsx',
  'app/lessons/page.tsx',
  'app/mistakes/page.tsx',
  'app/mistakes/typical/page.tsx',
  'app/mistakes/typical/quiz/page.tsx',
  'app/onboarding/page.tsx',
  'app/page.tsx',
  'app/practice/page.tsx',
  'app/profile/page.tsx',
  'app/profile/progress/page.tsx',
  'app/reading/page.tsx',
  'app/situations/[code]/page.tsx',
  'app/situations/[code]/roleplay/page.tsx',
  'app/situations/page.tsx',
  'proxy.ts',
];

function sources(): Map<string, string> {
  const files = new Map<string, string>([['proxy.ts', readFileSync(join(ROOT, 'proxy.ts'), 'utf8')]]);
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

test('швидка перевірка входу — лише в дозволених файлах', () => {
  const users = [...sources()]
    .filter(([f, src]) => f !== 'lib/session-user.ts' && /lib\/session-user['"]|\.\/session-user(\.ts)?['"]|auth\.getClaims\(/.test(src))
    .map(([f]) => f)
    .sort();
  assert.deepEqual(users, [...ALLOWED].sort());
});

test('адмінка, зміна пароля й «Почати з початку» — повна перевірка на сервері входу', () => {
  const all = sources();
  for (const f of ['app/admin/layout.tsx', 'app/reset-password/page.tsx', 'app/actions/restart.ts', 'app/actions/assessment.ts']) {
    assert.match(all.get(f) ?? '', /auth\.getUser\(\)/, f);
  }
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

// Екрани й логіка не прив'язані до сервера Next.js: той самий компонент має збиратися й без нього.
// Запити до бази — у функціях lib/ (клієнта Supabase отримують параметром), сторінка чи дія лише викликає їх.
const ROOT = join(import.meta.dirname, '..');

/** Старі сторінки й дії із запитами всередині. Перелік лише коротшає: новий файл сюди не додаємо. */
const PAGES_WITH_QUERIES = [
  'app/(main)/lesson/[id]/page.tsx',
  'app/admin/page.tsx',
  'app/assessment/[slug]/page.tsx',
  'app/dictionary/page.tsx',
  'app/lessons/grammar/review/page.tsx',
  'app/lessons/page.tsx',
  'app/lessons/tests/page.tsx',
  'app/mistakes/page.tsx',
  'app/onboarding/page.tsx',
  'app/page.tsx',
  'app/profile/page.tsx',
  'app/reading/[id]/page.tsx',
  'app/reading/page.tsx',
  'app/situations/[code]/page.tsx',
  'app/situations/[code]/roleplay/page.tsx',
  'app/situations/page.tsx',
  'app/trainer/page.tsx',
];
const ACTIONS_WITH_QUERIES = [
  'app/actions/adult-content.ts',
  'app/actions/assessment.ts',
  'app/actions/chat.ts',
  'app/actions/goals.ts',
  'app/actions/interference.ts',
  'app/actions/learning-settings.ts',
  'app/actions/mascot.ts',
  'app/actions/offline-sync.ts',
  'app/actions/offline.ts',
  'app/actions/onboarding.ts',
  'app/actions/restart.ts',
  'app/actions/roleplay.ts',
  'app/actions/speaking.ts',
  'app/actions/translate.ts',
  'app/actions/writing.ts',
];

const QUERY = /(?<!\bArray)\s*\.(from|rpc)\(\s*['"`]/;

function sources(dir: string, ext: RegExp): Map<string, string> {
  const files = new Map<string, string>();
  const walk = (d: string) => {
    for (const name of readdirSync(d)) {
      const full = join(d, name);
      if (statSync(full).isDirectory()) walk(full);
      else if (ext.test(name) && !/\.test\.ts$/.test(name)) files.set(relative(ROOT, full).split('\\').join('/'), readFileSync(full, 'utf8'));
    }
  };
  walk(join(ROOT, dir));
  return files;
}

const imports = (src: string) => [...src.matchAll(/(?:from|import|import\()\s*['"]([^'"]+)['"]/g)].map((m) => m[1]);

test('компоненти беруть з Next.js лише посилання й навігацію', () => {
  const extra: string[] = [];
  for (const [f, src] of sources('components', /\.tsx?$/))
    for (const i of imports(src)) {
      if ((i === 'next' || i.startsWith('next/')) && i !== 'next/link' && i !== 'next/navigation') extra.push(`${f}: ${i}`);
      if (i === 'server-only' || /utils\/supabase\/server/.test(i)) extra.push(`${f}: ${i}`);
    }
  // Замір швидкості сторінок потрібен лише сайту
  assert.deepEqual(extra, ['components/WebVitals.tsx: next/web-vitals']);
});

test('логіка в lib/ не залежить від Next.js і React', () => {
  const users = [...sources('lib', /\.tsx?$/)].filter(([, src]) => imports(src).some((i) => /^(next|react)(\/|$)/.test(i))).map(([f]) => f);
  assert.deepEqual(users, ['lib/server-context.ts']);
});

test('нові сторінки не роблять запитів до бази самі', () => {
  const pages = [...sources('app', /^page\.tsx$/)].filter(([, src]) => QUERY.test(src)).map(([f]) => f).sort();
  assert.deepEqual(pages, [...PAGES_WITH_QUERIES].sort());
});

test('нові дії (server actions) не роблять запитів до бази самі', () => {
  const actions = [...sources('app/actions', /\.ts$/)].filter(([, src]) => QUERY.test(src)).map(([f]) => f).sort();
  assert.deepEqual(actions, [...ACTIONS_WITH_QUERIES].sort());
});

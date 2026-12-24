import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

// Кожен файл, що читає модулі, уроки чи перевірки рівня, має врахувати вид модуля (lib/module-track.ts):
// інакше 18+ побачать усі, а модулі «Поза рівнем» потраплять у прогрес рівня. Виняток — лише з причиною.
const ROOT = join(import.meta.dirname, '..');
const READS = /from\(['"](?:modules|lessons|assessments)['"]\)|\b(?:modules|lessons)(?:![a-z]+)?\(/;
const HANDLES = /module-track(?:\.ts)?['"]|'track'/;

const EXEMPT: Record<string, string> = {
  'app/admin/page.tsx': 'адмінка: редактор бачить усе',
  'app/actions/onboarding.ts': 'лише тест рівня (placement), не модулі',
  'app/actions/offline-sync.ts': 'приймає вже пройдений урок, нічого не показує',
  'app/lessons/grammar/review/page.tsx': 'лише адреса фіналу; модулі — у lib/grammar-repo-supabase.ts',
  'app/profile/page.tsx': 'лише рівні: власного прогресу й ті, що можна обрати (без 18+); слова 18+ ховає isVisibleWord',
  'app/trainer/page.tsx': 'лише слова з повторення: 18+ ховає isVisibleWord, тему — lib/word-theme.ts',
};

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
  for (const d of ['app', 'components', 'lib', 'utils']) walk(join(ROOT, d));
  return files;
}

/** Лише запити до бази: рядок `.from(…)` або вкладення в `.select(…)`, без коментарів. */
const code = (src: string) => src.replace(/\/\*[\s\S]*?\*\/|^\s*\/\/.*$/gm, '');

test('файли, що читають модулі, уроки чи перевірки, враховують вид модуля', () => {
  const readers = [...sources()].filter(([, src]) => READS.test(code(src)));
  assert.ok(readers.length >= 10, 'пошук запитів зламався');
  const missing = readers.filter(([f, src]) => !EXEMPT[f] && !HANDLES.test(src)).map(([f]) => f);
  assert.deepEqual(missing, []);
});

test('винятки ще потрібні', () => {
  const all = sources();
  for (const f of Object.keys(EXEMPT)) assert.match(code(all.get(f) ?? ''), READS, f);
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

// M32: anon / authenticated не читають відповіді перевірок рівня. Код, що бере assessment_items від імені
// користувача, має просити лише дозволені колонки (інакше після міграції — помилка прав), а відповіді для оцінки
// бере лише utils/supabase/server-writes.ts (readGradingItems, службовий ключ).
const ROOT = join(import.meta.dirname, '..');
const DIRS = ['app', 'components', 'lib', 'utils'];
const GRADER = 'utils/supabase/server-writes.ts';
const HIDDEN = ['correct_index', 'answer_text', 'answer_alternatives', 'explanation_ua', 'passage_ua'];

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
  return files;
}

/** Колонки з `.from('assessment_items') … .select('…')`; null — select не рядком (змінна, шаблон). */
function itemSelects(src: string): Array<string | null> {
  const out: Array<string | null> = [];
  const re = /\.from\(\s*['"]assessment_items['"]\s*\)\s*\.select\(\s*(?:'([^']*)'|"([^"]*)"|([^)]*))\)/g;
  for (const m of src.matchAll(re)) out.push(m[1] ?? m[2] ?? null);
  return out;
}

test('assessment_items від імені користувача — лише дозволені колонки', () => {
  let found = 0;
  for (const [f, src] of sources()) {
    if (f === GRADER) continue;
    const all = src.match(/\.from\(\s*['"]assessment_items['"]\s*\)/g)?.length ?? 0;
    const selects = itemSelects(src);
    assert.equal(selects.length, all, `${f}: assessment_items без .select('…') одразу після .from()`);
    for (const cols of selects) {
      found++;
      assert.ok(cols !== null, `${f}: select assessment_items — лише рядком з переліком колонок`);
      assert.ok(!/\*/.test(cols), `${f}: select('*') з assessment_items — лише через readGradingItems`);
      for (const h of HIDDEN) assert.doesNotMatch(cols, new RegExp(`\\b${h}\\b`), `${f}: ${h} — лише через readGradingItems`);
    }
  }
  assert.ok(found >= 2, 'сторож не знайшов жодного запиту до assessment_items — змінився код?');
});

test('відповіді для оцінки бере лише server-writes.ts (readGradingItems)', () => {
  const all = sources();
  assert.match(all.get(GRADER) ?? '', /export async function readGradingItems/);
  const users = [...all].filter(([, src]) => /\breadGradingItems(<[^>]*>)?\(/.test(src)).map(([f]) => f).sort();
  assert.deepEqual(users, ['app/actions/assessment.ts', 'app/actions/onboarding.ts', GRADER]);
});

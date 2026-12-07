// CI, робота e2e-user, лише на PR від Dependabot (рішення власника 2026-12-07).
// Порівнює package-lock.json двох комітів: чи змінилась версія Next.js або бібліотек Supabase.
// Ні  → E2E з входом пропущено (оновлення бібліотек перевіряють lint, типи, unit, збірка, smoke) — вихід 0.
// Так → вихід 1: тест із входом для таких оновлень обов'язковий — Claude готує власну гілку з тим самим оновленням,
//       де секрети тестового акаунта доступні; PR від Dependabot закривають.
// Використання: node scripts/dev/dependabot_core_bump.mjs <base-ref> <head-ref>   (у CI: HEAD^1 HEAD)
import { execFileSync } from 'node:child_process';

const CORE = /^node_modules\/(next|@supabase\/[^/]+)$/;

function coreVersions(ref) {
  let text;
  try {
    text = execFileSync('git', ['show', `${ref}:package-lock.json`], { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 });
  } catch {
    return {};
  }
  const packages = JSON.parse(text).packages ?? {};
  const out = {};
  for (const [key, info] of Object.entries(packages)) {
    if (CORE.test(key)) out[key.slice('node_modules/'.length)] = info.version;
  }
  return out;
}

const [base = 'HEAD^1', head = 'HEAD'] = process.argv.slice(2);
const before = coreVersions(base);
const after = coreVersions(head);
const changed = [...new Set([...Object.keys(before), ...Object.keys(after)])]
  .filter((name) => before[name] !== after[name])
  .sort()
  .map((name) => `${name} ${before[name] ?? '—'} → ${after[name] ?? '—'}`);

if (changed.length) {
  console.log(`::error::Оновлення Next.js / Supabase (${changed.join('; ')}): потрібен E2E з тестовим акаунтом, а на PR від Dependabot секретів немає. Попросіть Claude підготувати гілку з цим оновленням, а цей PR закрийте (рішення власника 2026-12-07, docs/TESTING.md §4).`);
  process.exit(1);
}
console.log('::notice::E2E з тестовим акаунтом пропущено: оновлення залежностей від Dependabot без Next.js і Supabase перевіряють lint, типи, unit-тести, збірка й E2E без входу (рішення власника 2026-12-07).');

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

// Відповідь людини не губиться, а незавантажений файл не ламає екран: нові екрани мають іти тим самим шляхом.
const ROOT = join(import.meta.dirname, '..');
const sources = ['app', 'components', 'lib', 'utils'].flatMap((dir) =>
  (readdirSync(join(ROOT, dir), { recursive: true }) as string[])
    .filter((f) => /\.tsx?$/.test(f) && !/\.test\.ts$/.test(f))
    .map((f) => ({ file: `${dir}/${f.split('\\').join('/')}`, src: readFileSync(join(ROOT, dir, f), 'utf8') })),
);
const filesWith = (re: RegExp) => sources.filter(({ src }) => re.test(src)).map(({ file }) => file).sort();

test('частини екрана окремими файлами — лише через lazyOr() із запасним екраном', () => {
  assert.deepEqual(filesWith(/\blazy\(\s*\(\)|\blazy\b[^;\n]*from 'react'|from 'next\/dynamic'/), ['components/lazy-or.ts']);
});

test('відповіді зберігають обгортки з чергою, а не екрани напряму', () => {
  assert.deepEqual(filesWith(/from '@\/app\/actions\/writing'/), ['lib/writing-save-client.ts']);
  assert.deepEqual(filesWith(/from '@\/app\/actions\/speaking'/), ['lib/speaking-save-client.ts']);
  assert.deepEqual(filesWith(/\bsendReport\b.*from '@\/app\/actions\/report'/), ['lib/report-save-client.ts']);
  // Решта дій із відповідями: екран сам кладе відповідь у чергу (queueProgress)
  for (const action of ['progress', 'reading', 'dictionary', 'mistakes', 'srs', 'interference']) {
    const callers = sources.filter(({ src }) => src.includes(`from '@/app/actions/${action}'`));
    assert.ok(callers.length > 0, action);
    for (const { file, src } of callers) assert.match(src, /queueProgress\(/, `${file}: відповідь без черги`);
  }
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { GROUPS_FROM, PHRASE_PURPOSES, groupPhrases, shortTranslation } from './phrase-groups.ts';

const make = (...purposes: Array<string | null>) => purposes.map((purpose, id) => ({ id, purpose }));
const shape = (list: ReturnType<typeof make>) => groupPhrases(list).map((g) => [g.code, g.items.length]);

test('групи фраз: перелік той самий, що в CHECK бази', () => {
  const sql = readFileSync(join(import.meta.dirname, '../supabase/migrations/20261231110000_m43_phrase_purpose.sql'), 'utf8');
  const inDb = [...sql.match(/purpose in \(([^)]+)\)/)![1].matchAll(/'(\w+)'/g)].map((m) => m[1]);
  assert.deepEqual(PHRASE_PURPOSES.map((p) => p.code), inDb);
});

test('групи фраз: порядок груп сталий, поодинокі фрази й фрази без групи — в «Інші фрази», нічого не губиться', () => {
  const list = make('about', 'polite', 'fillers', 'polite', 'about', 'ask', null, 'fillers', 'nova');
  assert.deepEqual(shape(list), [['fillers', 2], ['polite', 2], ['about', 2], ['other', 3]]);
  assert.equal(groupPhrases(list).flatMap((g) => g.items).length, list.length);
  assert.equal(groupPhrases(list).at(-1)!.label, 'Інші фрази');
});

test('групи фраз: мало фраз, груп немає або вона одна — один список без заголовка', () => {
  assert.deepEqual(shape(make('ask', 'ask', 'need', 'need')), [['all', 4]]);
  assert.deepEqual(shape(make(...Array(GROUPS_FROM).fill(null))), [['all', GROUPS_FROM]]);
  assert.deepEqual(shape(make(...Array(GROUPS_FROM).fill('ask'))), [['all', GROUPS_FROM]]);
  assert.deepEqual(groupPhrases([]), []);
});

test('групи фраз: коротка плитка — перше значення перекладу', () => {
  assert.equal(shortTranslation('Як його... / Як це називається...'), 'Як його...');
  assert.equal(shortTranslation('Ну...'), 'Ну...');
});

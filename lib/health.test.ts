// Монітор доступності: чи відповідає база (/api/health). Запуск: npm test
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { checkDatabase } from './health.ts';

const URL_ = 'https://db.example';
const reply = (body: string, status = 200): typeof fetch => async () => new Response(body, { status });

test('база відповіла модулем — ok; запит легкий, з відкритим ключем і без кешу', async () => {
  let url = '';
  let init: RequestInit | undefined;
  const fetchFn: typeof fetch = async (input, options) => {
    url = String(input);
    init = options;
    return new Response('[{"id":"m1"}]');
  };
  assert.equal(await checkDatabase(`${URL_}/`, 'anon', fetchFn), 'ok');
  assert.equal(url, `${URL_}/rest/v1/modules?select=id&status=eq.PUBLISHED&limit=1`);
  assert.deepEqual(init?.headers, { apikey: 'anon' });
  assert.equal(init?.cache, 'no-store');
});

test('відмова, збій бази, порожня чи хибна відповідь — error', async () => {
  for (const [body, status] of [['{}', 401], ['{}', 503], ['[]', 200], ['{"id":"m1"}', 200], ['<html>', 200]] as const) {
    assert.equal(await checkDatabase(URL_, 'anon', reply(body, status)), 'error', `${status} ${body}`);
  }
});

test('мережа впала або немає налаштувань — error, без винятку', async () => {
  const broken: typeof fetch = async () => { throw new TypeError('fetch failed'); };
  assert.equal(await checkDatabase(URL_, 'anon', broken), 'error');
  assert.equal(await checkDatabase(undefined, 'anon', reply('[{}]')), 'error');
  assert.equal(await checkDatabase(URL_, '', reply('[{}]')), 'error');
});

test('база мовчить — error після ліміту часу, а не вічне чекання', async () => {
  const silent: typeof fetch = (_input, options) =>
    new Promise((_resolve, reject) => {
      const keepAlive = setTimeout(() => {}, 1000);
      options?.signal?.addEventListener('abort', () => {
        clearTimeout(keepAlive);
        reject(options.signal?.reason);
      });
    });
  assert.equal(await checkDatabase(URL_, 'anon', silent, 20), 'error');
});

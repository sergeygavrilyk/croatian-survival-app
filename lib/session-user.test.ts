import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createHmac, generateKeyPairSync, randomUUID, sign, type KeyObject } from 'node:crypto';
import { createClient } from '@supabase/supabase-js';
import { getSessionUser, userFromClaims } from './session-user.ts';

const UID = '4f49a26c-0000-4000-8000-000000000001';
const b64 = (o: unknown) => Buffer.from(JSON.stringify(o)).toString('base64url');
const nowSec = () => Math.floor(Date.now() / 1000);
const claims = (over: Record<string, unknown> = {}) => ({
  sub: UID, role: 'authenticated', aud: 'authenticated', email: 'a@example.com', user_metadata: { full_name: 'Даша' },
  iat: nowSec(), exp: nowSec() + 3600, ...over,
});

function token(payload: unknown, key: KeyObject, kid: string): string {
  const body = `${b64({ alg: 'ES256', typ: 'JWT', kid })}.${b64(payload)}`;
  return `${body}.${sign('sha256', Buffer.from(body), { key, dsaEncoding: 'ieee-p1363' }).toString('base64url')}`;
}

/** Справжній клієнт Supabase з підставною мережею; окремий storageKey — окремий кеш ключів. */
function setup(expiresIn = 3600) {
  const { publicKey, privateKey } = generateKeyPairSync('ec', { namedCurve: 'P-256' });
  const kid = randomUUID();
  const storageKey = `test-${kid}`;
  const calls: string[] = [];
  const fakeFetch = (async (input: RequestInfo | URL) => {
    const path = new URL(String(input instanceof Request ? input.url : input)).pathname;
    calls.push(path);
    if (path.endsWith('/jwks.json')) {
      const jwk = { ...publicKey.export({ format: 'jwk' }), kid, alg: 'ES256', use: 'sig', key_ops: ['verify'] };
      return Response.json({ keys: [jwk] });
    }
    return Response.json({ code: 'refused', message: 'refused' }, { status: 400 });
  }) as typeof fetch;
  const clientWith = (access_token: string) => {
    const session = JSON.stringify({
      access_token, refresh_token: 'r', token_type: 'bearer', expires_in: expiresIn, expires_at: nowSec() + expiresIn, user: { id: UID },
    });
    const store = new Map([[storageKey, session]]);
    return createClient('http://auth.test', 'anon', {
      global: { fetch: fakeFetch },
      auth: {
        storageKey, autoRefreshToken: false, persistSession: true, detectSessionInUrl: false,
        storage: { getItem: (k) => store.get(k) ?? null, setItem: (k, v) => void store.set(k, v), removeItem: (k) => void store.delete(k) },
      },
    });
  };
  return { privateKey, kid, calls, clientWith };
}

test('дійсний токен → користувач; сервер входу не питаємо, ключ беремо один раз', async () => {
  const { privateKey, kid, calls, clientWith } = setup();
  const jwt = token(claims(), privateKey, kid);
  const expected = { id: UID, email: 'a@example.com', user_metadata: { full_name: 'Даша' } };
  assert.deepEqual(await getSessionUser(clientWith(jwt)), expected);
  assert.deepEqual(await getSessionUser(clientWith(jwt)), expected);
  assert.deepEqual(calls, ['/auth/v1/.well-known/jwks.json']);
});

test('чужий підпис → не увійшли', async () => {
  const { kid, clientWith } = setup();
  const stranger = generateKeyPairSync('ec', { namedCurve: 'P-256' }).privateKey;
  assert.equal(await getSessionUser(clientWith(token(claims(), stranger, kid))), null);
});

test('змінений вміст із чужим id → не увійшли', async () => {
  const { privateKey, kid, clientWith } = setup();
  const [head, , signature] = token(claims(), privateKey, kid).split('.');
  const forged = `${head}.${b64(claims({ sub: '4f49a26c-0000-4000-8000-000000000002' }))}.${signature}`;
  assert.equal(await getSessionUser(clientWith(forged)), null);
});

test('HS256 і alg none не обходять перевірку: без згоди сервера входу — не увійшли', async () => {
  const { kid, calls, clientWith } = setup();
  const hsBody = `${b64({ alg: 'HS256', typ: 'JWT', kid })}.${b64(claims())}`;
  const hs = `${hsBody}.${createHmac('sha256', 'guess').update(hsBody).digest('base64url')}`;
  assert.equal(await getSessionUser(clientWith(hs)), null);
  assert.ok(calls.includes('/auth/v1/user'), 'HS256 має перевіряти сервер');
  const none = `${b64({ alg: 'none', typ: 'JWT', kid })}.${b64(claims())}.${Buffer.from('x').toString('base64url')}`;
  const result = await getSessionUser(clientWith(none)).catch(() => null);
  assert.equal(result, null);
});

test('прострочений токен, який не вдалося оновити, → не увійшли', async () => {
  const { privateKey, kid, clientWith } = setup(-60);
  assert.equal(await getSessionUser(clientWith(token(claims({ exp: nowSec() - 60 }), privateKey, kid))), null);
  // Сесія в cookie каже «ще діє», а сам токен уже прострочений
  const lying = setup(3600);
  assert.equal(await getSessionUser(lying.clientWith(token(claims({ exp: nowSec() - 60 }), lying.privateKey, lying.kid))), null);
});

test('userFromClaims: без id чи з іншою роллю — гість; немає email та імені — не ламається', () => {
  assert.equal(userFromClaims(null), null);
  assert.equal(userFromClaims(undefined), null);
  assert.equal(userFromClaims({ role: 'authenticated' }), null);
  assert.equal(userFromClaims({ sub: UID, role: 'anon' }), null);
  assert.equal(userFromClaims({ sub: UID, role: 'service_role' }), null);
  assert.deepEqual(userFromClaims({ sub: UID, role: 'authenticated', email: '', user_metadata: null }), { id: UID, email: undefined, user_metadata: {} });
});

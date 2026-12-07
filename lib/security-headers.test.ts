import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  ENFORCED_CSP,
  PERMISSIONS_POLICY,
  buildReportOnlyCsp,
  originOf,
  securityHeaders,
  sentryCspReportUri,
  wsOriginOf,
} from './security-headers.ts';

const SUPABASE = 'https://abcdefgh.supabase.co';
const DSN = 'https://0123abcd@o4501.ingest.de.sentry.io/4502';

function directive(csp: string, name: string): string[] {
  const part = csp.split(';').map((s) => s.trim()).find((s) => s.startsWith(`${name} `));
  if (!part) return assert.fail(`немає директиви ${name}`);
  return part.split(/\s+/).slice(1);
}

test('5 заголовків + діюча CSP: усі 6 на місці, кожен — один раз', () => {
  const keys = securityHeaders({ supabaseUrl: SUPABASE }).map((h) => h.key);
  assert.deepEqual(keys, [
    'Content-Security-Policy',
    'Content-Security-Policy-Report-Only',
    'X-Frame-Options',
    'X-Content-Type-Options',
    'Referrer-Policy',
    'Permissions-Policy',
  ]);
  const byKey = Object.fromEntries(securityHeaders().map((h) => [h.key, h.value]));
  assert.equal(byKey['X-Frame-Options'], 'DENY');
  assert.equal(byKey['X-Content-Type-Options'], 'nosniff');
  assert.equal(byKey['Referrer-Policy'], 'strict-origin-when-cross-origin');
});

test('діюча CSP не обмежує скрипти, стилі й запити — нічого не ламає', () => {
  assert.match(ENFORCED_CSP, /frame-ancestors 'none'/);
  assert.match(ENFORCED_CSP, /object-src 'none'/);
  for (const risky of ['default-src', 'script-src', 'style-src', 'connect-src', 'img-src', 'media-src']) {
    assert.ok(!ENFORCED_CSP.includes(risky), `${risky} має бути лише в режимі звіту`);
  }
});

test('мікрофон дозволено своєму сайту (вимова), камеру й геолокацію — ні', () => {
  assert.match(PERMISSIONS_POLICY, /(^|, )microphone=\(self\)(,|$)/);
  assert.match(PERMISSIONS_POLICY, /(^|, )camera=\(\)(,|$)/);
  assert.match(PERMISSIONS_POLICY, /(^|, )geolocation=\(\)(,|$)/);
});

test('звіт CSP: Supabase (https + wss) і Sentry у connect-src, звук і картинки Supabase дозволені', () => {
  const csp = buildReportOnlyCsp({ supabaseUrl: `${SUPABASE}/`, sentryDsn: DSN });
  assert.deepEqual(directive(csp, 'connect-src'), [
    "'self'",
    SUPABASE,
    'wss://abcdefgh.supabase.co',
    'https://o4501.ingest.de.sentry.io',
  ]);
  assert.ok(directive(csp, 'media-src').includes(SUPABASE));
  assert.ok(directive(csp, 'img-src').includes(SUPABASE));
  assert.deepEqual(directive(csp, 'frame-ancestors'), ["'none'"]);
  assert.deepEqual(directive(csp, 'report-uri'), [
    'https://o4501.ingest.de.sentry.io/api/4502/security/?sentry_key=0123abcd',
  ]);
  assert.ok(!directive(csp, 'script-src').includes("'unsafe-eval'"));
});

test('без Supabase і Sentry — лише свій сайт, без report-uri; dev — з unsafe-eval', () => {
  const csp = buildReportOnlyCsp({});
  assert.deepEqual(directive(csp, 'connect-src'), ["'self'"]);
  assert.ok(!csp.includes('report-uri'));
  assert.ok(directive(buildReportOnlyCsp({ dev: true }), 'script-src').includes("'unsafe-eval'"));
});

test('локальна Supabase у CI (http) → ws://', () => {
  const csp = buildReportOnlyCsp({ supabaseUrl: 'http://127.0.0.1:54321' });
  assert.deepEqual(directive(csp, 'connect-src'), ["'self'", 'http://127.0.0.1:54321', 'ws://127.0.0.1:54321']);
});

test('хибні адреси не потрапляють у політику', () => {
  assert.equal(originOf(undefined), null);
  assert.equal(originOf('not a url'), null);
  assert.equal(originOf('javascript:alert(1)'), null);
  assert.equal(wsOriginOf('https://a.b'), 'wss://a.b');
  assert.equal(sentryCspReportUri('https://o1.ingest.sentry.io/1'), null); // без ключа
  assert.equal(sentryCspReportUri('http://k@o1.ingest.sentry.io/1'), null); // не https
  assert.equal(sentryCspReportUri('https://k@o1.ingest.sentry.io/abc'), null); // не номер проєкту
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  markServiceWorkerFailure,
  PROD_TRACES_SAMPLE_RATE,
  scrubBreadcrumb,
  scrubEvent,
  sentryBaseOptions,
  stripQuery,
} from './sentry-options.ts';

test('sentryBaseOptions: без DSN Sentry вимкнено (CI, чужі копії)', () => {
  for (const dsn of [undefined, '', '   ']) {
    const o = sentryBaseOptions({ dsn, nodeEnv: 'production' });
    assert.equal(o.enabled, false);
    assert.equal(o.dsn, undefined);
  }
});

test('sentryBaseOptions: продакшн — 10 % трасувань, локально — усі; особисті дані вимкнено', () => {
  const prod = sentryBaseOptions({ dsn: 'https://k@o1.ingest.de.sentry.io/2', nodeEnv: 'production' });
  assert.equal(prod.enabled, true);
  assert.equal(prod.environment, 'production');
  assert.equal(prod.tracesSampleRate, PROD_TRACES_SAMPLE_RATE);
  assert.equal(prod.sendDefaultPii, false);
  assert.equal(prod.traceLifecycle, 'static');

  const dev = sentryBaseOptions({ dsn: 'https://k@o1.ingest.de.sentry.io/2', nodeEnv: 'development' });
  assert.equal(dev.environment, 'development');
  assert.equal(dev.tracesSampleRate, 1.0);

  const preview = sentryBaseOptions({ dsn: 'https://k@o1.ingest.de.sentry.io/2', nodeEnv: 'production', vercelEnv: 'preview' });
  assert.equal(preview.environment, 'preview');
});

test('stripQuery: адреса без query і hash', () => {
  assert.equal(stripQuery('https://a.hr/auth/callback?code=secret#x'), 'https://a.hr/auth/callback');
  assert.equal(stripQuery('/lesson/1#top'), '/lesson/1');
  assert.equal(stripQuery('/lessons'), '/lessons');
});

test('scrubEvent: лишає лише id користувача, прибирає cookies, тіло, query й заголовки входу', () => {
  const event = {
    message: 'boom',
    user: { id: 'u-1', email: 'a@b.hr', ip_address: '1.2.3.4', username: 'daša' },
    request: {
      url: 'https://app.hr/reset-password?token=abc',
      query_string: 'token=abc',
      cookies: { sb: 'x' },
      data: { answer: 'Dobar dan' },
      headers: { Cookie: 'sb=x', Authorization: 'Bearer t', 'X-Forwarded-For': '1.2.3.4', 'User-Agent': 'UA' },
    },
  };
  const out = scrubEvent(event);
  assert.deepEqual(out?.user, { id: 'u-1' });
  assert.equal(out?.request.url, 'https://app.hr/reset-password');
  assert.equal('query_string' in (out?.request ?? {}), false);
  assert.equal('cookies' in (out?.request ?? {}), false);
  assert.equal('data' in (out?.request ?? {}), false);
  assert.deepEqual(out?.request.headers, { 'User-Agent': 'UA' });
  assert.equal(out?.message, 'boom');
});

test('scrubEvent: користувач без id — прибрано повністю; подія без user/request — без змін', () => {
  const out = scrubEvent({ user: { email: 'a@b.hr' } });
  assert.equal(out?.user, undefined);
  const plain = { message: 'x' };
  assert.deepEqual(scrubEvent(plain), { message: 'x' });
  assert.equal(scrubEvent(null), null);
});

test('scrubEvent: збій під час очищення — подію не надсилаємо (null), а не кидаємо помилку', () => {
  const broken = {
    get user() {
      throw new Error('getter');
    },
  };
  assert.equal(scrubEvent(broken), null);
});

test('scrubEvent: трасування — адреси кроків без query, query-поля прибрано', () => {
  const tx = {
    type: 'transaction',
    contexts: { trace: { data: { 'url.full': 'https://app.hr/auth/callback?code=secret', 'url.query': '?code=secret' } } },
    spans: [
      { op: 'http.client', data: { 'http.url': 'https://x.supabase.co/rest/v1/progress?user_id=eq.u-1', 'http.query': 'user_id=eq.u-1', 'http.method': 'GET' } },
      { op: 'db', description: 'select' },
    ],
  };
  const out = scrubEvent(tx);
  assert.deepEqual(out?.contexts.trace.data, { 'url.full': 'https://app.hr/auth/callback' });
  assert.deepEqual(out?.spans[0].data, { 'http.url': 'https://x.supabase.co/rest/v1/progress', 'http.method': 'GET' });
  assert.deepEqual(out?.spans[1], { op: 'db', description: 'select' });
});

test('scrubBreadcrumb: адреси переходів і запитів без query', () => {
  const out = scrubBreadcrumb({
    category: 'fetch',
    data: { url: 'https://x.supabase.co/rest/v1/progress?user_id=eq.u-1', method: 'GET', from: '/a?x=1', to: '/b#c' },
  });
  assert.deepEqual(out?.data, { url: 'https://x.supabase.co/rest/v1/progress', method: 'GET', from: '/a', to: '/b' });
  assert.deepEqual(scrubBreadcrumb({ message: 'click' }), { message: 'click' });
});


test('markServiceWorkerFailure: збій реєстрації service worker — попередження з позначкою й одним issue', () => {
  // Chrome: «unknown error when fetching the script» (фільтр мережі блокує sw.js)
  const fetchFailed = {
    level: 'error',
    tags: { handled: 'no' },
    exception: {
      values: [
        {
          type: 'TypeError',
          value:
            "Failed to register a ServiceWorker for scope ('https://app.hr/') with script ('https://app.hr/sw.js'): An unknown error occurred when fetching the script.",
        },
      ],
    },
  };
  const out = markServiceWorkerFailure(fetchFailed);
  assert.equal(out.level, 'warning');
  assert.deepEqual((out as { fingerprint?: string[] }).fingerprint, ['service-worker-registration-failed']);
  assert.deepEqual(out.tags, { handled: 'no', cause: 'sw_register' });

  // інший браузер: «Rejected», але в стеку — ServiceWorkerContainer.register
  const rejected = {
    exception: {
      values: [
        {
          type: 'Error',
          value: 'Rejected',
          stacktrace: { frames: [{ function: 'a' }, { function: 'ServiceWorkerContainer.register' }] },
        },
      ],
    },
  };
  const out2 = markServiceWorkerFailure(rejected) as { level?: string; fingerprint?: string[]; tags?: unknown };
  assert.equal(out2.level, 'warning');
  assert.deepEqual(out2.fingerprint, ['service-worker-registration-failed']);
  assert.deepEqual(out2.tags, { cause: 'sw_register' });
});

test('markServiceWorkerFailure: інші помилки й дивні події — без змін', () => {
  const other = { level: 'error', exception: { values: [{ type: 'TypeError', value: 'x is undefined', stacktrace: { frames: [{ function: 'LessonPlayer' }] } }] } };
  const out = markServiceWorkerFailure(other);
  assert.equal(out.level, 'error');
  assert.equal('fingerprint' in out, false);
  assert.equal('tags' in out, false);
  for (const odd of [null, undefined, 'text', { exception: null }, { exception: { values: 'x' } }]) {
    assert.equal(markServiceWorkerFailure(odd), odd);
  }
});

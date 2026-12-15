import { test } from 'node:test';
import assert from 'node:assert/strict';
import { adminFetchErrorText, adminRequestLabel, isAdminFailureStatus } from './admin-request.ts';

test('adminRequestLabel: метод і шлях без query', () => {
  const url = 'https://x.supabase.co/rest/v1/assessment_items?select=*&assessment_id=eq.a1b2&status=eq.PUBLISHED';
  assert.equal(adminRequestLabel(url), 'GET /rest/v1/assessment_items');
  assert.equal(adminRequestLabel(new URL(url), 'post'), 'POST /rest/v1/assessment_items');
  assert.equal(adminRequestLabel({ url, method: 'PATCH' }), 'PATCH /rest/v1/assessment_items');
  assert.equal(adminRequestLabel('/rest/v1/ai_usage_events?x=1', 'POST'), 'POST /rest/v1/ai_usage_events');
});

test('isAdminFailureStatus: 4xx і 5xx', () => {
  for (const s of [200, 201, 204, 304]) assert.equal(isAdminFailureStatus(s), false, String(s));
  for (const s of [400, 401, 403, 404, 409, 500, 503]) assert.equal(isAdminFailureStatus(s), true, String(s));
});

test('adminFetchErrorText: без тексту помилки (там може бути ключ)', () => {
  const secret = 'sb_secret_abc\n123';
  const headerErr = new TypeError(`Headers.append: "Bearer ${secret}" is an invalid header value.`);
  const text = adminFetchErrorText(headerErr);
  assert.match(text, /^TypeError: некоректне значення заголовка/);
  assert.ok(!text.includes('sb_secret'), 'ключ не потрапляє в опис');
  assert.equal(adminFetchErrorText(new TypeError('fetch failed')), 'TypeError: запит не відправлено (мережа чи налаштування)');
  assert.equal(adminFetchErrorText('x'), 'Error: запит не відправлено (мережа чи налаштування)');
});

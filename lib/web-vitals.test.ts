// Web Vitals реальних користувачів: перевірка тіла /api/vitals, оцінка й шаблон адреси. Запуск: npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  buildWebVitalProps,
  parseWebVitalBody,
  rateWebVital,
  roundWebVital,
  routePattern,
  shouldReportWebVitals,
  MAX_WEB_VITAL_BODY_BYTES,
  WEB_VITAL_NAMES,
  WEB_VITAL_THRESHOLDS,
} from './web-vitals.ts';
import { buildAnalyticsRow } from './analytics.ts';

test('лише три Core Web Vitals; межі «добре» — цілі на телефоні', () => {
  assert.deepEqual([...WEB_VITAL_NAMES], ['LCP', 'INP', 'CLS']);
  assert.equal(WEB_VITAL_THRESHOLDS.LCP.good, 2500);
  assert.equal(WEB_VITAL_THRESHOLDS.INP.good, 200);
  assert.equal(WEB_VITAL_THRESHOLDS.CLS.good, 0.1);
});

test('оцінка: межа «добре» включно, далі «треба покращити», понад «погано» — погано', () => {
  assert.equal(rateWebVital('LCP', 2500), 'good');
  assert.equal(rateWebVital('LCP', 2501), 'needs-improvement');
  assert.equal(rateWebVital('LCP', 4000), 'needs-improvement');
  assert.equal(rateWebVital('LCP', 4001), 'poor');
  assert.equal(rateWebVital('INP', 200), 'good');
  assert.equal(rateWebVital('INP', 201), 'needs-improvement');
  assert.equal(rateWebVital('INP', 501), 'poor');
  assert.equal(rateWebVital('CLS', 0.1), 'good');
  assert.equal(rateWebVital('CLS', 0.11), 'needs-improvement');
  assert.equal(rateWebVital('CLS', 0.26), 'poor');
});

test('округлення: мілісекунди цілими, CLS — 3 знаки', () => {
  assert.equal(roundWebVital('LCP', 1234.56), 1235);
  assert.equal(roundWebVital('INP', 48.4), 48);
  assert.equal(roundWebVital('CLS', 0.012345), 0.012);
});

test('шаблон адреси: динамічні сегменти як у app/, без query, hash і домену', () => {
  assert.equal(routePattern('https://example.com/lesson/c0000000-0000-0000-0000-000000000001?x=1#top'), '/lesson/[id]');
  assert.equal(routePattern('/'), '/');
  assert.equal(routePattern('/lessons?level=A1'), '/lessons');
  assert.equal(routePattern('/lessons/grammar/2f0c7a8e-1b2c-4d3e-8f90-123456789abc'), '/lessons/grammar/[id]');
  assert.equal(routePattern('/lessons/grammar/review?level=A0'), '/lessons/grammar/review');
  assert.equal(routePattern('/reading/u-kafiću'), '/reading/[id]');
  assert.equal(routePattern('/assessment/a1-module-3'), '/assessment/[slug]');
  assert.equal(routePattern('/situations/doctor/roleplay'), '/situations/[code]/roleplay');
  assert.equal(routePattern('/situations/songs'), '/situations/songs');
  assert.equal(routePattern('/Trainer/'), '/trainer');
  assert.equal(routePattern('/x/123'), '/x/[n]');
  assert.equal(routePattern(''), null);
  assert.equal(routePattern(42), null);
});

test('подія з тіла: метрика, значення, оцінка, success = «добре», шаблон адреси', () => {
  const props = buildWebVitalProps({
    name: 'LCP', value: 1834.7, url: 'https://app.example/lesson/c0000000-0000-0000-0000-000000000001',
    navigation_type: 'navigate', effective_type: '4g', id: 'v5-123', entries: [{}],
  });
  assert.deepEqual(props, {
    metric: 'LCP', value: 1835, rating: 'good', success: true,
    path: '/lesson/[id]', navigation_type: 'navigate', effective_type: '4g',
  });

  const cls = buildWebVitalProps({ name: 'CLS', value: 0.31, navigation_type: 'soft-navigation' })!;
  assert.equal(cls.rating, 'poor');
  assert.equal(cls.success, false);
  assert.equal(cls.navigation_type, 'soft-navigation');
  assert.equal(cls.path, undefined);
});

test('чуже й неправдоподібне не пишемо', () => {
  assert.equal(buildWebVitalProps({ name: 'FCP', value: 900 }), null);
  assert.equal(buildWebVitalProps({ name: 'TTFB', value: 100 }), null);
  assert.equal(buildWebVitalProps({ name: 'LCP', value: -1 }), null);
  assert.equal(buildWebVitalProps({ name: 'LCP', value: Number.NaN }), null);
  assert.equal(buildWebVitalProps({ name: 'LCP', value: '1200' }), null);
  assert.equal(buildWebVitalProps({ name: 'LCP', value: 10 * 60_000 }), null); // сторінку тримали у фоні
  assert.equal(buildWebVitalProps({ name: 'CLS', value: 99 }), null);
  assert.equal(buildWebVitalProps(null), null);
  assert.equal(buildWebVitalProps([]), null);
  // невідомі тип переходу й мережа — просто без них
  const props = buildWebVitalProps({ name: 'INP', value: 120, navigation_type: 'teleport', effective_type: '5g' })!;
  assert.equal(props.navigation_type, undefined);
  assert.equal(props.effective_type, undefined);
});

test('тіло запиту: JSON до 2 КБ, інакше — нічого', () => {
  assert.equal(parseWebVitalBody(JSON.stringify({ name: 'INP', value: 64 }))?.value, 64);
  assert.equal(parseWebVitalBody('{not json'), null);
  assert.equal(parseWebVitalBody(''), null);
  assert.equal(parseWebVitalBody(JSON.stringify({ name: 'INP', value: 64, pad: 'x'.repeat(MAX_WEB_VITAL_BODY_BYTES) })), null);
});

test('подія web_vital проходить загальну перевірку аналітики: success — колонка, решта — у properties', () => {
  const props = buildWebVitalProps({ name: 'INP', value: 240, url: '/trainer', effective_type: '3g' })!;
  const row = buildAnalyticsRow('web_vital', props, new Date('2026-12-10T12:00:00Z'))!;
  assert.equal(row.event_name, 'web_vital');
  assert.equal(row.success, false);
  assert.deepEqual(row.properties, { metric: 'INP', value: 240, rating: 'needs-improvement', path: '/trainer', effective_type: '3g' });
});

test('міряємо лише справжніх користувачів: не автотести, не без мережі, не в розробці', () => {
  assert.equal(shouldReportWebVitals({ production: true, webdriver: false, online: true }), true);
  assert.equal(shouldReportWebVitals({ production: true }), true);
  assert.equal(shouldReportWebVitals({ production: true, webdriver: true }), false);
  assert.equal(shouldReportWebVitals({ production: true, online: false }), false);
  assert.equal(shouldReportWebVitals({ production: false }), false);
});

test('LCP — ще й обставини відкриття: лише відомі поля й правдоподібні значення; INP і CLS — без них', () => {
  const open = { ttfb: 3120.6, server_ms: 2400, pause_min: 95, after_update: true, cold: true, from_copy: false };
  const props = buildWebVitalProps({ name: 'LCP', value: 4100, url: '/', ...open, email: 'x@example.com' })!;
  assert.deepEqual(props, { metric: 'LCP', value: 4100, rating: 'poor', success: false, path: '/', ...open, ttfb: 3121 });
  assert.equal(buildWebVitalProps({ name: 'LCP', value: 900, from_copy: true, copy_age_min: 40 })!.copy_age_min, 40);
  const bad = buildWebVitalProps({ name: 'LCP', value: 900, ttfb: -5, server_ms: 'x', pause_min: Number.NaN, cold: 'yes', copy_age_min: 1e12 })!;
  assert.deepEqual(bad, { metric: 'LCP', value: 900, rating: 'good', success: true });
  assert.equal(buildWebVitalProps({ name: 'INP', value: 120, ...open })!.ttfb, undefined);
});

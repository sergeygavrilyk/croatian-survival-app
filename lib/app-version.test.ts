import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { buildAnalyticsRow } from './analytics.ts';
import { buildAppVersion, eventAppVersion } from './app-version.ts';
import { parseWebVitalBody } from './web-vitals.ts';

const SHA = 'f9638d1c0ffee0123456789abcdef0123456789a';

test('buildAppVersion: версія + 7 знаків коміту; без коміту чи з хибним — лише версія', () => {
  assert.equal(buildAppVersion('0.1.0', SHA), '0.1.0+f9638d1');
  for (const sha of [undefined, null, '', 'main', 'abc']) assert.equal(buildAppVersion('0.1.0', sha), '0.1.0');
});

test('eventAppVersion: версія телефона, навіть старіша за серверну', () => {
  assert.equal(eventAppVersion('0.1.0+aaaaaaa', '0.1.0+bbbbbbb'), '0.1.0+aaaaaaa');
  assert.equal(eventAppVersion(buildAppVersion('0.1.0', SHA), 'x'), '0.1.0+f9638d1');
  assert.equal(eventAppVersion('0.1.0', 'x'), '0.1.0');
});

test('eventAppVersion: телефон не передав або передав казна-що — серверна з позначкою server:', () => {
  for (const v of [undefined, null, 5, '', 'server:0.1.0', '<script>', '0.1.0+zzzzzzz', 'x'.repeat(500)]) {
    assert.equal(eventAppVersion(v, '0.1.0+bbbbbbb'), 'server:0.1.0+bbbbbbb');
  }
});

test('версія вміщується в колонку app_version без обрізання', () => {
  const version = eventAppVersion(undefined, buildAppVersion('10.20.30', SHA));
  assert.equal(buildAnalyticsRow('app_open', { app_version: version })?.app_version, version);
});

test('web_vital: версію з тіла запиту передаємо далі, без неї — нічого', () => {
  const body = { name: 'LCP', value: 1200, url: '/lessons' };
  assert.equal(parseWebVitalBody(JSON.stringify({ ...body, app_version: '0.1.0+f9638d1' }))?.app_version, '0.1.0+f9638d1');
  assert.equal(parseWebVitalBody(JSON.stringify(body))?.app_version, undefined);
});

test('іконки: усі файли з manifest.json є на місці, є окремі any і maskable; підпис однаковий для iPhone й Android', () => {
  const root = new URL('../', import.meta.url);
  const manifest = JSON.parse(readFileSync(new URL('public/manifest.json', root), 'utf8')) as {
    short_name: string; icons: { src: string; sizes: string; purpose: string }[];
  };
  for (const icon of manifest.icons) {
    const png = readFileSync(new URL(`public${icon.src}`, root));
    assert.equal(`${png.readUInt32BE(16)}x${png.readUInt32BE(20)}`, icon.sizes, icon.src);
  }
  assert.deepEqual([...new Set(manifest.icons.map((i) => i.purpose))].sort(), ['any', 'maskable']);
  const apple = readFileSync(new URL('app/apple-icon.png', root));
  assert.equal(apple.readUInt32BE(16), 180);
  assert.equal(apple[25], 2, 'RGB без прозорості: прозоре iPhone малює чорним');
  assert.ok(readFileSync(new URL('app/layout.tsx', root), 'utf8').includes(`title: "${manifest.short_name}"`));
});

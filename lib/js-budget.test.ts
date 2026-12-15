import { test } from 'node:test';
import assert from 'node:assert/strict';
import { checkBudget, chunksInManifest, DEFAULT_LIMIT_KB, PAGE_LIMITS_KB, routeOf } from './js-budget.ts';

test('адреса сторінки — як у переліку маршрутів Next.js', () => {
  assert.equal(routeOf('page'), '/');
  assert.equal(routeOf('lessons/page'), '/lessons');
  assert.equal(routeOf('(main)/lesson/[id]/page'), '/lesson/[id]');
  assert.equal(routeOf('situations/[code]/roleplay/page'), '/situations/[code]/roleplay');
});

test('файли з маніфесту: без повторів, зі знятим кодуванням', () => {
  const src = '{"chunks":["1307","static/chunks/1307-aa.js","7","static/chunks/app/lesson/%5Bid%5D/page-b.js","1307","static/chunks/1307-aa.js"],"css":["static/css/x.css"]}';
  assert.deepEqual(chunksInManifest(src), ['static/chunks/1307-aa.js', 'static/chunks/app/lesson/[id]/page-b.js']);
});

test('межа: рівно — можна, більше — ні; сторінка без своєї межі — загальна; найважчі вгорі', () => {
  const rows = checkBudget([{ page: '/', kb: 100 }, { page: '/a', kb: 101 }, { page: '/b', kb: 60 }], { '/': 100, '/a': 100 }, 50);
  assert.deepEqual(rows.map((r) => [r.page, r.limit, r.over]), [['/a', 100, true], ['/', 100, false], ['/b', 50, true]]);
});

test('межа «Сьогодні» — найсуворіша: вона ловить приріст спільного коду', () => {
  const others = Object.entries(PAGE_LIMITS_KB).filter(([p]) => p !== '/').map(([, kb]) => kb);
  assert.ok(PAGE_LIMITS_KB['/'] < Math.min(DEFAULT_LIMIT_KB, ...others));
});

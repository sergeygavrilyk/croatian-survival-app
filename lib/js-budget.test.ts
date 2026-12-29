import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  checkBudget, chunkIds, clientModules, DEFAULT_LIMIT_KB, importedChunkIds, laterFiles, PAGE_LIMITS_KB, pageFiles, routeOf,
} from './js-budget.ts';

test('адреса сторінки — як у переліку маршрутів Next.js', () => {
  assert.equal(routeOf('page'), '/');
  assert.equal(routeOf('lessons/page'), '/lessons');
  assert.equal(routeOf('(main)/lesson/[id]/page'), '/lesson/[id]');
  assert.equal(routeOf('situations/[code]/roleplay/page'), '/situations/[code]/roleplay');
});

const manifest = (modules: Record<string, string[]>) =>
  `globalThis.__RSC_MANIFEST=(globalThis.__RSC_MANIFEST||{});globalThis.__RSC_MANIFEST["/lessons/[id]/page"]=${JSON.stringify({
    moduleLoading: { prefix: '/_next/' },
    clientModules: Object.fromEntries(Object.entries(modules).map(([path, chunks]) => [path, { id: 1, name: '*', chunks, async: false }])),
  })};`;

test('компоненти з маніфесту: лише файли .js, зі знятим кодуванням', () => {
  const src = manifest({ '/app/components/A.tsx': ['1307', 'static/chunks/1307-aa.js', '7', 'static/chunks/app/lesson/%5Bid%5D/page-b.js'], '/app/B.tsx': [] });
  assert.deepEqual(clientModules(src), [
    { path: '/app/components/A.tsx', files: ['static/chunks/1307-aa.js', 'static/chunks/app/lesson/[id]/page-b.js'] },
    { path: '/app/B.tsx', files: [] },
  ]);
});

test('невідомий формат маніфесту — помилка, а не порожній перелік', () => {
  assert.throws(() => clientModules('self.__SOMETHING_NEW={"clientModules":{}};'), /формат/);
  assert.throws(() => clientModules('globalThis.__RSC_MANIFEST["/page"]={"modules":{}};'), /формат/);
});

const TODAY = 'static/chunks/app/page-t.js';
const LESSONS = 'static/chunks/app/lessons/page-l.js';
const OWN = 'static/chunks/app/lessons/grammar/page-g.js';
const LAYOUT = 'static/chunks/app/layout-x.js';
const MODULES = [
  { path: '/app/components/AppShell.tsx', files: ['static/chunks/1-a.js', LAYOUT] },
  { path: '/app/components/TodayView.tsx', files: ['static/chunks/1-a.js', 'static/chunks/2-b.js', TODAY] },
  { path: '/app/components/LessonsView.tsx', files: ['static/chunks/3-c.js', LESSONS] },
  { path: '/app/components/GrammarLevelView.tsx', files: ['static/chunks/1-a.js', 'static/chunks/4-d.js', OWN] },
];
const GRAMMAR_CODE = String.raw`Error("call \"/app/components/GrammarLevelView.tsx\" from the server"),"/app/components/GrammarLevelView.tsx","default"`;

test('сторінка не рахує код сторінок, вищих за адресою: «Граматика рівня» — без «Сьогодні» й «Уроків»', () => {
  assert.deepEqual(pageFiles('lessons/grammar/page', MODULES, GRAMMAR_CODE), ['static/chunks/1-a.js', LAYOUT, 'static/chunks/4-d.js', OWN]);
});

test('спільний компонент у файлі чужої сторінки рахуємо, якщо сторінка ним користується', () => {
  const link = { path: '/app/node_modules/next/link.js', files: ['static/chunks/1-a.js', LESSONS] };
  const files = pageFiles('lessons/grammar/page', [...MODULES, link], `${GRAMMAR_CODE};"/app/node_modules/next/link.js"`);
  assert.ok(files.includes(LESSONS));
  assert.ok(!files.includes(TODAY));
});

test('схожа назва — не згадка: LessonsView.ts і LessonsView.tsx — різні файли', () => {
  const modules = [...MODULES, { path: '/app/components/LessonsView.ts', files: [LESSONS] }];
  const code = `${GRAMMAR_CODE};"/app/components/LessonsView.tsx"`;
  assert.ok(pageFiles('lessons/grammar/page', modules, code).includes('static/chunks/3-c.js'));
  assert.ok(!pageFiles('lessons/grammar/page', modules.filter((m) => !m.path.endsWith('sView.tsx')), code).includes(LESSONS));
});

test('шляхи Windows у маніфесті й серверному коді', () => {
  const modules = [
    { path: 'D:\\New app\\components\\TodayView.tsx', files: [TODAY] },
    { path: 'D:\\New app\\components\\SongsView.tsx', files: ['static/chunks/5-e.js', TODAY] },
  ];
  const code = String.raw`Error("call \"D:\\New app\\components\\SongsView.tsx\" from")`;
  assert.deepEqual(pageFiles('songs/page', modules, code), ['static/chunks/5-e.js', TODAY]);
});

test('серверний код не згадує жодного компонента — помилка: формат збірки змінився', () => {
  assert.throws(() => pageFiles('lessons/grammar/page', MODULES, 'var a=1'), /не згадує/);
});

test('номери файлів webpack та import() у коді', () => {
  assert.deepEqual(chunkIds('"use strict";(self.webpackChunk_N_E=self.webpackChunk_N_E||[]).push([[5577,12],{1:e=>{}}]);'), ['5577', '12']);
  assert.deepEqual(chunkIds('var a=1'), []);
  assert.deepEqual(importedChunkIds('Promise.all([n.e(2400),n.e(9950)]).then(n.bind(n,1));$t.e(7);n.e(2400);x.each(5)'), ['2400', '9950', '7']);
});

const chunk = (ids: string[], imports: string[] = []) => ({ ids, imports });

test('після відкриття: import() сторінки і самих довантажених файлів, без повторів', () => {
  const chunks = new Map([
    ['c/app/page-a.js', chunk(['10'], ['1', '2'])],
    ['c/1.aa.js', chunk(['1'], ['3', '2', '10'])],
    ['c/2-bb.js', chunk(['2'])],
    ['c/dc97.cc.js', chunk(['3'], ['1'])], // назва без номера — шукаємо за номером усередині
  ]);
  assert.deepEqual(laterFiles(['c/app/page-a.js'], chunks), ['c/1.aa.js', 'c/2-bb.js', 'c/dc97.cc.js']);
});

test('кілька файлів з одним номером: береться названий ним, а не чужа сторінка; порядок файлів не важить', () => {
  const entries: [string, { ids: string[]; imports: string[] }][] = [
    ['c/app/profile/page-p.js', chunk(['20'], ['3214'])],
    ['c/3214.ad.js', chunk(['3214'])],
    ['c/app/admin/page-z.js', chunk(['3214', '30'])],
  ];
  assert.deepEqual(laterFiles(['c/app/profile/page-p.js'], new Map(entries)), ['c/3214.ad.js']);
  assert.deepEqual(laterFiles(['c/app/profile/page-p.js'], new Map([...entries].reverse())), ['c/3214.ad.js']);
});

test('номер уже є в завантаженому файлі — довантажувати нічого; невідомий номер — помилка', () => {
  const chunks = new Map([['c/error-e.js', chunk(['1'], ['4861'])], ['c/not-found-n.js', chunk(['2', '4861'])], ['c/4861.aa.js', chunk(['4861'])]]);
  assert.deepEqual(laterFiles(['c/error-e.js', 'c/not-found-n.js'], chunks), []);
  assert.throws(() => laterFiles(['c/x.js'], new Map([['c/x.js', chunk(['1'], ['99'])]])), /99/);
});

test('межа: рівно — можна, більше — ні; сторінка без своєї межі — загальна; найважчі вгорі', () => {
  const rows = checkBudget([{ page: '/', kb: 100, laterKb: 0 }, { page: '/a', kb: 101, laterKb: 900 }, { page: '/b', kb: 60, laterKb: 0 }], { '/': 100, '/a': 100 }, 50);
  assert.deepEqual(rows.map((r) => [r.page, r.limit, r.over]), [['/a', 100, true], ['/', 100, false], ['/b', 50, true]]);
});

test('межа найлегшої сторінки — найсуворіша: вона ловить приріст спільного коду', () => {
  // «/_not-found» і «/_global-error» — службові, без коду екранів
  const others = Object.entries(PAGE_LIMITS_KB).filter(([p]) => p !== '/situations' && !p.startsWith('/_')).map(([, kb]) => kb);
  assert.ok(PAGE_LIMITS_KB['/situations'] < Math.min(DEFAULT_LIMIT_KB, ...others));
});

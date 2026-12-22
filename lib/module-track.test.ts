import { test } from 'node:test';
import assert from 'node:assert/strict';
import { isCoreTrack, isVisibleTrack, moduleTrack, splitByTrack } from './module-track.ts';
import { nextLesson, suggestAssessment, type TodayAssessment, type TodayLesson } from './today.ts';
import { midLastModule } from './assessment.ts';

test('вид модуля: без значення — core, невідоме — як 18+', () => {
  assert.equal(moduleTrack(undefined), 'core');
  assert.equal(moduleTrack(null), 'core');
  assert.equal(moduleTrack('extra'), 'extra');
  assert.equal(moduleTrack('adult'), 'adult');
  assert.equal(moduleTrack('щось нове'), 'adult');
  assert.equal(isCoreTrack('core'), true);
  assert.equal(isCoreTrack('extra'), false);
});

test('18+ видно лише з перемикачем, додаткові — усім', () => {
  assert.equal(isVisibleTrack('adult', false), false);
  assert.equal(isVisibleTrack('adult', true), true);
  assert.equal(isVisibleTrack('extra', false), true);
  assert.equal(isVisibleTrack('core', false), true);
});

test('splitByTrack: модулі рівня окремо від «Поза рівнем», порядок зберігається', () => {
  const mods = [{ id: 1, track: 'extra' }, { id: 2, track: 'core' }, { id: 3, track: 'adult' }, { id: 4 }];
  const ids = (r: { core: { id: number }[]; beyond: { id: number }[] }) => [r.core.map((m) => m.id), r.beyond.map((m) => m.id)];
  assert.deepEqual(ids(splitByTrack(mods, false)), [[2, 4], [1]]);
  assert.deepEqual(ids(splitByTrack(mods, true)), [[2, 4], [1, 3]]);
});

test('B1: 14 модулів рівня пройдено — «Сьогодні» пропонує фінал, а не урок поза рівнем', () => {
  const all = Array.from({ length: 16 }, (_, i): TodayLesson & { track: string } => ({
    id: `l${i + 1}`, title_ua: 'Урок', order_index: 1, unit_order: 1, module_order: i + 1, module_id: `m${i + 1}`, module_title: null,
    track: i < 14 ? 'core' : i === 14 ? 'extra' : 'adult',
  }));
  const done = new Set(all.slice(0, 14).map((l) => l.id));
  const tests = [
    { id: 't-mid', slug: 'b1-mid', kind: 'mid', module_id: null, estimated_minutes: 25 },
    { id: 't-final', slug: 'b1-final', kind: 'final', module_id: null, estimated_minutes: 60 },
  ] as TodayAssessment[];
  const core = all.filter((l) => isCoreTrack(l.track));
  assert.deepEqual(nextLesson(core, done), { lesson: null, done: 14, total: 14 });
  assert.equal(suggestAssessment(core, done, tests, new Set(), midLastModule('B1'))?.slug, 'b1-final');
  // Середина B1 — після модуля 6
  assert.equal(suggestAssessment(core, new Set(['l1', 'l2', 'l3', 'l4', 'l5']), tests, new Set(), midLastModule('B1')), null);
  assert.equal(suggestAssessment(core, new Set(core.slice(0, 6).map((l) => l.id)), tests, new Set(), midLastModule('B1'))?.slug, 'b1-mid');
  assert.equal(midLastModule('B1', 14), 6);
});

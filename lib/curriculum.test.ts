import { test } from 'node:test';
import assert from 'node:assert/strict';
import { currentLesson, groupByParent, lessonsHref, pickLessonsLevel } from './curriculum.ts';

test('pickLessonsLevel: рівень з адреси, інакше A0', () => {
  assert.equal(pickLessonsLevel('A1'), 'A1');
  assert.equal(pickLessonsLevel('B2'), 'B2');
  assert.equal(pickLessonsLevel('a1'), 'A0');
  assert.equal(pickLessonsLevel('C1'), 'A0');
  assert.equal(pickLessonsLevel(undefined), 'A0');
  assert.equal(pickLessonsLevel(['A1']), 'A0');
});

test('lessonsHref: A0 — просто /lessons, інші рівні — з параметром', () => {
  assert.equal(lessonsHref('A0'), '/lessons');
  assert.equal(lessonsHref('A1'), '/lessons?level=A1');
  assert.equal(lessonsHref(null), '/lessons');
});

test('groupByParent: порядок рядків зберігається, порожні батьки — порожній список, чужі рядки відкидаємо', () => {
  const lessons = [
    { id: 'l1', unit_id: 'u2' },
    { id: 'l2', unit_id: 'u1' },
    { id: 'l3', unit_id: 'u2' },
    { id: 'l4', unit_id: 'u-other' },
  ];
  assert.deepEqual(groupByParent(['u1', 'u2', 'u3'], lessons, 'unit_id'), {
    u1: [{ id: 'l2', unit_id: 'u1' }],
    u2: [{ id: 'l1', unit_id: 'u2' }, { id: 'l3', unit_id: 'u2' }],
    u3: [],
  });
  assert.deepEqual(groupByParent([], lessons, 'unit_id'), {});
  assert.deepEqual(groupByParent<{ id: string; unit_id: string }, 'unit_id'>(['u1'], null, 'unit_id'), { u1: [] });
});

test('currentLesson: перший непройдений урок за програмою; рівень не почато, пройдено, модуль без уроків', () => {
  const units = { m1: [{ id: 'u1' }, { id: 'u2' }], m2: [], m3: [{ id: 'u3' }] };
  const lessons = { u1: [{ id: 'a' }, { id: 'b' }], u2: [{ id: 'c' }], u3: [{ id: 'd' }] };
  const at = (...done: string[]) => currentLesson(['m1', 'm2', 'm3'], units, lessons, new Set(done));
  assert.deepEqual(at(), { moduleId: 'm1', lessonId: 'a', started: false });
  assert.deepEqual(at('a', 'b'), { moduleId: 'm1', lessonId: 'c', started: true });
  assert.deepEqual(at('a', 'b', 'c'), { moduleId: 'm3', lessonId: 'd', started: true }, 'порожній модуль пропускаємо');
  assert.deepEqual(at('a', 'd'), { moduleId: 'm1', lessonId: 'b', started: true }, 'пропущений урок — раніше за пізніші');
  assert.equal(at('a', 'b', 'c', 'd'), null, 'рівень пройдено');
  assert.deepEqual(at('x'), { moduleId: 'm1', lessonId: 'a', started: false }, 'уроки інших рівнів не рахуємо');
  assert.equal(currentLesson([], {}, {}, new Set()), null);
});

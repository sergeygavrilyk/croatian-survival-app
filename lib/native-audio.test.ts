import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  clearLessonReturn, groupBySentence, hasLessonReturn, isAllowedAudioUrl, markLessonReturn, MAX_NATIVE_AUDIO_LINKS, parseNativeAudio, RETURN_TTL_MS,
} from './native-audio.ts';
import { buildLessonContent, isLessonContent, type LessonRows } from './lesson-content.ts';

const URL_OK = 'https://hrvatski-zvucni-atlas.com/interaktivni-zemljovid.html?r=216&m=31';
const link = (over: Record<string, unknown> = {}) => ({
  title_ua: 'Кайкавська', place: 'Krapina, Загор’є', hr: 'Jesi li danas kupila mlijeko?', ua: 'Ти сьогодні купила молоко?',
  url: URL_OK, source: 'Звуковий атлас', license: 'лише посилання', ...over,
});

test('посилання: лише https і лише сайт із переліку', () => {
  assert.equal(isAllowedAudioUrl(URL_OK), true);
  for (const bad of [
    'http://hrvatski-zvucni-atlas.com/', 'javascript:alert(1)', 'data:text/html,x', '//hrvatski-zvucni-atlas.com/', '/lessons', '',
    'https://hrvatski-zvucni-atlas.com.evil.example/', 'https://evil.example/hrvatski-zvucni-atlas.com', 'https://sub.hrvatski-zvucni-atlas.com/',
    'https://hrvatski-zvucni-atlas.com@evil.example/', 'https://user:pass@hrvatski-zvucni-atlas.com/', 'https://hrvatski-zvucni-atlas.com:8443/', null, 7,
  ]) assert.equal(isAllowedAudioUrl(bad), false, String(bad));
});

test('parseNativeAudio: хибне відкидає, решту лишає; не масив — порожньо', () => {
  for (const raw of [undefined, null, {}, 'x', 5]) assert.deepEqual(parseNativeAudio(raw), []);
  const rows = parseNativeAudio([link(), link({ url: 'javascript:alert(1)' }), link({ hr: ' ' }), link({ place: undefined }), null, 'x', link({ extra: 1 })]);
  assert.equal(rows.length, 2);
  assert.equal('extra' in rows[1], false);
  assert.equal(parseNativeAudio(Array.from({ length: 20 }, () => link())).length, MAX_NATIVE_AUDIO_LINKS);
});

test('groupBySentence: одне речення — одна група, порядок збережено', () => {
  const groups = groupBySentence(parseNativeAudio([link(), link({ hr: 'Može li on to?' }), link({ title_ua: 'Чакавська' })]));
  assert.deepEqual(groups.map((g) => [g.hr, g.links.map((l) => l.title_ua)]), [
    ['Jesi li danas kupila mlijeko?', ['Кайкавська', 'Чакавська']],
    ['Može li on to?', ['Кайкавська']],
  ]);
});

test('урок: посилання — необов’язкові; без колонки чи з хибними даними урок збирається без картки', () => {
  const rows: LessonRows = {
    lesson: { id: 'l', title_ua: 'Урок', title_hr: null, level_code: 'A1', objectives: [], estimated_minutes: 10 },
    items: [], lexemes: [], exercises: [], conversations: [], turns: [], grammar: [], errors: [],
  };
  for (const externalLinks of [undefined, null, 'x', [link({ url: 'http://x.example' })]]) {
    const content = buildLessonContent({ ...rows, externalLinks });
    assert.equal('nativeAudio' in content, false);
    assert.equal(isLessonContent(content), true);
  }
  assert.equal(buildLessonContent({ ...rows, externalLinks: [link()] }).nativeAudio?.length, 1);
});

function memoryStorage() {
  const map = new Map<string, string>();
  return {
    get length() { return map.size; },
    key: (i: number) => [...map.keys()][i] ?? null,
    getItem: (k: string) => map.get(k) ?? null,
    setItem: (k: string, v: string) => void map.set(k, v),
    removeItem: (k: string) => void map.delete(k),
  };
}

test('повернення до уроку: лише той самий урок, до 12 годин, до першого «Далі»', () => {
  const s = memoryStorage();
  assert.equal(hasLessonReturn(s, 'a', 1000), false);
  markLessonReturn(s, 'a', 1000);
  assert.equal(hasLessonReturn(s, 'a', 1000 + RETURN_TTL_MS), true);
  assert.equal(hasLessonReturn(s, 'a', 1001 + RETURN_TTL_MS), false);
  assert.equal(hasLessonReturn(s, 'a', 999), false); // годинник перевели назад
  assert.equal(hasLessonReturn(s, 'b', 1000), false);
  clearLessonReturn(s);
  assert.equal(hasLessonReturn(s, 'a', 1000), false);
});

test('повернення до уроку: сховище недоступне чи зіпсоване — без помилок', () => {
  const broken = { ...memoryStorage(), getItem: () => { throw new Error('x'); }, setItem: () => { throw new Error('x'); }, removeItem: () => { throw new Error('x'); } };
  for (const s of [null, broken]) {
    markLessonReturn(s, 'a', 1);
    clearLessonReturn(s);
    assert.equal(hasLessonReturn(s, 'a', 1), false);
  }
  const s = memoryStorage();
  s.setItem('cs_lesson_return', '{зіпсовано');
  assert.equal(hasLessonReturn(s, 'a', 1), false);
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { initials, isLessonStory, pictureForExercise, storyScreens } from './story.ts';
import { parseStoryImages, storyFrom } from './story-data.ts';

const EX = '9d1b1f0e-0000-4000-8000-000000000001';
const picture = { kind: 'picture', file: 'eu-27.svg', title_ua: 'Карта', title_hr: 'Karta', alt_ua: 'Карта Європи', author: 'А', source: 'Б', license: 'В', exercise: EX };
const person = { kind: 'person', name: 'Alcide De Gasperi', role_hr: 'premijer', role_ua: 'прем’єр', years: '1881–1954', work_ua: 'Справа' };

test('історія: малюнок і людина розбираються, підпис — автор, джерело, ліцензія', () => {
  const { pictures, people } = parseStoryImages([picture, person]);
  assert.deepEqual(pictures, [{ src: '/lesson-images/eu-27.svg', title_ua: 'Карта', title_hr: 'Karta', alt: 'Карта Європи', credit: 'А · Б · В', exercise: EX }]);
  assert.equal(people[0].name, 'Alcide De Gasperi');
});

test('історія: малюнок без автора, джерела, ліцензії чи з чужою адресою не показуємо', () => {
  for (const field of ['file', 'title_ua', 'alt_ua', 'author', 'source', 'license']) {
    assert.equal(parseStoryImages([{ ...picture, [field]: ' ' }]).pictures.length, 0, field);
  }
  for (const file of ['../a.svg', 'https://example.org/a.svg', '/a.svg', 'a.exe', 'A.svg']) {
    assert.equal(parseStoryImages([{ ...picture, file }]).pictures.length, 0, file);
  }
  assert.deepEqual(parseStoryImages(null), { pictures: [], people: [] });
  assert.deepEqual(parseStoryImages([null, 5, 'x', {}, { kind: 'video' }]), { pictures: [], people: [] });
  assert.equal(parseStoryImages([{ ...picture, exercise: 'x' }]).pictures[0].exercise, undefined);
});

test('історія: з рядка бази; без тексту — null (урок як звичайний)', () => {
  const row = { id: 't1', title_ua: 'Т', title_hr: 'N', body_hr: 'Tekst.', body_ua: 'Текст.', glossary: [{ form: 'tekst', lemma: 'tekst', ua: 'текст' }], word_count: 1, images: [picture, person] };
  const story = storyFrom(row);
  assert.ok(story && isLessonStory(story) && isLessonStory(JSON.parse(JSON.stringify(story))));
  assert.equal(storyScreens(story), 2);
  assert.equal(storyScreens(storyFrom({ ...row, images: [picture] })), 1);
  assert.equal(storyScreens(null), 0);
  assert.equal(pictureForExercise(story, EX)?.src, '/lesson-images/eu-27.svg');
  assert.equal(pictureForExercise(story, 'інша'), null);
  assert.equal(storyFrom(null), null);
  assert.equal(storyFrom({ ...row, body_hr: '' }), null);
  assert.equal(isLessonStory({ id: 't1' }), false);
});

test('ініціали', () => {
  assert.equal(initials('Alcide De Gasperi'), 'AG');
  assert.equal(initials('Tin'), 'T');
});

test('історія: посилання в підписі — лише Commons і Creative Commons; розмір — додатні цілі числа', () => {
  const source_url = 'https://commons.wikimedia.org/wiki/File:Pa%C5%A1ka_%C4%8Dipka.JPG';
  const license_url = 'https://creativecommons.org/licenses/by-sa/3.0/';
  const [p] = parseStoryImages([{ ...picture, source_url, license_url, width: 880, height: 814 }]).pictures;
  assert.deepEqual([p.source_url, p.license_url, p.width, p.height], [source_url, license_url, 880, 814]);
  for (const bad of ['javascript:alert(1)', 'http://commons.wikimedia.org/wiki/File:A.jpg', 'https://example.org/File:A.jpg', 'https://commons.wikimedia.org.evil.org/wiki/File:A.jpg', 5]) {
    const [q] = parseStoryImages([{ ...picture, source_url: bad, license_url: bad }]).pictures;
    assert.equal(q.source_url, undefined, String(bad));
    assert.equal(q.license_url, undefined, String(bad));
  }
  for (const width of [0, -1, 1.5, '880', 99999]) assert.equal(parseStoryImages([{ ...picture, width, height: 10 }]).pictures[0].width, undefined);
});

test('файли малюнків: лише дозволені назви, без скриптів і чужих адрес; SVG (у кеші застосунку наперед) — разом до 300 КБ, кожне фото — до 120 КБ', () => {
  const dir = new URL('../public/lesson-images/', import.meta.url);
  assert.ok(existsSync(dir));
  let total = 0;
  for (const f of readdirSync(dir)) {
    assert.match(f, /^[a-z0-9-]+\.(svg|webp|jpg)$/);
    const bytes = statSync(new URL(f, dir)).size;
    if (f.endsWith('.svg')) total += bytes;
    else assert.ok(bytes <= 120 * 1024, `${f}: ${Math.round(bytes / 1024)} КБ`);
    if (f.endsWith('.svg')) assert.doesNotMatch(readFileSync(new URL(f, dir), 'utf8').replace('http://www.w3.org/2000/svg', ''), /<script|href|https?:|on\w+=/i, f);
  }
  assert.ok(total <= 300 * 1024, `${Math.round(total / 1024)} КБ`);
});

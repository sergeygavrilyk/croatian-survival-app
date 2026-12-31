import { test } from 'node:test';
import assert from 'node:assert/strict';
import { STARTERS, TOPICS_FROM, dialogueSections, moduleTopic, startLevel, topicLabel, topicOf } from './dialogue-topics.ts';

test('тема діалогу: українська назва модуля', () => {
  assert.equal(topicLabel('Модуль A0.5 — Obitelj (сім’я)'), 'Сім’я');
  assert.equal(topicLabel('Модуль A0.12 — Posao: prvi dani (робота: перші дні)'), 'Робота: перші дні');
  assert.equal(topicLabel('Модуль A0.1 — Pozdrav!'), 'Привітання');
  assert.equal(topicLabel('Модуль A0.2 — Ja sam…'), 'Знайомство');
  assert.equal(topicLabel('Модуль A1.9 — Люди й вільний час'), 'Люди й вільний час');
  assert.equal(moduleTopic('A0', 5, 'Модуль A0.5 — Obitelj (сім’я)').key, 'A0.5');
});

const topics = { a: { key: 'a', label: 'А', icon: '👋' }, b: { key: 'b', label: 'Б', icon: '🏠' }, c: { key: 'c', label: 'В', icon: '🐾' }, d: { key: 'd', label: 'Г', icon: '🕒' } };
const make = (keys: Array<string | null>) => keys.map((topic, id) => ({ id, topic }));

test('діалоги: довгий список — перші діалоги трьох найбільших тем і всі теми по черзі, жоден діалог не губиться', () => {
  const items = make(['a', 'a', 'b', 'b', 'c', 'd', 'd', null, 'немає']);
  const s = dialogueSections(items, topics)!;
  assert.deepEqual(s.starters.map((x) => x.id), [0, 2, 5]);
  assert.equal(s.starters.length, STARTERS);
  assert.deepEqual(s.topics.map((t) => [t.topic.key, t.items.length]), [['a', 2], ['b', 2], ['c', 1], ['d', 2], ['other', 2]]);
  assert.equal(s.topics.flatMap((t) => t.items).length, items.length);
  for (const t of s.topics) for (const x of t.items) assert.equal(topicOf(x, topics), t.topic.key);
});

test('діалоги: короткий список або одна тема — простим списком', () => {
  assert.equal(dialogueSections(make(Array(TOPICS_FROM - 1).fill('a')), topics), null);
  assert.equal(dialogueSections(make(Array(TOPICS_FROM + 3).fill('a')), topics), null);
});

test('діалоги: відкриваємо з рівня людини, інакше — найближчий нижчий, інакше — перший', () => {
  const order = ['A0', 'A1', 'A2', 'B1'];
  assert.equal(startLevel(['A0', 'A1', 'A2'], 'A1', order), 'A1');
  assert.equal(startLevel(['A0', 'A2'], 'A1', order), 'A0');
  assert.equal(startLevel(['A0', 'A1'], 'B1', order), 'A1');
  assert.equal(startLevel(['A1', 'A2'], 'A0', order), 'A1');
  assert.equal(startLevel(['A0', 'A1'], null, order), 'A0');
  assert.equal(startLevel(['none'], 'A1', order), 'none');
  assert.equal(startLevel([], 'A1', order), null);
});

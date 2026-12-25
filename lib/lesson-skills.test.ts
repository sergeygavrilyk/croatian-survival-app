import { test } from 'node:test';
import assert from 'node:assert/strict';
import { isSkill, learnedSkills, skillsOf } from './lesson-skills.ts';

test('уміння — лише дії, а не назви граматики', () => {
  for (const goal of [
    'Привітатися з другом і з незнайомою людиною',
    'Запитати «Як справи?» і відповісти',
    'Домовитися, коли забрати дитину',
    'Ввічливо поскаржитися на шум',
    'Викликати допомогу: požar, dim, hitna služba, 112',
  ]) assert.equal(isSkill(goal), true, goal);
  for (const goal of [
    'Минулий час: šetala sam, izgradili su',
    'Дієслово + інфінітив: moram prozračiti, trebaš upaliti',
    'Неправильні дієслова: leći — legnem, zaspati — zaspim',
    'Mogu li…? Moram li…? — модальні дієслова в магазині',
    'Кличний відмінок однини й множини',
    'Короткі форми давального: mi, ti, mu, joj',
    'Форми ти й ви',
    '',
  ]) assert.equal(isSkill(goal), false, goal);
});

test('цілі уроку з бази: не список, не рядки й повтори не ламають', () => {
  assert.deepEqual(skillsOf(null), []);
  assert.deepEqual(skillsOf('Замовити каву'), []);
  assert.deepEqual(skillsOf([' Замовити каву ', 7, null, 'Замовити каву', 'Знахідний: kavu']), ['Замовити каву']);
});

const L = (day: string | null, ...objectives: string[]) => ({ completed_at: day && `2026-12-${day}T10:00:00Z`, objectives });

test('останні вміння: по одному з трьох останніх уроків, новіші — перші', () => {
  const s = learnedSkills([
    L('01', 'Читати меню', 'Замовити каву'),
    L('04', 'Купити квиток', 'Запитати дорогу'),
    L('02', 'Назвати ціну', 'Попросити рахунок'),
    L('03', 'Минулий час: išla sam', 'Розповісти про вихідні'),
  ]);
  assert.deepEqual(s, { recent: ['Купити квиток', 'Розповісти про вихідні', 'Назвати ціну'], total: 7 });
});

test('уроків мало — добираємо з них самих; порядок — за уроком', () => {
  const second = L('02', 'Вітатися зранку', 'Прощатися', 'Казати «до завтра»');
  const first = L('01', 'Привітатися з другом', 'Запитати «Як справи?»', 'Подякувати');
  assert.deepEqual(learnedSkills([first]).recent, ['Привітатися з другом', 'Запитати «Як справи?»', 'Подякувати']);
  assert.deepEqual(learnedSkills([first, second]), { recent: ['Вітатися зранку', 'Прощатися', 'Привітатися з другом'], total: 6 });
  assert.deepEqual(learnedSkills([L('01', 'Замовити каву')]), { recent: ['Замовити каву'], total: 1 });
});

test('повтор в іншому уроці рахуємо раз; без умінь і без дати — без збою', () => {
  assert.deepEqual(learnedSkills([L('01', 'Замовити каву'), L('02', 'Замовити каву', 'Замовити чай')]), { recent: ['Замовити каву', 'Замовити чай'], total: 2 });
  assert.deepEqual(learnedSkills([L(null, 'Замовити чай'), L('02', 'Замовити каву')]).recent, ['Замовити каву', 'Замовити чай']);
  assert.deepEqual(learnedSkills([L('02', 'Знахідний: kavu')]), { recent: [], total: 0 });
  assert.deepEqual(learnedSkills([]), { recent: [], total: 0 });
});

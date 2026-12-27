import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  GOAL_SHORT,
  GOAL_SITUATIONS,
  aheadLesson,
  buildPracticeItems,
  firstQuestion,
  groupsForGoal,
  lessonNumber,
  mainGoal,
  ownRole,
  parsePracticeKey,
  phraseSets,
  pickPractice,
  practiceHref,
  upcomingLessons,
  withMainGoal,
  type DialogueRow,
  type DialogueTurn,
  type PracticeItem,
  type PracticeSource,
} from './goal-practice.ts';
import { LEARNING_GOALS } from './onboarding.ts';
import { isKnownSituation } from './situations.ts';

const ID = (n: number) => `00000000-0000-4000-8000-${String(n).padStart(12, '0')}`;
const turn = (speaker_name: string, hr_text: string, ua_translation: string | null = 'переклад'): DialogueTurn => ({
  id: hr_text,
  speaker_name,
  hr_text,
  ua_translation,
});

test('кожна мета має ситуації з довідника й коротку назву', () => {
  for (const g of LEARNING_GOALS) {
    assert.ok(GOAL_SITUATIONS[g.key].length > 0, g.key);
    assert.ok(GOAL_SITUATIONS[g.key].every(isKnownSituation), g.key);
    assert.ok(GOAL_SHORT[g.key].length <= 11, g.key);
  }
});

test('головна мета — перша; обрана стає першою, решта — у тому самому порядку', () => {
  assert.equal(mainGoal(['work', 'daily_life']), 'work');
  assert.equal(mainGoal(['hack', 'travel']), 'travel');
  assert.equal(mainGoal([]), null);
  assert.equal(mainGoal(null), null);
  assert.deepEqual(withMainGoal(['daily_life', 'work', 'social'], 'social'), ['social', 'daily_life', 'work']);
  assert.deepEqual(withMainGoal(['daily_life'], 'work'), ['work', 'daily_life']);
});

test('ключ практики: діалог, фрази, текст; чуже — ні', () => {
  assert.deepEqual(parsePracticeKey(`dlg_${ID(1)}`), { kind: 'dialogue', id: ID(1) });
  assert.deepEqual(parsePracticeKey('phr_daily_life_A1_2'), { kind: 'phrases', goal: 'daily_life', level: 'A1', part: 2 });
  assert.equal(practiceHref(`txt_${ID(3)}`), `/reading/${ID(3)}`);
  assert.equal(practiceHref('phr_work_A0_0'), '/practice?item=phr_work_A0_0');
  for (const bad of ['', 'dlg_1', 'phr_hack_A0_0', 'phr_work_C2_0', '../lessons', null, 5]) assert.equal(parsePracticeKey(bad), null);
});

test('набори фраз по 6, самотній хвіст — до попереднього', () => {
  const n = (k: number) => phraseSets(Array.from({ length: k }, (_, i) => i)).map((s) => s.length);
  assert.deepEqual(n(0), []);
  assert.deepEqual(n(5), [5]);
  assert.deepEqual(n(13), [6, 7]);
  assert.deepEqual(n(14), [6, 6, 2]);
});

test('роль людини: героїня курсу, інакше — кого запитали; замало реплік — null', () => {
  const interview = [turn('Gospodin Kovačević', 'Dobar dan. Imate li iskustva?'), turn('Daša', 'Imam.'), turn('Gospodin Kovačević', 'Možete li početi?'), turn('Daša', 'Mogu!')];
  assert.equal(ownRole(interview), 'Daša');
  assert.equal(firstQuestion(interview, 'Daša'), 'Imate li iskustva?');

  const shop = [turn('Prodavač', 'Izvolite?'), turn('Marko', 'Kruh, molim.'), turn('Prodavač', 'Još nešto?'), turn('Marko', 'Ne, hvala.')];
  assert.equal(ownRole(shop), 'Marko');

  // Даша має одну репліку — грає той, у кого їх досить
  assert.equal(ownRole([turn('Daša', 'Gdje je?'), turn('Ivan', 'Tu.'), turn('Ivana', 'Tamo.'), turn('Ivan', 'Da.')]), 'Ivan');
  assert.equal(ownRole([turn('Ana', 'Bok!'), turn('Ivan', 'Bok!')]), null);
  // без перекладу згадувати нічого
  assert.equal(ownRole([turn('Ana', 'Kako si?'), turn('Ivan', 'Dobro.', null), turn('Ana', 'Super.', null), turn('Ivan', 'Da.', null)]), null);
  assert.equal(ownRole([]), null);
});

test('запитання для назви кроку — лише коротке', () => {
  assert.equal(firstQuestion([turn('A', `${'Dugo '.repeat(12)}pitanje?`), turn('B', 'Da.')], 'B'), null);
  assert.equal(firstQuestion([turn('A', 'Dobar dan.'), turn('B', 'Dobar dan.')], 'B'), null);
});

const dlg = (n: number, level: string, lesson: Partial<NonNullable<DialogueRow['lesson']>> | null): DialogueRow => ({
  id: ID(n),
  title_ua: `Діалог ${n}`,
  level,
  lesson: lesson && { id: `L${n}`, title_ua: `Урок ${n}: Тема`, order_index: n, unit_order: 1, module_order: 1, track: 'core', ...lesson },
});
const source = (over: Partial<PracticeSource>): PracticeSource => ({
  goal: 'work',
  level: 'A1',
  dialogues: [],
  phrases: [],
  texts: [],
  completedLessons: new Set(),
  completedModules: new Set(),
  ...over,
});

test('матеріал практики: свій рівень — лише пройдене, нижчі — усе, вищі й поза рівнем — ні', () => {
  const items = buildPracticeItems(
    source({
      dialogues: [
        dlg(1, 'A0', {}),
        dlg(2, 'A1', {}),
        dlg(3, 'A1', {}),
        dlg(4, 'A2', {}),
        dlg(5, 'A0', { track: 'adult' }),
        dlg(6, 'A0', { track: 'extra' }),
        dlg(7, 'A1', null),
      ],
      completedLessons: new Set(['L2']),
      phrases: [...Array(7).fill({ cefr: 'A0' }), { cefr: 'A1' }, ...Array(3).fill({ cefr: 'A2' })],
      texts: [
        { id: ID(21), title_ua: 'Вакансія', cefr: 'A1', module_order: 6, word_count: 36 },
        { id: ID(22), title_ua: 'Пошта', cefr: 'A1', module_order: 7, word_count: 40 },
        { id: ID(23), title_ua: 'Години', cefr: 'A0', module_order: 4, word_count: 10 },
      ],
      completedModules: new Set([6]),
    }),
  );
  assert.deepEqual(items.map((i) => i.key).sort(), [`dlg_${ID(1)}`, `dlg_${ID(2)}`, `dlg_${ID(7)}`, 'phr_work_A0_0', `txt_${ID(21)}`, `txt_${ID(23)}`].sort());
  assert.equal(items.find((i) => i.kind === 'phrases')?.title, 'пригадати 7 фраз');
  assert.equal(items.find((i) => i.key === `dlg_${ID(1)}`)?.lessonTitle, 'урок 1 · A0');
  assert.ok(items.find((i) => i.key === `dlg_${ID(2)}`)!.rank > items.find((i) => i.key === `dlg_${ID(1)}`)!.rank);
});

test('номер уроку з назви', () => {
  assert.equal(lessonNumber('Урок 12: Ким ви працюєте?'), 'урок 12');
  assert.equal(lessonNumber('Хто є хто на роботі'), 'урок «Хто є хто на роботі»');
  assert.equal(lessonNumber('Карта: море, гори, річки'), 'урок «Карта: море, гори, річки»');
});

const item = (key: string, rank: number): PracticeItem => ({ key, kind: parsePracticeKey(key)!.kind, rank, title: key, minutes: 2 });

test('практика дня: спершу нове й свіже, іншого виду, ніж минулого разу; далі — повтор за 7 і 21 день', () => {
  const a = item(`dlg_${ID(1)}`, 10);
  const b = item(`dlg_${ID(2)}`, 20);
  const p = item('phr_work_A0_0', 1);
  const t = item(`txt_${ID(9)}`, 5);
  assert.equal(pickPractice([a, b, p], [], '2026-12-22'), b);
  assert.equal(pickPractice([a, b, p], [{ key: b.key, day: '2026-12-21' }], '2026-12-22'), p);
  assert.equal(pickPractice([a, b], [{ key: b.key, day: '2026-12-21' }], '2026-12-22'), a);

  const once = [{ key: a.key, day: '2026-12-10' }, { key: b.key, day: '2026-12-15' }];
  assert.equal(pickPractice([a, b], once, '2026-12-16'), null); // закінчилась
  assert.equal(pickPractice([a, b], once, '2026-12-17'), a); // 7 днів
  const twice = [...once, { key: a.key, day: '2026-12-17' }];
  assert.equal(pickPractice([a, b], twice, '2026-12-22'), b);
  assert.equal(pickPractice([a], twice, '2027-01-06'), null);
  assert.equal(pickPractice([a], twice, '2027-01-07'), a); // 21 день
  // двічі за один день — одне повторення; прочитаний текст удруге не пропонуємо
  assert.equal(pickPractice([a], [once[0], once[0]], '2026-12-17'), a);
  assert.equal(pickPractice([t], [{ key: t.key, day: '2026-01-01' }], '2026-12-22'), null);
  assert.equal(pickPractice([], [], '2026-12-22'), null);
});

const L = (id: string, m: number, o = 1) => ({ id, title_ua: id, order_index: o, unit_order: 1, module_order: m });

test('урок наперед: модулі мети, пізніші за програмний; на A0 — з 60 % рівня', () => {
  const a1 = [L('a', 1), L('b', 3), L('w2', 6, 2), L('w1', 6, 1), L('x', 9)];
  assert.equal(aheadLesson('work', 'A1', a1, new Set(['a']), a1[1])?.id, 'w1');
  assert.equal(aheadLesson('work', 'A1', a1, new Set(['a', 'w1']), a1[1])?.id, 'w2');
  assert.equal(aheadLesson('work', 'A1', a1, new Set(['a', 'w1', 'w2']), a1[1]), null);
  assert.equal(aheadLesson('daily_life', 'A1', a1, new Set(['a']), a1[1]), null); // A1.3 — і так наступний
  assert.equal(aheadLesson('work', 'A1', a1, new Set(), null), null);

  const a0 = [L('1', 1), L('2', 2), L('3', 3), L('4', 4), L('d', 11)];
  assert.equal(aheadLesson('documents', 'A0', a0, new Set(['1', '2']), a0[2]), null);
  assert.equal(aheadLesson('documents', 'A0', a0, new Set(['1', '2', '3']), a0[3])?.id, 'd');
});

test('«Ситуації»: теми мети — першою групою, без повторів', () => {
  const s = (code: string) => ({ code });
  const groups = [
    { key: 'everyday', label: 'Щодня', items: [s('basics'), s('shopping')] },
    { key: 'papers', label: 'Документи й робота', items: [s('it_work'), s('work')] },
  ];
  const out = groupsForGoal(groups, 'work');
  assert.deepEqual(out.map((g) => [g.key, g.items.map((i) => i.code)]), [
    ['goal', ['work', 'it_work']],
    ['everyday', ['basics', 'shopping']],
  ]);
  assert.equal(out[0].label, 'Для вашої мети · Робота');
  assert.deepEqual(groupsForGoal(groups, null), groups);
  assert.deepEqual(groupsForGoal(groups, 'study'), groups); // ситуацій мети ще немає
});

test('практика з модуля під мету: лише своєї мети й лише пройдені уроки, також після переходу на A1', () => {
  const keys = (over: Partial<PracticeSource>) =>
    buildPracticeItems(
      source({
        dialogues: [
          dlg(1, 'A0', { track: 'extra', module_order: 12 }),
          dlg(2, 'A0', { track: 'extra', module_order: 12 }),
          dlg(3, 'A0', { track: 'extra', module_order: 13 }),
          dlg(4, 'A0', { track: 'adult', module_order: 12 }),
        ],
        completedLessons: new Set(['L1', 'L3', 'L4']),
        ...over,
      }),
    ).map((i) => i.key);
  assert.deepEqual(keys({ level: 'A0' }), [`dlg_${ID(1)}`]);
  assert.deepEqual(keys({ level: 'A1' }), [`dlg_${ID(1)}`]);
  assert.deepEqual(keys({ level: 'A0', goal: 'study' }), [`dlg_${ID(3)}`]);
  assert.deepEqual(keys({ level: 'A0', goal: 'travel' }), []);
});

test('уроки під мету: по одному після A0.2–A0.6; далеко в рівні — по черзі з програмою', () => {
  const lessons = [1, 2, 3, 4, 5, 6, 7, 8].map((m) => L(`m${m}`, m));
  const goalLessons = [3, 1, 2, 5, 4].map((n) => L(`w${n}`, 12, n));
  const queue = (done: string[], over: Partial<Parameters<typeof upcomingLessons>[0]> = {}) =>
    upcomingLessons({ goal: 'work', level: 'A0', lessons, goalLessons, completed: new Set(done), last: done.at(-1) ?? null, count: 2, ...over }).map((l) => l.id);

  assert.deepEqual(queue([]), ['m1', 'm2']);
  assert.deepEqual(queue(['m1', 'm2']), ['w1', 'm3']);
  assert.deepEqual(queue(['m1', 'm2', 'w1']), ['m3', 'w2']);
  // увесь курс по одному: урок під мету — одразу після свого модуля
  const all: string[] = [];
  for (let next = queue(all)[0]; next; next = queue(all)[0]) all.push(next);
  assert.deepEqual(all, ['m1', 'm2', 'w1', 'm3', 'w2', 'm4', 'w3', 'm5', 'w4', 'm6', 'w5', 'm7', 'm8']);

  // мету обрали, коли пройдено шість модулів: через один, а в кінці рівня — решта підряд
  const late = ['m1', 'm2', 'm3', 'm4', 'm5', 'm6'];
  assert.deepEqual(queue(late, { count: 9 }), ['w1', 'm7', 'w2', 'm8', 'w3', 'w4', 'w5']);

  // інша мета, інший рівень або модуля ще немає в базі — лише програма
  assert.deepEqual(queue(['m1', 'm2'], { goal: 'travel' }), ['m3', 'm4']);
  assert.deepEqual(queue(['m1', 'm2'], { goal: null }), ['m3', 'm4']);
  assert.deepEqual(queue(['m1', 'm2'], { goalLessons: [] }), ['m3', 'm4']);
});

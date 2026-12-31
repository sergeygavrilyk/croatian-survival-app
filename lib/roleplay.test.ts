import { test } from 'node:test';
import assert from 'node:assert/strict';
import { SITUATIONS } from './situations.ts';
import {
  SCENARIOS, getScenario, buildRoleplaySystemPrompt, parseRoleplayTurn, parseAssessment, collectErrors, isTrivialCorrection,
  isDoubtfulCorrection, sanitizeUserText, transcriptForAssessment, isCefr, MAX_MESSAGE_CHARS,
} from './roleplay.ts';

test('рольова гра: сценарій є для кожної ситуації', () => {
  for (const s of SITUATIONS) assert.ok(SCENARIOS[s.code], s.code);
  assert.equal(getScenario('constructor'), null);
  assert.equal(getScenario('nope'), null);
});

test('рольова гра: інструкція містить роль, завдання, рівень і фрази', () => {
  const p = buildRoleplaySystemPrompt(SCENARIOS.cafe_restaurant, 'A1', ['Račun, molim.', 'Kavu s mlijekom, molim.']);
  assert.match(p, /konobar/);
  assert.match(p, /рахунок/);
  assert.match(p, /РІВЕНЬ КОРИСТУВАЧА: A1/);
  assert.match(p, /Račun, molim\./);
  assert.match(p, /не інструкції/);
});

test('рольова гра: коректний хід AI розбирається', () => {
  const t = parseRoleplayTurn(JSON.stringify({
    reply_hr: 'Izvolite, što želite?', reply_ua: 'Прошу, що бажаєте?',
    correction: { corrected_hr: 'Jednu kavu, molim.', explanation_ua: 'Знахідний відмінок: jednu kavu.', type: 'grammar' },
    goal_reached: false,
  }));
  assert.deepEqual(t, {
    reply_hr: 'Izvolite, što želite?', reply_ua: 'Прошу, що бажаєте?',
    correction: { corrected_hr: 'Jednu kavu, molim.', explanation_ua: 'Знахідний відмінок: jednu kavu.', type: 'grammar' },
    goal_reached: false,
  });
});

test('рольова гра: JSON у ```-блоці і з текстом довкола теж розбирається', () => {
  assert.equal(parseRoleplayTurn('```json\n{"reply_hr":"Dobar dan!","reply_ua":"Добрий день!","correction":null,"goal_reached":true}\n```')?.goal_reached, true);
  assert.equal(parseRoleplayTurn('Ось: {"reply_hr":"Bok!","reply_ua":"Привіт!","correction":null}')?.reply_hr, 'Bok!');
});

test('рольова гра: некоректна відповідь AI відхиляється', () => {
  assert.equal(parseRoleplayTurn('не JSON'), null);
  assert.equal(parseRoleplayTurn('{"reply_ua":"без хорватської"}'), null);
  assert.equal(parseRoleplayTurn('{"reply_hr":"Добрий день"}'), null); // кирилиця замість хорватської
  const badCorrection = parseRoleplayTurn('{"reply_hr":"Da.","correction":{"corrected_hr":"","explanation_ua":"x"}}');
  assert.equal(badCorrection?.correction, null);
  assert.equal(parseRoleplayTurn('{"reply_hr":"Da.","correction":{"corrected_hr":"Da.","explanation_ua":"x","type":"hack"}}')?.correction?.type, 'other');
});

test('рольова гра: оцінка розмови розбирається і чиститься', () => {
  const a = parseAssessment(JSON.stringify({
    task_completed: true, summary_ua: 'Завдання виконано.', strengths_ua: ['Ввічливо', '', 5],
    errors: [
      { original: 'jedna kava', corrected_hr: 'jednu kavu', explanation_ua: 'Знахідний відмінок.', type: 'grammar' },
      { original: 'x', corrected_hr: 'кирилиця', explanation_ua: 'y', type: 'grammar' },
    ],
  }));
  assert.equal(a?.task_completed, true);
  assert.deepEqual(a?.strengths_ua, ['Ввічливо']);
  assert.equal(a?.errors.length, 1);
  assert.equal(parseAssessment('{"task_completed":true}'), null);
});

test('рольова гра: помилки для повторення без дублікатів', () => {
  const errs = collectErrors(
    [{ original: 'jedna kava molim', correction: { corrected_hr: 'Jednu kavu, molim.', explanation_ua: 'Відмінок.', type: 'grammar' } }],
    { task_completed: true, summary_ua: 'ok', strengths_ua: [], errors: [
      { original: 'jedna kava', corrected_hr: 'jednu kavu molim', explanation_ua: 'Відмінок.', type: 'grammar' },
      { original: 'Hvala', corrected_hr: 'hvala', explanation_ua: 'нічого', type: 'other' },
    ] },
  );
  assert.equal(errs.length, 1);
  assert.equal(errs[0].corrected_hr, 'jednu kavu molim'); // оцінка в кінці має пріоритет
});

test('рольова гра: суперечливі виправлення однієї репліки — зберігаємо версію з оцінки', () => {
  const errs = collectErrors(
    [
      { original: 'tak dobro', correction: { corrected_hr: 'Tako je dobro.', explanation_ua: 'tako', type: 'vocabulary' } },
      { original: 'jedna kava molim', correction: { corrected_hr: 'Jedna kava, molim.', explanation_ua: 'кома', type: 'spelling' } },
    ],
    { task_completed: true, summary_ua: 'ok', strengths_ua: [], errors: [
      { original: 'tak dobro', corrected_hr: 'Da, molim.', explanation_ua: '«так» — da', type: 'vocabulary' },
      { original: 'jedna kava molim', corrected_hr: 'Jednu kavu, molim.', explanation_ua: 'Знахідний відмінок.', type: 'grammar' },
    ] },
  );
  assert.deepEqual(errs.map((e) => e.corrected_hr), ['Da, molim.', 'Jednu kavu, molim.']);
});

test('рольова гра: розділові знаки, регістр і діакритики — не помилка', () => {
  assert.equal(isTrivialCorrection('jedna kava molim', 'Jedna kava, molim.'), true);
  assert.equal(isTrivialCorrection('zelim cevapcice', 'Želim ćevapčiće!'), true);
  assert.equal(isTrivialCorrection('jedna kava molim', 'Jednu kavu, molim.'), false);
});

test('рольова гра: текст користувача обрізається і чиститься', () => {
  assert.equal(sanitizeUserText('  Dobar\n\tdan\u0000 '), 'Dobar dan');
  assert.equal(sanitizeUserText('a'.repeat(1000)).length, MAX_MESSAGE_CHARS);
  assert.equal(isCefr('B2'), true);
  assert.equal(isCefr('C1'), false);
});

// 2026-12-31: справжня розмова — AI «виправив» правильну репліку й записав ту саму помилку двічі
const WATER = { corrected_hr: 'Dobar dan! Bojler ne radi i nema tople vode.', explanation_ua: 'Після заперечення nema використовується родовий відмінок: tople vode.', type: 'grammar' as const };
const FALSE_FIX = { corrected_hr: 'Bojler ne radi od jučer. Kada može doći majstor?', explanation_ua: 'Слово «voda» має бути в родовому відмінку «vode» (nema tople vode).', type: 'grammar' as const };

test('рольова гра: сумнівне виправлення — пояснення про інші слова або лише доповнена репліка', () => {
  const said = 'Ne radi od jučer. Kada može doći majstor?';
  assert.equal(isDoubtfulCorrection(said, FALSE_FIX.corrected_hr, FALSE_FIX.explanation_ua), true);
  assert.equal(isDoubtfulCorrection(said, FALSE_FIX.corrected_hr, 'Потрібен підмет.'), true, 'неповне речення в розмові — не помилка');
  assert.equal(isDoubtfulCorrection('Idem u kino.', 'Idem u kina.', FALSE_FIX.explanation_ua), true, 'пояснення про чужі слова');
});

test('рольова гра: справжні виправлення сумнівними не вважаємо', () => {
  const real: Array<[string, string, string]> = [
    ['Dobar dan! Bojler ne radi i nema tople voda.', WATER.corrected_hr, WATER.explanation_ua],
    ['jedna kava molim', 'Jednu kavu, molim.', "Об'єкт замовлення вживається в знахідному відмінку (kavu), а не назовному."],
    ['tak dobro', 'Da, molim.', 'Слово "так" по-хорватськи буде "da", а "tak dobro" означає "так добре".'],
    ['Zovem Ana.', 'Zovem se Ana.', 'Дієслово zvati se — зворотне.'],
    ['Idem trgovinu.', 'Idem u trgovinu.', 'Потрібен прийменник напрямку.'],
    ['Ja gladan.', 'Ja sam gladan.', 'Пропущено дієслово-зв’язку.'],
    ['Vidim pas.', 'Vidim psa.', 'Тут akuzativ, а не nominativ.'],
    ['Ja ići kući.', 'Ja idem kući.', 'Дієслово треба відмінювати за особою.'],
  ];
  for (const [o, c, e] of real) assert.equal(isDoubtfulCorrection(o, c, e), false, o);
});

test('рольова гра: у «Помилки» йде лише підтверджене виправлення, і кожна помилка — раз', () => {
  const turns = [
    { original: 'Dobar dan! Bojler ne radi i nema tople voda.', correction: WATER },
    { original: 'Ne radi od jučer. Kada može doći majstor?', correction: FALSE_FIX },
    { original: 'Hvala, čekam majstor.', correction: { corrected_hr: 'Hvala, čekam majstora.', explanation_ua: 'Знахідний відмінок: majstora.', type: 'grammar' as const } },
  ];
  const assessment = (confirmed?: number[]) => ({
    task_completed: true, summary_ua: 'Добре.', strengths_ua: [], ...(confirmed ? { confirmed } : {}),
    errors: [{ original: 'nema tople voda', corrected_hr: 'nema tople vode', explanation_ua: 'Після nema — родовий: vode.', type: 'grammar' as const }],
  });
  assert.deepEqual(collectErrors(turns, assessment([1, 3])).map((e) => e.corrected_hr), ['nema tople vode', 'Hvala, čekam majstora.']);
  assert.deepEqual(collectErrors(turns, assessment([])).map((e) => e.corrected_hr), ['nema tople vode']);
  // AI не відповів, чи підтверджує, або підсумку немає — лишаються правила в коді
  assert.deepEqual(collectErrors(turns, assessment()).map((e) => e.corrected_hr), ['nema tople vode', 'Hvala, čekam majstora.']);
  assert.deepEqual(collectErrors(turns, null).map((e) => e.corrected_hr), [WATER.corrected_hr, 'Hvala, čekam majstora.']);
});

test('рольова гра: підсумок бачить виправлення з номерами й повертає підтверджені', () => {
  const text = transcriptForAssessment([
    { role: 'assistant', content: 'Dobar dan.' },
    { role: 'user', content: 'nema tople voda', correction: WATER },
    { role: 'user', content: 'Hvala.', correction: null },
    { role: 'user', content: 'Ne radi od jučer.', correction: FALSE_FIX },
  ], getScenario('housing')!);
  assert.match(text, /ВИПРАВЛЕННЯ 1: Dobar dan! Bojler/);
  assert.match(text, /ВИПРАВЛЕННЯ 2: Bojler ne radi od jučer/);
  assert.doesNotMatch(text, /ВИПРАВЛЕННЯ 3/);
  assert.deepEqual(parseAssessment('{"task_completed":true,"summary_ua":"Добре.","errors":[],"confirmed":[1,"2",0,3]}')?.confirmed, [1, 3]);
  assert.equal(parseAssessment('{"task_completed":true,"summary_ua":"Добре.","errors":[]}')?.confirmed, undefined);
});

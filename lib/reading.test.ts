import { test } from 'node:test';
import assert from 'node:assert/strict';
import { planReading,
  readingCompletedProps,
  glossaryIndex, glossaryLemmas, withGlossaryLabels, isCroatianOption, isReadingText, readingTextFrom, knownLabel, levelIntro, moduleHeading, moduleTitle, paragraphs, pickReadingLevel, questionsFrom, readingMinutes,
  scoreAnswers, seededShuffle, speechChunks, textTypeLabel, tokenize,
} from './reading.ts';
import { moduleCardTitles } from './module-titles.ts';

test('tokenize: слова з діакритикою, розділові знаки окремо, текст складається назад без змін', () => {
  const line = 'Bok, Olena! Jesi li slobodna u subotu?';
  const segs = tokenize(line);
  assert.equal(segs.map((s) => s.text).join(''), line);
  assert.deepEqual(segs.filter((s) => s.word).map((s) => s.word), ['bok', 'olena', 'jesi', 'li', 'slobodna', 'u', 'subotu']);
});

test('tokenize: слова з дефісом цілі, числа й пошта — не слова', () => {
  const segs = tokenize('Platite SMS-om 1,60 € ili pišite na posao@hotelmarina.hr.');
  const words = segs.filter((s) => s.word).map((s) => s.word);
  assert.deepEqual(words, ['platite', 'sms-om', 'ili', 'pišite', 'na']);
  assert.ok(segs.some((s) => s.text === 'posao@hotelmarina.hr.' && s.word === null));
});

test('paragraphs: рядки без порожніх', () => {
  assert.deepEqual(paragraphs('Mama: Tko?\n\nTata: Ja.\r\n'), ['Mama: Tko?', 'Tata: Ja.']);
});

test('glossaryIndex: за формою в нижньому регістрі, некоректні записи пропускаємо', () => {
  const idx = glossaryIndex([
    { form: 'Kupujem', lemma: 'kupovati', ua: 'купувати', lesson: false },
    { form: 'kruh', lemma: 'kruh', ua: 'хліб', lesson: true },
    { form: 'x' },
    null,
  ]);
  assert.equal(idx.size, 2);
  assert.equal(idx.get('kupujem')?.lemma, 'kupovati');
  assert.equal(idx.get('kruh')?.lesson, true);
  assert.equal(glossaryIndex('oops').size, 0);
});

test('glossaryIndex: граматичні підказки (§56) — лише непорожні рядки, обрізані до 200 символів', () => {
  const idx = glossaryIndex([
    { form: 'subotu', lemma: 'subota', ua: 'субота', lesson: true, pos: 'іменник, жіночий рід', gram: 'знахідний відмінок, однина' },
    { form: 'bok', lemma: 'bok', ua: 'привіт', pos: '  ', gram: 42 },
    { form: 'dugo', lemma: 'dug', ua: 'довгий', pos: 'x'.repeat(500) },
  ]);
  assert.equal(idx.get('subotu')?.pos, 'іменник, жіночий рід');
  assert.equal(idx.get('subotu')?.gram, 'знахідний відмінок, однина');
  assert.equal(idx.get('bok')?.pos, undefined);
  assert.equal(idx.get('bok')?.gram, undefined);
  assert.equal(idx.get('dugo')?.pos?.length, 200);
});

test('questionsFrom і scoreAnswers', () => {
  const qs = questionsFrom([
    { question_ua: 'Де?', options: ['Тут', 'Там'], answer: 'Тут' },
    { question_ua: 'Коли?', options: ['Зараз'], answer: 'Потім' },
    { question_ua: 'Хто?', options: ['Ана', 'Іван'], answer: 'Іван' },
  ]);
  assert.equal(qs.length, 2);
  assert.equal(scoreAnswers(qs, ['Тут', 'Ана']), 1);
  assert.equal(scoreAnswers(qs, ['Тут', 'Іван']), 2);
  assert.equal(scoreAnswers(qs, [null, null]), 0);
});

test('seededShuffle: сталий порядок для зерна, ті самі елементи', () => {
  const a = seededShuffle(['a', 'b', 'c'], 'RD-A1-001:0');
  assert.deepEqual(seededShuffle(['a', 'b', 'c'], 'RD-A1-001:0'), a);
  assert.deepEqual([...a].sort(), ['a', 'b', 'c']);
  // різні зерна дають різний порядок хоча б іноді
  const orders = new Set(Array.from({ length: 12 }, (_, i) => seededShuffle(['a', 'b', 'c'], `s${i}`).join('')));
  assert.ok(orders.size > 1);
});

test('speechChunks: шматки до ліміту, нічого не губиться', () => {
  const body = 'Taras živi u Zagrebu. Svaki dan se budi u šest i pol, prvo se tušira, a onda doručkuje s obitelji, pa ide na posao tramvajem i radi u skladištu do četiri.\nNavečer čita.';
  const chunks = speechChunks(body, 60);
  assert.ok(chunks.every((c) => c.length <= 60), JSON.stringify(chunks));
  assert.equal(chunks.join(' ').replace(/\s+/g, ' '), body.replace(/\s+/g, ' '));
});

test('підписи: вид тексту, хвилини, знайомі слова', () => {
  assert.equal(textTypeLabel('menu'), 'Меню');
  assert.equal(textTypeLabel('poem'), 'Текст');
  assert.equal(readingMinutes(20), 1);
  assert.equal(readingMinutes(150), 3);
  assert.equal(knownLabel(0.923), 'знайомих слів 92\u00a0%');
  assert.equal(knownLabel(null), null);
});

test('рівень читання: з адреси, з профілю (B1/B2 → A2), інакше A1; лише наявні рівні', () => {
  // ARCH-03: наявні рівні тепер завжди передаються (з бази); раніше A0–A2 були значенням за замовчуванням
  const published = ['A0', 'A1', 'A2'] as const;
  assert.equal(pickReadingLevel('A2', 'A0', published), 'A2');
  assert.equal(pickReadingLevel(undefined, 'A0', published), 'A0');
  assert.equal(pickReadingLevel(null, 'B1', published), 'A2');
  assert.equal(pickReadingLevel('x', null, published), 'A1');
  assert.equal(pickReadingLevel(null, 'B1', [...published, 'B1']), 'B1'); // тексти B1 опубліковано — видно одразу
  assert.equal(pickReadingLevel('A2', 'A2', ['A0', 'A1']), 'A1'); // A2 ще не опубліковано — найближчий нижчий
  assert.equal(pickReadingLevel('A0', null, ['A1', 'A2']), 'A1');
  assert.equal(pickReadingLevel('A2', null, []), 'A2');
});

test('заголовки груп: модулі A0/A1/A2, вивіски', () => {
  assert.equal(moduleTitle('Модуль A0.10 — Survival Croatian (виживання)'), 'Survival Croatian (виживання)');
  assert.equal(moduleHeading('A1', 3, 'Модуль A1.3 — Покупки'), 'Після модуля A1.3 · Покупки');
  assert.equal(moduleHeading('A0', 2, null), 'Після модуля A0.2');
  assert.equal(moduleHeading('A2', 1, null), 'Після модуля A2.1 · Туризм і подорожі: Адріатика'); // A2 v2 (2026-11-12)
  assert.equal(moduleHeading('A2', 5, 'Модуль A2.5 — Робота й кар’єра'), 'Після модуля A2.5 · Робота й кар’єра');
  assert.equal(moduleHeading('A2', null), 'Інші тексти');
  assert.equal(textTypeLabel('sign'), 'Вивіски');
  assert.ok(levelIntro('A0').includes('Вивіски'));
});

test('варіант відповіді хорватською: літери без кирилиці; числа й ціни — ні', () => {
  assert.equal(isCroatianOption('Hvala i doviđenja!'), true);
  assert.equal(isCroatianOption('Дякуємо і до побачення'), false);
  assert.equal(isCroatianOption('1,50 €'), false);
  assert.equal(isCroatianOption('На поверсі біля входу (prizemlje)'), false);
});

test('шапка модуля: без потрійного «Модуль», хорватська назва — лише якщо нова', () => {
  assert.deepEqual(moduleCardTitles('Модуль A0.1 — Pozdrav!', 'Modul A0.1 — Pozdrav!', 'A0', 1),
    { kicker: 'Модуль A0.1', title: 'Pozdrav!', subtitle: null });
  assert.deepEqual(moduleCardTitles('Модуль A0.2 — Ja sam…', 'Modul A0.2 — Ja sam...', 'A0', 2).subtitle, null);
  assert.deepEqual(moduleCardTitles('Модуль A0.3 — Brojevi (числа)', 'Modul A0.3 — Brojevi', 'A0', 3),
    { kicker: 'Модуль A0.3', title: 'Brojevi (числа)', subtitle: null });
  assert.deepEqual(moduleCardTitles('Модуль A1.1 — Повсякденне життя', 'Modul A1.1 — Svakodnevni život', 'A1', 1),
    { kicker: 'Модуль A1.1', title: 'Повсякденне життя', subtitle: 'Svakodnevni život' });
  assert.deepEqual(moduleCardTitles('Без префікса', null, 'A1', 10),
    { kicker: 'Модуль A1.10', title: 'Без префікса', subtitle: null });
});

test('textTypeIcon: у кожного типу тексту свій емодзі, невідомий — 📄', async () => {
  const { TEXT_TYPES, textTypeIcon } = await import('./reading.ts');
  const icons = TEXT_TYPES.map((t) => textTypeIcon(t));
  assert.equal(new Set(icons).size, TEXT_TYPES.length);
  assert.equal(textTypeIcon('sign'), '🏷️');
  assert.equal(textTypeIcon('poem'), '📄');
  assert.equal(textTypeIcon(undefined), '📄');
});

test('readingTextFrom: рядок бази → текст; хибний словничок і питання відкидаємо', () => {
  const t = readingTextFrom({
    id: 't1', code: 'A0-M01-01', cefr: 'A0', text_type: 'message', situation: null, module_order: 1,
    title_ua: 'Привіт', title_hr: 'Bok', body_hr: 'Bok, Dašo!', body_ua: null,
    glossary: [{ form: 'Bok', lemma: 'bok', ua: 'привіт', lesson: true }, { form: 1 }],
    questions: [{ question_ua: 'Хто?', options: ['Daša', 'Darja'], answer: 'Daša' }, { question_ua: 'Що?', options: ['a'], answer: 'b' }],
    word_count: 2, known_ratio: '0.95',
  });
  assert.equal(t.body_ua, '');
  assert.equal(t.module_order, 1);
  assert.deepEqual(t.glossary, [{ form: 'bok', lemma: 'bok', ua: 'привіт', lesson: true }]);
  assert.equal(t.questions.length, 1);
  assert.equal(t.known_ratio, 0.95);
  assert.equal(readingTextFrom({ id: 't2', known_ratio: null }).known_ratio, null);
  assert.equal(readingTextFrom({ id: 't3', known_ratio: 'abc' }).known_ratio, null);
});

test('isReadingText: свіжий текст — так; старий кеш і сміття — ні', () => {
  const t = readingTextFrom({ id: 't1', cefr: 'A0', title_hr: 'Bok', body_hr: 'Bok!' });
  assert.equal(isReadingText(t), true);
  assert.equal(isReadingText({ ...t, cachedAt: 1 }), true);
  assert.equal(isReadingText({ id: 't1', cefr: 'A0', title_hr: 'Bok', body_hr: 'Bok!', glossary: {} }), false);
  assert.equal(isReadingText(null), false);
});

test('словничок тексту: мітки слова з lexemes за лемою і «стандартно: …» (рішення 2026-11-13)', () => {
  const glossary = [
    { form: 'fjaka', lemma: 'fjaka', ua: 'ліньки' },
    { form: 'kužiš', lemma: 'kužiti', ua: 'розуміти', lesson: true },
    { form: 'kuća', lemma: 'kuća', ua: 'дім' },
    { form: 'luk', lemma: 'luk', ua: 'цибуля; лук' },
    { form: 'ništa', lemma: 'ništa', ua: 'нічого' },
  ];
  assert.deepEqual(glossaryLemmas([...glossary, { form: 'kuće', lemma: 'kuća', ua: 'дім' }]), ['fjaka', 'kužiti', 'kuća', 'luk', 'ništa']);

  const out = withGlossaryLabels(
    glossary,
    [
      { lemma: 'fjaka', register: 'colloquial', regionality: 'Dalmatia', usage_tags: ['italianism'] },
      { lemma: 'kužiti', register: 'colloquial', regionality: 'general', usage_tags: [], standard_lexeme_id: 's1' },
      { lemma: 'kuća', register: 'standard', regionality: 'general', usage_tags: [] },
      // омоніми з різними мітками — не вгадуємо
      { lemma: 'luk', register: 'standard', regionality: 'general', usage_tags: [] },
      { lemma: 'luk', register: 'slang', regionality: 'general', usage_tags: [] },
    ],
    [{ id: 's1', lemma: 'razumjeti' }],
  );
  assert.deepEqual(out[0].labels, { register: 'colloquial', regionality: 'Dalmatia', usage_tags: ['italianism'] });
  assert.equal(out[0].standard_lemma, undefined);
  assert.deepEqual(out[1].labels, { register: 'colloquial', regionality: 'general', usage_tags: [] });
  assert.equal(out[1].standard_lemma, 'razumjeti');
  assert.equal(out[1].lesson, true);
  assert.deepEqual(out[2], glossary[2]); // звичайне слово — без міток
  assert.deepEqual(out[3], glossary[3]); // омоніми
  assert.deepEqual(out[4], glossary[4]); // немає в словнику
});

test('словничок тексту: мітки переживають офлайн-копію, невідомі значення відкидаємо', () => {
  const idx = glossaryIndex([
    { form: 'Fjaka', lemma: 'fjaka', ua: 'ліньки', labels: { register: 'colloquial', regionality: 'Dalmatia', usage_tags: ['italianism', 'oops'] }, standard_lemma: 'lijenost' },
    { form: 'kuća', lemma: 'kuća', ua: 'дім', labels: { register: 'weird', regionality: 'Mars', usage_tags: [] } },
  ]);
  assert.deepEqual(idx.get('fjaka')?.labels, { register: 'colloquial', regionality: 'Dalmatia', usage_tags: ['italianism'] });
  assert.equal(idx.get('fjaka')?.standard_lemma, 'lijenost');
  assert.equal(idx.get('kuća')?.labels, undefined); // після readLabels — звичайне слово, без позначки
});

test('readingCompletedProps: як і раніше — успіх від 0,67 частки правильних, рівень тексту важливіший за рівень з екрана', () => {
  assert.deepEqual(readingCompletedProps({ cefr: 'A1', level: 'A0', correct: 3, total: 3, durationMs: 1234.6 }), {
    skill: 'reading', source: 'reading', level: 'A1', success: true, count: 3, correct_count: 3, duration_ms: 1235,
  });
  assert.equal(readingCompletedProps({ cefr: null, level: 'A0', correct: 2, total: 3 }).success, false);
  assert.equal(readingCompletedProps({ cefr: null, level: 'A0', correct: 0, total: 0 }).success, true);
  assert.equal(readingCompletedProps({ cefr: null, level: 'A0', correct: 0, total: 0, durationMs: -5 }).duration_ms, undefined);
});

test('список читання: перший непрочитаний — «Далі почитайте», решта — за модулями, прочитані — окремо', () => {
  const t = (id: string, module_order: number | null) => ({ id, module_order });
  const items = [t('b1', 2), t('a1', 1), t('a2', 1), t('b2', 2), t('b3', 2)];
  const plan = planReading(items, (id) => id === 'a1');
  assert.equal(plan.next?.id, 'a2');
  assert.deepEqual(plan.groups.map((g) => [g.order, g.items.map((x) => x.id)]), [[2, ['b1', 'b2', 'b3']]]);
  assert.deepEqual(plan.read.map((x) => x.id), ['a1']);

  const fresh = planReading(items, () => false);
  assert.equal(fresh.next?.id, 'a1');
  assert.deepEqual(fresh.groups.map((g) => g.order), [1, 2]);

  const all = planReading(items, () => true);
  assert.equal(all.next, null);
  assert.deepEqual([all.groups.length, all.read.length], [0, 5]);
});

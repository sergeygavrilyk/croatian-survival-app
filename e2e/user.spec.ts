import { expect, test, type BrowserContext, type Locator, type Page, type Request, type Route } from '@playwright/test';
import { HAS_USER, NO_USER_REASON, TEST_LESSON_ID } from './env';
import { overTarget, readTiming, throttle, timingTable, writeStepSummary, type PageTiming } from './perf';

/** Слова уроку: A0–A2 — порціями («Нові слова»), вищі рівні й повний список — «Слова уроку» */
const WORDS_HEADING = { name: /^(Слова уроку|Нові слова)$/ };

/**
 * Сценарії з тестовим акаунтом: у власника — `npm run e2e`, у CI — робота `e2e-user` на кожному PR (з 2026-11-14).
 * Пишуть у робочу базу лише прогрес тестового акаунта (lesson_progress, reading_progress, повторення, події, client_ops).
 */
test.skip(!HAS_USER, NO_USER_REASON);

/** Картка вмінь на «Сьогодні»: другий заголовок — поки не пройдено жодного уроку */
const SKILLS_HEADING = /^(Ви вже вмієте|Після першого уроку ви зможете)$/;

test('/api/health: робоча база відповідає — 200 ok (адреса монітора доступності)', async ({ request }) => {
  const res = await request.get('/api/health');
  expect(res.status()).toBe(200);
  expect(await res.json()).toEqual({ status: 'ok' });
});

test('вхід через Google увімкнено в Supabase: запит іде до Google з адресою повернення Supabase', async ({ request }) => {
  const supabase = process.env.NEXT_PUBLIC_SUPABASE_URL;
  test.skip(!supabase, 'немає NEXT_PUBLIC_SUPABASE_URL');
  // Лише перше перенаправлення: в Google не входимо, у базу нічого не пишемо
  const res = await request.get(`${supabase}/auth/v1/authorize?provider=google`, { maxRedirects: 0 });
  expect(res.status(), 'провайдер Google увімкнено').toBe(302);
  const target = new URL(res.headers()['location']);
  expect(target.origin).toBe('https://accounts.google.com');
  expect(target.searchParams.get('client_id')).toMatch(/\.apps\.googleusercontent\.com$/);
  expect(target.searchParams.get('redirect_uri')).toBe(`${supabase}/auth/v1/callback`);
});

test('«Уроки»: A0 за замовчуванням, перемикання рівня через адресу, «Назад» повертає A0', async ({ page }) => {
  await page.goto('/lessons');
  await expect(page.getByRole('heading', { level: 1, name: 'Уроки' })).toBeVisible();
  await expect(page.getByText(/^A0 · /)).toBeVisible();
  // перший модуль розгорнуто, у ньому є уроки
  await expect(page.locator('button[aria-expanded="true"]').first()).toBeVisible();
  await expect(page.locator('a[href^="/lesson/"]').first()).toBeVisible();
  // Модуль, у якому людина зараз, — карткою з кнопкою наступного уроку; «Тренажер» — лише в «Практиці»
  await expect(page.getByText(/^(Ви тут|Почніть звідси) · модуль A0\.\d+$/)).toBeVisible();
  await expect(page.getByRole('link', { name: /^(Продовжити урок|Почати перший урок)$/ })).toHaveAttribute('href', /^\/lesson\/[0-9a-f-]{36}$/);
  await expect(page.getByRole('link', { name: 'Тренажер', exact: true })).toHaveCount(0);

  // Лише рівні, у яких уже є уроки (з бази); B2 — чернетка
  const levels = page.getByRole('navigation', { name: 'Рівень' });
  for (const l of ['A0', 'A1', 'A2']) await expect(levels.getByRole('link', { name: l, exact: true })).toBeVisible();
  await expect(levels.getByRole('link', { name: 'B2', exact: true })).toHaveCount(0);
  await levels.getByRole('link', { name: 'A1', exact: true }).click();
  await expect(page).toHaveURL(/\/lessons\?level=A1$/);
  await expect(page.getByText(/^A1 · /)).toBeVisible();
  await expect(levels.getByRole('link', { name: 'A1', exact: true })).toHaveAttribute('aria-current', 'page');
  await expect(page.locator('a[href^="/lesson/"]').first()).toBeVisible();

  await page.goBack();
  await expect(page).toHaveURL(/\/lessons$/);
  await expect(page.getByText(/^A0 · /)).toBeVisible();
});

test('«Граматика рівня»: з «Уроків» → теми A1 → тема → тренування; пошук без діакритик', async ({ page }) => {
  await page.goto('/lessons?level=A1');
  await page.getByRole('link', { name: /Граматика рівня A1/ }).click();
  await expect(page).toHaveURL(/\/lessons\/grammar\?level=A1$/);
  await expect(page.getByRole('heading', { level: 1, name: 'Граматика рівня' })).toBeVisible();
  await expect(page.getByRole('banner').getByRole('navigation', { name: 'Рівень' }).getByRole('link', { name: 'A1', exact: true })).toHaveAttribute('aria-current', 'page');
  await expect(page.getByText(/^Пройдено \d+ з \d+$/)).toBeVisible();

  await page.getByRole('searchbox').fill('akuzativ');
  await expect(page.getByRole('list', { name: 'Знайдені теми' }).getByRole('link')).not.toHaveCount(0);
  await page.getByRole('list', { name: 'Знайдені теми' }).getByRole('link').first().click();
  await expect(page).toHaveURL(/\/lessons\/grammar\/[0-9a-f-]{36}$/);
  await expect(page.getByRole('heading', { level: 1, name: 'Знахідний відмінок' })).toBeVisible();
  await expect(page.getByRole('heading', { name: 'Уроки з цією темою' })).toBeVisible();

  const train = page.getByRole('button', { name: /Потренувати тему/ });
  if (await train.count()) {
    await train.click();
    await expect(page.getByText(/^Вправа 1 з \d+$/)).toBeVisible();
    // Лічильник і смуга рухаються після кожної відповіді, також неправильної
    const second = page.getByText(/^Вправа 2 з \d+$/);
    await walkThroughLesson(page, second);
    await expect(second).toBeVisible();
    expect(Number(await page.getByRole('progressbar', { name: 'Пройдено вправ' }).getAttribute('aria-valuenow'))).toBeGreaterThan(0);
    await page.getByRole('button', { name: 'Закрити тренування' }).click();
  }
  await page.getByRole('button', { name: 'Назад' }).click();
  await expect(page).toHaveURL(/\/lessons\/grammar\?level=A1$/);
});

test('комп’ютер: тема граматики — зміст і «Потренувати» праворуч; вужче — кнопка внизу, рівна з текстом', async ({ page }) => {
  await page.goto('/lessons/grammar?level=A1');
  const href = await page.locator('main a[href^="/lessons/grammar/"]:not([href*="review"])').first().getAttribute('href');
  const rules = page.locator('[id^="rule-"]');
  const contents = page.getByRole('navigation', { name: 'У цій темі' });
  const train = page.getByRole('button', { name: /Потренувати тему/ });
  await page.setViewportSize({ width: 1366, height: 768 });
  await page.goto(href!);
  await expect(contents).toBeVisible();
  await expect(train).toHaveCount(1);
  const [rule, side] = [(await rules.first().boundingBox())!, (await contents.boundingBox())!];
  expect(side.x).toBeGreaterThan(rule.x + rule.width);
  await contents.getByRole('link').nth(1).click();
  await expect(rules.nth(1)).toBeInViewport();
  await expect(contents.getByRole('link').nth(1)).toHaveAttribute('aria-current', 'location');
  await expect(train, 'зміст і кнопка лишаються на місці').toBeInViewport({ ratio: 1 });

  await page.setViewportSize({ width: 820, height: 1180 });
  await expect(contents).toBeHidden();
  const [button, card] = [(await train.boundingBox())!, (await rules.nth(1).boundingBox())!];
  expect(Math.abs(button.x - card.x)).toBeLessThanOrEqual(1);
  expect(Math.abs(button.width - card.width)).toBeLessThanOrEqual(1);
});

test('комп’ютер: текст для читання — запитання поруч, переклад слова під текстом; телефон — лист знизу', async ({ page }) => {
  await page.setViewportSize({ width: 1366, height: 768 });
  await openFirstReadingText(page);
  const word = page.getByRole('main').locator('p[lang="hr"] button').first();
  const questions = page.getByRole('region', { name: 'Чи все зрозуміло?' });
  const sheet = page.getByRole('dialog', { name: /^Слово «/ });
  await word.click();
  await expect(sheet).toBeVisible();
  const [left, right, card] = [(await word.boundingBox())!, (await questions.boundingBox())!, (await sheet.boundingBox())!];
  expect(right.x).toBeGreaterThan(left.x + left.width);
  expect(card.x + card.width, 'переклад не закриває запитань').toBeLessThanOrEqual(right.x);
  await expect(sheet).toBeInViewport({ ratio: 0.9 });
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(1366);

  await page.setViewportSize({ width: 360, height: 740 });
  await expect(async () => {
    const bottom = (await sheet.boundingBox())!;
    expect(Math.abs(bottom.y + bottom.height - 740)).toBeLessThanOrEqual(1);
  }).toPass({ timeout: 5000 });
});

test('«Підсумок граматики»: позначити тему → вправи', async ({ page }) => {
  await page.goto('/lessons/grammar/review?level=A0');
  await expect(page.getByRole('heading', { level: 1, name: 'Підсумок граматики A0' })).toBeVisible();
  await page.getByRole('button', { name: 'Треба повторити' }).first().click();
  await expect(page.getByText('Позначено 1 з', { exact: false })).toBeVisible();
  await page.getByRole('button', { name: 'Далі: вправи' }).click();
  await expect(page.getByText(/^Вправа 1 з \d+$|Вправ на ці теми поки немає/)).toBeVisible();
});

test('урок від початку до святкового екрана: прогрес збережено', async ({ page }) => {
  test.slow(); // 17 вправ (15 + письмо й переказ), кожна неправильна — ще раз наприкінці
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  await page.getByRole('button', { name: 'Почати урок' }).click();

  await walkThroughLesson(page);

  await expect(page.getByRole('heading', { name: 'Урок пройдено!' })).toBeVisible();
  await expect(page.getByText('Зберігаємо прогрес…')).toBeHidden({ timeout: 30_000 });
  await expect(page.getByText('Не вдалося зберегти прогрес')).toHaveCount(0);
  await expect(page.getByRole('link', { name: 'До уроків' })).toHaveAttribute('href', /^\/lessons/);
  // Головна дія — інший урок, а не цей самий; «До уроків» лишається поруч
  const next = page.getByRole('link', { name: 'Наступний урок' });
  await expect(next).toHaveAttribute('href', /^\/lesson\/[0-9a-f-]{36}$/);
  await expect(next).not.toHaveAttribute('href', `/lesson/${TEST_LESSON_ID}`);

  // «Що ви тренували»: п'ять видів вправ; говоріння й письмо walkThroughLesson пропускає — «пропущено», а не «0 з 2»
  const trained = page.getByRole('region', { name: 'Що ви тренували в уроці' });
  for (const kind of ['Слова', 'Слухання', 'Речення', 'Говоріння', 'Письмо й переказ']) await expect(trained.getByText(kind, { exact: true })).toBeVisible();
  await expect(trained.getByRole('listitem').filter({ hasText: 'Говоріння' })).toContainText('пропущено');
  await expect(trained.getByRole('listitem').filter({ hasText: 'Слова' })).toContainText(/\d+ з \d+/);

  // Комп'ютер — дві картки поруч, кнопки в лівій; телефон — одна картка, кнопки внизу екрана
  const title = page.getByRole('heading', { name: 'Урок пройдено!' });
  await page.setViewportSize({ width: 1366, height: 768 });
  expect((await trained.boundingBox())!.x).toBeGreaterThan((await title.boundingBox())!.x + (await title.boundingBox())!.width);
  await expect(page.getByRole('link', { name: 'До уроків' })).toBeInViewport();
  await page.setViewportSize({ width: 360, height: 740 });
  expect((await trained.boundingBox())!.y).toBeGreaterThan((await title.boundingBox())!.y);
  await expect(page.getByRole('link', { name: 'До уроків' })).toBeInViewport();
  await expect(next).toBeInViewport();
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);
});

test('модуль проби A0.7: решта слів уроку — на підсумку; вибране слово без зв’язку — у черзі', async ({ page }) => {
  test.slow(); // урок від початку до кінця
  await page.goto('/lesson/1436c20e-0aea-550a-b66d-fb3149a1c2e2'); // «Що є в кімнаті?»
  await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
  await walkThroughLesson(page);
  await expect(page.getByText('Зберігаємо прогрес…')).toBeHidden({ timeout: 30_000 });
  await expect(page.getByText('Не вдалося зберегти прогрес')).toHaveCount(0);

  const rest = page.getByRole('region', { name: /^Решта \d+ слів уроку$/ });
  await expect(rest).toBeVisible();
  await expect(rest.getByRole('button', { name: /^krevet — / }), 'слово бази повторюється саме').toHaveCount(0);
  await rest.getByRole('button', { name: /^Показати ще \d+$/ }).click();
  const word = rest.getByRole('button', { name: /^vješalica — / });
  await expect(word).toHaveAttribute('aria-pressed', 'false');

  // Справжня база: слово бази вже в повторенні, слово за вибором — ні
  const dictionary = await page.context().newPage();
  await dictionary.setViewportSize({ width: 360, height: 740 });
  for (const [lemma, learning] of [['krevet', true], ['vješalica', false]] as const) {
    await dictionary.goto('/dictionary');
    await dictionary.getByLabel('Пошук слова').fill(lemma);
    await dictionary.getByRole('button', { name: new RegExp(`^${lemma} — .*Відкрити картку слова`) }).click();
    const sheet = dictionary.getByRole('dialog', { name: lemma, exact: true });
    await expect(learning ? sheet.getByText('Ви вже вчите це слово', { exact: false }) : sheet.getByRole('button', { name: 'Додати в повторення' }), lemma).toBeVisible();
  }
  await dictionary.close();

  // Зв'язку з сервером немає: слово лишається в черзі на телефоні (і в базу тестового акаунта не потрапляє)
  await page.route('**/*', async (route: Route) => {
    if (route.request().method() === 'POST' && route.request().headers()['next-action']) await route.abort('internetdisconnected');
    else await route.continue();
  });
  await word.click();
  await expect(word).toHaveAttribute('aria-pressed', 'true');
  await expect(rest.getByRole('status')).toContainText('vješalica');
  expect(await queuedKinds(page)).toContain('word_saved');
  await expect(page.getByText(/^Завтра повторимо \d+ .*(ваше|ваші|ваших|ви вибрали)\.$/), 'додане слово одразу в підсумку').toBeVisible();
  await page.setViewportSize({ width: 360, height: 740 });
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);
  await expect(page.getByRole('link', { name: /^(Наступний урок|До уроків)$/ }).first()).toBeInViewport();
  await page.evaluate(() => window.scrollTo(0, 0));
  await expect(rest.getByRole('listitem').first(), 'слова на вибір видно без прокручування').toBeInViewport({ ratio: 0.9 });
});

test('урок на планшеті й комп’ютері: шапка й вправа однакової ширини; 1–4 — відповідь, Enter — далі', async ({ page }) => {
  await page.setViewportSize({ width: 1366, height: 768 });
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
  await walkThroughLesson(page, page.getByText(/^Вправа 1 з \d+$/));
  // Смуга — за часом етапів: на першій вправі позаду близько половини уроку, а не 80 %
  const lessonBar = page.getByRole('progressbar', { name: 'Прогрес уроку' });
  const atStart = Number(await lessonBar.getAttribute('aria-valuenow'));
  expect(atStart).toBeGreaterThan(30);
  expect(atStart).toBeLessThan(65);
  const options = page.getByRole('group', { name: 'Варіанти відповіді' });
  const closeIcon = page.getByRole('button', { name: 'Закрити урок' }).locator('svg');
  for (const [width, height] of [[1366, 768], [820, 1180]]) {
    await page.setViewportSize({ width, height });
    await expect(async () => {
      const [icon, list] = [(await closeIcon.boundingBox())!, (await options.boundingBox())!];
      expect(Math.abs(icon.x - list.x), `${width} px: ліві краї`).toBeLessThanOrEqual(2);
      expect(Math.round(list.width), `${width} px: колонка`).toBe(632);
    }).toPass({ timeout: 5000 });
  }

  await page.setViewportSize({ width: 1366, height: 768 });
  await page.keyboard.press('9'); // такого варіанта немає
  await expect(options.getByRole('button').first()).toBeEnabled();
  await page.keyboard.press('2');
  await expect(options.getByRole('button').first()).toBeDisabled();
  await expect(options.getByRole('button').nth(1).getByLabel(/^(Правильна відповідь|Ваша відповідь)$/)).toBeVisible();
  await page.keyboard.press('Enter');
  await expect(options.getByRole('button').first()).toBeEnabled(); // наступна вправа
  // Лічильник і смуга рухаються й після неправильної відповіді
  await expect(page.getByText(/^Вправа 2 з \d+$/)).toBeVisible();
  expect(Number(await lessonBar.getAttribute('aria-valuenow'))).toBeGreaterThan(atStart);
});

test('«Перевірки рівня»: комп’ютер — перевірки у два стовпчики, рівень праворуч; вужче — рівень у шапці', async ({ page }) => {
  const levels = page.getByRole('navigation', { name: 'Рівень' });
  const tests = page.getByRole('main').getByRole('link', { name: /^A1\.\d+ · / });
  await page.setViewportSize({ width: 1366, height: 768 });
  await page.goto('/lessons/tests?level=A1');
  const [first, second, level] = [(await tests.nth(0).boundingBox())!, (await tests.nth(1).boundingBox())!, (await levels.boundingBox())!];
  expect(Math.abs(first.y - second.y)).toBeLessThan(1);
  expect(second.x).toBeGreaterThan(first.x + first.width);
  expect(level.x).toBeGreaterThan(second.x + second.width);

  await page.setViewportSize({ width: 820, height: 1180 });
  const [above, card] = [(await levels.boundingBox())!, (await tests.nth(0).boundingBox())!];
  expect(above.y + above.height).toBeLessThan(card.y);
  expect(Math.abs(above.x - card.x), 'шапка й картки — від одного краю').toBeLessThanOrEqual(1);
  expect(Math.abs(above.width - card.width)).toBeLessThanOrEqual(1);
});

test('«Перекажіть другу»: переписка, «головне» лише після спроби, відповідає друг', async ({ page }) => {
  test.slow();
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await page.getByRole('button', { name: 'Почати урок' }).click();
  const heading = page.getByRole('heading', { name: 'Поясніть українською' });
  await walkThroughLesson(page, heading);
  await expect(heading).toBeVisible();

  // текст хорватською з 🔊, питання друга; «головне» сховано — лише кількість і підказка
  await expect(page.getByText('Текст хорватською')).toBeVisible();
  await expect(page.getByRole('button', { name: 'Прослухати' }).first()).toBeVisible();
  await expect(page.getByText('Передайте 2 думки')).toBeVisible();
  await expect(page.getByText('Головне, що треба передати')).toHaveCount(0);
  const points = page.getByRole('region', { name: 'Що має бути у відповіді' }).getByRole('listitem');
  await expect(points).toHaveCount(0);
  await page.getByRole('button', { name: 'Підказка' }).click();
  await expect(points).toHaveCount(1);

  // у полі — початок речення; лише його не зараховуємо
  const answer = page.getByLabel('Ви — другові');
  // початок — з даних вправи (лист Даші — «Вона пише, що »), до запуску пакета — «Там написано, що »
  await expect(answer).toHaveValue(/^(Там написано|Вона пише), що $/);
  const starter = await answer.inputValue();
  await page.getByRole('button', { name: 'Перевірити' }).click();
  await expect(page.locator('#writing-error')).toContainText('Допишіть речення українською');

  await answer.fill(`${starter}в неї все добре.`);
  await page.getByRole('button', { name: 'Перевірити' }).click();
  await expect(page.getByText('А що ще там написано?')).toBeVisible();
  await expect(page.getByText('Головне, що треба передати')).toBeVisible();

  await answer.fill(`${starter}в неї все добре, тільки трохи втомилася.`);
  await page.getByRole('button', { name: 'Перевірити' }).click();
  await expect(page.getByText('Ясно, дякую!')).toBeVisible();
  await expect(page.getByRole('button', { name: 'Далі', exact: true })).toBeVisible();
});

test('«Напишіть повідомлення»: слова уроку сховано, «Підказка» відкриває по одному', async ({ page }) => {
  test.slow();
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await page.getByRole('button', { name: 'Почати урок' }).click();
  const answer = page.getByLabel('Ваша відповідь хорватською');
  await walkThroughLesson(page, page.getByText('Має бути в повідомленні'));
  await expect(answer).toBeVisible();

  const words = page.getByRole('region', { name: 'Слова з уроку' });
  await expect(words.getByRole('button')).toHaveCount(1); // лише «Підказка»
  await words.getByRole('button', { name: 'Підказка' }).click();
  await expect(words.getByRole('button')).toHaveCount(2); // слово і «Ще слово»
  const word = words.getByRole('button').filter({ hasNotText: 'Ще слово' });
  const text = (await word.textContent())!.trim();
  await word.click();
  await expect(answer).toHaveValue(`${text} `);
  await words.getByRole('button', { name: 'Ще слово' }).click();
  await expect(words.getByRole('button').filter({ hasNotText: 'Ще слово' })).toHaveCount(2);
});

/** «Зразки вправ» (/samples): нові види вправ на справжніх екранах; у базу нічого не пишеться. */
async function openSample(page: Page, index: number) {
  await page.goto('/samples');
  await expect(page.getByRole('heading', { level: 1, name: 'Зразки вправ' })).toBeVisible();
  await page.getByRole('button', { name: 'Спробувати' }).nth(index).click();
}

/** Коротка тиша (WAV, 50 мс) замість озвучення. */
function silence(): Buffer {
  const wav = Buffer.alloc(444);
  wav.write('RIFF', 0); wav.writeUInt32LE(436, 4); wav.write('WAVEfmt ', 8); wav.writeUInt32LE(16, 16);
  wav.writeUInt16LE(1, 20); wav.writeUInt16LE(1, 22); wav.writeUInt32LE(8000, 24); wav.writeUInt32LE(8000, 28);
  wav.writeUInt16LE(1, 32); wav.writeUInt16LE(8, 34); wav.write('data', 36); wav.writeUInt32LE(400, 40); wav.fill(128, 44);
  return wav;
}

test('«Виправте помилку»: не те слово — підказка, потім виправлення й пояснення', async ({ page }) => {
  await openSample(page, 0);
  const check = page.getByRole('button', { name: 'Перевірити', exact: true });
  await expect(check).toBeDisabled();
  await page.getByRole('button', { name: 'novom', exact: true }).click();
  await page.getByLabel('Правильне слово').fill('novim');
  await check.click();
  await expect(page.getByText('Слово «novom» тут правильне. Пошукайте інше.')).toBeVisible();

  await page.getByRole('button', { name: 'te', exact: true }).click();
  await page.getByLabel('Правильне слово').fill('ti');
  await check.click();
  await expect(page.getByText('Правильно!')).toBeVisible();
  await expect(page.getByText('Українською вітаємо кого')).toBeVisible();
  await page.getByRole('button', { name: 'Далі', exact: true }).click();
  await expect(page.getByText('Виправте помилку: зараховано')).toBeVisible();
});

test('«Змініть форму слова»: підказка — правило; хибне закінчення не зараховуємо як одруківку; правильне — з поясненням', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 640 });
  await openSample(page, 5);
  const field = page.getByLabel('Правильна форма');
  const check = page.getByRole('button', { name: 'Перевірити', exact: true });
  await expect(page.getByRole('heading', { name: 'Trebam karta za Zadar.' })).toBeVisible();
  await expect(check).toBeDisabled();
  await expect(check).toBeInViewport({ ratio: 1 });
  await field.fill('karte');
  await check.click();
  await expect(page.getByText('Trebam kartu za Zadar.').last()).toBeVisible();
  await expect(page.getByText('Чому так')).toBeVisible();
  await page.getByRole('button', { name: 'Далі', exact: true }).click();
  await expect(page.getByText('Змініть форму слова: не зараховано')).toBeVisible();

  await page.getByRole('button', { name: 'Спробувати' }).nth(5).click();
  await page.getByRole('button', { name: 'Підказка: правило' }).click();
  await expect(page.getByText('Це знахідний відмінок.')).toBeVisible();
  await field.fill('Kartu');
  await field.press('Enter');
  await expect(page.getByText('Правильно!')).toBeVisible();
  await page.getByRole('button', { name: 'Далі', exact: true }).click();
  await expect(page.getByText('Змініть форму слова: зараховано')).toBeVisible();
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);
});

test('файл вправи не завантажився — вправу можна пропустити, сторінка не падає', async ({ browser, page: signedIn }) => {
  // без service worker: він узяв би файл зі збереженого
  const context = await browser.newContext({ storageState: await signedIn.context().storageState(), serviceWorkers: 'block' });
  try {
    const page = await context.newPage();
    let blocked = 0;
    await page.route('**/_next/static/chunks/**', async (route) => {
      const response = await route.fetch();
      if (!(await response.text()).includes('Речення з помилкою')) return route.fulfill({ response });
      blocked += 1;
      return route.abort();
    });
    await openSample(page, 0);
    await expect(page.getByText('Не вдалося відкрити вправу. Її можна пропустити — це не помилка.')).toBeVisible();
    expect(blocked).toBeGreaterThan(0);
    await page.getByRole('button', { name: 'Пропустити', exact: true }).click();
    await expect(page.getByText('Виправте помилку: пропущено')).toBeVisible();
  } finally {
    await context.close();
  }
});

test('довге слухання: спершу запитання, відповіді своїми словами, потім текст і переклад', async ({ page }) => {
  // звук — коротка тиша: перевіряємо екран, а не озвучення (і не витрачаємо денний ліміт)
  await page.route('**/api/tts?**', (route) => route.fulfill({ contentType: 'audio/wav', body: silence() }));

  await openSample(page, 3);
  await expect(page.getByRole('heading', { name: 'Спершу прочитайте запитання' })).toBeVisible();
  await expect(page.getByText('Dobro jutro, slušate lokalne vijesti.')).toHaveCount(0);
  await page.getByRole('button', { name: 'Слухати', exact: true }).click();

  await page.getByRole('button', { name: 'Вокзал, лікарню й університет' }).click();
  await page.getByLabel(/Як часто він ходить/).fill('svakih 20 minuta');
  await page.getByLabel(/Скільки часу проїзд/).fill('5 днів');
  await expect(page.getByText('Ще 1 запитання без відповіді')).toBeVisible();
  await page.getByRole('button', { name: 'Довго чекали на цей маршрут' }).click();
  await page.getByRole('button', { name: 'Перевірити', exact: true }).click();

  await expect(page.getByText('3 з 4 правильно')).toBeVisible();
  await expect(page.getByText('Ваша відповідь — 5 днів')).toBeVisible();
  await expect(page.locator('mark')).toHaveCount(4);
  await page.getByRole('button', { name: 'Показати переклад' }).click();
  await expect(page.getByText('Доброго ранку, ви слухаєте місцеві новини.')).toBeVisible();
});

/**
 * Правило iPhone: звук можна запустити лише невдовзі (≤ 1 с) після дотику, але той самий програвач далі грає вільно.
 * Настільний WebKit цього не вимагає, тож імітуємо; звук — коротка тиша.
 */
async function likeIphoneAudio(page: Page) {
  await page.addInitScript(() => {
    let touched = 0;
    const allowed = new WeakSet<HTMLMediaElement>();
    addEventListener('click', () => (touched = Date.now()), true);
    const play = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function (this: HTMLMediaElement) {
      if (!allowed.has(this) && Date.now() - touched > 1000) return Promise.reject(new DOMException('iPhone', 'NotAllowedError'));
      allowed.add(this);
      return play.call(this);
    };
  });
}

test('довге слухання «Повільніше»: на iPhone звучать усі речення, а не лише перше; є «Назад»', async ({ page }) => {
  test.slow();
  await likeIphoneAudio(page);
  await page.route('**/api/tts?**', (route) => route.fulfill({ contentType: 'audio/wav', body: silence() }));
  await openSample(page, 3);
  await page.getByRole('button', { name: 'Повільніше' }).click();
  await page.getByRole('button', { name: 'Слухати', exact: true }).click();
  await expect(page.getByText('Звучить речення 3 з 10')).toBeVisible({ timeout: 10_000 });
  await expect(page.getByText('Можна прослухати ще 2 рази')).toBeVisible({ timeout: 30_000 });
  await expect(page.getByText('Не вдалося відтворити звук.')).toHaveCount(0);

  await page.getByRole('button', { name: 'Назад' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Зразки вправ' })).toBeVisible();
});

test('лист по кроках: сторінку закрито посередині — лист повертається на тому самому кроці; закінчено — чернетки немає', async ({ page }) => {
  await openSample(page, 4);
  const answer = page.getByRole('textbox');
  await answer.fill('Draga Ana, kako si?');
  await page.getByRole('button', { name: 'Перевірити', exact: true }).click();
  await page.getByRole('button', { name: 'Наступний крок' }).click();
  await answer.fill('Prošli vikend');

  await openSample(page, 4); // нова сторінка одразу після останньої літери
  await expect(page.getByText('Ми зберегли ваш лист. Можна продовжувати.')).toBeVisible();
  await expect(page.getByText('Крок 2 з 5')).toBeVisible();
  await expect(answer).toHaveValue('Prošli vikend');
  await expect(page.getByText('Draga Ana, kako si?')).toBeVisible();

  await page.getByRole('button', { name: 'Пропустити лист' }).click();
  await openSample(page, 4);
  await expect(page.getByText('Крок 1 з 5')).toBeVisible();
  await expect(answer).toHaveValue('');
});

test('лист по кроках: чого бракує, приклад, готовий лист, правка кроку', async ({ page }) => {
  await openSample(page, 4);
  const answer = page.getByRole('textbox');
  const next = page.getByRole('button', { name: /^(Наступний крок|Готовий лист|До листа)$/ });
  const write = async (text: string) => {
    await answer.fill(text);
    await page.getByRole('button', { name: /^Перевірити/ }).click();
  };
  await page.getByRole('button', { name: 'Підказка', exact: true }).click();
  await page.getByRole('button', { name: 'Draga Ana,', exact: true }).click();
  await expect(answer).toHaveValue('Draga Ana, ');
  await write('Dobar dan. Kako si ti?'); // правильно, але подрузі частіше пишуть інакше: зараховано з порадою
  await expect(page.getByText('Подрузі частіше пишуть')).toBeVisible();
  await expect(page.getByText(/Бракує/)).toHaveCount(0);
  await expect(next).toBeVisible();
  await write('Draga Ana, kako si?');
  await expect(page.getByText('Подрузі частіше пишуть')).toHaveCount(0);
  await next.click();
  await write('Prosli vikend bila sam u Ninu s prijateljicom.');
  await expect(page.getByText('Зверніть увагу на літери')).toBeVisible();
  await next.click();
  await write('Šetale smo po starom gradu.');
  await next.click();

  await write('Najviše mi se svidjelo more.');
  await expect(page.getByText(/Бракує: причина/)).toBeVisible();
  await expect(next).toHaveCount(0);
  await page.getByRole('button', { name: 'Показати приклад' }).click();
  await page.getByRole('button', { name: 'Лишити як є — далі' }).click();
  await write('Dođi k nama! Puno pozdrava, Olena');
  await next.click();

  await expect(page.getByRole('heading', { name: 'Лист готовий' })).toBeVisible();
  await expect(page.getByText('Ще бракує головного: крок 4')).toBeVisible();
  await page.getByRole('button', { name: /^Змінити крок 4/ }).click();
  await write('Najviše mi se svidjelo more jer je bilo toplo.');
  await next.click();
  await expect(page.getByText('Головне є в кожному кроці')).toBeVisible();
  const width = await page.evaluate(() => document.documentElement.scrollWidth - innerWidth);
  expect(width, 'не ширше за екран').toBeLessThanOrEqual(0);
  await page.getByRole('button', { name: 'Далі', exact: true }).click();
  await expect(page.getByText('Лист по кроках: зараховано')).toBeVisible();
});

test('«Відіграти роль» у діалозі: гра відкривається окремим файлом, ✕ повертає до діалогу', async ({ page }) => {
  const lessonId = '8633c234-d638-57f1-ad92-1c78be43fb07'; // A1, урок 89 «Краї Хорватії»
  await page.goto(`/lesson/${lessonId}`);
  await page.evaluate((lesson) => localStorage.setItem('cs_lesson_return', JSON.stringify({ lesson, at: Date.now() })), lessonId);
  await page.reload();
  await page.getByRole('button', { name: 'Відіграти роль' }).click();
  await expect(page.getByRole('heading', { name: 'Оберіть свою роль' })).toBeVisible(); // ролі не обираємо: у базу нічого не пишемо
  await page.getByRole('button', { name: 'Закрити гру' }).click();
  await expect(page.getByRole('button', { name: 'Відіграти роль' })).toBeVisible();
});

test('«Послухати носія»: після повернення урок відкривається на останньому діалозі, «Далі» прибирає позначку', async ({ page }) => {
  const lessonId = '8633c234-d638-57f1-ad92-1c78be43fb07'; // A1, урок 89 «Краї Хорватії»
  await page.goto(`/lesson/${lessonId}`);
  await expect(page.getByRole('button', { name: 'Почати урок' })).toBeVisible();

  // Так лишає позначку кнопка «Послухати носія»; телефон закрив сторінку — людина повернулася
  await page.evaluate((lesson) => localStorage.setItem('cs_lesson_return', JSON.stringify({ lesson, at: Date.now() })), lessonId);
  await page.reload();
  await expect(page.getByText(/^Діалог (\d+) з \1$/)).toBeVisible();

  // Картка — лише коли в базі є посилання (M35); без них урок працює так само
  const links = page.getByTestId('native-audio').getByRole('link');
  for (const link of await links.all()) {
    await expect(link).toHaveAttribute('href', /^https:\/\/hrvatski-zvucni-atlas\.com\//);
    await expect(link).toHaveAttribute('target', '_blank');
    await expect(link).toHaveAttribute('rel', /noopener/);
  }

  await page.getByRole('button', { name: 'Далі', exact: true }).click();
  await page.reload();
  // позначки немає — вступ; місце вже інше (далі за діалог), тож «Продовжити»
  await expect(page.getByRole('button', { name: 'Продовжити', exact: true })).toBeVisible();
});

test('урок: подвійний дотик на «Почати урок» лишає на словах, головна кнопка не стрибає, «Назад» — ліворуч від неї', async ({ page }) => {
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  const start = page.getByRole('button', { name: 'Почати урок' });
  await expect(start).toBeVisible();
  const startBox = (await start.boundingBox())!;
  await start.dblclick();

  await expect(page.getByRole('heading', WORDS_HEADING)).toBeVisible();
  const next = page.getByRole('button', { name: 'Перевірити себе', exact: true });
  const back = page.getByRole('button', { name: 'Назад', exact: true });
  const nextBox = (await next.boundingBox())!;
  const backBox = (await back.boundingBox())!;
  expect(Math.abs(nextBox.y - startBox.y), 'головна кнопка — на тій самій висоті').toBeLessThanOrEqual(2);
  expect(backBox.x + backBox.width, '«Назад» — ліворуч').toBeLessThanOrEqual(nextBox.x);

  await page.waitForTimeout(400); // довше за DOUBLE_TAP_MS — це вже новий дотик
  await back.click();
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  await expect(page.getByRole('heading', WORDS_HEADING)).toHaveCount(0);
});

test('слова A0 порціями: до 7 слів → 4 запитання; кнопка на місці, «Показати всі», «Продовжити» — на тій самій порції', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 740 });
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
  await expect(page.getByRole('heading', { name: 'Нові слова' })).toBeVisible();
  const rows = page.locator('main ol > li');
  const shown = await rows.count();
  expect(shown).toBeGreaterThan(2);
  expect(shown).toBeLessThanOrEqual(7);
  await expect(page.getByRole('banner').getByText(new RegExp(`^Слова 1–${shown} з \\d+$`))).toBeVisible();

  // «Показати всі»: увесь список без запитань, «Назад» — до порції
  const all = page.getByRole('button', { name: /^Показати всі \d+$/ });
  const total = Number((await all.textContent())!.match(/\d+/)![0]);
  await all.click();
  await expect(page.getByRole('heading', { name: 'Слова уроку' })).toBeVisible();
  await expect(rows).toHaveCount(total);
  await page.waitForTimeout(400); // довше за DOUBLE_TAP_MS
  await page.getByRole('button', { name: 'Назад', exact: true }).click();
  await expect(rows).toHaveCount(shown);

  const check = page.getByRole('button', { name: 'Перевірити себе', exact: true });
  const place = (await check.boundingBox())!;
  await page.waitForTimeout(400);
  await check.click();
  const choices = page.getByRole('group', { name: 'Варіанти відповіді' }).getByRole('button');
  for (let i = 1; i <= 4; i++) {
    await expect(page.getByRole('banner').getByText(`Слова · ${i} з 4`)).toBeVisible();
    await expect(choices).toHaveCount(4);
    await page.waitForTimeout(400);
    await choices.first().click();
    // Результат — під варіантами, правильна пара — зеленим; кнопка — там, де була «Перевірити себе»
    const result = page.getByRole('main').getByRole('status');
    await expect(result).toBeInViewport({ ratio: 1 });
    await expect(result.getByText(/ — /).first()).toBeVisible();
    const next = page.getByRole('button', { name: 'Далі', exact: true });
    expect(Math.abs((await next.boundingBox())!.y - place.y), 'кнопка не стрибає').toBeLessThanOrEqual(2);
    expect((await result.boundingBox())!.y + (await result.boundingBox())!.height).toBeLessThanOrEqual((await next.boundingBox())!.y);
    await next.click();
  }
  const second = page.getByRole('banner').getByText(new RegExp(`^Слова ${shown + 1}–\\d+ з ${total}$`));
  await expect(second).toBeVisible();
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);

  await page.reload();
  await expect(page.getByText('Ви зупинилися тут: слова')).toBeVisible();
  await page.getByRole('button', { name: 'Продовжити', exact: true }).click();
  await expect(second).toBeVisible();
});

test('вкладки на телефоні 360 px: сторінка не ширша за екран, нижню панель видно всю', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 740 });
  for (const path of ['/', '/lessons', '/trainer', '/dictionary', '/situations', '/profile']) {
    await page.goto(path);
    await expect(page.getByRole('heading', { level: 1 }).first()).toBeVisible();
    expect(await page.evaluate(() => document.documentElement.scrollWidth), `${path}: ширина сторінки`).toBeLessThanOrEqual(360);
    await expect(page.getByRole('navigation', { name: 'Головна навігація' }).getByRole('link', { name: 'Профіль' })).toBeInViewport({ ratio: 1 });
  }
});

test('«Практика» на телефоні й планшеті: чотири рівні вкладки на всю ширину', async ({ page }) => {
  for (const [width, height] of [[320, 568], [390, 844], [820, 1180]]) {
    await page.setViewportSize({ width, height });
    for (const path of ['/trainer', '/mistakes', '/reading', '/dictionary']) {
      await page.goto(path);
      const tabs = page.getByRole('navigation', { name: 'Розділи практики' });
      await expect(tabs).toBeVisible();
      const row = await tabs.evaluate(async (el) => {
        await document.fonts.ready; // запасний шрифт ширший за Fixel
        const { left, right } = el.getBoundingClientRect();
        const links = [...el.querySelectorAll('a')].map((a) => a.getBoundingClientRect());
        return { left, right, scroll: el.scrollWidth - el.clientWidth, first: links[0].left, last: links[links.length - 1].right, widths: links.map((l) => l.width) };
      });
      const where = `${path}, ${width} px`;
      expect(row.scroll, `${where}: рядок не гортається`).toBeLessThanOrEqual(0);
      expect(row.first, `${where}: від лівого краю`).toBeCloseTo(row.left, 0);
      expect(row.last, `${where}: до правого краю`).toBeCloseTo(row.right, 0);
      expect(row.widths).toHaveLength(4);
      if (width >= 360) expect(Math.max(...row.widths) - Math.min(...row.widths), `${where}: рівні частини`).toBeLessThan(1);
    }
  }
});

test('«Практика» на комп’ютері: назва й вкладки в одному рядку, на чотирьох сторінках — на тому самому місці', async ({ page }) => {
  for (const [width, height] of [[1366, 768], [1024, 768]]) {
    await page.setViewportSize({ width, height });
    const places: number[] = [];
    for (const path of ['/trainer', '/mistakes', '/reading', '/dictionary']) {
      await page.goto(path);
      const tabs = page.getByRole('navigation', { name: 'Розділи практики' });
      await expect(tabs).toBeVisible();
      await page.evaluate(() => document.fonts.ready);
      const title = (await page.getByRole('heading', { level: 1, name: 'Практика' }).boundingBox())!;
      const row = (await tabs.boundingBox())!;
      expect(title.x + title.width, `${path}, ${width} px: вкладки праворуч від назви`).toBeLessThan(row.x);
      expect(row.y, `${path}, ${width} px: в одному рядку`).toBeLessThan(title.y + title.height);
      places.push(row.x);
    }
    // смуга прокрутки довгих сторінок зсуває вміст щонайбільше на пів своєї ширини
    expect(Math.max(...places) - Math.min(...places), `${width} px: вкладки не стрибають`).toBeLessThanOrEqual(8);
  }
});

test('планшет і повернутий телефон: вкладки не ширші за екран, нижню панель видно всю', async ({ page }) => {
  for (const [width, height] of [[810, 1080], [1080, 810], [740, 360]]) {
    await page.setViewportSize({ width, height });
    for (const path of ['/', '/lessons', '/trainer', '/dictionary', '/situations', '/profile']) {
      await page.goto(path);
      await expect(page.getByRole('heading', { level: 1 }).first()).toBeVisible();
      expect(await page.evaluate(() => document.documentElement.scrollWidth), `${path}, ${width} px`).toBeLessThanOrEqual(width);
      await expect(page.getByRole('navigation', { name: 'Головна навігація' }).getByRole('link', { name: 'Профіль' })).toBeInViewport({ ratio: 1 });
    }
  }
});

test('комп’ютер: меню збоку, сторінка поруч із ним; урок — без меню; телефон — панель знизу', async ({ page }) => {
  const nav = page.getByRole('navigation', { name: 'Головна навігація' });
  for (const [width, height] of [[1366, 768], [1024, 768]]) {
    await page.setViewportSize({ width, height });
    for (const path of ['/', '/lessons', '/lessons/grammar', '/trainer', '/mistakes/typical', '/reading', '/dictionary', '/situations', '/situations/basics', '/profile', '/profile/progress']) {
      await page.goto(path);
      const title = page.getByRole('heading', { level: 1 }).first();
      await expect(title).toBeVisible();
      const box = (await nav.boundingBox())!;
      expect([box.x, box.y, box.width, box.height], `${path}, ${width} px: меню на всю висоту`).toEqual([0, 0, 232, height]);
      expect((await title.boundingBox())!.x, `${path}, ${width} px: заголовок не під меню`).toBeGreaterThan(232);
      expect(await page.evaluate(() => document.documentElement.scrollWidth), `${path}, ${width} px`).toBeLessThanOrEqual(width);
      await expect(nav.getByRole('link')).toHaveCount(5);
    }
  }
  await nav.getByRole('link', { name: 'Уроки' }).click();
  await expect(page).toHaveURL(/\/lessons$/);
  await expect(nav.getByRole('link', { name: 'Уроки' })).toHaveAttribute('aria-current', 'page');

  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  await expect(nav).toHaveCount(0);
  expect((await page.getByRole('main').boundingBox())!.x + (await page.getByRole('main').boundingBox())!.width / 2).toBeCloseTo(512, -1);

  await page.setViewportSize({ width: 1023, height: 768 });
  await page.goto('/lessons');
  const bottom = (await nav.boundingBox())!;
  expect(Math.round(bottom.y + bottom.height), 'вужче за 1024 px — панель знизу').toBe(768);
  expect(bottom.width).toBe(1023);
});

test('комп’ютер: дві колонки — «Сьогодні», «Уроки», слова уроку; вужче за 1120 px поруч із меню — одна', async ({ page }) => {
  const box = async (l: ReturnType<typeof page.locator>) => (await l.boundingBox())!;
  // Вміст з'являється з невеликим рухом — порівнюємо, коли він зупинився
  const sameRow = (a: ReturnType<typeof page.locator>, b: ReturnType<typeof page.locator>, what: string) =>
    expect(async () => {
      const [first, second] = [await box(a), await box(b)];
      expect(Math.abs(first.y - second.y), what).toBeLessThan(1);
      expect(second.x, what).toBeGreaterThan(first.x + first.width);
    }).toPass({ timeout: 5000 });
  await page.setViewportSize({ width: 1366, height: 768 });
  await page.goto('/');
  const skills = page.getByRole('heading', { name: SKILLS_HEADING });
  const say = page.getByRole('heading', { name: 'Мені потрібно сказати…' });
  await expect(skills).toBeVisible();
  const shown = await page.getByRole('list', { name: SKILLS_HEADING }).getByRole('listitem').allInnerTexts();
  expect(shown.length, 'від одного до трьох умінь').toBeGreaterThan(0);
  expect(shown.length, 'від одного до трьох умінь').toBeLessThanOrEqual(3);
  const left = await box(page.getByRole('main').locator('> div').first());
  expect((await box(skills)).x, 'уміння — праворуч від плану').toBeGreaterThan(left.x + left.width);
  expect((await box(say)).y, '«Мені потрібно сказати» — під уміннями').toBeGreaterThan((await box(skills)).y);

  await page.goto('/lessons');
  const levels = page.getByRole('navigation', { name: 'Рівень' });
  const card = page.locator('button[aria-expanded="true"]').first();
  await expect(card).toBeVisible();
  expect((await box(levels)).x, 'рівень — праворуч від модулів').toBeGreaterThan((await box(card)).x + (await box(card)).width);
  await expect(page.getByText(/^Пройдено \d+ з \d+ уроків$/)).toBeVisible();
  const lessons = page.getByRole('main').getByRole('listitem').getByRole('link');
  await sameRow(lessons.nth(0), lessons.nth(1), 'уроки модуля — у два стовпчики');

  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
  await expect(page.getByRole('heading', WORDS_HEADING)).toBeVisible();
  const words = page.locator('main ol > li'); // у слові є ще й список міток
  await sameRow(words.nth(0), words.nth(1), 'слова уроку — у два стовпчики');

  await page.setViewportSize({ width: 1024, height: 768 });
  await page.goto('/lessons');
  await expect(card).toBeVisible();
  expect((await box(levels)).y + (await box(levels)).height, '1024 px: рівень — над модулями').toBeLessThan((await box(card)).y);
  await page.goto('/');
  await expect(skills).toBeVisible();
  expect((await box(say)).x, '1024 px: дві картки під планом поруч').toBeGreaterThan((await box(skills)).x);
});

test('комп’ютер: діалоги — список і діалог поруч; словник — слово поруч зі списком, без панелі поверх', async ({ page }) => {
  await page.setViewportSize({ width: 1366, height: 768 });
  await page.goto('/situations/basics');
  await page.getByRole('tab', { name: /^Діалоги/ }).click();
  const levels = page.getByRole('group', { name: 'Рівень діалогів' });
  await levels.getByRole('button', { name: 'A0', exact: true }).click();
  const starters = page.locator('button[id^="starter-"]');
  const rows = page.locator('button[id^="dialogue-"]');
  const current = page.locator('button[id^="dialogue-"][aria-current="true"]');
  const lines = page.locator('main section ol > li');
  // Нічого не вибрано — перший діалог уже поруч, адреса без змін
  await expect(lines.nth(1)).toBeVisible();
  await expect(page.getByRole('region').getByRole('heading', { level: 2, name: (await starters.first().locator('span span').first().textContent())!, exact: true })).toBeVisible();
  await expect(page).toHaveURL(/\/situations\/basics$/);
  await page.locator('main button[aria-expanded="false"]').first().click();

  const id = (await rows.nth(5).getAttribute('id'))!;
  const title = (await rows.nth(5).locator('span span').first().textContent())!;
  await rows.nth(5).click();
  await expect(page.getByRole('region', { name: title, exact: true }).getByRole('heading', { level: 2, name: title })).toBeVisible();
  await expect(page).toHaveURL(new RegExp(`\\?d=${id.replace('dialogue-', '')}$`));
  await expect(page.getByRole('tab', { name: /^Діалоги/, selected: true })).toBeVisible();
  await expect(rows.first()).toBeVisible();
  await page.getByRole('button', { name: /^Далі: / }).click();
  await expect(current).toHaveId((await rows.nth(6).getAttribute('id'))!);

  // Інший рівень — інші діалоги, перший уже поруч; «Фрази» прибирають діалог з адреси
  await levels.getByRole('button', { name: 'A1', exact: true }).click();
  await expect(page.locator(`[id="starter-${id.replace('dialogue-', '')}"]`)).toHaveCount(0);
  await expect(page.locator('button[id^="starter-"][aria-current="true"]')).toHaveCount(1);
  await expect(page).toHaveURL(/\/situations\/basics$/);
  await starters.nth(1).click();
  await expect(page).toHaveURL(/\?d=/);
  await page.getByRole('tab', { name: /^Фрази/ }).click();
  await expect(page).toHaveURL(/\/situations\/basics$/);
  await expect(page.getByRole('button', { name: 'Перевір себе' })).toBeVisible();

  await page.goto('/dictionary');
  const words = page.getByRole('main').getByRole('listitem').getByRole('button', { name: /Відкрити картку слова$/ });
  await expect(words.first()).toHaveAttribute('aria-current', 'true');
  const lemma = (await words.nth(2).getAttribute('aria-label'))!.split(' — ')[0];
  await words.nth(2).click();
  await expect(page.getByRole('region', { name: lemma, exact: true })).toBeVisible();
  await expect(words.nth(2)).toHaveAttribute('aria-current', 'true');
  await expect(page.getByRole('dialog')).toHaveCount(0);
  // Новий пошук без вибраного слова — поруч перше знайдене
  await page.getByLabel('Пошук слова').fill('pomidor');
  await expect(page.getByRole('region', { name: 'pomidor', exact: true })).toBeVisible();
});

test('iPad горизонтально: дві колонки на «Сьогодні», «Уроках», у діалогах і «Словнику»; вертикально — одна', async ({ page }) => {
  for (const [width, height] of [[1133, 744], [1180, 820]]) {
    await page.setViewportSize({ width, height });
    /** `right` — праворуч від `left`, сторінка не ширша за екран */
    const beside = async (left: ReturnType<typeof page.locator>, right: ReturnType<typeof page.locator>, what: string) => {
      await expect(right).toBeVisible();
      await expect(left).toBeVisible();
      const [l, r] = [(await left.boundingBox())!, (await right.boundingBox())!];
      expect(r.x, `${what}, ${width} px`).toBeGreaterThanOrEqual(l.x + l.width);
      expect(await page.evaluate(() => document.documentElement.scrollWidth), `${what}, ${width} px`).toBeLessThanOrEqual(width);
    };
    await page.goto('/');
    await beside(page.getByRole('main').locator('> div').first(), page.getByRole('heading', { name: SKILLS_HEADING }), 'уміння поруч із планом');
    await page.goto('/lessons');
    await beside(page.locator('button[aria-expanded="true"]').first(), page.getByRole('navigation', { name: 'Рівень' }), 'рівень поруч із модулями');
    await page.goto('/situations/basics');
    await page.getByRole('tab', { name: /^Діалоги/ }).click();
    await beside(page.locator('button[id^="starter-"]').first(), page.locator('main section ol > li').first(), 'діалог поруч зі списком');
    await page.goto('/dictionary');
    await beside(page.getByRole('main').getByRole('listitem').first(), page.getByRole('main').getByRole('region'), 'слово поруч зі списком');
  }

  // Повернули вертикально: вибраний діалог — на весь екран, «Назад» — до списку
  await page.goto('/situations/basics');
  await page.getByRole('tab', { name: /^Діалоги/ }).click();
  const rows = page.locator('button[id^="starter-"]');
  await rows.nth(2).click();
  await expect(page).toHaveURL(/\?d=/);
  await page.setViewportSize({ width: 820, height: 1180 });
  await expect(rows.first()).toBeHidden();
  await expect(page.locator('main section ol > li').first()).toBeVisible();
  await page.getByRole('button', { name: 'Назад' }).click();
  await expect(rows.first()).toBeVisible();
  await expect(page).toHaveURL(/\/situations\/basics$/);
});

test('«Типові помилки»: список з поясненнями → категорія → вправа з неї → назад до категорії; телефон і планшет', async ({ page }) => {
  for (const [width, height] of [[360, 740], [820, 1180], [1180, 820]]) {
    await page.setViewportSize({ width, height });
    await page.goto('/mistakes/typical');
    // перша картка вже відкрита — пояснення видно без вправи
    await expect(page.getByRole('main').getByRole('button', { expanded: true })).toHaveCount(1);
    await expect(page.getByRole('link', { name: /^Перевірити себе · \d+ питан/ })).toBeVisible();
    expect(await page.evaluate(() => document.documentElement.scrollWidth), `ширина сторінки при ${width}`).toBeLessThanOrEqual(width);
  }

  await expect(async () => {
    await page.getByRole('group', { name: 'Категорія помилок' }).getByRole('button', { name: /^Рід/ }).click();
    await expect(page).toHaveURL(/category=gender/, { timeout: 2000 });
  }).toPass();
  const cards = page.getByRole('main').getByRole('listitem');
  const card = cards.first();
  await card.getByRole('button', { expanded: false }).click();
  await expect(card.getByRole('button', { name: /^Прослухати/ }).first()).toBeVisible();
  // правильні речення категорії — щоб відповісти правильно й не додавати помилок тестовому акаунту
  const correct = await page.getByRole('main').locator('span[lang="hr"].font-semibold').allTextContents();

  await page.getByRole('link', { name: /^Перевірити себе/ }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Перевірити себе' })).toBeVisible();
  await expect(page.getByRole('navigation', { name: 'Головна навігація' })).toHaveCount(0);
  const options = page.getByRole('group', { name: 'Варіанти відповіді' }).getByRole('button');
  await expect(options).toHaveCount(2);
  const right = (await options.allTextContents()).find((t) => correct.includes(t.trim()));
  expect(right, 'правильний варіант — зі списку категорії').toBeTruthy();
  await page.getByRole('button', { name: right!.trim(), exact: true }).click();
  await expect(page.getByText('Правильно!')).toBeVisible();
  await expect(page.getByRole('button', { name: /^(Далі|Завершити)$/ })).toBeVisible();

  await page.getByRole('button', { name: 'Назад' }).click();
  await expect(page).toHaveURL(/\/mistakes\/typical\?category=gender$/);
  await expect(page.getByRole('button', { name: /^Рід/, pressed: true })).toBeVisible();
});

test('слова A1 і A2 теж порціями: до 7 слів, далі запитання з 4 варіантами', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 740 });
  // A1, урок 89 «Краї Хорватії»; A2.15 «Історія створення ЄС» — перед словами ще історія
  for (const id of ['8633c234-d638-57f1-ad92-1c78be43fb07', 'c53cefd4-64e0-57f1-a507-9fd2189b760f']) {
    await page.goto(`/lesson/${id}`);
    await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
    const words = page.getByRole('heading', { name: 'Нові слова' });
    const story = page.getByRole('button', { name: 'Далі: хто є хто' });
    await expect(words.or(story)).toBeVisible();
    if (await story.isVisible()) {
      await stepTo(page, 'Далі: хто є хто', page.getByRole('heading', { name: 'Хто є хто' }));
      await stepTo(page, 'До слів уроку', words);
    }
    // вкладки «Етапи уроку» в уроці з історією — теж ol, їх не рахуємо
    const shown = await page.locator('main ol:not([aria-label]) > li').count();
    expect(shown).toBeGreaterThan(2);
    expect(shown).toBeLessThanOrEqual(7);
    await stepTo(page, 'Перевірити себе', page.getByRole('banner').getByText('Слова · 1 з 4'));
    await expect(page.getByRole('group', { name: 'Варіанти відповіді' }).getByRole('button')).toHaveCount(4);
    expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth), 'не ширше за екран').toBeLessThanOrEqual(0);
  }
});

test('урок з історією: текст із малюнком → «Хто є хто» → слова; «Назад» і «Продовжити» повертають туди ж', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 740 });
  await page.goto('/lesson/c53cefd4-64e0-57f1-a507-9fd2189b760f'); // A2.15 «Історія створення ЄС»
  await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
  const tabs = page.getByRole('list', { name: 'Етапи уроку' });
  await expect(tabs.or(page.getByRole('heading', WORDS_HEADING))).toBeVisible();
  test.skip(!(await tabs.isVisible()), 'історії ще немає в базі: пакет M37 чекає на запуск');

  await expect(tabs.locator('[aria-current="step"]')).toHaveText('Історія');
  await expect(page.locator('main figure img').first()).toHaveJSProperty('complete', true);
  expect(await page.locator('main figure img').first().evaluate((i: HTMLImageElement) => i.naturalWidth), 'малюнок завантажився').toBeGreaterThan(0);
  expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth), 'не ширше за екран').toBeLessThanOrEqual(0);
  // Вкладки — в один рядок і на найвужчому телефоні
  const tops = await tabs.getByRole('listitem').evaluateAll((els) => els.map((e) => Math.round(e.getBoundingClientRect().top)));
  expect(new Set(tops).size).toBe(1);

  await page.getByRole('button', { name: 'ugljen', exact: true }).first().click();
  const sheet = page.getByRole('dialog', { name: 'Слово «ugljen»' });
  await expect(sheet).toBeInViewport();
  await sheet.getByRole('button', { name: 'Закрити переклад' }).click();

  await page.getByRole('button', { name: 'Далі: хто є хто' }).click();
  await expect(page.getByRole('heading', { name: 'Robert Schuman' })).toBeVisible();
  await page.reload();
  await expect(page.getByText('Ви зупинилися тут: історія')).toBeVisible();
  await page.getByRole('button', { name: 'Продовжити', exact: true }).click();
  await expect(page.getByRole('heading', { name: 'Хто є хто' })).toBeVisible();
  await page.waitForTimeout(400); // другий дотик одразу після кроку вважається випадковим
  await page.getByRole('button', { name: 'До слів уроку' }).click();
  await expect(page.getByRole('heading', WORDS_HEADING)).toBeVisible();
  await page.waitForTimeout(400);
  await page.getByRole('button', { name: 'Назад', exact: true }).click();
  await expect(page.getByRole('heading', { name: 'Хто є хто' })).toBeVisible();
});

test('урок з історією: фото завантажуються разом з уроком, з підписом і посиланням на ліцензію', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 740 });
  await page.goto('/lesson/c71597ab-1dac-5b9d-a304-b389f93a420a'); // A2.11 «Клапа, тамбурица й спадщина ЮНЕСКО»
  await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
  const tabs = page.getByRole('list', { name: 'Етапи уроку' });
  await expect(tabs.or(page.getByRole('heading', WORDS_HEADING))).toBeVisible();
  test.skip(!(await tabs.isVisible()), 'історії ще немає в базі: пакет 20270102 чекає на запуск');

  const photos = page.locator('main figure img');
  await expect(photos).toHaveCount(5);
  await expect.poll(() => photos.evaluateAll((els) => els.filter((i) => (i as HTMLImageElement).naturalWidth > 0).length), { message: 'усі фото завантажились' }).toBe(5);
  expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth), 'не ширше за екран').toBeLessThanOrEqual(0);
  const license = page.getByRole('link', { name: /^Ліцензія/ });
  await expect(license).toHaveCount(5);
  await expect(license.first()).toHaveAttribute('href', 'https://creativecommons.org/licenses/by-sa/3.0/');
  expect((await license.first().boundingBox())?.height ?? 0, 'зона дотику').toBeGreaterThanOrEqual(44);
});

test('місце в уроці: закрили посеред вправ — «Продовжити» з тієї самої вправи, «Почати спочатку» — зі слів', async ({ page }) => {
  test.slow();
  const lessonUrl = `/lesson/${TEST_LESSON_ID}`;
  await page.goto(lessonUrl);
  await page.getByRole('button', { name: 'Почати урок' }).click();
  const third = page.getByText(/Вправа 3 з \d+/);
  await walkThroughLesson(page, third);
  await expect(third).toBeVisible();
  const counter = (await third.textContent())?.trim() ?? '';

  await page.reload();
  await expect(page.getByText(/^Ви зупинилися тут: вправи, 3 з \d+$/)).toBeVisible();
  await page.getByRole('button', { name: 'Продовжити', exact: true }).click();
  await expect(third).toHaveText(counter);

  await page.goto(lessonUrl);
  await page.getByRole('button', { name: 'Почати спочатку' }).click();
  await expect(page.getByRole('heading', WORDS_HEADING)).toBeVisible();
  await walkThroughLesson(page, page.getByText(/Вправа \d+ з \d+/));
  await expect(page.getByText(/Вправа 1 з \d+/)).toBeVisible();
});

test('«Прослухайте і складіть фразу» без мережі: пояснення і «Пропустити» без помилки (§76)', async ({ page, context }) => {
  test.slow();
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await page.getByRole('button', { name: 'Почати урок' }).click();
  const title = page.getByText('Прослухайте і складіть фразу');
  await walkThroughLesson(page, title);
  await expect(title).toBeVisible();
  const counter = page.getByText(/Вправа \d+ з \d+/);
  const before = await counter.textContent();

  await context.setOffline(true);
  try {
    await expect(page.getByRole('status').filter({ hasText: 'Аудіо доступне з інтернетом.' })).toBeVisible();
    await expect(page.getByRole('button', { name: 'Прослухати фразу' })).toBeDisabled();
    await expect(page.getByRole('button', { name: 'Не знаю — показати', exact: true })).toHaveCount(0);
    await page.getByRole('button', { name: 'Пропустити', exact: true }).click();
    // одразу наступна вправа, без «Ще раз запитаємо наприкінці» — пропуск не помилка
    await expect(counter).not.toHaveText(before ?? '');
    await expect(page.getByText('Ще раз запитаємо наприкінці.')).toHaveCount(0);
  } finally {
    await context.setOffline(false);
  }
});

test.describe('«Сьогодні» на iPhone', () => {
  // Chromium з адресою браузера iPhone: Safari не можна запустити, але логіка підказки дивиться саме на неї
  test.use({
    userAgent:
      'Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.1 Mobile/15E148 Safari/604.1',
  });

  test('підказка «Додати на початковий екран» (§76): кроки в Safari, «Не зараз» ховає', async ({ page }) => {
    // Підказка — після першого уроку: попередній тест щойно пройшов урок (серія ≥ 1)
    await page.goto('/');
    const hint = page.getByTestId('install-hint');
    await expect(hint).toBeVisible();
    await expect(hint.getByRole('heading', { name: 'Додайте застосунок на початковий екран' })).toBeVisible();
    await expect(hint.getByRole('list', { name: 'Як додати на iPhone' })).toContainText('«На початковий екран»');
    await expect(hint.getByRole('button', { name: 'Встановити' })).toHaveCount(0);

    await hint.getByRole('button', { name: 'Не зараз' }).click();
    await expect(hint).toBeHidden();
    await page.reload();
    await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
    await expect(page.getByTestId('install-hint')).toHaveCount(0);
  });
});

test('«План на сьогодні»: головна мета → план; практика під мету → галочка в плані', async ({ page }) => {
  await page.goto('/');
  const picker = page.getByTestId('goal-picker');
  const plan = page.getByTestId('day-plan');
  await expect(picker.or(plan)).toBeVisible();
  // лише найперший запуск: акаунт має кілька цілей, а головної ще не обирав
  if (await picker.isVisible()) await picker.getByRole('button', { name: 'Побут і повсякденне життя' }).click();
  await expect(plan.getByRole('heading', { name: 'План на сьогодні' })).toBeVisible();
  await expect(plan.getByText(/^Мета: .+ хв на день$/)).toBeVisible();
  await expect(plan.getByRole('listitem').first()).toBeVisible();

  await plan.getByRole('button', { name: 'Змінити мету' }).click();
  await expect(picker.getByRole('link', { name: 'Інші цілі й хвилини на день' })).toHaveAttribute('href', '/profile#learning');
  await picker.getByRole('button', { name: 'Закрити' }).click();
  await expect(plan).toBeVisible();

  // Практику відкриваємо за адресою: що саме в плані, залежить від пройденого й від попередніх запусків
  const key = 'phr_daily_life_A0_0';
  await page.goto(`/practice?item=${key}`);
  await expect(page.getByRole('heading', { level: 1, name: 'Фрази для вашої мети' })).toBeVisible();
  const total = Number(await page.getByRole('progressbar', { name: 'Прогрес практики' }).getAttribute('aria-valuemax'));
  expect(total).toBeGreaterThan(1);
  for (let i = 0; i < total; i++) {
    await page.getByRole('button', { name: 'Показати' }).click();
    await page.getByRole('button', { name: i === 0 ? 'Ще ні' : 'Згадалося' }).click();
  }
  await expect(page.getByText(`Згадали самі: ${total - 1} з ${total}.`)).toBeVisible();
  await expect(page.getByRole('link', { name: 'До плану' })).toHaveAttribute('href', '/');

  // Подія йде у фоні, тож план перечитуємо, доки сервер її побачить
  await expect(async () => {
    await page.goto('/');
    await expect(plan.locator(`a[href*="${key}"]`)).toContainText('зроблено', { timeout: 3_000 });
  }).toPass({ timeout: 30_000 });

  await page.goto('/practice?item=nema');
  await expect(page.getByRole('heading', { name: 'Практику не знайдено' })).toBeVisible();
});

test('«Повідомити про помилку»: слово з екрана уроку → причина → «Дякуємо»; без мережі — у чергу; «Написати нам» — у профілі', async ({ page, context }) => {
  await page.setViewportSize({ width: 360, height: 740 });
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
  await expect(page.getByRole('heading', { name: 'Нові слова' })).toBeVisible();

  const flag = page.getByRole('button', { name: 'Повідомити про помилку' });
  const sheet = page.getByRole('dialog', { name: 'Повідомити про помилку' });
  const send = sheet.getByRole('button', { name: 'Надіслати' });
  await flag.click();
  await expect(send).toBeDisabled();
  await expect(send, 'кнопку видно, поки причини гортаються').toBeInViewport({ ratio: 1 });
  await sheet.getByRole('combobox', { name: 'Про що саме?' }).selectOption({ index: 1 });
  await sheet.getByRole('radio', { name: 'Інше' }).check();
  await expect(send, '«Інше» — лише зі словами').toBeDisabled();
  await sheet.getByRole('radio', { name: 'Помилка в перекладі' }).check();
  await sheet.getByRole('textbox').fill('Автотест: перевірка кнопки');
  await send.click();
  await expect(sheet.getByRole('status')).toContainText('Дякуємо!', { timeout: 15_000 });
  await sheet.getByRole('button', { name: 'Готово' }).click();
  await expect(sheet).toHaveCount(0);
  await expect(page.getByRole('heading', { name: 'Нові слова' }), 'урок на тому самому місці').toBeVisible();

  // Панель уже завантажено, мережі немає: повідомлення чекає в черзі, а не губиться
  await context.setOffline(true);
  try {
    await flag.click();
    await sheet.getByRole('radio', { name: 'Помилка в хорватській' }).check();
    await send.click();
    await expect(sheet.getByRole('status')).toContainText('Надішлемо, щойно з’явиться інтернет');
    expect(await queuedKinds(page)).toContain('content_report');
    await page.keyboard.press('Escape');
    await expect(sheet).toHaveCount(0);
  } finally {
    await context.setOffline(false);
  }

  await page.goto('/profile');
  await page.getByRole('button', { name: /^Написати нам/ }).click();
  await expect(page.getByRole('dialog', { name: 'Написати нам' }).getByRole('radio')).toHaveCount(3);
});

test('урок, якого немає: «Урок не знайдено» і шлях до уроків', async ({ page }) => {
  await page.goto('/lesson/00000000-0000-0000-0000-000000000000');
  await expect(page.getByRole('heading', { name: 'Урок не знайдено' })).toBeVisible();
  await expect(page.getByRole('link', { name: 'До уроків' })).toHaveAttribute('href', '/lessons');
});

test('читання: список → текст відкривається', async ({ page }) => {
  await openFirstReadingText(page);
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
});

test('словник: пошук → картка слова → «Додати в повторення»', async ({ page }) => {
  await page.goto('/dictionary');
  await expect(page).toHaveTitle('Словник · Croatia survival');
  await page.getByLabel('Пошук слова').fill('pomidor');
  await page.getByRole('button', { name: /^pomidor — .*Відкрити картку слова/ }).click();
  const sheet = page.getByRole('dialog', { name: 'pomidor' });
  await expect(sheet).toBeVisible();
  await expect(sheet).toContainText('регіонально');
  // тестовий акаунт міг додати слово в минулому запуску; кнопка з'являється, лише коли відомо, що слова ще немає в повтореннях
  const add = sheet.getByRole('button', { name: 'Додати в повторення' });
  const status = sheet.getByRole('status');
  await expect(add.or(status)).toBeVisible();
  if (await add.isVisible()) {
    await add.click();
    await expect(status).toContainText('Додано в повторення');
  } else {
    await expect(status).toContainText('вже вчите');
  }
  await page.keyboard.press('Escape');
  await expect(sheet).toBeHidden();
  await expect(page.getByRole('button', { name: /^pomidor — .*вчу\. Відкрити картку слова/ })).toBeVisible();
});

test('словник: слова немає — далматинець з лупою, порада й озвучена репліка', async ({ page }) => {
  await page.goto('/dictionary');
  await page.getByLabel('Пошук слова').fill('zzqxw');
  await expect(page.getByRole('heading', { name: 'Слів не знайдено' })).toBeVisible();
  const scene = page.locator('img[src^="/mascot/scenes/no-word-"]');
  await expect(scene).toBeVisible();
  expect(await scene.evaluate((img: HTMLImageElement) => img.naturalWidth)).toBeGreaterThan(0);
  await expect(page.getByText('Nema te riječi!')).toHaveAttribute('lang', 'hr');
  await expect(page.getByRole('button', { name: 'Прослухати', exact: true })).toBeVisible();
});

test('теми A0–A2 — малюнками, а не емодзі; усі файли завантажено', async ({ page }) => {
  // модулі рівня (A0.12–A0.14 і A2.15 — поза рівнем) і кубок фінальної перевірки
  for (const [level, count] of [['A0', 15], ['A1', 14], ['A2', 16]] as const) {
    await page.goto(`/lessons?level=${level}`);
    const art = page.locator('main img[src^="/topics/"]');
    await expect(art, level).toHaveCount(count);
    await expect.poll(() => art.evaluateAll((all) => all.every((img) => (img as HTMLImageElement).naturalWidth > 0)), level).toBe(true);
  }
});

test('ситуації — малюнками: у кожного рядка свій файл, і його завантажено', async ({ page }) => {
  await page.goto('/situations');
  const rows = page.locator('a[href^="/situations/"]');
  await expect(page.getByRole('link', { name: /^Пісні/ })).toBeVisible();
  const count = await rows.count();
  expect(count).toBeGreaterThan(10);
  const art = rows.locator('img[src^="/topics/"]');
  await expect(art).toHaveCount(count);
  expect(new Set(await art.evaluateAll((all) => all.map((img) => img.getAttribute('src')))).size).toBe(count);
  await expect.poll(() => art.evaluateAll((all) => all.every((img) => (img as HTMLImageElement).naturalWidth > 0))).toBe(true);
});

test('словник: позначка категорії на картці й фільтр «Категорія»', async ({ page }) => {
  await page.goto('/dictionary');
  // Рівень і категорія — у панелі «Фільтри» (UI-008)
  const categories = page.getByRole('dialog', { name: 'Фільтри' }).getByRole('group', { name: 'Категорія слів' });
  const chosen = page.getByRole('group', { name: 'Обрані фільтри' });
  const choose = async (name: string) => {
    await page.getByRole('button', { name: /^Фільтри/ }).click();
    await categories.getByRole('button', { name, exact: true }).click();
    await expect(categories.getByRole('button', { name, exact: true, pressed: true })).toBeVisible();
    await page.getByRole('button', { name: 'Показати слова' }).click();
    await expect(categories).toBeHidden();
  };
  await page.getByRole('button', { name: 'Фільтри', exact: true }).click();
  await expect(categories.getByRole('button', { name: 'Усі', pressed: true })).toBeVisible();
  await page.keyboard.press('Escape');
  await expect(categories).toBeHidden();
  await expect(page.getByRole('button', { name: 'Фільтри', exact: true })).toBeFocused();

  // Сленг + пошук: обидві умови разом (два «or» у запиті до бази)
  await choose('Сленг');
  await expect(page.getByRole('button', { name: 'Фільтри · 1' })).toBeVisible();
  await expect(chosen.getByRole('button', { name: 'Прибрати фільтр: Сленг' })).toBeVisible();
  await page.getByLabel('Пошук слова').fill('onak');
  const row = page.getByRole('button', { name: /^onak — .*сленг.*Відкрити картку слова/ });
  await expect(row).toBeVisible();
  await row.click();
  const sheet = page.getByRole('dialog', { name: 'onak' });
  await expect(sheet.getByRole('list', { name: /Категорія: сленг, регіонально · Загреб/ })).toBeVisible();
  await page.keyboard.press('Escape');

  // Інша категорія — слова немає, кнопка повертає всі категорії
  await choose('Ідіоми');
  await expect(page.getByRole('heading', { name: 'Слів не знайдено' })).toBeVisible();
  await page.getByRole('button', { name: 'Показати всі категорії' }).click();
  await expect(chosen).toHaveCount(0);
  await expect(row).toBeVisible();
});

test('читання: «Далі почитайте» або «усе прочитано», прочитані — згорнуті', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 740 });
  await page.goto('/reading?level=A2');
  const next = page.getByTestId('reading-next');
  await expect(next.or(page.getByTestId('reading-all-read'))).toBeVisible();
  if ((await next.count()) > 0) {
    // Текст із картки не повторюється в списку нижче
    const href = (await next.getByRole('link', { name: 'Читати' }).getAttribute('href'))!;
    await expect(page.locator(`a[href="${href}"]`)).toHaveCount(1);
  }
  const read = page.locator('details a[href^="/reading/"]');
  if (await openReadTexts(page)) {
    await expect(read.first()).toBeVisible();
    await expect(read.first()).toContainText('прочитано');
  }
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);
});

test('словник: рівень у «Фільтрах» — лише зі словами; обраний прибирається дотиком', async ({ page }) => {
  await page.goto('/dictionary');
  await page.getByRole('button', { name: 'Фільтри', exact: true }).click();
  const levels = page.getByRole('dialog', { name: 'Фільтри' }).getByRole('group', { name: 'Рівень слів' });
  for (const l of ['Усі', 'A0', 'A1', 'A2', 'B1']) await expect(levels.getByRole('button', { name: l, exact: true })).toBeVisible();
  await levels.getByRole('button', { name: 'A2', exact: true }).click();
  await page.getByRole('button', { name: 'Показати слова' }).click();
  await expect(page.getByRole('heading', { level: 2, name: /^A2 · / })).toBeVisible();
  await page.getByRole('button', { name: 'Прибрати фільтр: A2' }).click();
  await expect(page.getByRole('heading', { level: 2, name: 'Усі слова' })).toBeVisible();
});

test('ситуація: діалоги фільтруються за рівнем', async ({ page }) => {
  await page.goto('/situations/basics');
  // Вкладки — не менші за 44 px (§98), нижня панель непрозора
  expect((await page.getByRole('tab', { name: /^Діалоги/ }).boundingBox())!.height).toBeGreaterThanOrEqual(44);
  const nav = page.getByRole('navigation', { name: 'Головна навігація' });
  expect(await nav.evaluate((el) => getComputedStyle(el).backgroundColor)).not.toMatch(/\/|rgba/);
  await page.getByRole('tab', { name: /^Діалоги/ }).click();
  const levels = page.getByRole('group', { name: 'Рівень діалогів' });
  // Один рівень вибрано завжди; у списку — лише його діалоги, і вибір лишається після «Назад»
  await expect(levels.getByRole('button', { pressed: true })).toHaveCount(1);
  const starters = page.locator('button[id^="starter-"]');
  let before = '';
  for (const level of ['A0', 'A1']) {
    await levels.getByRole('button', { name: level, exact: true }).click();
    await expect(levels.getByRole('button', { pressed: true })).toHaveText(level);
    const id = (await starters.first().getAttribute('id'))!;
    expect(id).not.toBe(before);
    before = id;
    await starters.first().click();
    await expect(page.locator('main section').getByText(level, { exact: true })).toBeVisible();
    await page.getByRole('button', { name: 'Назад' }).click();
    await expect(levels.getByRole('button', { pressed: true })).toHaveText(level);
    await expect(starters.first(), 'фокус — на тому самому рядку').toBeFocused();
  }
});

test('ситуація на телефоні: розмова з AI і вправи видно без прокручування, смуга не закриває останню фразу', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 740 });
  await page.goto('/situations/small_talk');
  await expect(page.getByRole('heading', { level: 1, name: 'Дружня розмова' })).toBeVisible();
  const talk = page.getByRole('link', { name: 'Почати розмову' });
  const check = page.getByRole('button', { name: 'Перевір себе' });
  await expect(talk).toBeInViewport({ ratio: 1 });
  await expect(check).toBeInViewport({ ratio: 1 });
  expect((await check.boundingBox())!.height, 'підпис в один рядок').toBeLessThanOrEqual(50);
  await page.evaluate(() => window.scrollTo(0, document.documentElement.scrollHeight));
  const last = (await page.getByRole('main').getByRole('listitem').last().boundingBox())!;
  expect(last.y + last.height, 'остання фраза — над смугою').toBeLessThanOrEqual((await check.boundingBox())!.y);
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);
});

test('ситуація: діалоги — спершу назви; відкритий діалог, наступний і «Назад» до того самого рядка', async ({ page }) => {
  await page.goto('/situations/basics');
  await page.getByRole('tab', { name: /^Діалоги/ }).click();
  await page.getByRole('group', { name: 'Рівень діалогів' }).getByRole('button', { name: 'A0', exact: true }).click();
  await expect(page.getByRole('heading', { level: 2, name: 'Почніть із цих' })).toBeVisible();
  // Теми розгортаються на місці: разом у них — усі діалоги рівня
  const rows = page.locator('button[id^="dialogue-"]');
  await expect(rows).toHaveCount(0);
  const closed = page.locator('main button[aria-expanded="false"]');
  for (let left = await closed.count(); left > 0; left--) await closed.first().click();
  await expect(closed).toHaveCount(0);
  expect(await rows.count()).toBeGreaterThan(10);
  await expect(page.locator('section[aria-labelledby="dialogues-topics"] > div').first()).toHaveText(`За темами${await rows.count()}`);

  const row = rows.nth(8);
  const id = (await row.getAttribute('id'))!.replace('dialogue-', '');
  await row.click();
  await expect(page).toHaveURL(new RegExp(`\\?d=${id}$`));
  await expect(page.getByRole('tab')).toHaveCount(0);
  // Репліки приходять, коли діалог відкрили, — рівно стільки, скільки їх у базі
  const lines = page.locator('main ol > li');
  await expect(lines.nth(1)).toBeVisible();
  const answer = (await (await page.request.get(`/api/dialogues/${id}`)).json()) as { total: number; turns: unknown[] };
  expect(answer.turns).toHaveLength(answer.total);
  await expect(lines).toHaveCount(answer.total);
  const translation = lines.first().locator('p').nth(1);
  await expect(translation).toBeVisible();
  await page.getByRole('button', { name: 'Без перекладу' }).click();
  await expect(translation).toHaveCount(0);

  // Наступний діалог замінює цей в історії: один крок «Назад» — і знову список
  await page.getByRole('button', { name: /^Далі: / }).click();
  await expect(page).not.toHaveURL(new RegExp(id));
  await page.goBack();
  await expect(page).toHaveURL(/\/situations\/basics$/);
  await expect(page.getByRole('tab', { name: /^Діалоги/, selected: true })).toBeVisible();
  await expect(rows.nth(9)).toBeFocused();

  // За посиланням репліки вже на сторінці, без окремого запиту; «Назад» у шапці веде до списку, а не з ситуації
  const asked: string[] = [];
  page.on('request', (r) => r.url().endsWith(`/api/dialogues/${id}`) && asked.push(r.url()));
  await page.goto(`/situations/basics?d=${id}`);
  await expect(lines).toHaveCount(answer.total);
  expect(asked).toEqual([]);
  await page.getByRole('button', { name: 'Назад' }).click();
  await expect(page.locator(`[id="dialogue-${id}"]`), 'тема цього діалогу вже розгорнута').toBeVisible();
  await expect(page).toHaveURL(/\/situations\/basics$/);
});

test.describe('ситуація: репліки з помилкою', () => {
  // Без service worker: його запити page.route не перехоплює, і збій, який підставляє тест, до сторінки не дійшов би
  test.use({ serviceWorkers: 'block' });

  test('ситуація: репліки не прийшли або прийшли не всі — повідомлення й «Спробувати ще раз», а не обрізаний діалог', async ({ page }) => {
    let broken: 'cut' | 'down' | null = 'cut';
    await page.route('**/api/dialogues/*', async (route) => {
      if (broken === 'down') return route.abort('internetdisconnected');
      if (!broken) return route.continue();
      const res = await route.fetch();
      const body = (await res.json()) as { total: number; turns: unknown[] };
      return route.fulfill({ response: res, json: { ...body, turns: body.turns.slice(0, -1) } });
    });
    await page.goto('/situations/basics');
    await page.getByRole('tab', { name: /^Діалоги/ }).click();
    await page.locator('button[id^="starter-"]').first().click();
    const failed = page.getByRole('heading', { name: 'Не вдалося завантажити діалог' });
    const lines = page.locator('main ol > li');
    await expect(failed, 'бракує останньої репліки').toBeVisible();
    await expect(lines).toHaveCount(0);

    broken = 'down';
    await page.getByRole('button', { name: 'Спробувати ще раз' }).click();
    await expect(failed, 'немає зв’язку').toBeVisible();

    broken = null;
    await page.getByRole('button', { name: 'Спробувати ще раз' }).click();
    await expect(lines.nth(1)).toBeVisible();
    await expect(failed).toBeHidden();
  });
});

test('ситуація: довгий список фраз фільтрується за рівнем, «Перевір себе» — лише вибрані', async ({ page }) => {
  await page.goto('/situations/administration');
  await expect(page.getByRole('tab', { name: /^Фрази/, selected: true })).toBeVisible();
  const levels = page.getByRole('group', { name: 'Рівень фраз' });
  await expect(levels.getByRole('button', { name: /^Усі · \d+$/, pressed: true })).toBeVisible();

  const a1 = levels.getByRole('button', { name: /^A1 · \d+$/ });
  const count = Number((await a1.textContent())?.split('·')[1]?.trim());
  await a1.click();
  await expect(levels.getByRole('button', { name: /^A1 · \d+$/, pressed: true })).toBeVisible();
  await expect(page.getByText(new RegExp(`^${count} фраз.* · рівень A1$`))).toBeVisible();

  await page.getByRole('button', { name: 'Перевір себе' }).click();
  await expect(page.getByText(`1 / ${count}`, { exact: true })).toBeVisible();
  await page.getByRole('button', { name: 'Завершити' }).click();

  await levels.getByRole('button', { name: /^Усі · \d+$/ }).click();
  await expect(page.getByText(/ · рівень A1$/)).toBeHidden();
});

test('профіль: коротко про прогрес → «Мій прогрес» і назад; талісман — у панелі знизу', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 740 });
  await page.goto('/profile');
  for (const name of ['Навчання', 'Акаунт']) await expect(page.getByRole('heading', { level: 2, name, exact: true })).toBeVisible();
  await expect(page.getByRole('list', { name: 'Дні занять за тиждень' }).getByRole('listitem')).toHaveCount(7);
  // дні — завжди з понеділка
  await expect(page.getByRole('list', { name: 'Дні занять за тиждень' }).getByRole('listitem').first()).toContainText('Пн');
  await expect(page.getByRole('heading', { name: 'Навчання цього тижня' })).toHaveCount(0);

  await page.getByRole('button', { name: /^Талісман/ }).click();
  const sheet = page.getByRole('dialog', { name: 'Талісман' });
  await expect(sheet.getByRole('radio')).toHaveCount(3);
  await page.keyboard.press('Escape');
  await expect(sheet).toHaveCount(0);

  await page.getByRole('link', { name: 'Мій прогрес докладно' }).click();
  await expect(page).toHaveURL(/\/profile\/progress$/);
  await expect(page.getByRole('heading', { level: 1, name: 'Мій прогрес' })).toBeVisible();
  await expect(page.getByRole('heading', { level: 2, name: 'Навчання цього тижня' })).toBeVisible();
  await expect(page.getByRole('table').getByRole('rowheader').first()).toContainText('Пн');
  await expect(page.getByText('повторити зараз')).toBeVisible();
  await expect(page.getByRole('heading', { level: 2, name: 'Навички' })).toBeVisible();
  await expect(page.getByRole('link', { name: 'До перевірок рівня' })).toHaveAttribute('href', '/lessons/tests');
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);
  await page.getByRole('button', { name: 'Назад' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Профіль' })).toBeVisible();
});

test('профіль → «Навчання»: кожен рядок відкриває свою панель; хвилини зберігаються без онбордингу', async ({ page }) => {
  await page.goto('/profile#learning');
  const learning = page.locator('#learning');
  const panel = page.getByRole('dialog');
  const open = (row: RegExp) => learning.getByRole('button', { name: row }).click();

  await open(/^Рівень і тест рівня/);
  await expect(panel.getByRole('heading', { name: 'Рівень' })).toBeVisible();
  for (const l of ['A0', 'A1', 'A2']) await expect(panel.getByRole('radio', { name: new RegExp(`${l}$`) })).toBeVisible();
  await expect(panel.getByRole('link', { name: /^Пройти/ })).toHaveAttribute('href', '/onboarding?test=1');
  await page.keyboard.press('Escape');

  await open(/^Мета/);
  await expect(panel.getByRole('heading', { name: 'Мета' })).toBeVisible();
  await expect(panel.getByRole('group', { name: 'Мета навчання' }).getByRole('button')).toHaveCount(6);
  await page.keyboard.press('Escape');
  await expect(panel).toHaveCount(0);

  // Хвилини: змінили, збереглося в базі, повернули, як було
  const minutes = async () => (await learning.getByRole('button', { name: /^Щоденна ціль/ }).innerText()).match(/\d+ хв/)![0];
  const before = await minutes();
  const other = before === '5 хв' ? '30 хв' : '5 хв';
  for (const value of [other, before]) {
    await open(/^Щоденна ціль/);
    await panel.getByRole('radio', { name: new RegExp(`^${value}`) }).click();
    await panel.getByRole('button', { name: 'Зберегти' }).click();
    await expect(panel).toHaveCount(0);
    await page.reload();
    expect(await minutes()).toBe(value);
  }

  // «Пройти тест» — одразу тест, без цілей і хвилин; «Назад» — у профіль
  await page.goto('/onboarding?test=1');
  await expect(page.getByRole('button', { name: 'Почати тест' })).toBeVisible();
  await expect(page.getByText('Для чого вам хорватська?')).toHaveCount(0);
  await page.getByRole('button', { name: 'Назад' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Профіль' })).toBeVisible();
});

test('профіль: «Почати з початку» — вибір і підтвердження; «Скасувати» нічого не змінює', async ({ page }) => {
  await page.goto('/profile?restart=1#restart');
  const section = page.locator('#restart');
  test.skip((await section.count()) === 0, 'функцій M33 у базі ще немає — запустяться після мержу');

  // Прогрес тестового акаунта не чіпаємо: саме прибирання й повернення перевіряє supabase/tests/progress_restart.test.sql
  await expect(section.getByRole('radio', { name: /^Увесь курс/ })).toBeChecked();
  await expect(section.getByRole('button', { name: 'Так, почати заново' })).toBeVisible();
  await section.getByRole('button', { name: 'Скасувати' }).click();
  await expect(section.getByRole('radio')).toHaveCount(0);
  await expect(section.getByRole('button', { name: 'Почати з початку' })).toBeVisible();
});

test('профіль: «Показувати контент 18+» — вимкнено, увімкнути лише з підтвердженням 18+', async ({ page }) => {
  await page.goto('/profile');
  const toggle = page.getByRole('switch', { name: 'Показувати контент 18+' });
  test.skip((await toggle.count()) === 0, 'колонки profiles.adult_content ще немає — M26 запуститься після мержу');

  const startOn = (await toggle.getAttribute('aria-checked')) === 'true';
  if (startOn) {
    await toggle.click(); // залишок попереднього прогону — повертаємо «вимкнено»
    await expect(toggle).toHaveAttribute('aria-checked', 'false');
  }
  await toggle.click();
  await expect(page.getByText('Підтвердьте, що вам уже виповнилося 18 років.')).toBeVisible();
  await page.getByRole('button', { name: 'Скасувати' }).click();
  await expect(toggle).toHaveAttribute('aria-checked', 'false');

  await toggle.click();
  await page.getByRole('button', { name: 'Так, мені 18+' }).click();
  await expect(toggle).toHaveAttribute('aria-checked', 'true');
  await expect(page.getByText('Контент 18+ увімкнено.')).toBeVisible();

  // Вимкнення прибирає з телефона копії уроків і колоду тренажера (там могли бути 18+), решту — ні
  await page.evaluate(() => {
    localStorage.setItem('cs_offline_lesson_e2e', '{}');
    localStorage.setItem('cs_offline_trainer_e2e', '{}');
    localStorage.setItem('cs_offline_reading_e2e', '{}');
  });
  await toggle.click(); // тестовий акаунт лишаємо з вимкненим 18+
  await expect(toggle).toHaveAttribute('aria-checked', 'false');
  await expect(page.getByText('Контент 18+ приховано.')).toBeVisible();
  expect(
    await page.evaluate(() => ['lesson', 'trainer', 'reading'].map((k) => localStorage.getItem(`cs_offline_${k}_e2e`) !== null)),
  ).toEqual([false, false, true]);
});

test('озвучення /api/tts віддає звук частинами (206) — так його просить програвач iPhone', async ({ request }) => {
  const url = '/api/tts?text=Dobar%20dan&v=2';
  const probe = await request.get(url, { headers: { Range: 'bytes=0-1' } });
  expect(probe.status()).toBe(206);
  expect(probe.headers()['content-type']).toBe('audio/mpeg');
  expect(probe.headers()['content-range']).toMatch(/^bytes 0-1\/\d+$/);
  expect((await probe.body()).length).toBe(2);

  const size = Number(probe.headers()['content-range'].split('/')[1]);
  const full = await request.get(url);
  expect(full.status()).toBe(200);
  expect(full.headers()['accept-ranges']).toBe('bytes');
  expect((await full.body()).length).toBe(size);
});

test('офлайн (§76): відкриті раз урок і текст відкриваються без інтернету', async ({ page, context, request }) => {
  test.slow();
  const sw = await request.get('/sw.js');
  test.skip(!sw.ok(), 'PWA вимкнено (npm run dev) — офлайн перевіряємо лише у збірці: npm run e2e');

  const lessonUrl = `/lesson/${TEST_LESSON_ID}`;
  await page.goto(lessonUrl);
  const lessonTitle = (await page.getByRole('heading', { level: 1 }).textContent())?.trim() ?? '';
  expect(lessonTitle).not.toBe('');
  await waitForServiceWorker(page);
  await page.reload(); // тепер сторінку віддає service worker і кладе в кеш
  await expect(page.getByRole('heading', { level: 1, name: lessonTitle })).toBeVisible();

  const textPath = await openFirstReadingText(page);
  const textTitle = (await page.getByRole('heading', { level: 1 }).textContent())?.trim() ?? '';
  await page.reload();
  await expect(page.getByRole('heading', { level: 1, name: textTitle })).toBeVisible();

  // Кеш PWA справді містить обидві сторінки (не залежить від того, як браузер емулює офлайн)
  for (const path of [lessonUrl, textPath]) {
    const cached = await page.evaluate(async (p) => {
      const res = await caches.match(new URL(p, location.origin).href, { ignoreSearch: true });
      return res ? (await res.text()).length : 0;
    }, path);
    expect(cached, `сторінка ${path} у кеші PWA`).toBeGreaterThan(0);
  }

  // Без мережі кожну сторінку відкриваємо в новій вкладці — як людина, що знову відкриває застосунок офлайн.
  await page.close();
  const journal = await recordNavigations(context);
  await context.setOffline(true);
  try {
    for (const [path, title] of [
      [lessonUrl, lessonTitle],
      [textPath, textTitle],
    ] as const) {
      const offlinePage = await context.newPage();
      await offlinePage.goto(path);
      await expect(offlinePage.getByRole('heading', { level: 1, name: title }), `${path} без мережі`).toBeVisible();
      await offlinePage.close();
    }

    // Мережа «моргнула» (подія online): сторінка не перезавантажується сама — інакше губиться незбережене в уроці
    // і скасовується перехід, який людина вже почала. Саме це раз на кілька прогонів ламало тест (2026-11-16):
    // Chromium без мережі інколи сам шле online, а PWA мала reloadOnOnline: true.
    const lessonPage = await context.newPage();
    await lessonPage.goto(lessonUrl);
    await expect(lessonPage.getByRole('heading', { level: 1, name: lessonTitle })).toBeVisible();
    await lessonPage.evaluate(() => {
      (window as unknown as { __e2eStay?: boolean }).__e2eStay = true;
      window.dispatchEvent(new Event('online'));
    });
    await lessonPage.waitForTimeout(1_000);
    expect(
      await lessonPage.evaluate(() => (window as unknown as { __e2eStay?: boolean }).__e2eStay === true),
      'подія online не перезавантажує сторінку',
    ).toBe(true);
    await lessonPage.close();

    // Як людина в застосунку: без мережі «Читання» → натиснути на текст (перехід усередині застосунку)
    const listPage = await context.newPage();
    await listPage.goto('/reading');
    await openReadTexts(listPage);
    await listPage.locator(`a[href="${textPath}"]`).first().click();
    await expect(listPage).toHaveURL(new RegExp(`${textPath}$`));
    await expect(listPage.getByRole('heading', { level: 1, name: textTitle }), 'перехід зі списку без мережі').toBeVisible();
  } catch (err) {
    // Запис кроків (trace) у CI не вивантажуємо (у ньому пароль), тож журнал переходів — у лог кроку
    console.log(`Журнал переходів без мережі:\n${journal.join('\n')}`);
    throw err;
  } finally {
    await context.setOffline(false);
  }
});

test('офлайн без втрат: урок без зв\'язку з сервером — у черзі, з\'явився зв\'язок — прогрес збережено', async ({ page }) => {
  test.slow(); // урок від початку до кінця
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  // Зв'язку з сервером немає: кожен виклик server action обривається, як без інтернету (сторінки — як завжди)
  const dropActions = async (route: Route) => {
    if (route.request().method() === 'POST' && route.request().headers()['next-action']) await route.abort('internetdisconnected');
    else await route.continue();
  };
  await page.route('**/*', dropActions);
  await page.getByRole('button', { name: 'Почати урок' }).click();
  await walkThroughLesson(page);

  await expect(page.getByRole('heading', { name: 'Урок пройдено!' })).toBeVisible();
  await expect(page.getByText('Прогрес збережемо, щойно з’явиться інтернет')).toBeVisible({ timeout: 30_000 });
  await expect(page.getByText('Не вдалося зберегти прогрес')).toHaveCount(0);
  expect(await queuedKinds(page), 'завершення уроку — у черзі на телефоні').toContain('lesson_completed');

  // «Уроки» без зв'язку: значок «… чекають на інтернет»
  await page.goto('/lessons');
  await expect(page.getByText(/чека(є|ють) на інтернет/)).toBeVisible();

  // Зв'язок з'явився — черга відправляється сама, значок зникає
  await page.unroute('**/*', dropActions);
  await page.evaluate(() => window.dispatchEvent(new Event('online')));
  await expect.poll(() => queuedKinds(page), { timeout: 60_000, message: 'черга відправлена' }).toEqual([]);
  await expect(page.getByText(/чека(є|ють) на інтернет/)).toHaveCount(0);
});

test('офлайн без втрат: збій застосунку — невідправлене й місце в уроці повертаються з другої копії', async ({ page }) => {
  test.slow();
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  const dropActions = async (route: Route) => {
    if (route.request().method() === 'POST' && route.request().headers()['next-action']) await route.abort('internetdisconnected');
    else await route.continue();
  };
  await page.route('**/*', dropActions);
  await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
  await walkThroughLesson(page, page.getByText(/Вправа 3 з \d+/));
  await expect.poll(async () => (await queuedKinds(page)).length, { message: 'події чекають на телефоні' }).toBeGreaterThan(0);
  await page.waitForTimeout(500); // друга копія дописана
  const waiting = (await queuedKinds(page)).length;

  // Після збою в localStorage немає того, що не встигло записатися на диск
  await page.evaluate(() => {
    for (const key of Object.keys(localStorage)) if (/^cs_(queue|lesson_places)_/.test(key)) localStorage.removeItem(key);
  });
  expect(await queuedKinds(page)).toEqual([]);
  await page.reload();
  await expect(page.getByText(/^Ви зупинилися тут: вправи, 3 з \d+$/)).toBeVisible();
  await expect.poll(async () => (await queuedKinds(page)).length, { message: 'черга повернулася' }).toBeGreaterThanOrEqual(waiting);

  await page.unroute('**/*', dropActions);
  await page.evaluate(() => window.dispatchEvent(new Event('online')));
  await expect.poll(() => queuedKinds(page), { timeout: 60_000, message: 'черга відправлена' }).toEqual([]);
});

test('офлайн без втрат: текст без інтернету — «Результат збережемо…», інтернет з\'явився — черга порожня', async ({ page, context }) => {
  await openFirstReadingText(page);
  await context.setOffline(true);
  try {
    for (const group of await page.locator('section[aria-labelledby="reading-questions"]').getByRole('group').all()) {
      await group.getByRole('button').first().click();
    }
    await page.getByRole('button', { name: 'Перевірити' }).click();
    await expect(page.getByText('Результат збережемо, щойно з’явиться інтернет.')).toBeVisible();
    expect(await queuedKinds(page)).toContain('reading_completed');
  } finally {
    await context.setOffline(false);
  }
  await expect.poll(() => queuedKinds(page), { timeout: 60_000, message: 'черга відправлена' }).toEqual([]);
});

test('офлайн без втрат: сервер дав збій, хоча інтернет є — результат у черзі без повідомлення про помилку, потім відправлено', async ({ page }) => {
  await openFirstReadingText(page);
  const failActions = async (route: Route) => {
    if (route.request().method() === 'POST' && route.request().headers()['next-action']) await route.fulfill({ status: 500, contentType: 'text/plain', body: 'Internal Server Error' });
    else await route.fallback();
  };
  await page.route('**/*', failActions);
  for (const group of await page.locator('section[aria-labelledby="reading-questions"]').getByRole('group').all()) {
    await group.getByRole('button').first().click();
  }
  await page.getByRole('button', { name: 'Перевірити' }).click();
  await expect.poll(() => queuedKinds(page), { message: 'результат — у черзі на телефоні' }).toContain('reading_completed');
  await expect(page.getByText('результат не збережено')).toHaveCount(0);
  await expect(page.getByText('щойно з’явиться інтернет')).toHaveCount(0);

  await page.unroute('**/*', failActions);
  await page.evaluate(() => window.dispatchEvent(new Event('online')));
  await expect.poll(() => queuedKinds(page), { timeout: 60_000, message: 'черга відправлена' }).toEqual([]);
});

test('офлайн без втрат: «Типові помилки» без інтернету — відповідь у черзі, інтернет з\'явився — відправлено', async ({ page, context }) => {
  await page.goto('/mistakes/typical/quiz');
  const answers = page.getByRole('group', { name: 'Варіанти відповіді' }).getByRole('button');
  await expect(answers.first()).toBeVisible();
  await context.setOffline(true);
  try {
    await answers.first().click();
    await expect(page.getByText('Відповідь збережемо, щойно з’явиться інтернет.')).toBeVisible();
    expect(await queuedKinds(page)).toContain('srs_rating');
  } finally {
    await context.setOffline(false);
  }
  await expect.poll(() => queuedKinds(page), { timeout: 60_000, message: 'черга відправлена' }).toEqual([]);
});

test('перевірка рівня: сторінку закрито посередині — «Продовжити» з того самого завдання, «Почати спочатку» стирає', async ({ page }) => {
  await page.goto('/assessment/a1-m01');
  await page.getByRole('button', { name: /^(Почати|Пройти ще раз)$/ }).click();
  const skip = page.getByRole('button', { name: /^(Не знаю|Не можу говорити — пропустити)$/ });
  await skip.click();
  await expect(page.getByText(/^2 \/ \d+$/)).toBeVisible();
  await skip.click();
  await expect(page.getByText(/^3 \/ \d+$/)).toBeVisible();

  await page.reload();
  await expect(page.getByText(/^Ви зупинилися на завданні 3 з \d+$/)).toBeVisible();
  await page.getByRole('button', { name: 'Продовжити', exact: true }).click();
  await expect(page.getByText(/^3 \/ \d+$/)).toBeVisible();

  await page.reload();
  await page.getByRole('button', { name: 'Почати спочатку' }).click();
  await expect(page.getByText(/^1 \/ \d+$/)).toBeVisible();
  await page.reload();
  await expect(page.getByRole('button', { name: /^(Почати|Пройти ще раз)$/ })).toBeVisible();
});

test('перевірка рівня без зв\'язку: відповіді на пристрої, сторінку можна закрити й повернутися', async ({ page }) => {
  test.slow();
  // До сервера нічого не доходить: спроба в історію тестового акаунта не потрапляє
  const dropActions = async (route: Route) => {
    if (route.request().method() === 'POST' && route.request().headers()['next-action']) await route.abort('internetdisconnected');
    else await route.fallback();
  };
  await page.route('**/*', dropActions);
  await page.goto('/assessment/a1-m01');
  await page.getByRole('button', { name: /^(Почати|Пройти ще раз)$/ }).click();
  const failed = page.getByText('Не вдалося перевірити тест');
  const skip = page.getByRole('button', { name: /^(Не знаю|Не можу говорити — пропустити)$/ });
  await expect(async () => {
    if (await failed.isVisible()) return;
    await skip.click({ timeout: 2_000 });
    expect(await failed.isVisible()).toBe(true);
  }).toPass({ timeout: 60_000, intervals: [50] });
  await expect(page.getByText('Відповіді збережено на цьому пристрої')).toBeVisible();

  await page.reload();
  await expect(page.getByText('Відповіді чекають на перевірку')).toBeVisible();
  await page.getByRole('button', { name: 'Перевірити відповіді' }).click();
  await expect(failed).toBeVisible();

  await page.reload();
  await page.getByRole('button', { name: 'Пройти тест спочатку' }).click();
  await expect(skip).toBeVisible();
  await page.reload();
  await expect(page.getByTestId('assessment-intro')).toBeVisible();
});

test('офлайн без втрат: черга майже повна — попередження; вихід з акаунта чергу не стирає', async ({ page }) => {
  // Нічого не доходить до сервера: дії обриваються, а вихід лишається в цій вкладці (сеанс інших тестів чинний)
  await page.route('**/*', async (route) => {
    const request = route.request();
    if (request.method() === 'POST' && request.headers()['next-action']) await route.abort('internetdisconnected');
    else if (request.url().includes('/auth/v1/logout')) await route.fulfill({ status: 204, headers: { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*, authorization' } });
    else await route.fallback();
  });
  await page.goto('/lessons');
  const warning = page.getByText('На телефоні багато незбережених відповідей. Підключіться до інтернету, щоб їх не втратити.');
  const fill = (count: number) =>
    page.evaluate((n) => {
      const uid = document.cookie.split('; ').find((c) => c.startsWith('cs_uid='))!.slice('cs_uid='.length);
      const ops = Array.from({ length: n }, (_, i) => ({
        op_id: crypto.randomUUID(),
        kind: 'event',
        user_id: uid,
        at: new Date(Date.now() - (n - i) * 1000).toISOString(),
        payload: { name: 'exercise_completed', props: {} },
      }));
      localStorage.setItem(`cs_queue_${uid}`, JSON.stringify({ f: 1, ops }));
      return `cs_queue_${uid}`;
    }, count);
  await fill(100);
  await page.reload();
  await expect(page.getByText(/чека(є|ють) на інтернет/)).toBeVisible();
  await expect(warning).toHaveCount(0);
  const key = await fill(160);
  await page.reload();
  await expect(warning).toBeVisible();

  const queued = () => page.evaluate((k) => (JSON.parse(localStorage.getItem(k) ?? '{"ops":[]}') as { ops: unknown[] }).ops.length, key);
  const before = await queued();
  await page.goto('/profile');
  await page.getByRole('button', { name: 'Вийти з акаунту' }).click();
  await expect(page).toHaveURL(/\/login/);
  expect(await queued(), 'незбережені відповіді чекають на вхід').toBeGreaterThanOrEqual(before);
});

test('офлайн без втрат, етап 2: тренажер без інтернету — картки з телефона, відповідь у черзі, інтернет з\'явився — черга порожня', async ({ page, context }) => {
  // Режим «Картки», усі рівні — тоді перемикання на «Написати» без мережі збирає нову сесію з копії
  await page.addInitScript(() => localStorage.setItem('cs_trainer_prefs_v2', JSON.stringify({ mode: 'recognize', level: 'ALL' })));
  await page.goto('/trainer');
  await expect(page.getByRole('heading', { level: 1, name: 'Практика' })).toBeVisible();
  await expect(page).toHaveTitle('Тренажер · Croatia survival');
  await expect(page.getByLabel('Підготовка карток')).toHaveCount(0, { timeout: 30_000 });
  test.skip(await page.getByText('Тут з’являться ваші слова').isVisible(), 'у тестового акаунта ще немає слів у повторенні');
  // Онлайн тренажер зберіг копію колоди на телефоні
  await expect
    .poll(() => page.evaluate(() => {
      const uid = document.cookie.split('; ').find((c) => c.startsWith('cs_uid='))?.slice('cs_uid='.length);
      return uid ? Boolean(localStorage.getItem(`cs_offline_trainer_${uid}`)) : false;
    }), { message: 'копія колоди на телефоні' })
    .toBe(true);
  // Слів на сьогодні може вже не бути — тоді повторюємо наперед (вибір діє до кінця відвідування, також без мережі)
  const ahead = page.getByRole('button', { name: 'Повторити наперед' });
  if (await ahead.isVisible()) {
    await ahead.click();
    await expect(page.getByRole('button', { name: 'Знаю', exact: true })).toBeVisible();
  }

  await context.setOffline(true);
  try {
    await page.getByRole('button', { name: 'Написати', exact: true }).click();
    await expect(page.getByText('Без інтернету: картки з телефона.')).toBeVisible();
    await expect(page.getByLabel('Хорватське слово')).toBeVisible();
    await page.getByRole('button', { name: 'Не знаю', exact: true }).click();
    await expect(page.getByRole('button', { name: /Далі/ })).toBeVisible();
    await expect(page.getByText('Не вдалося зберегти відповідь')).toHaveCount(0);
    expect(await queuedKinds(page), 'відповідь — у черзі на телефоні').toContain('srs_rating');
  } finally {
    await context.setOffline(false);
  }
  await page.evaluate(() => window.dispatchEvent(new Event('online')));
  await expect.poll(() => queuedKinds(page), { timeout: 60_000, message: 'черга відправлена' }).toEqual([]);
});

test.describe('тренажер на комп’ютері', () => {
  // 650 px — висота сторінки в браузері на ноутбуці 1366 × 768. Відповіді до сервера не доходять: база не змінюється
  test.use({ viewport: { width: 1366, height: 650 }, isMobile: false, hasTouch: false, deviceScaleFactor: 1, serviceWorkers: 'block' });

  test('картка й кнопки видно без прокручування; пробіл — переклад, ← не знаю, → знаю', async ({ page }) => {
    await page.route(/\/rest\/v1\/user_progress\?/, async (route) => {
      if (route.request().method() !== 'GET') return route.continue();
      const response = await route.fetch();
      const rows = (await response.json()) as object[];
      await route.fulfill({ response, json: rows.map((r, i) => ({ ...r, next_review_date: new Date(Date.now() + (i < 4 ? -2 : 10) * 86_400_000).toISOString() })) });
    });
    await page.route('**/*', async (route) => {
      if (route.request().method() === 'POST' && route.request().headers()['next-action']) await route.abort('internetdisconnected');
      else await route.fallback();
    });
    await page.addInitScript(() => localStorage.setItem('cs_trainer_prefs_v2', JSON.stringify({ mode: 'recognize', level: 'ALL' })));
    await page.goto('/trainer');
    await expect(page.getByLabel('Підготовка карток')).toHaveCount(0, { timeout: 30_000 });
    const position = page.getByText('1 / 4', { exact: true });
    test.skip(!(await position.isVisible()), 'у тестового акаунта менше чотирьох слів у повторенні');

    const know = page.getByRole('button', { name: 'Знаю', exact: true });
    await expect(know).toBeInViewport({ ratio: 1 });
    await expect(page.getByRole('button', { name: 'Не знаю', exact: true })).toBeInViewport({ ratio: 1 });
    await expect(page.locator('kbd', { hasText: 'Пробіл' })).toBeInViewport({ ratio: 1 });
    await expect(page.getByText(/^Свайп вправо/)).toBeHidden();
    // Перемикач режиму — рівно над кнопками відповіді; прогрес — в одному рядку з рівнем
    const [modes, no, yes] = [
      (await page.getByRole('group', { name: 'Режим тренування' }).boundingBox())!,
      (await page.getByRole('button', { name: 'Не знаю', exact: true }).boundingBox())!,
      (await know.boundingBox())!,
    ];
    expect(modes.x).toBeCloseTo(no.x, 0);
    expect(modes.x + modes.width).toBeCloseTo(yes.x + yes.width, 0);

    // Поки попередня картка відлітає, їх на мить дві — тому рахуємо, а не лише дивимось
    const reveal = page.getByRole('button', { name: 'Показати переклад' });

    // Прапорець на картці: панель відкривається, а картка під нею не перегортається й не відповідає на клавіші
    await page.getByRole('button', { name: 'Повідомити про помилку' }).click();
    const report = page.getByRole('dialog', { name: 'Повідомити про помилку' });
    await report.getByRole('textbox').fill('a');
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('Escape');
    await expect(report).toHaveCount(0);
    await expect(position).toBeVisible();
    await expect(reveal).toHaveCount(1);
    await page.evaluate(() => (document.activeElement as HTMLElement | null)?.blur()); // фокус повернувся на прапорець: пробіл натиснув би його

    await page.keyboard.press('Space');
    await expect(reveal).toHaveCount(0);
    await page.keyboard.press('ArrowRight');
    await expect(page.getByText('2 / 4', { exact: true })).toBeVisible();
    await expect(reveal).toHaveCount(1);
    await page.keyboard.press('ArrowLeft');
    await expect(page.getByText('3 / 4', { exact: true })).toBeVisible();

    // Після натискання мишкою пробіл показує переклад, а не відповідає вдруге
    await know.click();
    await expect(page.getByText('4 / 4', { exact: true })).toBeVisible();
    await page.keyboard.press('Space');
    await expect(reveal).toHaveCount(0);
    await expect(page.getByText('4 / 4', { exact: true })).toBeVisible();
  });
});

test.describe('тренажер: слів на сьогодні більше немає', () => {
  // Дати повторень підставляємо у відповідь бази; робоча база не змінюється, крім однієї відповіді «Знаю»
  test.use({ serviceWorkers: 'block' });

  test('«На сьогодні все»: песик, скільки слів завтра, новий урок і «Повторити наперед»; те саме — після останнього слова', async ({ page }) => {
    let due = 0;
    await page.route(/\/rest\/v1\/user_progress\?/, async (route) => {
      if (route.request().method() !== 'GET') return route.continue();
      const response = await route.fetch();
      const rows = (await response.json()) as { next_review_date: string }[];
      const day = (n: number) => {
        const d = new Date();
        d.setDate(d.getDate() + n);
        d.setHours(12, 0, 0, 0);
        return d.toISOString();
      };
      // due слів чекають зараз, наступні два — завтра, решта — за 10 днів
      await route.fulfill({ response, json: rows.map((r, i) => ({ ...r, next_review_date: i < due ? day(-2) : day(i < due + 2 ? 1 : 10) })) });
    });
    await page.addInitScript(() => localStorage.setItem('cs_trainer_prefs_v2', JSON.stringify({ mode: 'recognize', level: 'ALL' })));

    await page.goto('/trainer');
    await expect(page.getByLabel('Підготовка карток')).toHaveCount(0, { timeout: 30_000 });
    test.skip(await page.getByText('Тут з’являться ваші слова').isVisible(), 'у тестового акаунта ще немає слів у повторенні');
    await expect(page.getByRole('heading', { name: 'На сьогодні все' })).toBeVisible();
    await expect(page.getByText('Vidimo se sutra!')).toHaveAttribute('lang', 'hr');
    await expect(page.getByText('Завтра повторимо 2 слова.')).toBeVisible();
    await expect(page.getByRole('link', { name: 'Новий урок' })).toHaveAttribute('href', /^\/lesson(s$|\/)/);
    await page.getByRole('button', { name: 'Повторити наперед' }).click();
    await expect(page.getByRole('button', { name: 'Знаю', exact: true })).toBeVisible();

    // Рівень слів — у кнопці, у панелі лише рівні зі словами людини (якщо їх кілька)
    const levelButton = page.getByRole('button', { name: /^Рівень слів:/ });
    if (await levelButton.isVisible()) {
      await levelButton.click();
      const sheet = page.getByRole('dialog', { name: 'Рівень слів' });
      await expect(sheet.getByRole('button', { name: /^Усі рівні/, pressed: true })).toBeVisible();
      await sheet.getByRole('button', { name: 'Закрити' }).click();
      await expect(sheet).toBeHidden();
    }

    // Одне слово на сьогодні — рівно одна картка, після неї — той самий екран з підсумком
    due = 1;
    await page.reload();
    await expect(page.getByText('1 / 1', { exact: true })).toBeVisible({ timeout: 30_000 });
    await page.getByRole('button', { name: 'Знаю', exact: true }).click();
    await expect(page.getByRole('heading', { name: 'На сьогодні все' })).toBeVisible();
    await expect(page.getByText(/^Знаєте 1 з 1 слова\. Завтра повторимо/)).toBeVisible();
  });
});

// ------------------------------------------------------------------ помічники

/** Види дій у черзі на телефоні поточного користувача (lib/offline-queue.ts: ключ cs_queue_<id>). */
async function queuedKinds(page: Page): Promise<string[]> {
  return page.evaluate(() => {
    const uid = document.cookie.split('; ').find((c) => c.startsWith('cs_uid='))?.slice('cs_uid='.length);
    if (!uid) return ['<немає cs_uid>'];
    try {
      const raw = localStorage.getItem(`cs_queue_${uid}`);
      return raw ? (JSON.parse(raw) as { ops: { kind: string }[] }).ops.map((o) => o.kind) : [];
    } catch {
      return ['<пошкоджено>'];
    }
  });
}


/** Пройти етапи уроку й вправи до підсумку. Відповідаємо «не знаю» / пропускаємо / перший варіант:
 *  неправильна вправа повторюється один раз, тож урок усе одно доходить до кінця.
 *  Пропускаємо «скажіть уголос», «напишіть повідомлення» / «перекажіть другу» (з 2026-11-05 — дві останні вправи
 *  тестового уроку) і «прослухайте діалог чи оголошення»: пропуск зараховано, вправа не повертається. */
async function walkThroughLesson(page: Page, until?: Locator) {
  const done = page.getByRole('heading', { name: 'Урок пройдено!' });
  const exact = (name: string) => page.getByRole('button', { name, exact: true });
  const stageNext = [exact('Далі'), exact('Перевірити себе'), exact('Наступний діалог'), exact('До вправ')];
  const giveUp = exact('Не знаю — показати');
  const skipSpeech = page.getByRole('button', {
    name: /^(Не можу говорити зараз|Пропустити й іти далі|Пропустити|Не можу слухати зараз — пропустити)$/,
  });
  const choices = page.getByRole('group', { name: 'Варіанти відповіді' }).getByRole('button');

  for (let step = 0; step < 120; step++) {
    if (until && (await until.isVisible())) return;
    if (await done.isVisible()) return;
    if (await giveUp.isVisible()) await giveUp.click();
    else if (await skipSpeech.isVisible()) await skipSpeech.click();
    else if (await choices.first().isVisible()) {
      if (await choices.first().isEnabled()) await choices.first().click();
    }
    let moved = false;
    for (const b of stageNext) {
      if (await b.isVisible()) {
        await b.click();
        moved = true;
        break;
      }
    }
    if (!moved) await page.waitForTimeout(200); // відгук на відповідь ще з'являється
  }
  throw new Error('Урок не дійшов до підсумку за 120 кроків');
}

/** «Читання»: розгорнути «Прочитані» (згорнуті за замовчуванням). false — прочитаних ще немає. */
async function openReadTexts(page: Page): Promise<boolean> {
  await expect(page.getByRole('progressbar', { name: /^Прочитано текстів/ })).toBeVisible();
  const summary = page.locator('summary', { hasText: 'Прочитані' });
  if ((await summary.count()) === 0) return false;
  await summary.click();
  return true;
}

async function openFirstReadingText(page: Page): Promise<string> {
  await page.goto('/reading');
  // Уже прочитаний текст, якщо є: інакше кожен прогін дочитував би тестовому акаунту новий
  const list = (await openReadTexts(page)) ? page.locator('details') : page;
  const link = list.locator('a[href^="/reading/"]').first();
  await expect(link).toBeVisible();
  const href = (await link.getAttribute('href')) ?? '';
  await link.click();
  await expect(page).toHaveURL(new RegExp(`${href}$`));
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  return href;
}

/** Журнал переходів у нових вкладках (для логу CI, якщо офлайн-тест упаде): хто і куди перезавантажив сторінку,
 *  події online / offline, помилки консолі. Стек показує, який код запустив перехід. */
async function recordNavigations(context: BrowserContext): Promise<string[]> {
  const journal: string[] = [];
  await context.addInitScript(() => {
    const t0 = Date.now();
    const log = (m: string) => console.log(`[nav] +${Date.now() - t0}ms ${location.pathname} ${m}`);
    addEventListener('online', () => log('online'));
    addEventListener('offline', () => log('offline'));
    const nav = (window as unknown as { navigation?: EventTarget }).navigation;
    nav?.addEventListener('navigate', (ev) => {
      const e = ev as unknown as { navigationType: string; destination: { url: string; sameDocument: boolean } };
      if (e.destination.sameDocument) return;
      const stack = (new Error().stack ?? '').split('\n').slice(2, 6).map((l) => l.trim()).join(' <- ');
      log(`${e.navigationType} -> ${e.destination.url} | ${stack}`);
    });
  });
  context.on('console', (m) => {
    if (m.text().startsWith('[nav]') || m.type() === 'error') journal.push(m.text().slice(0, 600));
  });
  context.on('page', (p) =>
    p.on('framenavigated', (f) => {
      if (f === p.mainFrame()) journal.push(`відкрито ${f.url()}`);
    }),
  );
  return journal;
}

async function waitForServiceWorker(page: Page) {
  await page.evaluate(async () => {
    const reg = await navigator.serviceWorker.ready;
    if (!navigator.serviceWorker.controller) {
      await new Promise<void>((resolve) => {
        navigator.serviceWorker.addEventListener('controllerchange', () => resolve(), { once: true });
        setTimeout(resolve, 5_000);
      });
    }
    return Boolean(reg.active);
  });
}

/** Сторінка «/» у кешах телефона: у яких кешах є і яка в них позначка часу сервера. */
const todayCopies = (page: Page) =>
  page.evaluate(async () => {
    const out: Record<string, number> = {};
    for (const name of await caches.keys()) {
      const res = await (await caches.open(name)).match('/', { ignoreVary: true });
      if (res) out[name] = Number((await res.text()).match(/data-rendered="(\d+)"/)?.[1] ?? 0);
    }
    return out;
  });

/** Відкрити «Сьогодні» так, щоб на телефоні лишилась її копія. */
async function openTodayWithCopy(page: Page): Promise<number> {
  await page.goto('/');
  await waitForServiceWorker(page);
  await page.reload();
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  await expect.poll(async () => (await todayCopies(page)).pages ?? 0, { message: '«Сьогодні» збережено на телефоні' }).toBeGreaterThan(0);
  return (await todayCopies(page)).pages;
}

test('«Сьогодні» без інтернету (§76): остання збережена, навіть якщо перед тим сервер дав збій; сторінка вантажиться раз', async ({ page, context, request }) => {
  test.slow();
  const sw = await request.get('/sw.js');
  test.skip(!sw.ok(), 'PWA вимкнено (npm run dev) — офлайн перевіряємо лише у збірці: npm run e2e');
  await openTodayWithCopy(page);

  // Одне відкриття — один запит «/» до сервера (раніше — два); переходи роутера (RSC) не рахуємо
  const loads: string[] = [];
  const count = (r: Request) => {
    if (new URL(r.url()).pathname === '/' && r.serviceWorker() && !r.headers()['rsc']) loads.push(r.url());
  };
  context.on('request', count);
  await page.reload();
  await page.waitForTimeout(6_000);
  context.off('request', count);
  expect(loads.length, 'запитів «/» за одне відкриття').toBe(1);

  // Збій сервера не стає «збереженою» сторінкою
  const kept = (await todayCopies(page)).pages;
  const fail = (route: Route) => route.fulfill({ status: 500, contentType: 'text/html', body: '<h1>500 server error</h1>' });
  const isToday = (url: URL) => url.pathname === '/';
  await context.route(isToday, fail);
  await page.reload();
  await expect(page.getByText('500 server error')).toBeVisible();
  await context.unroute(isToday, fail);
  expect((await todayCopies(page)).pages, 'копія та сама').toBe(kept);

  await page.close();
  await context.setOffline(true);
  try {
    const offlinePage = await context.newPage();
    await offlinePage.goto('/');
    await expect(offlinePage.getByRole('heading', { level: 1 }), '«Сьогодні» без мережі').toBeVisible();
    await expect(offlinePage.locator(`[data-rendered="${kept}"]`), 'саме збережена сторінка').toHaveCount(1);
  } finally {
    await context.setOffline(false);
  }
});

test('«Сьогодні» — копія не відстає після переходів; сервер довго мовчить — спершу копія, потім сама стає свіжою', async ({ page, context, request }) => {
  test.slow();
  const sw = await request.get('/sw.js');
  test.skip(!sw.ok(), 'PWA вимкнено (npm run dev) — офлайн перевіряємо лише у збірці: npm run e2e');
  const first = await openTodayWithCopy(page);
  // Копія годину тому: після переходу «Уроки» → «Сьогодні» оновлюється сама
  await page.evaluate(async (at) => {
    const cache = await caches.open('pages');
    const html = await (await cache.match('/', { ignoreVary: true }))!.text();
    await cache.delete('/', { ignoreVary: true });
    await cache.put('/', new Response(html.replaceAll(String(at), String(at - 3_600_000)), { headers: { 'Content-Type': 'text/html; charset=utf-8' } }));
  }, first);
  const nav = page.getByRole('navigation').first();
  await nav.getByRole('link', { name: 'Уроки' }).click();
  await expect(page).toHaveURL(/\/lessons/);
  await nav.getByRole('link', { name: 'Сьогодні' }).click();
  await expect.poll(async () => (await todayCopies(page)).pages ?? 0, { timeout: 30_000, message: 'копію оновлено' }).toBeGreaterThan(first);

  // Сервер мовчить довше за 5 с: видно копію, а щойно відповідь прийшла — свіжу сторінку, без дій людини
  const copy = (await todayCopies(page)).pages;
  const isToday = (url: URL) => url.pathname === '/';
  const slow = async (route: Route) => {
    if (!route.request().headers()['rsc']) await new Promise((r) => setTimeout(r, 7_000));
    await route.continue();
  };
  await context.route(isToday, slow);
  await page.reload();
  await expect(page.locator(`[data-rendered="${copy}"]`), 'спершу — копія з телефона').toHaveCount(1);
  await expect
    .poll(async () => Number(await page.locator('[data-rendered]').getAttribute('data-rendered')), { timeout: 40_000, message: 'потім — свіжа сторінка' })
    .toBeGreaterThan(copy);
  await context.unroute(isToday, slow);
});

test('вихід з акаунта (§76): «Сьогодні» людини на телефоні не лишається; без мережі вихід чесно каже, що не вдався', async ({ page, context, request }) => {
  const sw = await request.get('/sw.js');
  test.skip(!sw.ok(), 'PWA вимкнено (npm run dev) — офлайн перевіряємо лише у збірці: npm run e2e');
  // Вихід лишається в цій вкладці: сеанс інших тестів чинний
  let online = false;
  await page.route('**/auth/v1/logout*', (route) =>
    online ? route.fulfill({ status: 204, headers: { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*, authorization' } }) : route.abort('internetdisconnected'));
  await openTodayWithCopy(page);
  // Копії, які лишила стара версія застосунку
  await page.evaluate(async () => {
    for (const name of ['start-url', 'others']) await (await caches.open(name)).put('/', new Response('<h1>Bok, Ana!</h1>', { headers: { 'Content-Type': 'text/html' } }));
  });

  await page.goto('/profile');
  await page.getByRole('button', { name: 'Вийти з акаунту' }).click();
  await expect(page.getByText('Не вдалося вийти. Перевірте інтернет і спробуйте ще раз.')).toBeVisible();
  await expect(page).toHaveURL(/\/profile/);

  online = true;
  await page.getByRole('button', { name: 'Вийти з акаунту' }).click();
  await expect(page).toHaveURL(/\/login/);
  await expect.poll(() => todayCopies(page), { message: '«Сьогодні» немає в жодному кеші' }).toEqual({});
  await page.close();
  await context.setOffline(true);
  try {
    const offlinePage = await context.newPage();
    await offlinePage.goto('/').catch(() => {}); // без копії браузер показує свою сторінку «немає мережі»
    await expect(offlinePage.getByText('Bok')).toHaveCount(0);
  } finally {
    await context.setOffline(false);
  }
});

test('сайт оновився, поки телефон був без мережі: «Сьогодні» відкривається, черга відправлена, старий кеш прибрано', async ({ page, context, request }) => {
  test.slow();
  const sw = await request.get('/sw.js');
  test.skip(!sw.ok(), 'PWA вимкнено (npm run dev) — офлайн перевіряємо лише у збірці: npm run e2e');
  await openTodayWithCopy(page);
  await context.setOffline(true);
  // Наче все збережене — з попередньої версії: інша збірка, старий кеш «Сьогодні» і незбережені відповіді
  await page.evaluate(async () => {
    localStorage.setItem('cs_offline_build_v1', 'old-build');
    await (await caches.open('start-url')).put('/', new Response('<h1>stara verzija</h1>', { headers: { 'Content-Type': 'text/html' } }));
    const uid = document.cookie.split('; ').find((c) => c.startsWith('cs_uid='))!.slice('cs_uid='.length);
    const ops = Array.from({ length: 5 }, (_, i) => ({
      op_id: crypto.randomUUID(), kind: 'event', user_id: uid, at: new Date(Date.now() - (5 - i) * 1000).toISOString(),
      payload: { name: 'offline_queued', props: { kind: 'event' } },
    }));
    localStorage.setItem(`cs_queue_${uid}`, JSON.stringify({ f: 1, ops }));
  });
  await page.goto('/');
  await expect(page.getByRole('heading', { level: 1 }), 'без мережі — збережена «Сьогодні»').toBeVisible();
  await expect(page.getByText('stara verzija')).toHaveCount(0);

  await context.setOffline(false);
  await page.goto('/', { timeout: 20_000 });
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  await expect.poll(() => queuedKinds(page), { timeout: 60_000, message: 'черга відправлена' }).toEqual([]);
  await expect.poll(() => page.evaluate(() => caches.has('start-url')), { timeout: 45_000, message: 'старий кеш прибрано' }).toBe(false);
  await expect.poll(() => page.evaluate(() => localStorage.getItem('cs_offline_build_v1')), { timeout: 60_000 }).not.toBe('old-build');
});

test('словник без інтернету (§76): шукає серед слів на телефоні — з відкритого уроку', async ({ page, context, request }) => {
  test.slow();
  const sw = await request.get('/sw.js');
  test.skip(!sw.ok(), 'PWA вимкнено (npm run dev) — офлайн перевіряємо лише у збірці: npm run e2e');

  // Урок з інтернетом — його слова лягають у копію на телефоні
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  const lemma = await page.evaluate((key) => {
    const raw = localStorage.getItem(key);
    const words = raw ? (JSON.parse(raw) as { data?: { words?: { hr_text?: string }[] } }).data?.words : undefined;
    return words?.find((w) => (w.hr_text ?? '').trim().length > 2)?.hr_text?.trim() ?? '';
  }, `cs_offline_lesson_${TEST_LESSON_ID}`);
  expect(lemma, 'слово уроку в копії на телефоні').not.toBe('');

  await page.goto('/dictionary');
  await waitForServiceWorker(page);
  await page.reload(); // сторінку словника віддає service worker і кладе в кеш
  await expect(page.getByRole('heading', { level: 1, name: 'Практика' })).toBeVisible();

  await context.setOffline(true);
  try {
    await page.reload();
    await expect(page.getByTestId('dictionary-offline')).toBeVisible();
    await page.getByLabel('Пошук слова').fill(lemma);
    await expect(page.getByRole('list').getByText(lemma, { exact: true }).first()).toBeVisible();
  } finally {
    await context.setOffline(false);
  }
  // Інтернет повернувся — знову весь словник, без перезавантаження сторінки
  await expect(page.getByTestId('dictionary-offline')).toBeHidden({ timeout: 15_000 });
});

test('офлайн наперед (§76): наступні уроки модуля, тексти й фрази ситуацій відкриваються без інтернету', async ({ page, context, request }) => {
  test.slow();
  const sw = await request.get('/sw.js');
  test.skip(!sw.ok(), 'PWA вимкнено (npm run dev) — офлайн перевіряємо лише у збірці: npm run e2e');

  // Service worker має керувати сторінкою, інакше зберігати наперед нікуди
  await page.goto('/lessons');
  await waitForServiceWorker(page);
  await page.evaluate(() => localStorage.removeItem('cs_offline_prefetch_v1'));

  // Відкрили урок 1 — за кілька секунд на телефоні наступні уроки модуля й тексти модуля
  await page.goto(`/lesson/${TEST_LESSON_ID}`);
  await expect(page.getByRole('button', { name: 'Почати урок' })).toBeVisible();
  const cachedPaths = (prefix: string, exclude = '') =>
    page.evaluate(
      async ([p, ex]) => {
        const keys = await (await caches.open('pages')).keys();
        return keys.map((k) => new URL(k.url).pathname).filter((path) => path.startsWith(p) && (!ex || !path.endsWith(ex)));
      },
      [prefix, exclude] as const,
    );
  await expect
    .poll(async () => (await cachedPaths('/lesson/', TEST_LESSON_ID)).length, { timeout: 30_000, message: 'наступні уроки модуля в кеші' })
    .toBeGreaterThan(0);
  const nextLesson = (await cachedPaths('/lesson/', TEST_LESSON_ID))[0];
  await expect.poll(async () => (await cachedPaths('/reading/')).length, { timeout: 30_000, message: 'тексти модуля в кеші' }).toBeGreaterThan(0);
  const moduleText = (await cachedPaths('/reading/'))[0];

  // «Сьогодні» — ситуації з фразами
  await page.goto('/');
  await expect
    .poll(async () => (await cachedPaths('/situations/')).length, { timeout: 30_000, message: 'ситуації в кеші' })
    .toBeGreaterThan(0);
  const situation = (await cachedPaths('/situations/'))[0];

  await page.close();
  await context.setOffline(true);
  try {
    const lessonPage = await context.newPage();
    await lessonPage.goto(nextLesson);
    await expect(lessonPage.getByRole('button', { name: 'Почати урок' }), `${nextLesson} без мережі — ще не відкривали`).toBeVisible();
    await lessonPage.close();

    const textPage = await context.newPage();
    await textPage.goto(moduleText);
    await expect(textPage.getByRole('heading', { level: 1 }), `${moduleText} без мережі`).toBeVisible();
    await expect(textPage.getByText('Текст не знайдено')).toBeHidden();
    await textPage.close();

    const situationPage = await context.newPage();
    await situationPage.goto(situation);
    await expect(situationPage.getByRole('button', { name: 'Перевір себе' }), `${situation}: фрази без мережі`).toBeVisible();
    const dialogues = situationPage.getByRole('tab', { name: /^Діалоги/ });
    if (await dialogues.isEnabled()) {
      await dialogues.click();
      await expect(situationPage.getByTestId('situation-dialogues-online'), 'діалоги — лише з інтернетом').toBeVisible();
    }
  } finally {
    await context.setOffline(false);
  }
});

test('діалоги без інтернету (§76): в уроках — усі, в ситуації — відкриті раніше', async ({ page, context, request }) => {
  test.slow();
  const sw = await request.get('/sw.js');
  test.skip(!sw.ok(), 'PWA вимкнено (npm run dev) — офлайн перевіряємо лише у збірці: npm run e2e');

  await page.goto('/lessons');
  await waitForServiceWorker(page);
  await page.evaluate(() => localStorage.removeItem('cs_offline_prefetch_v1'));

  // Урок відкрили лише на вступі, до діалогів не дійшли; наступний урок телефон зберіг сам
  const lessonPath = `/lesson/${TEST_LESSON_ID}`;
  await page.goto(lessonPath);
  await expect(page.getByRole('button', { name: 'Почати урок' }).or(page.getByRole('button', { name: 'Почати спочатку' }))).toBeVisible();
  const dialogues = await page.evaluate((key) => {
    const raw = localStorage.getItem(key);
    const data = raw ? (JSON.parse(raw) as { data?: { dialogues?: { lines: { hr_text: string }[] }[] } }).data : undefined;
    return (data?.dialogues ?? []).map((d) => d.lines.map((l) => l.hr_text));
  }, `cs_offline_lesson_${TEST_LESSON_ID}`);
  expect(dialogues.length, 'діалоги уроку').toBeGreaterThan(0);
  const savedLessons = () =>
    page.evaluate(
      async (self) => (await (await caches.open('pages')).keys()).map((k) => new URL(k.url).pathname).filter((p) => p.startsWith('/lesson/') && p !== self),
      lessonPath,
    );
  await expect.poll(async () => (await savedLessons()).length, { timeout: 30_000, message: 'наступний урок у кеші' }).toBeGreaterThan(0);
  const nextLesson = (await savedLessons())[0];

  // У ситуації відкрили один діалог
  await page.goto('/situations/basics');
  await page.getByRole('tab', { name: /^Діалоги/ }).click();
  const rows = page.locator('button[id^="starter-"]');
  const openedId = (await rows.first().getAttribute('id'))!;
  await rows.first().click();
  const lines = page.locator('main ol > li');
  await expect(lines.nth(1)).toBeVisible();
  const lineCount = await lines.count();
  await expect
    .poll(() => page.evaluate(async () => (await (await caches.open('dialogues')).keys()).length), { message: 'репліки в кеші' })
    .toBeGreaterThan(0);
  await page.close();

  await context.setOffline(true);
  try {
    // Урок, який відкривали: кожен діалог, кожна репліка
    const opened = await context.newPage();
    await opened.goto(lessonPath);
    await openLessonDialogue(opened);
    for (const [i, expected] of dialogues.entries()) {
      await expect(opened.getByText(`Діалог ${i + 1} з ${dialogues.length}`)).toBeVisible();
      const shown = opened.locator('main ol > li p[lang="hr"]');
      await expect(shown).toHaveText(expected);
      if (i + 1 < dialogues.length) await stepTo(opened, 'Наступний діалог', opened.getByText(`Діалог ${i + 2} з ${dialogues.length}`));
    }
    await opened.close();

    // Урок, якого ще не відкривали: діалоги теж є
    const ahead = await context.newPage();
    await ahead.goto(nextLesson);
    await openLessonDialogue(ahead);
    await expect(ahead.locator('main ol > li').nth(1), `${nextLesson}: діалог без мережі`).toBeVisible();
    await ahead.close();

    // Ситуація: відкритий раніше діалог — повний; невідкритий — зрозуміле повідомлення
    const situation = await context.newPage();
    await situation.goto('/situations/basics');
    await situation.getByRole('tab', { name: /^Діалоги/ }).click();
    await situation.locator(`[id="${openedId}"]`).click();
    await expect(situation.locator('main ol > li')).toHaveCount(lineCount);
    await situation.getByRole('button', { name: 'Назад' }).click();
    await situation.locator('button[id^="starter-"]').last().click();
    await expect(situation.getByRole('heading', { name: 'Цей діалог відкриється з інтернетом' })).toBeVisible();
  } finally {
    await context.setOffline(false);
  }
});

/** Від вступу уроку через слова до першого діалогу. */
async function openLessonDialogue(page: Page) {
  await page.getByRole('button', { name: /^(Почати урок|Почати спочатку)$/ }).click();
  await expect(page.getByRole('heading', WORDS_HEADING)).toBeVisible();
  // A0–A2 — слова порціями: повний список веде одразу далі, без запитань
  const showAll = page.getByRole('button', { name: /^Показати всі \d+$/ });
  if (await showAll.isVisible()) await showAll.click();
  await stepTo(page, 'Далі', page.getByText(/^Діалог 1 з \d+$/));
}

/** Головна кнопка кроку уроку. Другий дотик < 350 мс урок навмисно не рахує, тож за потреби натискаємо ще раз. */
async function stepTo(page: Page, button: string, target: Locator) {
  await expect(async () => {
    if (!(await target.isVisible())) await page.getByRole('button', { name: button, exact: true }).click();
    await expect(target).toBeVisible({ timeout: 1_000 });
  }).toPass({ timeout: 10_000 });
}

test('оновлення застосунку (§76): збережені сторінки оновлюються самі й відкриваються без інтернету', async ({ page, context, request }) => {
  test.slow();
  const sw = await request.get('/sw.js');
  test.skip(!sw.ok(), 'PWA вимкнено (npm run dev) — офлайн перевіряємо лише у збірці: npm run e2e');

  await page.goto('/lessons');
  await waitForServiceWorker(page);
  // Наче сторінку уроку зберегла попередня версія застосунку (її файлів на телефоні вже немає)
  const lessonPath = `/lesson/${TEST_LESSON_ID}`;
  await page.evaluate(async (path) => {
    localStorage.setItem('cs_offline_build_v1', 'old-build');
    const cache = await caches.open('pages');
    await cache.put(path, new Response('<html><body>stara verzija</body></html>', { headers: { 'Content-Type': 'text/html' } }));
  }, lessonPath);

  // Нова версія відкрилась з мережею — за кілька секунд сторінка в кеші вже нова
  await page.reload();
  const cachedText = () =>
    page.evaluate(async (path) => (await (await caches.open('pages')).match(path))?.text() ?? '', lessonPath);
  await expect.poll(cachedText, { timeout: 45_000, message: 'збережену сторінку оновлено' }).not.toContain('stara verzija');
  await expect.poll(() => page.evaluate(() => localStorage.getItem('cs_offline_build_v1')), { timeout: 15_000 }).not.toBe('old-build');

  await page.close();
  await context.setOffline(true);
  try {
    const offlinePage = await context.newPage();
    await offlinePage.goto(lessonPath);
    await expect(offlinePage.getByRole('button', { name: 'Почати урок' }), 'урок без мережі після оновлення').toBeVisible();
  } finally {
    await context.setOffline(false);
  }
});

test('ARCH-03: рівні з опублікованими перевірками видно в «Перевірках» і на «Уроках» (A2)', async ({ page }) => {
  // Рівні беруться з бази, а не з переліку в коді: опубліковані перевірки A2 мають бути видні без правки коду
  await page.goto('/lessons/tests?level=A2');
  await expect(page.getByRole('heading', { level: 1, name: 'Перевірки рівня' })).toBeVisible();
  const levels = page.getByRole('navigation', { name: 'Рівень' });
  for (const l of ['A0', 'A1', 'A2']) await expect(levels.getByRole('link', { name: l, exact: true })).toBeVisible();
  await expect(levels.getByRole('link', { name: 'A2', exact: true })).toHaveAttribute('aria-current', 'page');
  await expect(page.getByText('Фінальна перевірка рівня A2')).toBeVisible();

  await page.goto('/lessons?level=A2');
  await expect(page.getByRole('link', { name: /Перевірки рівня A2/ })).toHaveAttribute('href', '/lessons/tests?level=A2');
  await expect(page.locator('a[href="/assessment/a2-m01"]')).toBeVisible();
  await expect(page.locator('a[href="/assessment/a2-final"]')).toBeVisible();
});

test('вступи без абзаців правил: перевірка, список перевірок, рольова гра, ситуація', async ({ page }) => {
  // Нічого не запускаємо: перевірка й розмова з AI пишуть у базу
  await page.goto('/lessons/tests?level=A1');
  await expect(page.getByRole('link', { name: /^A1\.1 · / })).toHaveAttribute('href', '/assessment/a1-m01');
  await expect(page.getByText('не офіційний сертифікат')).toBeVisible();
  await expect(page.getByText(/Кожна перевірка міряє 4 навички/)).toBeHidden();
  await page.getByText('Як рахуємо').click();
  await expect(page.getByText(/Кожна перевірка міряє 4 навички/)).toBeVisible();

  await page.goto('/assessment/a1-m01');
  await expect(page.getByRole('heading', { level: 1, name: 'Перевірка модуля A1.1' })).toBeVisible();
  await expect(page.getByText(/^\d+ завдан.* · ~\d+ хв$/)).toBeVisible();
  // Перший раз, минулого разу чи вже пройдено — залежить від історії тестового акаунта
  await expect(page.getByTestId('assessment-intro')).toHaveAttribute('data-kind', /^(first|retry|passed)$/);
  await expect(page.getByText('Мета: 70 % загалом і хоча б 50 % у кожній навичці')).toBeVisible();
  await expect(page.getByText('не офіційний сертифікат')).toBeVisible();
  await expect(page.getByRole('button', { name: /^(Почати|Пройти ще раз)$/ })).toBeVisible();
  await expect(page.getByText('Правильні відповіді покажемо наприкінці.')).toBeHidden();
  await page.getByText('Докладніше').click();
  await expect(page.getByText('Правильні відповіді покажемо наприкінці.')).toBeVisible();

  await page.goto('/assessment/a1-final');
  await expect(page.getByRole('heading', { level: 2, name: 'Усі модулі рівня' })).toBeVisible();

  await page.goto('/situations/basics');
  const roleplay = page.getByRole('link', { name: 'Почати розмову' });
  await expect(roleplay).toBeVisible();
  // Рольова гра — в одному місці, над фразами (UI-016)
  await page.getByRole('tab', { name: /^Діалоги/ }).click();
  await expect(roleplay).toBeHidden();
  await page.getByRole('tab', { name: /^Фрази/ }).click();
  await roleplay.click();
  await expect(page).toHaveURL(/\/situations\/basics\/roleplay$/);
  await expect(page.getByText('Текстом або голосом · до 8 ваших реплік')).toBeVisible();
  await expect(page.getByText(/Співрозмовника грає AI/)).toBeVisible();
  await expect(page.getByRole('button', { name: 'Почати розмову' })).toBeVisible();
});

test.describe('голос на iPhone', () => {
  test.use({
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/159.0 Mobile/15E148 Safari/604.1',
    permissions: ['microphone'],
    serviceWorkers: 'block',
  });

  test('згода → запис → текст від сервера; відмова в «Профілі» — запис більше не надсилається', async ({ page }) => {
    // Розпізнавання імітуємо: тестовий акаунт не має доступу, а ключ AI в CI не потрібен
    const sent: Array<{ consent?: string; type?: string; riff: string; bytes: number }> = [];
    let heard = '';
    await page.route(/\/api\/stt/, async (route) => {
      const req = route.request();
      if (req.method() === 'GET') return route.fulfill({ json: { enabled: true } });
      const body = req.postDataBuffer();
      const h = req.headers();
      sent.push({ consent: h['x-stt-consent'], type: h['content-type'], riff: body?.subarray(0, 4).toString('latin1') ?? '', bytes: body?.length ?? 0 });
      return route.fulfill({ json: { text: heard } });
    });

    await page.goto('/situations/basics');
    await page.getByRole('button', { name: 'Говорити' }).click();
    await page.getByRole('button', { name: /Повторити за диктором/ }).click();
    heard = (await page.locator('p[lang="hr"]').first().innerText()).trim();
    expect(heard).not.toBe('');

    await page.getByRole('button', { name: 'Почати говорити' }).click();
    const consent = page.getByRole('dialog', { name: /Google Gemini/ });
    await expect(consent).toBeVisible();
    expect(sent, 'до згоди нічого не надсилаємо').toHaveLength(0);
    await consent.getByRole('button', { name: 'Погоджуюся' }).click();

    await expect(page.getByText('Слухаю… говоріть')).toBeVisible();
    await page.waitForTimeout(1_500);
    await page.getByRole('button', { name: 'Зупинити' }).click();
    await expect(page.getByText('Чудово! Вас зрозуміють.')).toBeVisible();
    expect(sent).toHaveLength(1);
    expect(sent[0]).toMatchObject({ consent: '1', type: 'audio/wav', riff: 'RIFF' });
    expect(sent[0].bytes).toBeGreaterThan(20_000);

    await page.goto('/profile');
    const toggle = page.getByRole('switch', { name: /Надсилати записи в Google Gemini/ });
    await expect(toggle).toHaveAttribute('aria-checked', 'true');
    await toggle.click();
    await expect(toggle).toHaveAttribute('aria-checked', 'false');

    await page.goto('/situations/basics');
    await page.getByRole('button', { name: 'Говорити' }).click();
    await page.getByRole('button', { name: /Повторити за диктором/ }).click();
    await page.getByRole('button', { name: 'Почати говорити' }).click();
    await page.waitForTimeout(2_500);
    await expect(consent).toHaveCount(0);
    expect(sent, 'після відмови запису немає').toHaveLength(1);
  });
});

test.describe('швидкість сторінок', () => {
  // Без service worker: міряємо мережу й сервер, а не відповідь з кешу PWA
  test.use({ serviceWorkers: 'block' });

  test('телефон + повільна 4G: час відкриття 6 сторінок після входу записано (звіт — у підсумку запуску)', async ({ page }, testInfo) => {
    test.setTimeout(240_000);
    const pages = ['/', '/lessons', `/lesson/${TEST_LESSON_ID}`, '/reading', '/dictionary', '/trainer'];

    // Розігрів без обмежень: спільний JavaScript у кеші, як у людини, що вже відкривала застосунок
    await page.goto('/');
    await expect(page.getByRole('navigation').first()).toBeVisible();
    await throttle(page);

    const rows: PageTiming[] = [];
    for (const path of pages) {
      await page.goto(path, { waitUntil: 'load', timeout: 60_000 });
      await expect(page, `${path}: відкрилась сама сторінка, а не вхід`).not.toHaveURL(/\/(login|onboarding)(\?|$)/);
      await expect(page.getByRole('heading').first()).toBeVisible({ timeout: 30_000 });
      await page.waitForTimeout(1_500); // LCP і зсуви після гідратації
      const timing = await readTiming(page, path.replace(TEST_LESSON_ID, '[id]'));
      expect(timing.loadMs, `${path}: подія load`).toBeGreaterThan(0);
      rows.push(timing);
    }

    const table = timingTable(rows);
    console.log(`\n${table}`);
    writeStepSummary(table);
    await testInfo.attach('page-timings.json', { body: JSON.stringify(rows, null, 2), contentType: 'application/json' });
    for (const warning of overTarget(rows)) testInfo.annotations.push({ type: 'warning', description: warning });
    expect(rows).toHaveLength(pages.length);
  });
});

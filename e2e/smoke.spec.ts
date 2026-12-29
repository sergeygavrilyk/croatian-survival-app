import { expect, test as base } from '@playwright/test';
import { HAS_USER } from './env';
import { slowCpu } from './perf';
import { readBuiltJs } from '../scripts/dev/js-build';

/**
 * Smoke — без входу й без бази: працює і в CI (підставні адреси Supabase), і на комп'ютері власника.
 * Перевіряє, що збірка відкривається, захищені сторінки ведуть на вхід, а PWA зібрано.
 *
 * Тег `@ui` — сценарії зі сторінкою в браузері: вони ще й у проєктах інших браузерів і ширин (playwright.config.ts).
 * Перевірки через `request` (заголовки, API, маніфест) від браузера не залежать — лише в проєкті `smoke`.
 */
const UI = { tag: '@ui' };

/** Проєкт з `metadata.cpuSlowdown` (Chromium) — процесор повільніший, як на бюджетному Android. */
const test = base.extend({
  page: async ({ page, browserName }, provide, testInfo) => {
    const rate = Number((testInfo.project.metadata as { cpuSlowdown?: number })?.cpuSlowdown ?? 0);
    if (rate > 1 && browserName === 'chromium') await slowCpu(page, rate);
    await provide(page);
  },
});

test('вхід: форма українською, перемикач «Реєстрація»', UI, async ({ page }) => {
  await page.goto('/login');
  await expect(page.locator('html')).toHaveAttribute('lang', 'uk');
  await expect(page.getByRole('heading', { level: 1, name: 'Раді вас бачити!' })).toBeVisible();
  await expect(page.getByLabel('Email')).toBeVisible();
  await expect(page.getByLabel('Пароль')).toBeVisible();
  await expect(page.getByRole('button', { name: 'Увійти' })).toBeVisible();
  await expect(page.locator('img[src="/mascot/pjegica.svg"]')).toBeVisible();
  await expect(page.getByText(/^Кава, робота, нові друзі/)).toBeVisible();

  await page.getByRole('button', { name: 'Реєстрація' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Почнімо!' })).toBeVisible();
  await expect(page.getByText(/Щонайменше \d+ символів/)).toBeVisible();
  await expect(page.getByRole('button', { name: 'Створити акаунт' })).toBeVisible();
});

test('вхід на низькому екрані ноутбука: привітання ліворуч, форма праворуч, «Увійти» видно без прокручування', async ({ page }) => {
  await page.setViewportSize({ width: 1366, height: 650 });
  await page.goto('/login');
  const submit = page.getByRole('button', { name: 'Увійти', exact: true });
  await expect(submit).toBeInViewport({ ratio: 1 });
  const [title, form] = [(await page.getByRole('heading', { level: 1 }).boundingBox())!, (await submit.boundingBox())!];
  expect(form.x).toBeGreaterThan(title.x + title.width);
  expect(await page.evaluate(() => document.documentElement.scrollHeight)).toBeLessThanOrEqual(650);
});

test('поворот екрана: вхід і 404 не ширші за екран, кнопки видно', UI, async ({ page }) => {
  const size = page.viewportSize()!;
  for (const viewport of [size, { width: size.height, height: size.width }]) {
    await page.setViewportSize(viewport);
    await page.goto('/login');
    const logo = page.locator('img[src="/icons/google-g.png"]');
    await expect(logo).toBeVisible();
    expect(await logo.evaluate((img: HTMLImageElement) => img.naturalWidth)).toBeGreaterThan(0);
    await page.getByRole('button', { name: 'Увійти', exact: true }).scrollIntoViewIfNeeded();
    await expect(page.getByRole('button', { name: 'Увійти', exact: true })).toBeInViewport({ ratio: 1 });
    expect(await page.evaluate(() => document.documentElement.scrollWidth), `вхід, ${viewport.width} px`).toBeLessThanOrEqual(viewport.width);
    await page.goto('/nema-takve-stranice');
    await expect(page.getByRole('link', { name: 'До уроків' })).toBeVisible();
    expect(await page.evaluate(() => document.documentElement.scrollWidth), `404, ${viewport.width} px`).toBeLessThanOrEqual(viewport.width);
  }
});

test('вхід через Google: кнопка веде до Google через Supabase і повертає на цей сайт; скасовано — зрозуміле повідомлення', UI, async ({ page, baseURL }) => {
  // До Google не ходимо: перевіряємо адресу, на яку веде кнопка
  await page.route(/\/auth\/v1\/authorize/, (route) => route.fulfill({ contentType: 'text/html', body: '<h1>Google</h1>' }));
  await page.goto('/login');
  await page.getByRole('button', { name: 'Продовжити з Google' }).click();
  await page.waitForURL(/\/auth\/v1\/authorize/);
  const params = new URL(page.url()).searchParams;
  expect(params.get('provider')).toBe('google');
  expect(params.get('redirect_to')).toBe(`${new URL(baseURL!).origin}/auth/confirm?via=google`);
  expect(params.get('code_challenge'), 'код обмінює лише цей браузер (PKCE)').toBeTruthy();

  await page.goto('/auth/confirm?via=google&error=access_denied');
  await expect(page).toHaveURL(/\/login\?error=google$/);
  await expect(page.getByText('Вхід через Google не завершено.')).toBeVisible();
  await page.goto('/auth/confirm?error=access_denied');
  await expect(page.getByText('Посилання з листа недійсне або застаріле.')).toBeVisible();
});

test('вхід відкривається, навіть коли браузер блокує сховище', UI, async ({ page }) => {
  await page.addInitScript(() => {
    Object.defineProperty(window, 'localStorage', { get: () => { throw new DOMException('Access is denied', 'SecurityError'); } });
  });
  await page.goto('/login');
  await expect(page.locator('img[src="/mascot/pjegica.svg"]')).toBeVisible();
  await page.getByRole('button', { name: 'Реєстрація' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Почнімо!' })).toBeVisible();
});

test('шрифт: усі українські й хорватські літери — з одного шрифту застосунку, а не запасного', UI, async ({ page }) => {
  await page.goto('/login');
  const result = await page.evaluate(async () => {
    const letters = [...'абвгґдеєжзиіїйклмнопрстуфхцчшщьюяАБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯ’«»—ABCČĆDĐŠŽabcčćdđefghijklmnoprsštuvzž0123456789'];
    const h1 = document.querySelector('h1')!;
    const [heading, body] = [h1, document.body].map((el) => getComputedStyle(el).fontFamily.split(',')[0].trim());
    await document.fonts.load(`700 40px ${heading}`, letters.join(''));
    const ctx = document.createElement('canvas').getContext('2d')!;
    const width = (font: string, ch: string) => ((ctx.font = `700 40px ${font}`), ctx.measureText(ch).width);
    // Літери немає в шрифті → її ширину дає запасний, а в monospace і serif вона різна
    return { heading, body, missing: letters.filter((ch) => width(`${heading}, monospace`, ch) !== width(`${heading}, serif`, ch)) };
  });
  expect(result.heading).toBe(result.body);
  expect(result.missing).toEqual([]);
});

for (const path of [
  '/lessons',
  '/lessons?level=A1',
  '/lesson/c0000000-0000-0000-0000-000000000001',
  '/lessons/grammar?level=A1',
  '/lessons/grammar/review?level=A0',
  '/practice?item=phr_work_A0_0',
  '/samples',
]) {
  test(`без входу ${path} → сторінка входу`, UI, async ({ page }) => {
    await page.goto(path);
    await expect(page).toHaveURL(/\/login(\?|$)/);
    await expect(page.getByRole('heading', { level: 1, name: 'Раді вас бачити!' })).toBeVisible();
  });
}

test('текст для читання з хибною адресою — «Текст не знайдено» і шлях назад', UI, async ({ page }) => {
  await page.goto('/reading/not-a-text');
  await expect(page.getByRole('heading', { name: 'Текст не знайдено' })).toBeVisible();
  await expect(page.getByRole('link', { name: 'До текстів' })).toHaveAttribute('href', '/reading');
});

test('хибна адреса — 404 і сторінка «Сторінку не знайдено» українською з шляхом на головну', UI, async ({ page }) => {
  const res = await page.goto('/takoi-storinky-nemaje');
  expect(res?.status()).toBe(404);
  await expect(page.locator('html')).toHaveAttribute('lang', 'uk');
  await expect(page.getByRole('heading', { level: 1, name: 'Сторінку не знайдено' })).toBeVisible();
  await expect(page).toHaveTitle('Сторінку не знайдено · Croatia survival');
  await expect(page.getByText('Ваш прогрес збережено', { exact: false })).toBeVisible();
  await expect(page.getByRole('link', { name: 'На головну' })).toHaveAttribute('href', '/');
  await expect(page.getByRole('link', { name: 'До уроків' })).toHaveAttribute('href', '/lessons');
  await expect(page.getByText(/could not be found/i)).toHaveCount(0);
  // Сцена з талісманом: не обрано — Pjegica; 🔊 на 404 немає (сторінку бачать і без входу, а озвучення — лише після входу)
  const scene = page.locator('img[src="/mascot/scenes/404-pjegica.svg"]');
  await expect(scene).toBeVisible();
  expect(await scene.evaluate((img: HTMLImageElement) => img.naturalWidth)).toBeGreaterThan(0);
  await expect(page.getByText('Izgubili smo se!')).toHaveAttribute('lang', 'hr');
  await expect(page.getByRole('button', { name: 'Прослухати' })).toHaveCount(0);
});

test('PWA зібрано: маніфест і service worker віддаються', async ({ request }) => {
  const manifest = await request.get('/manifest.json');
  expect(manifest.ok()).toBe(true);
  const json = (await manifest.json()) as { name?: string; icons?: unknown[] };
  expect(json.name).toBeTruthy();
  expect(json.icons?.length).toBeGreaterThan(0);
  // Екран можна повертати (планшети, рішення власника 2026-12-23)
  expect((json as { orientation?: string }).orientation).toBeUndefined();
  for (const icon of json.icons as { src: string }[]) {
    const res = await request.get(icon.src);
    expect(res.status(), icon.src).toBe(200);
    expect(res.headers()['content-type'], icon.src).toBe('image/png');
  }

  const sw = await request.get('/sw.js');
  expect(sw.ok(), 'public/sw.js з\'являється лише після npm run build').toBe(true);
});

test('іконка на початковому екрані iPhone: посилання на сторінці, файл віддається без входу, підпис — «Хорватська»', UI, async ({ page, request }) => {
  await page.goto('/login');
  const icon = page.locator('link[rel="apple-touch-icon"]');
  await expect(icon).toHaveAttribute('sizes', '180x180');
  const res = await request.get((await icon.getAttribute('href')) ?? '');
  expect(res.status()).toBe(200);
  expect(res.headers()['content-type']).toBe('image/png');
  await expect(page.locator('meta[name="apple-mobile-web-app-title"]')).toHaveAttribute('content', 'Хорватська');
});

test('озвучення /api/tts без входу — 401, звук не віддається', async ({ request }) => {
  const res = await request.get('/api/tts?text=Dobar%20dan');
  expect(res.status()).toBe(401);
  expect(res.headers()['content-type'] ?? '').not.toContain('audio');
});

test('розпізнавання /api/stt без входу — 401: ні дозволу, ні тексту', async ({ request }) => {
  expect((await request.get('/api/stt')).status()).toBe(401);
  const res = await request.post('/api/stt?lang=hr-HR', {
    headers: { 'Content-Type': 'audio/wav', 'x-stt-consent': '1' },
    data: Buffer.alloc(4000),
  });
  expect(res.status()).toBe(401);
  expect(await res.text()).not.toContain('"text"');
});

test('тестової адреси Sentry /api/sentry-test немає — 404 (перевірку пройдено 2026-12-07)', async ({ request }) => {
  const res = await request.get('/api/sentry-test');
  expect(res.status()).toBe(404);
});

test('заголовки безпеки: сайт не вбудовується в чужі сторінки, повна CSP — у режимі звіту', async ({ request }) => {
  for (const path of ['/login', '/manifest.json']) {
    const h = (await request.get(path)).headers();
    expect(h['x-frame-options'], path).toBe('DENY');
    expect(h['x-content-type-options'], path).toBe('nosniff');
    expect(h['referrer-policy'], path).toBe('strict-origin-when-cross-origin');
    expect(h['permissions-policy'], path).toContain('microphone=(self)');
    expect(h['content-security-policy'], path).toContain("frame-ancestors 'none'");
    expect(h['content-security-policy'], path).not.toContain('script-src');
    expect(h['content-security-policy-report-only'], path).toContain("default-src 'self'");
  }
});

test('Web Vitals: /api/vitals приймає замір без входу й хибне тіло — 204, нічого не ламає', async ({ request }) => {
  const ok = await request.post('/api/vitals', { data: { name: 'LCP', value: 1200, url: '/lessons', navigation_type: 'navigate' } });
  expect(ok.status()).toBe(204);
  const bad = await request.post('/api/vitals', { data: '{not json', headers: { 'Content-Type': 'application/json' } });
  expect(bad.status()).toBe(204);
  const big = await request.post('/api/vitals', { data: { name: 'LCP', value: 1200, pad: 'x'.repeat(5000) } });
  expect(big.status()).toBe(204);
  expect((await request.get('/api/vitals')).status()).toBe(405);
});

test('/api/health: база не відповідає (підставна адреса) — 503 без подробиць і без кешу', async ({ request }) => {
  test.skip(HAS_USER, 'є .env.local зі справжньою базою — її перевіряє user.spec.ts');
  const res = await request.get('/api/health');
  expect(res.status()).toBe(503);
  expect(await res.json()).toEqual({ status: 'error' });
  expect(res.headers()['cache-control']).toContain('no-store');
});

test('вага сторінок: перевірка рахує саме ті файли, які завантажує браузер', async ({ browser, baseURL }) => {
  test.skip(Boolean(process.env.E2E_BASE_URL), 'Чужий сервер — збірка в .next може бути не його');
  const { pages } = readBuiltJs('.next');
  // «Вхід» — проста сторінка; у «Піснях» спільний Link лежить у файлі сусідньої сторінки «Ситуації»
  for (const path of ['/login', '/situations/songs']) {
    const counted = pages.find((p) => p.page === path)!;
    const context = await browser.newContext({ baseURL, serviceWorkers: 'block' });
    const page = await context.newPage();
    // Наступні сторінки застосунок готує наперед — їхній код не цієї сторінки
    await page.route((url) => url.searchParams.has('_rsc'), (route) => route.abort());
    const loaded = new Set<string>();
    page.on('request', (request) => {
      const file = decodeURIComponent(request.url()).match(/\/_next\/(static\/chunks\/[^?]+\.js)/)?.[1];
      if (file && request.resourceType() === 'script') loaded.add(file);
    });
    await page.goto(path, { waitUntil: 'load' });
    await expect(page.getByRole('heading', { level: 1 })).toBeVisible();

    const hint = 'формат збірки Next.js міг змінитися — lib/js-budget.ts';
    await expect.poll(() => counted.first.filter((f) => !loaded.has(f)), `${path}: пораховано, але не завантажено; ${hint}`).toEqual([]);
    const known = new Set([...counted.first, ...counted.later]);
    expect([...loaded].filter((f) => !known.has(f)), `${path}: завантажено, але не пораховано; ${hint}`).toEqual([]);
    await context.close();
  }
});

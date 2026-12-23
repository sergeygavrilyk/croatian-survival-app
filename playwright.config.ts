import { defineConfig, devices } from '@playwright/test';
import { AUTH_FILE, HAS_USER } from './e2e/env';

/**
 * E2E (docs/TESTING.md §3). Запуск: `npm run e2e` (збірка + сервер на :3100 + smoke, setup, user),
 * `npm run e2e:smoke` (лише без входу) або `npm run e2e:smoke:all` (без входу в усіх браузерах і ширинах;
 * спершу `npx playwright install chromium webkit`). CI: робота `app` — smoke, `e2e-browsers` — інші браузери,
 * `e2e-user` — setup + user.
 *
 * Тестовий акаунт: E2E_EMAIL і E2E_PASSWORD — у .env.local на комп'ютері власника (у git не потрапляє)
 * і в репозиторних секретах GitHub для CI (рішення власника 2026-11-14). Без них сценарії з входом пропускаються.
 * Офлайн перевіряємо лише у збірці: у `npm run dev` PWA вимкнено.
 */
const PORT = Number(process.env.E2E_PORT ?? 3100);
const baseURL = process.env.E2E_BASE_URL ?? `http://localhost:${PORT}`;

export default defineConfig({
  testDir: 'e2e',
  timeout: 90_000,
  expect: { timeout: 15_000 },
  fullyParallel: false,
  workers: 1, // один тестовий акаунт — сценарії по черзі
  forbidOnly: Boolean(process.env.CI),
  retries: process.env.CI ? 1 : 0,
  reporter: [['list'], ['html', { open: 'never' }]],
  use: {
    ...devices['Pixel 7'], // застосунок — для телефона
    baseURL,
    locale: 'uk-UA',
    timezoneId: 'Europe/Zagreb',
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
  },
  projects: [
    { name: 'smoke', testMatch: /smoke\.spec\.ts/ },
    // Інші браузери й ширини — лише сценарії зі сторінкою (тег @ui), без входу. Тримаємо за рушієм і шириною,
    // а не за моделями телефонів: Android 360 px (Chromium, темна тема, процесор ×4), iPhone і iPad (WebKit — усі браузери на iOS).
    {
      name: 'smoke-android-360',
      testMatch: /smoke\.spec\.ts/,
      grep: /@ui/,
      use: { ...devices['Galaxy S24'], colorScheme: 'dark', reducedMotion: 'reduce' },
      metadata: { cpuSlowdown: 4 },
    },
    {
      name: 'smoke-iphone',
      testMatch: /smoke\.spec\.ts/,
      grep: /@ui/,
      use: { ...devices['iPhone 17'], reducedMotion: 'reduce' },
    },
    // Планшет (рішення власника 2026-12-23): iPad 810 × 1080 у Safari; поворот екрана — у самому сценарії
    {
      name: 'smoke-ipad',
      testMatch: /smoke\.spec\.ts/,
      grep: /@ui/,
      use: { ...devices['iPad (gen 7)'], reducedMotion: 'reduce' },
    },
    { name: 'setup', testMatch: /auth\.setup\.ts/ },
    {
      name: 'user',
      testMatch: /user\.spec\.ts/,
      dependencies: ['setup'],
      use: {
        storageState: HAS_USER ? AUTH_FILE : undefined,
        // мікрофон-імітація Chrome (гудки) — для запису фрази; інших сценаріїв не стосується
        launchOptions: { args: ['--use-fake-ui-for-media-stream', '--use-fake-device-for-media-stream'] },
      },
    },
  ],
  // Свій сервер на :3100, щоб не заважати `npm run dev` на :3000. У CI збірка вже є — лише запуск.
  webServer: process.env.E2E_BASE_URL
    ? undefined
    : {
        command: process.env.CI ? `npm run start -- -p ${PORT}` : `npm run build && npm run start -- -p ${PORT}`,
        url: baseURL,
        reuseExistingServer: false,
        timeout: 300_000,
        stdout: 'ignore',
        stderr: 'pipe',
      },
});

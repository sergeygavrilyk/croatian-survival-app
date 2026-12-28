import type { NextConfig } from "next";
import withPWAInit from "@ducanh2912/next-pwa";
import { withSentryConfig } from "@sentry/nextjs/config";
import packageJson from "./package.json";
import { buildAppVersion } from "./lib/app-version.ts";
import { apiCacheRule, dialogueCacheRule, pageCacheRules, photoCacheRule, PUBLIC_EXCLUDES } from "./lib/pwa-cache.ts";
import { securityHeaders } from "./lib/security-headers.ts";
import { serverActionKey } from "./lib/server-action-key.ts";

// Сторінка, відкрита до оновлення сайту, і далі зберігає прогрес: номери server actions однакові в усіх збірках
const actionKey = serverActionKey(process.env);
if (actionKey) process.env.NEXT_SERVER_ACTIONS_ENCRYPTION_KEY = actionKey;

const withPWA = withPWAInit({
  dest: "public",
  cacheOnFrontEndNav: true,
  aggressiveFrontEndNavCaching: true,
  // «Сьогодні» («/») — за тими самими правилами, що й решта сторінок (lib/pwa-cache.ts). Вбудоване правило бібліотеки
  // (кеш `start-url`) завантажувало сторінку двічі, зберігало й сторінку помилки, а вихід з акаунта його не чистив.
  // Обидві опції разом: з одним `dynamicStartUrl: false` особиста сторінка потрапила б у файли застосунку.
  cacheStartUrl: false,
  dynamicStartUrl: false,
  // Не перезавантажувати сторінку, коли мережа повертається (§76): на телефоні мережа «моргає», і перезавантаження
  // губило відповіді уроку, ще не збережені, та скасовувало перехід, який людина вже почала (причина нестабільного
  // E2E-тесту офлайну, 2026-11-16). Свіжі дані й так приходять з мережею при наступному переході.
  reloadOnOnline: false,
  disable: process.env.NODE_ENV === "development",
  // Сторінки — 30 днів і до 200 штук замість стандартних 24 годин і 32 (§76, рішення власника 2026-11-16): lib/pwa-cache.ts
  extendDefaultRuntimeCaching: true,
  // Фото уроків — на телефон лише разом з уроком чи збереженням наперед (lib/pwa-cache.ts, photoCacheRule)
  publicExcludes: PUBLIC_EXCLUDES,
  workboxOptions: {
    disableDevLogs: true,
    runtimeCaching: [photoCacheRule, ...pageCacheRules, dialogueCacheRule, apiCacheRule],
  },
});

// Номер збірки для браузера: інший, ніж минулого разу, — застосунок оновився, і збережені для офлайну сторінки
// треба оновити (components/OfflineRefresh.tsx, §76). Vercel — id розгортання; інакше — час збірки.
const buildId = process.env.VERCEL_DEPLOYMENT_ID || process.env.VERCEL_GIT_COMMIT_SHA || String(Date.now());

// Версія в подіях аналітики (lib/app-version.ts): видно, яка збірка відкрита в людини
const appVersion = buildAppVersion(packageJson.version, process.env.VERCEL_GIT_COMMIT_SHA);

const nextConfig: NextConfig = {
  reactStrictMode: true,
  env: { NEXT_PUBLIC_BUILD_ID: buildId, NEXT_PUBLIC_APP_VERSION: appVersion, SERVER_ACTION_KEY: actionKey ? "fixed" : "random" },
  // Заголовки безпеки для всіх сторінок і файлів (lib/security-headers.ts): повна CSP — поки лише звіт.
  async headers() {
    return [
      {
        source: "/:path*",
        headers: securityHeaders({
          supabaseUrl: process.env.NEXT_PUBLIC_SUPABASE_URL,
          sentryDsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
          dev: process.env.NODE_ENV === "development",
        }),
      },
    ];
  },
};

// Sentry (рішення власника 2026-12-07): збірка без SENTRY_AUTH_TOKEN працює, лише без завантаження source maps
// (тоді стек на проді — мініфікований). Токен — лише в секретах хостингу / GitHub, ніколи в репозиторії.
export default withSentryConfig(withPWA(nextConfig), {
  org: "serhii-havryliuk",
  project: "croatian-survival-app",
  authToken: process.env.SENTRY_AUTH_TOKEN,
  silent: !process.env.CI,
  widenClientFileUpload: true,
  telemetry: false,
});
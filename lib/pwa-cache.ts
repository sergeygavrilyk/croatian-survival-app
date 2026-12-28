/**
 * Кеш сторінок PWA (§76, рішення власника 2026-11-16).
 *
 * Стандартні налаштування @ducanh2912/next-pwa зберігають сторінку лише 24 години й не більше 32 сторінок:
 * урок, відкритий учора, сьогодні без мережі не відкривався. Тут — власні правила для трьох кешів сторінок
 * (`pages-rsc-prefetch`, `pages-rsc`, `pages`); решту стандартних правил бібліотека додає сама
 * (`extendDefaultRuntimeCaching: true`), а однойменні стандартні — прибирає.
 *
 * Важливо:
 * - власні правила стають ПЕРЕД стандартними, тому правило `pages` ловить лише відкриття сторінки
 *   (`request.mode === 'navigate'`), а не скрипти, стилі й картинки — їх кешують стандартні правила;
 * - Workbox переносить `urlPattern` у service worker як текст функції, тому функції — без зовнішніх змінних;
 * - `networkTimeoutSeconds`: на слабкій мережі (метро) сторінка відкривається з кешу за 5 с замість «висіти»;
 *   якщо копії в кеші немає — чекаємо мережу далі. Свіжа сторінка з мережі все одно оновлює кеш;
 * - уроки й ситуації наперед (lib/offline-prefetch.ts) — звичайний запит із заголовком `X-Offline-Prefetch: page`;
 *   четверте правило кладе його в той самий кеш `pages`, і без мережі сторінка відкривається, як щойно відвідана.
 *   Лише відповіді 200: переадресація на вхід (сесія скінчилась) у кеш не потрапляє.
 * - після оновлення застосунку збережені сторінки оновлюються тим самим правилом (`X-Offline-Prefetch: full`,
 *   lib/offline-refresh.ts): стара сторінка посилається на файли старої збірки, яких на телефоні вже немає.
 */

/** Скільки зберігаємо сторінку в кеші: 30 днів. */
export const PAGE_CACHE_MAX_AGE_SECONDS = 30 * 24 * 60 * 60;
/** Скільки сторінок (уроків, текстів, екранів) тримаємо: 200 (~100 КБ кожна, разом ≤ ~20 МБ). */
export const PAGE_CACHE_MAX_ENTRIES = 200;
/** Скільки чекати мережу, перш ніж показати копію з кешу. */
export const PAGE_NETWORK_TIMEOUT_SECONDS = 5;

type UrlPatternArgs = { request: Request; url: URL; sameOrigin: boolean };

export type PageCacheRule = {
  urlPattern: (args: UrlPatternArgs) => boolean;
  handler: 'NetworkFirst';
  options: {
    cacheName: 'pages-rsc-prefetch' | 'pages-rsc' | 'pages';
    networkTimeoutSeconds?: number;
    expiration: { maxEntries: number; maxAgeSeconds: number };
    /** Які відповіді класти в кеш (за замовчуванням Workbox бере 0 і 200) */
    cacheableResponse?: { statuses: number[] };
  };
};

/** Кеші сторінок — їх чистимо, коли людина виходить з акаунта (там її «Сьогодні», прогрес, ім'я). */
export const PAGE_CACHE_NAMES = ['pages-rsc-prefetch', 'pages-rsc', 'pages'] as const;

/** Старий кеш «Сьогодні» (до 2026-12-28): правила вже немає, а копія могла лишитися на телефоні — прибираємо. */
export const OLD_START_CACHE = 'start-url';

/**
 * Загальний кеш бібліотеки: сюди потрапляють сторінки, які вона бере у фоні під час переходів, — теж особисті.
 * Чистимо при виході разом із PAGE_CACHE_NAMES.
 */
export const OTHER_PERSONAL_CACHES = [OLD_START_CACHE, 'others'] as const;

export const pageCacheRules: PageCacheRule[] = [
  {
    // Попереднє завантаження сторінки роутером Next.js (посилання на екрані)
    urlPattern: ({ request, url, sameOrigin }) =>
      sameOrigin &&
      !url.pathname.startsWith('/api/') &&
      request.headers.get('RSC') === '1' &&
      request.headers.get('Next-Router-Prefetch') === '1',
    handler: 'NetworkFirst',
    options: {
      cacheName: 'pages-rsc-prefetch',
      expiration: { maxEntries: PAGE_CACHE_MAX_ENTRIES, maxAgeSeconds: PAGE_CACHE_MAX_AGE_SECONDS },
    },
  },
  {
    // Перехід усередині застосунку (дані сторінки для роутера Next.js)
    urlPattern: ({ request, url, sameOrigin }) =>
      sameOrigin && !url.pathname.startsWith('/api/') && request.headers.get('RSC') === '1',
    handler: 'NetworkFirst',
    options: {
      cacheName: 'pages-rsc',
      networkTimeoutSeconds: PAGE_NETWORK_TIMEOUT_SECONDS,
      expiration: { maxEntries: PAGE_CACHE_MAX_ENTRIES, maxAgeSeconds: PAGE_CACHE_MAX_AGE_SECONDS },
    },
  },
  {
    // Відкриття сторінки (адреса, оновлення, нова вкладка, перехід без роутера)
    urlPattern: ({ request, url, sameOrigin }) =>
      sameOrigin && request.mode === 'navigate' && !url.pathname.startsWith('/api/'),
    handler: 'NetworkFirst',
    options: {
      cacheName: 'pages',
      networkTimeoutSeconds: PAGE_NETWORK_TIMEOUT_SECONDS,
      expiration: { maxEntries: PAGE_CACHE_MAX_ENTRIES, maxAgeSeconds: PAGE_CACHE_MAX_AGE_SECONDS },
    },
  },
  {
    // Сторінка наперед для офлайну (lib/offline-prefetch.ts, «page») чи оновлення збереженої після оновлення
    // застосунку (lib/offline-refresh.ts, «full»): той самий кеш, що й відкриття сторінки
    urlPattern: ({ request, url, sameOrigin }) =>
      sameOrigin &&
      !url.pathname.startsWith('/api/') &&
      ['page', 'full'].includes(request.headers.get('X-Offline-Prefetch') ?? ''),
    handler: 'NetworkFirst',
    options: {
      cacheName: 'pages',
      expiration: { maxEntries: PAGE_CACHE_MAX_ENTRIES, maxAgeSeconds: PAGE_CACHE_MAX_AGE_SECONDS },
      cacheableResponse: { statuses: [200] },
    },
  },
];

/**
 * Фото й картини уроків (public/lesson-images/*.webp, *.jpg) — на телефон не разом із застосунком (`publicExcludes` у
 * next.config.ts), а коли людина відкриває урок чи текст або зберігає уроки наперед (рішення власника 2026-12-27).
 * CacheFirst: файл не змінюється, нова картина — нова назва. До 200 штук (≤ 120 КБ кожна), рік. Правило має стояти ПЕРШИМ:
 * запит наперед має заголовок `X-Offline-Prefetch` і інакше потрапив би в кеш сторінок.
 */
export const photoCacheRule = {
  urlPattern: ({ url, sameOrigin }: UrlPatternArgs) => sameOrigin && /^\/lesson-images\/[a-z0-9-]+\.(webp|jpg)$/.test(url.pathname),
  handler: 'CacheFirst' as const,
  method: 'GET' as const,
  options: {
    cacheName: 'lesson-photos',
    expiration: { maxEntries: 200, maxAgeSeconds: 365 * 24 * 60 * 60 },
    cacheableResponse: { statuses: [200] },
  },
};

/** Файли public/, яких немає в кеші застосунку наперед: фото уроків (їх зберігає photoCacheRule). */
export const PUBLIC_EXCLUDES = ['!noprecache/**/*', '!lesson-images/*.webp', '!lesson-images/*.jpg'];

/**
 * Репліки діалогів «Ситуацій» (lib/dialogue-lines.ts): діалог, відкритий раз з інтернетом, відкривається й без нього —
 * 30 днів, до 200 останніх. У `apis` вони витісняли б одне одного (там лише 16 відповідей на добу). Лише повні відповіді
 * (200): «немає» чи збій у кеш не потрапляють. Вихід з акаунта кеш не чистить: діалоги для всіх однакові.
 */
export const dialogueCacheRule = {
  urlPattern: ({ url, sameOrigin }: UrlPatternArgs) => sameOrigin && url.pathname.startsWith('/api/dialogues/'),
  handler: 'NetworkFirst' as const,
  method: 'GET' as const,
  options: {
    cacheName: 'dialogues',
    networkTimeoutSeconds: PAGE_NETWORK_TIMEOUT_SECONDS,
    expiration: { maxEntries: PAGE_CACHE_MAX_ENTRIES, maxAgeSeconds: PAGE_CACHE_MAX_AGE_SECONDS },
    cacheableResponse: { statuses: [200] },
  },
};

/**
 * Запити до /api/ — як у стандартному правилі `apis`, яке це замінює (та сама назва кешу), але без /api/tts: звук
 * програвач бере напряму з мережі. Він просить файл частинами (Range → 206), а копія цілого файлу з кешу service worker
 * на iPhone не грає; офлайн звуку однаково немає (§76). Без /api/stt: дозвіл на розпізнавання має бути свіжим.
 */
export const apiCacheRule = {
  urlPattern: ({ url, sameOrigin }: UrlPatternArgs) =>
    sameOrigin && url.pathname.startsWith('/api/') && !url.pathname.startsWith('/api/auth/callback') && !['/api/tts', '/api/stt'].includes(url.pathname),
  handler: 'NetworkFirst' as const,
  method: 'GET' as const,
  options: {
    cacheName: 'apis',
    networkTimeoutSeconds: 10,
    expiration: { maxEntries: 16, maxAgeSeconds: 24 * 60 * 60 },
  },
};

import tailwind from '@tailwindcss/vite';
import react from '@vitejs/plugin-react';
import { resolve } from 'node:path';
import { defineConfig } from 'vite';

const site = resolve(import.meta.dirname, '..');
const shim = (file: string) => resolve(import.meta.dirname, 'src/shims', file);

/** Лише відкриті значення: усе, що тут, потрапляє у файл застосунку */
const PUBLIC_ENV = [
  'NEXT_PUBLIC_SUPABASE_URL', 'NEXT_PUBLIC_SUPABASE_ANON_KEY', 'NEXT_PUBLIC_SENTRY_DSN', 'NEXT_PUBLIC_VERCEL_ENV',
  'NEXT_PUBLIC_BUILD_ID', 'NEXT_PUBLIC_APP_VERSION', 'MOBILE_SHOWN_NAME',
];

export default defineConfig({
  plugins: [react(), tailwind()],
  publicDir: resolve(site, 'public'),
  build: { target: 'chrome111' },
  define: Object.fromEntries(PUBLIC_ENV.map((name) => [`process.env.${name}`, JSON.stringify(process.env[name] ?? '')])),
  resolve: {
    dedupe: ['react', 'react-dom'],
    // Порядок важливий: спершу підміни серверного, потім «@/» — корінь сайту
    alias: [
      { find: 'next/link', replacement: shim('link.tsx') },
      { find: 'next/navigation', replacement: shim('router.ts') },
      { find: 'next/headers', replacement: shim('headers.ts') },
      // Інше з Next.js у застосунку не працює: збірка має впасти тут, а не екран на телефоні
      { find: /^next(\/.*)?$/, replacement: 'лише-на-сайті:next$1' },
      { find: '@/lib/ai-gemini', replacement: shim('ai.ts') },
      { find: '@/lib/session-user', replacement: shim('session-user.ts') },
      { find: '@/utils/supabase/server-writes', replacement: shim('server-writes.ts') },
      { find: /^@\/utils\/supabase\/(client|server)$/, replacement: shim('supabase.ts') },
      { find: /^@\//, replacement: `${site}/` },
    ],
  },
});

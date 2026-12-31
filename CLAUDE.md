@AGENTS.md

# Croatia survival — інструкції для Claude

Your ultimate goal is to lead the user from zero to independent use of Croatian in everyday, social, and work environments. North Star: the "Successful Learning Session" (Retrieval + Production + Feedback/Review). Optimize for real-life capability, not XP or screen time.

## Спершу — приватний репозиторій з правилами й документами

Цей репозиторій **публічний**: тут лише код, SQL, скрипти й CI. Правила роботи (процес, PR, документи, база, хорватський контент), стан проєкту, рішення власника, ТЗ і огляди для носія — у **приватному** репозиторії `sergeygavrilyk/croatian-survival-docs` (рішення власника 2026-12-08).

1. На початку сесії: `add_repo` (owner `sergeygavrilyk`, repo `croatian-survival-docs`, access `push`) → `git clone --depth 1 https://github.com/sergeygavrilyk/croatian-survival-docs /home/claude/croatian-survival-docs` → `register_repo_root`. Його `CLAUDE.md` — головний; без нього не починати зміни.
2. **Перед кожною задачею, також новою в тому самому чаті:** `git pull` приватного репозиторію → таблиця skills у його `CLAUDE.md`, `docs/PROJECT_STATE.md`, останні рядки `docs/DECISIONS.md` → завантажити всі потрібні skills (Skill tool). У першому повідомленні власнику назвати skills і що прочитано. Просте запитання — прочитати лише те, чого воно стосується.
3. Шляхи `docs/…` і `content/reviews/…` у коментарях коду, SQL і skills — шляхи в приватному репозиторії.
4. Сюди не кладемо `docs/`, `content/`, огляди, плани, рішення дослівно, внутрішні документи (`/docs/` і `/content/` — у `.gitignore`). Коміти й описи PR — коротко про зміни коду, без переказу рішень і планів.

## Стек і команди

Next.js 16 (App Router; middleware = `proxy.ts`; звіряйся з `node_modules/next/dist/docs/`) + React 19 + TypeScript + Tailwind CSS 4 + Supabase (`@supabase/ssr`) + PWA (`@ducanh2912/next-pwa`, вимкнено в dev).

```bash
npm ci             # npm 11 (Node 24), як у CI; на npm 10 (Node 22) — npx -y npm@11 ci. Не npm install: він може змінити lock-файл
npm run dev        # http://localhost:3000
npm run build      # у хмарі недоступно — перевіряє CI на кожному PR
npm run lint && npm run typecheck
npm test           # node --test, Node 22.6+: lib/*.test.ts
npm run e2e        # Playwright (e2e/): збірка + :3100; з входом — E2E_EMAIL/E2E_PASSWORD (.env.local власника; у CI — секрети GitHub)
```

- CI (`.github/workflows/ci.yml`) на кожному PR і на push у `main` (гілки перевіряє PR): lint, unit, збірка, типи, smoke E2E, SQL-тести (`scripts/dev/sqltests.sh`); на PR — ще **E2E з тестовим акаунтом** (робота `e2e-user`; після мержу в `main` — лише для PR Dependabot); PR — лише з зеленим CI, і робота `e2e-user` має реально пройти, а не бути пропущеною; виняток — PR від Dependabot: без Next.js / Supabase E2E з входом пропущено, з ними робота червона — Claude готує свою гілку з тим самим оновленням; PR, що змінює лише `package.json` / `package-lock.json`, пропускає SQL-тести. Нова сторінка / сценарій → E2E у `e2e/` (без входу — `smoke.spec.ts`, з входом — `user.spec.ts`). SQL у CI — як у робочій базі: PostgreSQL 17, `en_US.UTF-8`, база = стан `main`, нові файли PR — через `scripts/db/apply.sh` за назвою (`scripts/dev/apply_like_prod.sh`; локально — перед push). Рядок у `curdb.sh` для нового пакета **не потрібен**; порядок пакетів задає лише назва файлу. CI не пропускає PR, що змінює чи видаляє вже змерджений SQL (`scripts/dev/check_frozen_sql.sh`).
- Логіка — у `lib/` (без БД, імпорти з `.ts`), server actions лише авторизують і викликають її; нова логіка → тест у `lib/*.test.ts` (`npm test` бере всі такі файли сам).
- SQL-тести — `supabase/tests/*.test.sql` (транзакція + `ROLLBACK`); нова таблиця з даними користувача → тест ізоляції. Локальна БД і перевірка типів без `node_modules` — `scripts/dev/README.md`.
- **Наявні тести не послаблювати** (знизити поріг, прибрати перевірку, додати виняток, «рівно N» → «щонайменше N») — лише з дозволу власника щоразу: старе → нове і чому. Точні кількості, що змінились за погодженим планом, — оновлювати й називати в описі PR.
- Server actions викликають і сторінки, відкриті до оновлення сайту: дію не перейменовувати, не переносити й не прибирати, нові параметри — необов'язкові; стара лишається ще на один випуск (перелік — `lib/server-actions-guard.test.ts`, ключ — `lib/server-action-key.ts`).
- Нова фіча → події §71 через `track()` / `trackEvent()`; аналітика ніколи не ламає навчання.

## Правила коду (§75)

- Server Components беруть дані, Client Components — інтерактив (`page.tsx` → `components/*View.tsx`). Сервер: `createClient()` з `utils/supabase/server.ts`.
- **Нові екрани — без прив'язки до сервера Next.js:** компонент бере з Next.js лише `next/link` і `next/navigation`; запит до бази — функція в `lib/` (`lib/*-repo-supabase.ts`), яка отримує клієнта Supabase параметром, а сторінка чи server action лише викликає її; можливості браузера — за однією обгорткою. Стереже `lib/portable-screens-guard.test.ts`; переліки старих файлів у ньому лише коротшають. Переносиш старий екран — прибери його з переліку.
- Хто увійшов: сторінки читання — `getSessionUser()` (`lib/session-user.ts`, без запиту до Supabase; перелік файлів — `lib/session-user-guard.test.ts`); server actions, адмінка, пароль, «Почати з початку» — `auth.getUser()`.
- RLS для кожної нової таблиці (`auth.uid()`); `SUPABASE_SERVICE_ROLE_KEY` — лише на сервері, ніколи `NEXT_PUBLIC_`.
- AI — лише через `AIProvider` (`lib/ai-provider.ts`, `getAIProvider()`), мовлення — через `speechInput` (`utils/speech-input.ts`, `SpeechProvider`; `browserSpeech` напряму не імпортувати); кожен виклик AI/TTS/STT → `recordAiUsage()`. Відповідь AI — через перевірку (строгий JSON, хорватське без кирилиці), денний ліміт, мітка «AI». Аудіо користувача не зберігаємо.
- JavaScript сторінок: межі — `lib/js-budget.ts`, перевіряє CI (`scripts/dev/check_js_size.mts` після збірки); підняти межу — як послабити тест. Sentry у браузері — лише через `lib/sentry-lazy.ts` (`reportError()`), `@sentry/nextjs` у клієнтський код не імпортувати.
- Офлайн (§76): уроки, словник, вправи, SRS, прогрес; AI і мовлення — онлайн.
- UI: семантичні токени (`bg-primary`, `text-ink`…), примітиви `components/ui/`, `lucide-react`, хорватське — в `<Hr>` з 🔊 (діалектні зразки — без 🔊, з посиланням на запис носія), доступність §98.
- Інтерфейс українською, ідентифікатори англійською. Нова залежність, таблиця, помітна зміна UX — спершу запропонувати.
- Файли з CRLF (частина файлів власника) — зберігай закінчення рядків при правці.
- Коміти — англійською, Conventional Commits. Ніколи не додавай `.env*`, ключі, дампи даних, email власника.

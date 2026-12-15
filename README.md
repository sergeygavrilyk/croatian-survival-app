# Croatia survival

PWA-застосунок для вивчення хорватської мови україномовними (A0 → B2).

- **Схема бази даних:** [`supabase/migrations/`](supabase/migrations/)
- **Інструкції для Claude:** [`CLAUDE.md`](CLAUDE.md)

Специфікація й документи проєкту ведуться окремо й тут не публікуються.

## Запуск

```bash
npm install
npm run dev
```

Відкрийте http://localhost:3000. Тестовий урок: http://localhost:3000/lesson/c0000000-0000-0000-0000-000000000001

Потрібен файл `.env.local` (у git не потрапляє):

```
NEXT_PUBLIC_SUPABASE_URL=...
NEXT_PUBLIC_SUPABASE_ANON_KEY=...
GEMINI_API_KEY=...
# розпізнавання голосу на сервері (/api/stt), необов'язково: кому, крім адміністраторів; off — вимкнути
STT_USER_IDS=
STT_MODE=
# лише для E2E з тестовим акаунтом (npm run e2e), необов'язково:
E2E_EMAIL=...
E2E_PASSWORD=...
```

## Перевірки

```bash
npm run lint && npm test && npm run build && npm run typecheck
npm run e2e        # Playwright: збірка + сервер на :3100 + усі сценарії
```

Те саме (крім E2E з входом) запускає CI на GitHub після кожного push — `.github/workflows/ci.yml`.

## Стек

Next.js 16 (App Router) · React 19 · TypeScript · Tailwind CSS 4 · Supabase · PWA

## Ліцензія

Усі права застережено — див. [`LICENSE`](LICENSE). Код відкритий для перегляду, але не для копіювання чи використання.

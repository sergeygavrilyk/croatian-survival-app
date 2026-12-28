# Застосунок для телефона (проба)

Ті самі екрани, що й на сайті, зібрані Vite у файли й загорнуті в [Capacitor](https://capacitorjs.com). Поки що чотири: вхід, «Сьогодні», урок, тренажер. Сайт цю папку не збирає й не перевіряє.

```bash
npm ci && npm ci --prefix mobile        # Node 24; бібліотеки екранів — з кореня
cd mobile
npm run typecheck
NEXT_PUBLIC_SUPABASE_URL=… NEXT_PUBLIC_SUPABASE_ANON_KEY=… npm run build
npm run android                          # створює mobile/android (у git не потрапляє)
cd android && ./gradlew assembleDebug    # потрібні Android SDK і Java 21
node test/scenario.mjs <файл apk>        # з папки mobile, з увімкненим емулятором; E2E_EMAIL, E2E_PASSWORD
```

| Файл | Навіщо |
|---|---|
| `src/main.tsx` | які сторінки сайту відкриваються, перевірка входу, повернення з Google, кнопка «Назад» |
| `src/shims/` | заміни того, що на сайті робить сервер Next.js; перелік — `alias` у `vite.config.ts` |
| `src/saved-answers.ts` | останні відповіді бази на телефоні: екрани відкриваються без мережі |
| `scripts/patch-android.mjs` | дописує в Android-проєкт посилання застосунку й дозвіл бачити стан мережі |
| `scripts/needs-android.mjs` | які зміни потребують віртуального Android |
| `test/` | сценарій на віртуальному Android |

Чого тут немає: озвучення й AI (вони на сервері сайту), завантаження уроків наперед, решти екранів.

Перевірка на GitHub (`.github/workflows/mobile.yml`): збірка екранів — на кожному PR, що змінює їхній код; віртуальний Android — коли змінилося щось із `scripts/needs-android.mjs` або вручну.

Нова сторінка: рядок у `SCREENS` (`src/main.tsx`). Якщо збірка просить серверний модуль — перенести запит у `lib/`, а не додавати заміну.

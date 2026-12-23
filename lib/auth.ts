/**
 * Вхід, реєстрація, новий пароль: тексти помилок Supabase Auth українською (без БД; тести — auth.test.ts).
 * Supabase повертає англійські повідомлення («Invalid login credentials») — користувач їх бачити не має.
 */

/** Мінімальна довжина нового пароля — як у налаштуваннях Supabase Auth проєкту (10, PROJECT_STATE «Безпека»). */
export const MIN_PASSWORD_LENGTH = 10;

const RULES: ReadonlyArray<[RegExp, string]> = [
  [/invalid login credentials/i, 'Неправильний email або пароль.'],
  [/email not confirmed/i, 'Пошту ще не підтверджено. Відкрийте лист від нас і натисніть посилання.'],
  [/user already registered|already been registered/i, 'Акаунт з цим email уже є. Увійдіть або відновіть пароль.'],
  [/password should be at least|password.*(short|length)/i, `Пароль має бути не коротший за ${MIN_PASSWORD_LENGTH} символів.`],
  [/weak|pwned|leaked|compromised/i, 'Цей пароль занадто простий або вже траплявся у витоках. Придумайте інший.'],
  [/different from the old|should be different/i, 'Новий пароль має відрізнятися від старого.'],
  [/rate limit|too many requests|security purposes/i, 'Забагато спроб. Зачекайте хвилину й спробуйте знову.'],
  [/invalid email|unable to validate email|email address .* invalid/i, 'Перевірте email — схоже, в адресі помилка.'],
  [/signups? not allowed|signup is disabled/i, 'Реєстрація зараз закрита.'],
  [/failed to fetch|network|fetch failed/i, 'Немає зв’язку з сервером. Перевірте інтернет і спробуйте ще раз.'],
];

/** Помилка Supabase Auth → зрозумілий український текст; невідома — загальний текст (без англійської). */
export function authErrorUk(message: string | null | undefined): string {
  const text = message ?? '';
  for (const [re, uk] of RULES) if (re.test(text)) return uk;
  return 'Не вдалося виконати дію. Спробуйте ще раз трохи згодом.';
}

/**
 * Куди перенаправити після входу за посиланням з листа: лише сторінка цього ж сайту.
 * Перевіряємо вже розібрану адресу, а не рядок: браузер читає `/\host` і `/<TAB>/host` як `//host`.
 * Будь-що підозріле → `fallback`.
 */
export function safeNextPath(raw: string | null | undefined, origin: string, fallback = '/'): string {
  if (!raw || !raw.startsWith('/') || /[\\\u0000-\u001f\u007f]/.test(raw)) return fallback;
  try {
    const base = new URL(origin);
    const url = new URL(raw, base);
    if (url.origin !== base.origin) return fallback;
    return url.pathname + url.search + url.hash;
  } catch {
    return fallback;
  }
}

/** Куди Supabase повертає людину після Google: той самий /auth/confirm, що й для листів (обмін коду на сесію). */
export function googleRedirectUrl(origin: string): string {
  return `${origin}/auth/confirm?via=google`;
}

/** Чому повернулися на вхід: /login?error=link (посилання з листа) або /login?error=google. Інше — null. */
export function loginErrorUk(code: string | null | undefined): string | null {
  if (code === 'link') return 'Посилання з листа недійсне або застаріле. Надішліть новий лист і відкрийте його на цьому ж пристрої.';
  if (code === 'google') return 'Вхід через Google не завершено. Спробуйте ще раз або увійдіть з email.';
  return null;
}

/** Перевірка нового пароля перед відправкою: null — усе гаразд. */
export function newPasswordProblem(password: string, confirm?: string): string | null {
  if (password.length < MIN_PASSWORD_LENGTH) return `Пароль має бути не коротший за ${MIN_PASSWORD_LENGTH} символів.`;
  if (confirm !== undefined && password !== confirm) return 'Паролі не збігаються.';
  return null;
}

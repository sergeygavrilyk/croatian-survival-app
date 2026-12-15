/**
 * Постійний ключ server actions (next.config.ts) — щоб оновлення сайту не губило роботу людини.
 *
 * Next.js називає кожну server action хешем від ключа, файлу й імені функції. Без заданого ключа збірка бере випадковий
 * (або з кешу збірки), і тоді сторінка, відкрита до оновлення, викликає дії, яких новий сервер «не знає»: прогрес,
 * голосові спроби й події не зберігаються (2026-12-15, UnrecognizedActionError після Redeploy). З постійним ключем
 * номери дій однакові в усіх збірках, доки не змінилися файл та ім'я функції, — їх тримає lib/server-actions-guard.test.ts.
 *
 * Ключ виводимо з секрету, який на сайті вже є: HMAC односторонній, секрет за ним не відновити. Власне значення
 * NEXT_SERVER_ACTIONS_ENCRYPTION_KEY має перевагу. Секрету немає (CI, чужий клон) — випадковий ключ, як і раніше.
 */
import { createHmac } from 'node:crypto';

const LABEL = 'croatian-survival-app/server-actions/v1';

type Env = Readonly<Record<string, string | undefined>>;

export function serverActionKey(env: Env): string | undefined {
  const own = env.NEXT_SERVER_ACTIONS_ENCRYPTION_KEY?.trim();
  if (own) return own;
  const secret = env.SUPABASE_SERVICE_ROLE_KEY?.trim();
  if (!secret) return undefined;
  return createHmac('sha256', secret).update(LABEL).digest('base64'); // 32 байти — AES-256
}

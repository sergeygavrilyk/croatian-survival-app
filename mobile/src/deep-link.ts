/** Посилання застосунку: сюди Supabase повертає людину після входу через Google. Схему додає scripts/patch-android.mjs. */
import config from '../capacitor.config.json';

const SCHEME = config.appId;

export function googleReturnUrl(): string {
  return `${SCHEME}://auth/confirm?via=google`;
}

/** Код входу з посилання; null — вхід не завершено; undefined — посилання не про вхід. */
export function signInCode(link: string): string | null | undefined {
  let url: URL;
  try {
    url = new URL(link);
  } catch {
    return undefined;
  }
  if (url.protocol !== `${SCHEME}:` || `${url.host}${url.pathname}` !== 'auth/confirm') return undefined;
  return url.searchParams.get('code');
}

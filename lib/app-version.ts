/**
 * Версія застосунку в подіях аналітики (колонка app_version, §72): яка збірка відкрита в людини. Тести — app-version.test.ts.
 *
 * `0.1.0+f9638d1` — версія з package.json + початок номера коміту; її вшито в JavaScript сторінки (next.config.ts),
 * тож довго не закритий застосунок чесно показує стару збірку. `server:…` — подію створив сам сервер
 * (телефон версії не передав): це збірка сервера, а не телефона.
 */

/** Номер збірки: з комітом (Vercel) або лише версія (комп'ютер розробника, CI). */
export function buildAppVersion(packageVersion: string, commitSha: string | null | undefined): string {
  const sha = /^[0-9a-f]{7,40}$/i.test(commitSha ?? '') ? commitSha!.slice(0, 7).toLowerCase() : '';
  return sha ? `${packageVersion}+${sha}` : packageVersion;
}

/** Збірка, з якої працює цей код: у браузері — відкрита сторінка, на сервері — розгорнута версія. */
export const APP_VERSION = process.env.NEXT_PUBLIC_APP_VERSION || 'dev';

const CLIENT_VERSION_RE = /^(?:dev|\d{1,4}\.\d{1,4}\.\d{1,4}(?:\+[0-9a-f]{7})?)$/;

/** Що записати в app_version: версію з телефона, якщо вона схожа на справжню, інакше — серверну з позначкою. */
export function eventAppVersion(fromClient: unknown, serverVersion: string = APP_VERSION): string {
  return typeof fromClient === 'string' && CLIENT_VERSION_RE.test(fromClient) ? fromClient : `server:${serverVersion}`;
}

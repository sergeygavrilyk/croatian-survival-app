/**
 * З чого відкрили застосунок: система, браузер, чи з іконки (подія app_open, раз на сесію).
 * Навмисно грубо: без моделі пристрою, версій і самого User-Agent — лише щоб знати, які платформи підтримувати.
 */
export type DeviceOs = 'ios' | 'ipados' | 'android' | 'windows' | 'macos' | 'chromeos' | 'linux' | 'other';
export type DeviceBrowser = 'safari' | 'chrome' | 'samsung' | 'firefox' | 'edge' | 'opera' | 'in_app' | 'other';

/** iPad з iPadOS 13+ називає себе Mac, тож відрізняємо його за сенсорним екраном (touchPoints надсилає браузер). */
export function deviceOs(userAgent: string | null | undefined, touchPoints: unknown = 0): DeviceOs {
  const ua = userAgent || '';
  if (/iPad/i.test(ua)) return 'ipados';
  if (/iPhone|iPod/i.test(ua)) return 'ios';
  if (/Macintosh/i.test(ua)) return typeof touchPoints === 'number' && touchPoints > 1 ? 'ipados' : 'macos';
  if (/Android/i.test(ua)) return 'android';
  if (/Windows/i.test(ua)) return 'windows';
  if (/CrOS/.test(ua)) return 'chromeos';
  if (/Linux/i.test(ua)) return 'linux';
  return 'other';
}

/** Порядок важливий: Edge, Opera й Samsung Internet теж називають себе Chrome, а Chrome — Safari. */
export function deviceBrowser(userAgent: string | null | undefined): DeviceBrowser {
  const ua = userAgent || '';
  if (/FBAN|FBAV|Instagram|; wv\)/.test(ua)) return 'in_app'; // вбудований браузер іншого застосунку
  if (/Edg(e|A|iOS)?\//.test(ua)) return 'edge';
  if (/OPR\/|OPiOS|OPT\//.test(ua)) return 'opera';
  if (/SamsungBrowser/.test(ua)) return 'samsung';
  if (/Firefox\/|FxiOS/.test(ua)) return 'firefox';
  if (/CriOS|Chrome\//.test(ua)) return 'chrome';
  // Застосунок з іконки на iPhone не пише «Safari», але працює на ньому
  if (/Safari\//.test(ua) || /(iPhone|iPad|iPod|Macintosh).*AppleWebKit/.test(ua)) return 'safari';
  return 'other';
}

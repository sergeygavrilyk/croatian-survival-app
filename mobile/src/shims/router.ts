/** Замість next/navigation: адреса — у history вбудованого браузера, тож «Назад» Android працює сам. */
import { useSyncExternalStore } from 'react';

const listeners = new Set<() => void>();
let version = 0;

function changed() {
  version += 1;
  listeners.forEach((listener) => listener());
}
window.addEventListener('popstate', changed);

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
}

export function navigate(href: string, { replace = false }: { replace?: boolean } = {}) {
  const url = new URL(href, window.location.href);
  if (url.origin !== window.location.origin) {
    window.open(url.href, '_blank');
    return;
  }
  window.history[replace ? 'replaceState' : 'pushState'](null, '', url);
  window.scrollTo(0, 0);
  changed();
}

const router = {
  push: (href: string) => navigate(href),
  replace: (href: string) => navigate(href, { replace: true }),
  back: () => window.history.back(),
  forward: () => window.history.forward(),
  refresh: changed,
  prefetch: () => {},
};

export const useRouter = () => router;
export const usePathname = () => useSyncExternalStore(subscribe, () => window.location.pathname);
export const useSearchParams = () => new URLSearchParams(useSyncExternalStore(subscribe, () => window.location.search));
/** Зростає з кожним переходом і `router.refresh()` — екран бере дані наново */
export const useNavigationVersion = () => useSyncExternalStore(subscribe, () => version);

/** `redirect()` на сторінці кидає помилку, як і в Next.js; ловить її main.tsx */
export class Redirect extends Error {
  readonly to: string;
  constructor(to: string) {
    super(`redirect: ${to}`);
    this.to = to;
  }
}

export function redirect(to: string): never {
  throw new Redirect(to);
}

/**
 * Згода надсилати записи голосу на розпізнавання (лише клієнт). Зберігаємо на цьому телефоні, окремо для кожного акаунта;
 * без згоди сервер запису не прийме (lib/stt.ts). Змінити рішення — «Профіль» → «Розпізнавання голосу».
 */
import { UID_COOKIE } from '@/lib/offline-queue';
import { STT_CONSENT_VERSION, STT_URL } from '@/lib/stt';

export type SttConsent = 'yes' | 'no';

function uid(): string {
  const pair = document.cookie.split('; ').find((c) => c.startsWith(`${UID_COOKIE}=`));
  return pair ? pair.slice(UID_COOKIE.length + 1) : '';
}
const consentKey = () => `cs_stt_consent:${STT_CONSENT_VERSION}:${uid()}`;

/** Якщо сховище недоступне (приватний режим) — рішення діє до закриття сторінки */
const memory = new Map<string, SttConsent>();

export function getSttConsent(): SttConsent | null {
  if (typeof document === 'undefined') return null;
  const key = consentKey();
  try {
    const v = localStorage.getItem(key);
    if (v === 'yes' || v === 'no') return v;
  } catch { /* сховище недоступне */ }
  return memory.get(key) ?? null;
}

export function setSttConsent(value: SttConsent): void {
  const key = consentKey();
  memory.set(key, value);
  try {
    localStorage.setItem(key, value);
  } catch { /* лишається в пам'яті сторінки */ }
}

const ACCESS_TIMEOUT_MS = 2500;
let access: { uid: string; enabled: boolean } | null = null;

/** Відоме з цієї сторінки: чи ввімкнено функцію для цієї людини; null — ще не питали */
export function knownSttAccess(): boolean | null {
  return access && access.uid === uid() ? access.enabled : null;
}

let asking: Promise<boolean> | null = null;

/** Чи ввімкнено функцію. Збій мережі не запам'ятовуємо: спитаємо наступного разу. */
export async function fetchSttAccess(): Promise<boolean> {
  const known = knownSttAccess();
  if (known !== null) return known;
  asking ??= requestAccess().finally(() => {
    asking = null;
  });
  return asking;
}

async function requestAccess(): Promise<boolean> {
  const abort = new AbortController();
  const timer = setTimeout(() => abort.abort(), ACCESS_TIMEOUT_MS);
  try {
    const res = await fetch(STT_URL, { signal: abort.signal, cache: 'no-store' });
    if (!res.ok) return false;
    const enabled = ((await res.json()) as { enabled?: unknown }).enabled === true;
    access = { uid: uid(), enabled };
    return enabled;
  } catch {
    return false;
  } finally {
    clearTimeout(timer);
  }
}

/** Код вікна згоди: потрібен один раз, тому окремим файлом */
export function loadConsentDialog() {
  return Promise.all([import('react-dom/client'), import('react'), import('@/components/SpeechConsentDialog')]);
}

/** Показати запит згоди. null — закрили без відповіді: спитаємо наступного разу. */
export async function askSttConsent(signal: AbortSignal): Promise<SttConsent | null> {
  const [{ createRoot }, { createElement }, { default: SpeechConsentDialog }] = await loadConsentDialog();
  if (signal.aborted) return null;
  return new Promise((resolve) => {
    const host = document.body.appendChild(document.createElement('div'));
    const root = createRoot(host);
    let answered = false;
    const answer = (value: SttConsent | null) => {
      if (answered) return;
      answered = true;
      root.unmount();
      host.remove();
      if (value) setSttConsent(value);
      resolve(value);
    };
    signal.addEventListener('abort', () => answer(null));
    root.render(createElement(SpeechConsentDialog, { onAnswer: answer }));
  });
}

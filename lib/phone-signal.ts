/**
 * Сигнали про сховище телефона для другої копії прогресу (lib/phone-backup.ts). Окремо й коротко: цей файл — у вазі
 * кожної сторінки, а сама копія приходить через import().
 */
export const PHONE_SAVED_EVENT = 'cs-phone-saved';

/** Записано чи прибрано ключ localStorage, який має другу копію. */
export function phoneSaved(key: string): void {
  if (typeof window !== 'undefined') window.dispatchEvent(new CustomEvent(PHONE_SAVED_EVENT, { detail: key }));
}

/** Підписка для useSyncExternalStore: сховище змінила інша вкладка або відновлення з другої копії. */
export function onPhoneStorage(changed: () => void): () => void {
  window.addEventListener('storage', changed);
  return () => window.removeEventListener('storage', changed);
}

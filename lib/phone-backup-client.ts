/**
 * Браузерна частина другої копії (lib/phone-backup.ts): IndexedDB і черговість записів. Приходить через import()
 * разом із lib/offline-sync-client.ts. Ніколи не кидає помилок: без копії все працює, як раніше.
 */
import { track } from './analytics-client';
import { browserStorage } from './offline-copy';
import { notifyQueueChanged } from './offline-client';
import { QUEUE_PREFIX } from './offline-queue';
import { isBackedUp, reconcile, type BackupRecord, type BackupStore } from './phone-backup';
import { PHONE_SAVED_EVENT } from './phone-signal';

const DB_NAME = 'cs_progress_copy';
const STORE = 'copies';

let opened: Promise<IDBDatabase> | null = null;

function open(): Promise<IDBDatabase> {
  opened ??= new Promise<IDBDatabase>((resolve, reject) => {
    const request = indexedDB.open(DB_NAME, 1);
    request.onupgradeneeded = () => request.result.createObjectStore(STORE);
    request.onerror = () => reject(request.error);
    request.onsuccess = () => {
      // iPhone закриває базу, коли застосунок довго був згорнутий, — наступний запис відкриє її знову
      request.result.onclose = () => { opened = null; };
      resolve(request.result);
    };
  }).catch((error: unknown) => {
    opened = null;
    throw error;
  });
  return opened;
}

/** Одна транзакція; закінчена — дані на диску (`strict`), а не лише в пам'яті системи. */
async function transaction(mode: IDBTransactionMode, work: (store: IDBObjectStore) => void): Promise<void> {
  const db = await open();
  let tx: IDBTransaction;
  try {
    tx = db.transaction(STORE, mode, { durability: 'strict' });
  } catch {
    // з'єднання вже закрите — ще раз із новим
    opened = null;
    tx = (await open()).transaction(STORE, mode, { durability: 'strict' });
  }
  return new Promise((resolve, reject) => {
    tx.oncomplete = () => resolve();
    tx.onerror = tx.onabort = () => reject(tx.error);
    work(tx.objectStore(STORE));
  });
}

const store: BackupStore = {
  async readAll() {
    const copies = new Map<string, BackupRecord>();
    await transaction('readonly', (s) => {
      s.openCursor().onsuccess = (event) => {
        const cursor = (event.target as IDBRequest<IDBCursorWithValue | null>).result;
        if (!cursor) return;
        copies.set(String(cursor.key), cursor.value as BackupRecord);
        cursor.continue();
      };
    });
    return copies;
  },
  write: (key, record) => transaction('readwrite', (s) => void s.put(record, key)),
};

const warn = (error: unknown) => console.warn('Друга копія прогресу недоступна:', error);

let ready: Promise<void> | null = null;

/** Скільки чекає перша відправка черги: базу телефона може відкривати інша вкладка чи тримати збій */
const READY_WAIT_MS = 2000;

/** Звести копії й далі копіювати кожен запис. Готово — коли зведено (або за 2 с). */
export function startPhoneBackup(): Promise<void> {
  ready ??= begin();
  return Promise.race([ready, new Promise<void>((resolve) => setTimeout(resolve, READY_WAIT_MS))]);
}

function begin(): Promise<void> {
  const storage = browserStorage();
  if (!storage || typeof indexedDB === 'undefined') return Promise.resolve();

  // Записи — лише після зведення: інакше нове значення перекрило б у копії те, чого в localStorage вже немає
  const first: Promise<void> = reconcile(storage, store, Date.now()).then((restored) => {
    if (restored.length === 0) return;
    window.dispatchEvent(new StorageEvent('storage'));
    if (restored.some((key) => key.startsWith(QUEUE_PREFIX))) notifyQueueChanged({ reason: 'queued' });
    track('offline_queued', { kind: 'restored', count: restored.length });
  }).catch(warn);
  let last = first;

  window.addEventListener(PHONE_SAVED_EVENT, (event) => {
    const key = (event as CustomEvent<string>).detail;
    // Значення — на мить запису, а не події: у черзі записів могло змінитися ще раз
    if (isBackedUp(key)) last = last.then(() => store.write(key, { raw: storage.getItem(key), savedAt: Date.now() })).catch(warn);
  });
  return first;
}

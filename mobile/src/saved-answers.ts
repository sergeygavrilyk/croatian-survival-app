/**
 * Останні відповіді бази на телефоні (IndexedDB): є мережа — свіжа відповідь і її копія, немає — копія.
 * Лише читання; записи без мережі тримає черга застосунку (lib/offline-queue.ts).
 */
const DB_NAME = 'cs_saved_answers';
const STORE = 'answers';

interface SavedAnswer {
  body: string | null;
  status: number;
  headers: [string, string][];
}

function done<T>(request: IDBRequest<T>): Promise<T> {
  return new Promise((resolve, reject) => {
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
  });
}

let database: Promise<IDBDatabase> | null = null;

async function store(mode: IDBTransactionMode): Promise<IDBObjectStore> {
  database ??= (() => {
    const request = indexedDB.open(DB_NAME, 1);
    request.onupgradeneeded = () => request.result.createObjectStore(STORE);
    return done(request);
  })();
  return (await database).transaction(STORE, mode).objectStore(STORE);
}

/** Той самий запит: час у фільтрі («повторити до цієї миті») щоразу інший, тож у ключ не йде. */
export function answerKey(method: string, url: string, accept: string): string {
  return `${method} ${accept} ${url.replace(/\d{4}-\d{2}-\d{2}T[\d%A.:]+Z/g, '<час>')}`;
}

async function save(key: string, method: string, response: Response) {
  const body = method === 'HEAD' ? null : await response.text();
  const answer: SavedAnswer = { body, status: response.status, headers: [...response.headers] };
  await done((await store('readwrite')).put(answer, key));
}

export const savedAnswersFetch: typeof fetch = async (input, init) => {
  const url = input instanceof Request ? input.url : String(input);
  const method = init?.method ?? 'GET';
  if (!url.includes('/rest/v1/') || !['GET', 'HEAD'].includes(method)) return fetch(input, init);

  const key = answerKey(method, url, new Headers(init?.headers).get('accept') ?? '');
  try {
    const response = await fetch(input, init);
    if (response.ok) void save(key, method, response.clone()).catch((error: unknown) => console.warn('Копія не збереглася:', error));
    return response;
  } catch (networkError) {
    const answer = await store('readonly')
      .then((answers) => done(answers.get(key) as IDBRequest<SavedAnswer | undefined>))
      .catch(() => undefined);
    if (!answer) throw networkError;
    return new Response(answer.body, { status: answer.status, headers: answer.headers });
  }
};

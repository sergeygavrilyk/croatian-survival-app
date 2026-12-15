/**
 * Віддача звуку /api/tts частинами (HTTP Range) і коротка пам'ять озвучених фраз. Без БД; тести — tts-audio.test.ts.
 *
 * Навіщо частини: програвач iPhone (Safari і всі браузери на iOS) спершу просить перші 2 байти (`Range: bytes=0-1`)
 * і чекає відповіді 206 з `Content-Range`. Отримавши 200 з цілим файлом, він повторює запит і мовчить.
 *
 * Навіщо пам'ять: одне натискання 🔊 на iPhone — це 2–3 запити. Усі частини мають бути з того самого файлу,
 * а денний ліміт і облік рахують озвучення, а не частини.
 */

export type ByteRange = { start: number; end: number };

/**
 * Заголовок Range → яку частину віддати: 'full' — цілий файл (заголовка немає, він незрозумілий або частин кілька:
 * за RFC 9110 сервер може такий Range не враховувати), 'unsatisfiable' — за межами файлу (416).
 */
export function parseByteRange(header: string | null | undefined, size: number): ByteRange | 'full' | 'unsatisfiable' {
  const m = /^bytes=(\d*)-(\d*)$/i.exec((header ?? '').trim());
  if (!m || (!m[1] && !m[2])) return 'full';
  if (!m[1]) {
    // «bytes=-500» — останні 500 байтів
    const last = Number(m[2]);
    if (last === 0 || size === 0) return 'unsatisfiable';
    return { start: Math.max(0, size - last), end: size - 1 };
  }
  const start = Number(m[1]);
  const end = m[2] ? Math.min(Number(m[2]), size - 1) : size - 1;
  if (m[2] && Number(m[2]) < start) return 'full';
  if (start >= size) return 'unsatisfiable';
  return { start, end };
}

/** Відповідь зі звуком: 200 — цілий файл, 206 — частина, 416 — частини за межами файлу немає. */
export function audioResponse(audio: ArrayBuffer, rangeHeader: string | null | undefined): Response {
  const size = audio.byteLength;
  const range = parseByteRange(rangeHeader, size);
  if (range === 'unsatisfiable') {
    return new Response(null, { status: 416, headers: { 'Accept-Ranges': 'bytes', 'Content-Range': `bytes */${size}` } });
  }
  const headers: Record<string, string> = {
    'Content-Type': 'audio/mpeg',
    'Accept-Ranges': 'bytes',
    // Кешує лише браузер користувача (private): повторне 🔊 того ж тексту не витрачає ліміт
    'Cache-Control': 'private, max-age=31536000, immutable',
  };
  if (range === 'full') {
    return new Response(audio, { status: 200, headers: { ...headers, 'Content-Length': String(size) } });
  }
  return new Response(audio.slice(range.start, range.end + 1), {
    status: 206,
    headers: {
      ...headers,
      'Content-Length': String(range.end - range.start + 1),
      'Content-Range': `bytes ${range.start}-${range.end}/${size}`,
    },
  });
}

/** Скільки останніх фраз тримає один екземпляр сервера (~5–30 КБ кожна). */
export const AUDIO_MEMORY_MAX = 100;

/** Останні озвучені фрази: найдавніше використана випадає першою. Лише звук за текстом, без даних користувача. */
export class AudioMemory {
  private readonly items = new Map<string, ArrayBuffer>();
  private readonly max: number;

  constructor(max: number = AUDIO_MEMORY_MAX) {
    this.max = max;
  }

  get(text: string): ArrayBuffer | undefined {
    const audio = this.items.get(text);
    if (!audio) return undefined;
    this.items.delete(text);
    this.items.set(text, audio);
    return audio;
  }

  set(text: string, audio: ArrayBuffer): void {
    if (audio.byteLength === 0) return;
    this.items.delete(text);
    this.items.set(text, audio);
    while (this.items.size > this.max) {
      const oldest = this.items.keys().next().value;
      if (oldest === undefined) break;
      this.items.delete(oldest);
    }
  }
}

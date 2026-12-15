import { test } from 'node:test';
import assert from 'node:assert/strict';
import { AudioMemory, audioResponse, parseByteRange } from './tts-audio.ts';
import { ttsUrl } from './tts.ts';

const audio = new Uint8Array(1000).map((_, i) => i % 251).buffer as ArrayBuffer;
const bytes = async (r: Response) => new Uint8Array(await r.arrayBuffer());

test('iPhone: перша проба «bytes=0-1» → 206 і рівно 2 байти (без цього програвач iOS мовчить)', async () => {
  const r = audioResponse(audio, 'bytes=0-1');
  assert.equal(r.status, 206);
  assert.equal(r.headers.get('content-range'), 'bytes 0-1/1000');
  assert.equal(r.headers.get('content-length'), '2');
  assert.equal(r.headers.get('accept-ranges'), 'bytes');
  assert.equal(r.headers.get('content-type'), 'audio/mpeg');
  assert.deepEqual([...(await bytes(r))], [0, 1]);
});

test('решта файлу частинами складається в той самий звук', async () => {
  const a = audioResponse(audio, 'bytes=0-399');
  const b = audioResponse(audio, 'bytes=400-');
  assert.equal(b.status, 206);
  assert.equal(b.headers.get('content-range'), 'bytes 400-999/1000');
  assert.deepEqual([...(await bytes(a)), ...(await bytes(b))], [...new Uint8Array(audio)]);
});

test('без Range — цілий файл, 200; кеш — лише браузер користувача', async () => {
  for (const header of [null, undefined, '']) {
    const r = audioResponse(audio, header);
    assert.equal(r.status, 200);
    assert.equal(r.headers.get('content-length'), '1000');
    assert.equal(r.headers.get('accept-ranges'), 'bytes');
    assert.match(r.headers.get('cache-control') ?? '', /^private,/);
    assert.equal((await bytes(r)).length, 1000);
  }
});

test('parseByteRange: кінець за межами файлу обрізаємо, останні N байтів, незрозуміле — цілий файл', () => {
  assert.deepEqual(parseByteRange('bytes=0-99999', 1000), { start: 0, end: 999 });
  assert.deepEqual(parseByteRange('bytes=-100', 1000), { start: 900, end: 999 });
  assert.deepEqual(parseByteRange('bytes=-5000', 1000), { start: 0, end: 999 });
  for (const h of ['bytes=-', 'bytes=abc', 'items=0-1', 'bytes=0-1,5-6', 'bytes=5-2']) assert.equal(parseByteRange(h, 1000), 'full', h);
});

test('частина за межами файлу → 416 з розміром', () => {
  assert.equal(parseByteRange('bytes=-0', 1000), 'unsatisfiable');
  const r = audioResponse(audio, 'bytes=1000-');
  assert.equal(r.status, 416);
  assert.equal(r.headers.get('content-range'), 'bytes */1000');
});

test('AudioMemory: тримає останні фрази, найдавніше використана випадає, порожній звук не зберігаємо', () => {
  const memory = new AudioMemory(2);
  memory.set('kava', audio);
  memory.set('čaj', audio);
  assert.equal(memory.get('kava'), audio);
  memory.set('sok', audio);
  assert.equal(memory.get('čaj'), undefined);
  assert.equal(memory.get('kava'), audio);
  assert.equal(memory.get('sok'), audio);
  memory.set('voda', new ArrayBuffer(0));
  assert.equal(memory.get('voda'), undefined);
});

test('ttsUrl: хорватські літери кодуються, адреса відрізняється від збережених до виправлення', () => {
  const url = new URL(ttsUrl('Želim čaj & sok'), 'https://x.test');
  assert.equal(url.pathname, '/api/tts');
  assert.equal(url.searchParams.get('text'), 'Želim čaj & sok');
  assert.equal(url.searchParams.get('v'), '2');
});

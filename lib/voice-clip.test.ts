import { test, mock, beforeEach, afterEach } from 'node:test';
import assert from 'node:assert/strict';
import { CLOSE_TIMEOUT_MS, END_SILENCE_MS, OPEN_TIMEOUT_MS, PhraseEnd, encodeWav, micErrorCode, peakOf, recordPhrase, sttStatusCode, type Clip, type ClipEnv, type ClipReport, type OpenMic } from './voice-clip.ts';
import { SpeechError } from './speech-provider.ts';

const flush = async () => { for (let i = 0; i < 30; i++) await Promise.resolve(); };
const codeOf = (p: Promise<unknown>) => p.then(() => 'resolved', (e) => (e instanceof SpeechError ? e.code : 'other'));
const opts = { lang: 'hr-HR' };

function setup(over: Partial<ClipEnv> = {}, clip: Partial<Clip> = {}) {
  const log: string[] = [];
  const reports: ClipReport[] = [];
  let level: (v: number) => void = () => {};
  const mic: OpenMic = {
    finish: async () => ({ body: new ArrayBuffer(8), type: 'audio/wav', peak: 0.3, ...clip }),
    release: () => { if (!log.includes('released')) log.push('released'); },
    onLevel: (cb) => { level = cb; },
  };
  const env: ClipEnv = {
    open: async () => { log.push('open'); return mic; },
    send: async () => { log.push('send'); return 'Dobar dan'; },
    provider: 'gemini',
    report: (r) => { reports.push(r); },
    ...over,
  };
  return { env, mic, log, reports, level: (v: number) => level(v) };
}

beforeEach(() => mock.timers.enable({ apis: ['setTimeout', 'Date'] }));
afterEach(() => mock.timers.reset());

test('«Стоп» → мікрофон вимкнено до відправки → текст', async () => {
  const { env, log, reports } = setup();
  const phases: string[] = [];
  const s = recordPhrase(env, { ...opts, onReady: () => phases.push('ready'), onProcessing: () => phases.push('processing') });
  await flush();
  mock.timers.tick(2000);
  s.stop();
  assert.deepEqual(await s.result, { transcripts: ['Dobar dan'], durationMs: 2000, provider: 'gemini' });
  assert.deepEqual(log, ['open', 'released', 'send']);
  assert.deepEqual(phases, ['ready', 'processing']);
  assert.equal(reports.length, 1);
  assert.equal(reports[0].outcome, 'ok');
  assert.ok(!reports[0].trace.includes('Dobar'), 'сказаного в діагностиці немає');
});

test('людина договорила — запис завершується сам; без кнопки й гучності — за межею часу', async () => {
  const a = setup();
  const s1 = recordPhrase(a.env, opts);
  await flush();
  const say = (v: number, ms: number) => { for (let t = 0; t < ms; t += 100) { mock.timers.tick(100); a.level(v); } };
  say(0.002, 500);
  say(0.1, 1000);
  say(0.002, END_SILENCE_MS + 200);
  assert.deepEqual((await s1.result).transcripts, ['Dobar dan']);

  const b = setup();
  const s2 = recordPhrase(b.env, { ...opts, timeoutMs: 12_000 });
  await flush();
  mock.timers.tick(12_000);
  assert.equal((await s2.result).durationMs, 12_000);
});

test('у записі тиша: довго слухали — збій телефона, коротко — «нічого не почули»; на сервер не надсилаємо', async () => {
  for (const [ms, code] of [[5000, 'deaf'], [1000, 'no-speech']] as const) {
    const { env, log } = setup({}, { peak: 0 });
    const s = recordPhrase(env, opts);
    const got = codeOf(s.result);
    await flush();
    mock.timers.tick(ms);
    s.stop();
    assert.equal(await got, code);
    assert.deepEqual(log, ['open', 'released']);
  }
});

test('запис не розібрали на телефоні (peak null) — однаково надсилаємо', async () => {
  const { env, log } = setup({}, { peak: null, type: 'audio/mp4' });
  const s = recordPhrase(env, opts);
  await flush();
  mock.timers.tick(1500);
  s.stop();
  assert.equal((await s.result).transcripts.length, 1);
  assert.ok(log.includes('send'));
});

test('відмова в доступі → not-allowed з назвою помилки телефона', async () => {
  const raw: string[] = [];
  const { env } = setup({ open: async () => { throw Object.assign(new Error('x'), { name: 'NotAllowedError' }); }, onRawError: (n) => raw.push(n) });
  assert.equal(await codeOf(recordPhrase(env, opts).result), 'not-allowed');
  assert.deepEqual(raw, ['NotAllowedError']);
});

test('пішли з екрана, поки телефон питав дозвіл: мікрофон, що відкрився запізно, одразу вимикаємо', async () => {
  let give!: (m: OpenMic) => void;
  const { env, mic, log } = setup({ open: () => new Promise((r) => { give = r; }) });
  const s = recordPhrase(env, opts);
  const got = codeOf(s.result);
  s.abort();
  assert.equal(await got, 'aborted');
  give(mic);
  await flush();
  assert.deepEqual(log, ['released']);
});

test('телефон завис: не відповів на запит доступу або не віддав запис — помилка, а не вічне «Зачекайте»', async () => {
  const a = setup({ open: () => new Promise(() => {}) });
  const first = codeOf(recordPhrase(a.env, opts).result);
  mock.timers.tick(OPEN_TIMEOUT_MS);
  assert.equal(await first, 'other');

  const b = setup();
  b.mic.finish = () => new Promise(() => {});
  const s = recordPhrase(b.env, opts);
  const second = codeOf(s.result);
  await flush();
  mock.timers.tick(2000);
  s.stop();
  mock.timers.tick(CLOSE_TIMEOUT_MS);
  assert.equal(await second, 'other');
  assert.ok(b.log.includes('released'), 'мікрофон не лишився ввімкненим');
});

test('скасування під час відправки обриває запит', async () => {
  let signal: AbortSignal | undefined;
  const { env } = setup({ send: (_c, _l, s) => { signal = s; return new Promise(() => {}); } });
  const s = recordPhrase(env, opts);
  const got = codeOf(s.result);
  await flush();
  mock.timers.tick(1000);
  s.stop();
  await flush();
  s.abort();
  assert.equal(await got, 'aborted');
  assert.equal(signal?.aborted, true);
});

test('кінець фрази: шум без слів і короткий стук запису не завершують; пауза між словами — теж', () => {
  const run = (levels: Array<[number, number]>) => {
    const p = new PhraseEnd();
    let now = 0;
    for (const [v, ms] of levels) for (let t = 0; t < ms; t += 100) { now += 100; if (p.push(v, now)) return now; }
    return null;
  };
  assert.equal(run([[0.03, 8000]]), null, 'рівний шум');
  assert.equal(run([[0.002, 500], [0.3, 100], [0.002, 5000]]), null, 'стук');
  assert.equal(run([[0.002, 500], [0.1, 600], [0.002, 1200], [0.1, 600]]), null, 'пауза між словами');
  assert.notEqual(run([[0.02, 500], [0.2, 800], [0.02, 2500]]), null, 'слова на тлі шуму');
});

test('WAV: заголовок, частота, межі гучності', () => {
  const wav = new DataView(encodeWav(new Float32Array([0, 1, -1, 2]), 16_000));
  assert.equal(wav.byteLength, 52);
  assert.equal(wav.getUint32(24, true), 16_000);
  assert.deepEqual([44, 46, 48, 50].map((i) => wav.getInt16(i, true)), [0, 32767, -32768, 32767]);
  assert.ok(Math.abs(peakOf(new Float32Array([0.1, -0.7])) - 0.7) < 1e-6);
});

test('коди помилок', () => {
  assert.equal(micErrorCode('NotReadableError'), 'audio-capture');
  assert.equal(micErrorCode('InvalidStateError'), 'other');
  assert.equal(sttStatusCode(429), 'limit');
  assert.equal(sttStatusCode(502), 'busy', 'сервіс перевантажений — не помилка людини');
  assert.equal(sttStatusCode(504), 'busy');
  assert.equal(sttStatusCode(500), 'other');
  assert.equal(sttStatusCode(403), 'other');
});

import { test, mock, beforeEach, afterEach } from 'node:test';
import assert from 'node:assert/strict';
import { AFTER_CUE_MS, CUE_WINDOW_MS, DRAIN_MS, DRAIN_WAIT_MS, SpeechListener, STOP_GRACE_MS, type ListenEnv, type ListenReport } from './speech-listen.ts';
import { SpeechError } from './speech-provider.ts';

/* eslint-disable @typescript-eslint/no-explicit-any */
/** Розпізнавач браузера під керуванням тесту */
class FakeRecognition {
  calls: string[] = [];
  [key: string]: any;
  start() { this.calls.push('start'); }
  stop() { this.calls.push('stop'); }
  abort() { this.calls.push('abort'); }
  opened() { this.onstart?.(); this.onaudiostart?.(); }
  hear(text: string, isFinal = false) {
    this.onspeechstart?.();
    const res: any = [{ transcript: text }];
    res.isFinal = isFinal;
    this.onresult?.({ resultIndex: 0, results: [res] });
  }
  fail(error: string) { this.onerror?.({ error }); }
}

function setup(ios: boolean) {
  const recs: FakeRecognition[] = [];
  const reports: ListenReport[] = [];
  const cues: Array<() => void> = [];
  const env: ListenEnv = {
    create: () => { const r = new FakeRecognition(); recs.push(r); return r; },
    ios,
    speakCue: (done) => { cues.push(done); },
    report: (r) => { reports.push(r); },
  };
  return { listener: new SpeechListener(), env, recs, reports, cues };
}

const flush = async () => { for (let i = 0; i < 10; i++) await Promise.resolve(); };
const codeOf = (p: Promise<unknown>) => p.then(() => 'resolved', (e) => (e instanceof SpeechError ? e.code : 'other'));
const opts = { lang: 'hr-HR' };

beforeEach(() => mock.timers.enable({ apis: ['setTimeout', 'Date'] }));
afterEach(() => mock.timers.reset());

test('iPhone, слід 2026-12-15: audiostart без звуку, після «Стоп» браузер шле aborted → пояснення, а не тиша', async () => {
  const { listener, env, recs } = setup(true);
  const s = listener.listen(env, opts);
  const code = codeOf(s.result);
  recs[0].opened();
  mock.timers.tick(8365);
  s.stop();
  recs[0].fail('aborted');
  assert.equal(await code, 'deaf');
});

test('iPhone: «Стоп» одразу віддає почуте і не обриває розпізнавач', async () => {
  const { listener, env, recs, reports } = setup(true);
  const s = listener.listen(env, opts);
  recs[0].opened();
  recs[0].hear('Dobar dan');
  mock.timers.tick(3000);
  s.stop();
  assert.deepEqual((await s.result).transcripts, ['Dobar dan']);
  assert.deepEqual(recs[0].calls, ['start']);
  assert.equal(reports.length, 0, 'слід дописуємо до природного кінця');
  recs[0].onend();
  assert.equal(reports.length, 1);
  assert.match(reports[0].trace, /stop@3000 done@3000 end@3000/);
});

test('iPhone: розпізнавач, що не завершився сам, обриваємо — мікрофон не лишається ввімкненим', async () => {
  const { listener, env, recs, reports } = setup(true);
  const s = listener.listen(env, opts);
  recs[0].opened();
  recs[0].hear('Hvala');
  s.stop();
  await s.result;
  await flush();
  mock.timers.tick(DRAIN_MS - 1);
  assert.deepEqual(recs[0].calls, ['start']);
  mock.timers.tick(1);
  assert.deepEqual(recs[0].calls, ['start', 'abort']);
  assert.equal(reports.length, 1);
  assert.equal(reports[0].outcome, 'ok');
});

test('iPhone: повторна спроба — спершу фраза, потім новий розпізнавач; «можна говорити» — лише тоді', async () => {
  const { listener, env, recs, cues } = setup(true);
  const first = listener.listen(env, opts);
  recs[0].hear('Hvala');
  recs[0].onend();
  await first.result;
  assert.equal(cues.length, 0, 'перша спроба — без фрази');

  mock.timers.tick(5000);
  let ready = false;
  const second = listener.listen(env, { ...opts, onReady: () => { ready = true; } });
  assert.equal(cues.length, 1);
  assert.equal(recs.length, 1);
  cues[0]();
  mock.timers.tick(AFTER_CUE_MS - 1);
  assert.equal(ready, false);
  mock.timers.tick(1);
  assert.equal(recs.length, 2);
  assert.equal(ready, true);
  recs[1].hear('Molim');
  recs[1].onend();
  assert.deepEqual((await second.result).transcripts, ['Molim']);
});

test('iPhone: давно не слухали — фраза не потрібна', async () => {
  const { listener, env, recs, cues } = setup(true);
  const first = listener.listen(env, opts);
  recs[0].hear('Hvala');
  recs[0].onend();
  await first.result;
  mock.timers.tick(CUE_WINDOW_MS);
  void codeOf(listener.listen(env, opts).result);
  assert.equal(cues.length, 0);
  assert.equal(recs.length, 2);
});

test('iPhone: нова спроба чекає на попередній розпізнавач, але не довше за DRAIN_WAIT_MS', async () => {
  const { listener, env, recs, cues } = setup(true);
  const first = listener.listen(env, opts);
  recs[0].hear('Hvala');
  first.stop();
  await first.result;
  void codeOf(listener.listen(env, opts).result);
  await flush();
  assert.equal(cues.length, 0);
  mock.timers.tick(DRAIN_WAIT_MS);
  await flush();
  assert.deepEqual(recs[0].calls, ['start', 'abort']);
  assert.equal(cues.length, 1);
});

test('iPhone: «Стоп» або вихід з екрана до початку слухання — мікрофон не вмикається', async () => {
  const { listener, env, recs, cues } = setup(true);
  const first = listener.listen(env, opts);
  recs[0].onend();
  await first.result;
  const second = listener.listen(env, opts);
  const code = codeOf(second.result);
  second.stop();
  cues[0]();
  mock.timers.tick(AFTER_CUE_MS);
  assert.equal(await code, 'aborted');
  assert.equal(recs.length, 1);
});

test('iPhone: застосунок згорнули — сеанс завершено, мікрофон вимкнено', async () => {
  const { listener, env, recs } = setup(true);
  const s = listener.listen(env, opts);
  recs[0].opened();
  listener.kill();
  assert.deepEqual((await s.result).transcripts, []);
  assert.deepEqual(recs[0].calls, ['start', 'abort']);
});

test('iPhone: коротке слухання без звуку — «нічого не почули», а не збій', async () => {
  const { listener, env, recs } = setup(true);
  const s = listener.listen(env, opts);
  recs[0].opened();
  mock.timers.tick(500);
  s.stop();
  mock.timers.tick(STOP_GRACE_MS);
  assert.deepEqual((await s.result).transcripts, []);
});

test('інші браузери — як раніше: stop() одразу, без фрази, навіть поспіль', async () => {
  const { listener, env, recs, cues, reports } = setup(false);
  for (let i = 0; i < 2; i++) {
    const s = listener.listen(env, opts);
    recs[i].hear('Dobar dan', true);
    s.stop();
    assert.deepEqual(recs[i].calls, ['start', 'stop']);
    recs[i].onend();
    assert.deepEqual((await s.result).transcripts, ['Dobar dan']);
  }
  assert.equal(cues.length, 0);
  assert.equal(reports.length, 2);
});

test('інші браузери: вихід з екрана обриває розпізнавач і лишається мовчазним', async () => {
  const { listener, env, recs } = setup(false);
  const s = listener.listen(env, opts);
  const code = codeOf(s.result);
  s.abort();
  assert.equal(await code, 'aborted');
  assert.deepEqual(recs[0].calls, ['start', 'abort']);
});

test('браузер не надіслав onend після stop() — завершуємо самі через STOP_GRACE_MS', async () => {
  const { listener, env, recs } = setup(false);
  const s = listener.listen(env, opts);
  recs[0].hear('Dobro');
  s.stop();
  mock.timers.tick(STOP_GRACE_MS);
  assert.deepEqual((await s.result).transcripts, ['Dobro']);
});

test('немає дозволу на мікрофон — код і справжня назва помилки', async () => {
  const { listener, env, recs } = setup(true);
  let raw = '';
  const s = listener.listen({ ...env, onRawError: (c) => { raw = c; } }, opts);
  const code = codeOf(s.result);
  recs[0].fail('service-not-allowed');
  assert.equal(await code, 'not-allowed');
  assert.equal(raw, 'service-not-allowed');
});

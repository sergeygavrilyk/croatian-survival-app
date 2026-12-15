import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createLazyMonitor, MAX_HELD, type MonitorTarget } from './lazy-monitor.ts';

const tick = () => new Promise((resolve) => setTimeout(resolve, 0));

function fakeWindow() {
  const events = new EventTarget();
  const target: MonitorTarget = {
    addEventListener: (type, fn) => events.addEventListener(type, fn),
    removeEventListener: (type, fn) => events.removeEventListener(type, fn),
    onerror: null,
    onunhandledrejection: null,
  };
  const fire = (type: string, props: Record<string, unknown> = {}) => events.dispatchEvent(Object.assign(new Event(type), props));
  return { target, fire, throwError: (message: string) => fire('error', { message, filename: 'a.js', lineno: 1, colno: 2, error: new Error(message) }) };
}

/** Підставний SDK: як справжній, слухає window.onerror / onunhandledrejection після запуску. */
function setup(fails = 0) {
  const win = fakeWindow();
  const seen: string[] = [];
  let starts = 0;
  let idle = () => {};
  const monitor = createLazyMonitor({
    target: win.target,
    start: async () => {
      starts += 1;
      if (starts <= fails) throw new Error('ChunkLoadError');
      win.target.onerror = (message, file, line, col, error) => void seen.push(`error:${message}:${file}:${line}:${col}:${error instanceof Error}`);
      win.target.onunhandledrejection = (event) => void seen.push(`rejection:${event.reason}`);
      return 'sdk';
    },
    whenIdle: (run) => { idle = run; },
  });
  return { ...win, seen, monitor, starts: () => starts, idle: () => idle() };
}

test('без помилок SDK не завантажується, доки браузер не вільний', async () => {
  const s = setup();
  await tick();
  assert.equal(s.starts(), 0);
  assert.equal(s.monitor.current(), null);
  s.idle();
  await tick();
  assert.equal(s.starts(), 1);
  assert.equal(s.monitor.current(), 'sdk');
});

test('рання помилка й відхилений Promise доходять до SDK: одразу, по порядку, один раз', async () => {
  const s = setup();
  s.throwError('перша');
  s.fire('unhandledrejection', { reason: 'друга' });
  await tick();
  assert.deepEqual(s.seen, ['error:перша:a.js:1:2:true', 'rejection:друга']);
  s.idle();
  await tick();
  assert.equal(s.starts(), 1);
  assert.equal(s.seen.length, 2);
});

test('після завантаження власні слухачі зняті: SDK сам бачить нові помилки, без дублів', async () => {
  const s = setup();
  s.idle();
  await tick();
  s.throwError('пізня');
  await tick();
  assert.deepEqual(s.seen, []);
});

test('SDK не завантажився без мережі: помилка чекає й доходить, коли мережа з\'явилась', async () => {
  const s = setup(1);
  s.throwError('без мережі');
  await tick();
  assert.deepEqual(s.seen, []);
  assert.equal(s.monitor.current(), null);
  s.fire('online');
  await tick();
  assert.deepEqual(s.seen, ['error:без мережі:a.js:1:2:true']);
});

test('load(): збій видно тому, хто викликав; наступний виклик пробує знову', async () => {
  const s = setup(1);
  await assert.rejects(s.monitor.load(), /ChunkLoadError/);
  assert.equal(await s.monitor.load(), 'sdk');
  assert.equal(await s.monitor.load(), 'sdk');
  assert.equal(s.starts(), 2);
});

test('помилка в циклі: у черзі не більше MAX_HELD', async () => {
  const s = setup();
  for (let i = 0; i < MAX_HELD + 30; i += 1) s.throwError(String(i));
  await tick();
  assert.equal(s.seen.length, MAX_HELD);
});

test('обробник, що кинув помилку, не зупиняє решту черги', async () => {
  const win = fakeWindow();
  const seen: unknown[] = [];
  const monitor = createLazyMonitor({
    target: win.target,
    start: async () => {
      win.target.onerror = () => { throw new Error('обробник'); };
      win.target.onunhandledrejection = (event) => void seen.push(event.reason);
      return 'sdk';
    },
    whenIdle: () => {},
  });
  win.throwError('x');
  win.fire('unhandledrejection', { reason: 'y' });
  assert.equal(await monitor.load(), 'sdk');
  assert.deepEqual(seen, ['y']);
});

// Керування екраном застосунку через протокол налагодження Chrome (вбудований браузер у debug-збірці його відкриває).
const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

export async function connect(port) {
  const deadline = Date.now() + 60_000;
  let target;
  while (!target) {
    const list = await fetch(`http://127.0.0.1:${port}/json/list`).then((r) => r.json()).catch(() => []);
    target = list.find((t) => t.type === 'page' && /^https?:\/\/localhost/.test(t.url));
    if (!target && Date.now() > deadline) throw new Error('Застосунок не відкрив екран за 60 с');
    if (!target) await wait(100);
  }
  const socket = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => {
    socket.onopen = resolve;
    socket.onerror = () => reject(new Error('Немає зв’язку з екраном застосунку'));
  });
  const pending = new Map();
  let lastId = 0;
  socket.onmessage = ({ data }) => {
    const { id, result, error } = JSON.parse(data);
    const call = pending.get(id);
    if (!call) return;
    pending.delete(id);
    if (error) call.reject(new Error(error.message));
    else call.resolve(result);
  };
  socket.onclose = () => pending.forEach((call) => call.reject(new Error('Екран застосунку закрився')));

  const send = (method, params = {}) =>
    new Promise((resolve, reject) => {
      if (socket.readyState !== WebSocket.OPEN) return reject(new Error('Екран застосунку закрився'));
      pending.set(++lastId, { resolve, reject });
      socket.send(JSON.stringify({ id: lastId, method, params }));
    });

  /** Виконати функцію на екрані; аргументи — JSON */
  async function run(fn, ...args) {
    const { result, exceptionDetails } = await send('Runtime.evaluate', {
      expression: `(${fn})(...${JSON.stringify(args)})`,
      awaitPromise: true,
      returnByValue: true,
    });
    if (exceptionDetails) throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
    return result.value;
  }

  /** Чекати, доки функція поверне правдиве значення (перехід на іншу сторінку посеред перевірки — не помилка) */
  async function until(what, fn, args = [], timeout = 30_000) {
    const end = Date.now() + timeout;
    for (;;) {
      const value = await run(fn, ...args).catch(() => null);
      if (value) return value;
      if (Date.now() > end) throw new Error(`Не дочекалися за ${timeout / 1000} с: ${what}`);
      await wait(50);
    }
  }

  const seesText = (text, timeout) => until(`«${text}»`, (t) => document.body.innerText.includes(t), [text], timeout);

  /** Натиснути видиму кнопку чи посилання з однією з цих назв. false — жодної немає або її щось закриває. */
  async function tap(...names) {
    const point = await run((wanted) => {
      const label = (el) => (el.getAttribute('aria-label') ?? el.innerText).trim();
      for (const name of wanted) {
        for (const el of document.querySelectorAll('button, a')) {
          if (label(el) !== name || el.disabled || !el.checkVisibility()) continue;
          el.scrollIntoView({ block: 'center', behavior: 'instant' });
          const box = el.getBoundingClientRect();
          const x = box.x + box.width / 2;
          const y = box.y + box.height / 2;
          if (el.contains(document.elementFromPoint(x, y))) return { x, y };
        }
      }
      return null;
    }, names);
    if (!point) return false;
    await click(point);
    return true;
  }

  async function click({ x, y }) {
    for (const type of ['mousePressed', 'mouseReleased']) {
      await send('Input.dispatchMouseEvent', { type, x, y, button: 'left', clickCount: 1 });
    }
  }

  async function mustTap(name) {
    const end = Date.now() + 15_000;
    while (!(await tap(name))) {
      if (Date.now() > end) throw new Error(`Не вдалося натиснути «${name}»`);
      await wait(100);
    }
  }

  async function type(selector, text) {
    await run((s) => document.querySelector(s).focus(), selector);
    await send('Input.insertText', { text });
  }

  /** Дотик пальцем: на відміну від click(), відкриває клавіатуру */
  async function touch(selector) {
    const point = await run((s) => {
      const el = document.querySelector(s);
      el.scrollIntoView({ block: 'center', behavior: 'instant' });
      const box = el.getBoundingClientRect();
      return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
    }, selector);
    await send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [point] });
    await send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  }

  return { run, until, touch, seesText, tap, mustTap, click, type, close: () => socket.close() };
}

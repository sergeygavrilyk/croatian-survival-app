// Сценарій проби на віртуальному Android: node test/scenario.mjs <файл apk>
// Вхід — тестовим акаунтом (E2E_EMAIL, E2E_PASSWORD); екран входу не знімаємо, ім'я на знімках підмінює збірка.
import { mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { connect } from './webview.mjs';

const device = await import(process.env.PROBE_DEVICE ?? './android.mjs');
const OUT = join(import.meta.dirname, '../artifacts');
const LESSON = '/lesson/c0000000-0000-0000-0000-000000000001';
const PHONE = { width: 1080, height: 2340, density: 420 };
const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

rmSync(OUT, { recursive: true, force: true });
mkdirSync(OUT, { recursive: true });
const report = [];
let screen;

async function step(name, body) {
  const from = Date.now();
  try {
    const note = (await body()) ?? '';
    report.push({ name, ok: true, note });
    console.log(`✓ ${name} (${Date.now() - from} мс) ${note}`);
  } catch (error) {
    report.push({ name, ok: false, note: error.message });
    console.log(`✗ ${name}: ${error.message}`);
    try {
      if (!(await screen.run(() => location.pathname === '/login'))) await device.screenshot(join(OUT, 'zbii.png'));
      console.log((await screen.run(() => `${location.pathname}: ${document.body.innerText}`)).slice(0, 600));
    } catch { /* екрана вже немає */ }
    throw error;
  }
}

const shot = async (name) => {
  await wait(700); // анімація появи
  await device.screenshot(join(OUT, `${name}.png`));
};

/** Запуск з нуля; повертає, за скільки мілісекунд з'явився текст */
async function launch(text) {
  const from = Date.now();
  await device.launch();
  screen = await connect(device.port);
  await screen.seesText(text, 60_000);
  return Date.now() - from;
}

/**
 * Закрити, як людина: згорнути й змахнути. Паузу не прибирати: localStorage потрапляє на диск не одразу —
 * у процесу, зупиненого раніше ніж за секунду, остання зміна губиться (IndexedDB — ні).
 */
async function closeApp() {
  device.home();
  await wait(1500);
  device.kill();
}

async function open(path, text) {
  await screen.run((to) => { setTimeout(() => location.assign(to), 0); }, path);
  await screen.until(path, (to) => location.pathname === to && document.readyState === 'complete', [path]);
  await screen.seesText(text);
}

const queue = () =>
  screen.run(() =>
    Object.keys(localStorage)
      .filter((key) => key.startsWith('cs_queue_'))
      .flatMap((key) => JSON.parse(localStorage.getItem(key)).ops.map(({ op_id, kind }) => ({ op_id, kind }))),
  );

/** До цього тексту: «не знаю» / пропустити / перший варіант (як walkThroughLesson в e2e/user.spec.ts) */
async function walkThroughLesson(until) {
  for (let i = 0; i < 200; i++) {
    if (await screen.run((text) => document.body.innerText.includes(text), until)) return;
    const answered =
      (await screen.tap('Не знаю — показати', 'Не можу говорити зараз', 'Пропустити й іти далі', 'Пропустити', 'Не можу слухати зараз — пропустити')) ||
      (await tapFirstChoice());
    await screen.tap('Далі', 'Наступний діалог', 'До вправ');
    // Урок не приймає надто швидких дотиків поспіль (захист від подвійного)
    await wait(answered ? 300 : 500);
  }
  throw new Error(`Урок не дійшов до «${until}»`);
}

async function tapFirstChoice() {
  const point = await screen.run(() => {
    const choice = document.querySelector('[role="group"][aria-label="Варіанти відповіді"] button:not(:disabled)');
    if (!choice) return null;
    choice.scrollIntoView({ block: 'center', behavior: 'instant' });
    const box = choice.getBoundingClientRect();
    return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
  });
  if (point) await screen.click(point);
  return Boolean(point);
}

/** Екран не ширший за телефон, нижню (чи бічну) панель видно всю */
async function checkLayout(withNav) {
  const size = await screen.run((nav) => {
    const box = nav && document.querySelector('nav')?.getBoundingClientRect();
    return {
      width: innerWidth,
      height: innerHeight,
      overflow: document.documentElement.scrollWidth - innerWidth,
      navFits: !nav || (Boolean(box) && box.left >= 0 && box.right <= innerWidth + 1 && box.bottom <= innerHeight + 1),
    };
  }, withNav);
  if (size.overflow > 0) throw new Error(`сторінка ширша за екран ${size.width} на ${size.overflow} px`);
  if (!size.navFits) throw new Error(`панель не вміщається на екрані ${size.width}×${size.height}`);
  return `${size.width}×${size.height}`;
}

async function scenario() {
  let stopVideo;
  let lessonOp;

  await step('Перший запуск: екран входу', async () => {
    device.install(process.argv[2]);
    await device.setScreen(PHONE);
    return `${await launch('Раді вас бачити!')} мс`;
  });

  await step('Google: відкривається системний браузер', async () => {
    await screen.mustTap('Продовжити з Google');
    for (let i = 0; i < 100 && device.isForeground(); i++) await wait(200);
    if (device.isForeground()) throw new Error('застосунок лишився на екрані');
    return device.foregroundApp();
  });

  await step('Google: посилання повертає в застосунок', async () => {
    device.openLink('app.croatiasurvival.probe://auth/confirm?via=google&error=access_denied');
    await screen.seesText('Вхід через Google не завершено');
    for (let i = 0; i < 25 && !device.isForeground(); i++) await wait(200);
    if (!device.isForeground()) throw new Error(`на екрані ${device.foregroundApp()}`);
  });

  await step('Вхід з email', async () => {
    await screen.type('#email', process.env.E2E_EMAIL);
    await screen.type('#password', process.env.E2E_PASSWORD);
    await screen.mustTap('Увійти');
    await screen.seesText('План на сьогодні');
    await shot('01-sohodni');
  });

  await step('Кнопка «Назад» Android', async () => {
    await screen.mustTap('Уроки');
    await screen.seesText('Цього екрана в пробі ще немає');
    device.back();
    await screen.until('повернення на «Сьогодні»', () => location.pathname === '/' && document.body.innerText.includes('План на сьогодні'));
  });

  await step('З мережею: тренажер і урок', async () => {
    await open('/trainer', 'Тренажер');
    await screen.until('тренажер завантажено', () => /слів? на сьогодні|слова на сьогодні|Ви вчите|Тут з’являться/.test(document.body.innerText));
    await shot('02-trenazher');
    await open(LESSON, 'Почати урок');
    await shot('03-urok');
    await wait(2000); // копія уроку дописується
  });

  await step('Без мережі, новий запуск, сеанс прострочений: «Сьогодні»', async () => {
    await screen.run(() => {
      const session = JSON.parse(localStorage.getItem('cs_session'));
      localStorage.setItem('cs_session', JSON.stringify({ ...session, expires_at: Math.floor(Date.now() / 1000) - 3600 }));
    });
    await closeApp();
    device.setOnline(false);
    await wait(2000);
    stopVideo = device.startVideo('bez-merezhi');
    const ms = await launch('План на сьогодні');
    if (await screen.run(() => navigator.onLine)) throw new Error('застосунок не знає, що мережі немає');
    await shot('04-bez-merezhi-sohodni');
    return `${ms} мс`;
  });

  await step('Без мережі: тренажер', async () => {
    await open('/trainer', 'Без інтернету: картки з телефона');
    await shot('05-bez-merezhi-trenazher');
  });

  await step('Без мережі: застосунок закрили посеред вправ — продовжує з того самого місця', async () => {
    await open(LESSON, 'Почати урок');
    await screen.mustTap('Почати урок');
    await walkThroughLesson('Вправа 3 з ');
    await closeApp();
    await launch('План на сьогодні');
    await open(LESSON, 'Ви зупинилися тут: вправи, 3 з ');
    await screen.mustTap('Продовжити');
    await screen.seesText('Вправа 3 з ');
  });

  await step('Без мережі: урок до кінця', async () => {
    await walkThroughLesson('Урок пройдено!');
    await screen.seesText('Прогрес збережемо, щойно з’явиться інтернет');
    await shot('06-bez-merezhi-pidsumok');
  });

  await step('Застосунок закрили після уроку: прогрес на телефоні', async () => {
    await closeApp();
    await launch('План на сьогодні');
    const ops = await queue();
    lessonOp = ops.find((op) => op.kind === 'lesson_completed')?.op_id;
    if (!lessonOp) throw new Error(`у черзі немає уроку: ${ops.map((op) => op.kind).join(', ') || 'порожньо'}`);
    return `у черзі ${ops.length} записів`;
  });

  await step('Мережа з’явилася: прогрес у базі', async () => {
    device.setOnline(true);
    await screen.until('черга відправлена', () => Object.keys(localStorage).filter((k) => k.startsWith('cs_queue_')).every((k) => !JSON.parse(localStorage.getItem(k)).ops.length), [], 90_000);
    const saved = await screen.run(
      async (url, key, id) => {
        const { access_token: token } = JSON.parse(localStorage.getItem('cs_session'));
        const res = await fetch(`${url}/rest/v1/client_ops?select=kind&op_id=eq.${id}`, { headers: { apikey: key, authorization: `Bearer ${token}` } });
        return res.ok ? (await res.json()).length : `HTTP ${res.status}`;
      },
      process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY, lessonOp,
    );
    // Саме дія з цього телефона: тим самим акаунтом водночас може йти E2E сайту
    if (saved !== 1) throw new Error(`урок у базі: ${saved}, а мав бути 1`);
    await shot('07-merezha-ye');
  });
  await stopVideo?.(join(OUT, 'bez-merezhi.mp4'));

  const screens = [
    ['Телефон 360 px', 'tel360', { width: 720, height: 1560, density: 320 }],
    ['Планшет вертикально', 'planshet-v', { width: 1600, height: 2560, density: 320 }],
    ['Планшет горизонтально', 'planshet-h', { width: 1600, height: 2560, density: 320, landscape: true }],
  ];
  for (const [name, file, size] of screens) {
    await step(name, async () => {
      await device.setScreen(size);
      const seen = [];
      for (const [path, text, nav, part] of [['/', 'План на сьогодні', true, 'sohodni'], ['/trainer', 'Тренажер', true, 'trenazher'], [LESSON, 'Почати урок', false, 'urok']]) {
        await open(path, text);
        seen.push(await checkLayout(nav));
        await shot(`08-${file}-${part}`);
      }
      return `${[...new Set(seen)].join(', ')} px`;
    });
  }

  await step('Клавіатура на екрані 360 px не закриває поле', async () => {
    await device.setScreen({ width: 720, height: 1560, density: 320 });
    await open('/', 'Мені потрібно сказати');
    const before = await screen.run(() => visualViewport.height);
    await screen.touch('#say-input');
    for (let i = 0; i < 50 && !device.keyboardShown(); i++) await wait(200);
    if (!device.keyboardShown()) throw new Error('клавіатура не з’явилася');
    await wait(1000);
    await shot('09-klaviatura');
    const field = await screen.run(() => {
      const box = document.querySelector('#say-input').getBoundingClientRect();
      return { top: box.top - visualViewport.offsetTop, bottom: box.bottom - visualViewport.offsetTop, visible: visualViewport.height };
    });
    if (field.visible >= before) throw new Error('екран не поступився клавіатурі місцем: вона лежить поверх сторінки');
    if (field.top < 0 || field.bottom > field.visible) throw new Error(`поле поза видимим місцем: ${Math.round(field.top)}–${Math.round(field.bottom)} з ${Math.round(field.visible)} px`);
    return `видно ${Math.round(field.visible)} px`;
  });

  await step('Застосунок жодного разу не впав', async () => {
    const lines = device.crashes();
    if (lines.length) throw new Error(lines[0]);
  });
}

let failed = false;
try {
  await scenario();
} catch {
  failed = true;
}
const rows = report.map(({ name, ok, note }) => `| ${ok ? '✅' : '❌'} | ${name} | ${note} |`);
writeFileSync(join(OUT, 'summary.md'), ['## Проба на віртуальному Android', '', device.about(), '', '| | Крок | Деталі |', '|---|---|---|', ...rows, ''].join('\n'));
process.exit(failed ? 1 : 0);

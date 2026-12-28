import { test } from 'node:test';
import assert from 'node:assert/strict';
import { deviceBrowser, deviceOs } from './device-details.ts';

const WEBKIT = 'AppleWebKit/605.1.15 (KHTML, like Gecko)';
const BLINK = 'AppleWebKit/537.36 (KHTML, like Gecko)';
const IPHONE = `Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) ${WEBKIT}`;
const MAC = `Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) ${WEBKIT} Version/18.5 Safari/605.1.15`;
const ANDROID = `Mozilla/5.0 (Linux; Android 10; K) ${BLINK}`;
const WINDOWS = `Mozilla/5.0 (Windows NT 10.0; Win64; x64) ${BLINK} Chrome/140.0.0.0 Safari/537.36`;

test('система: телефони, планшети, комп’ютери', () => {
  assert.equal(deviceOs(`${IPHONE} Version/18.5 Mobile/15E148 Safari/604.1`, 5), 'ios');
  assert.equal(deviceOs(`${ANDROID} Chrome/140.0.0.0 Mobile Safari/537.36`, 5), 'android');
  assert.equal(deviceOs(WINDOWS), 'windows');
  assert.equal(deviceOs(`Mozilla/5.0 (X11; CrOS x86_64 14541.0.0) ${BLINK} Chrome/140.0.0.0 Safari/537.36`), 'chromeos');
  assert.equal(deviceOs(`Mozilla/5.0 (X11; Linux x86_64) ${BLINK} Chrome/140.0.0.0 Safari/537.36`), 'linux');
  assert.equal(deviceOs(null), 'other');
});

test('iPad, що називає себе Mac, — за сенсорним екраном; ноутбук Windows із сенсорним екраном — Windows', () => {
  assert.equal(deviceOs(MAC, 5), 'ipados');
  assert.equal(deviceOs(MAC, 0), 'macos');
  assert.equal(deviceOs(MAC, '5'), 'macos'); // не число — не віримо
  assert.equal(deviceOs(MAC), 'macos');
  assert.equal(deviceOs('Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X)'), 'ipados');
  assert.equal(deviceOs(WINDOWS, 10), 'windows');
});

test('браузер: ті, що називають себе Chrome чи Safari, розрізняємо', () => {
  assert.equal(deviceBrowser(`${IPHONE} Version/18.5 Mobile/15E148 Safari/604.1`), 'safari');
  assert.equal(deviceBrowser(`${IPHONE} CriOS/140.0.0.0 Mobile/15E148 Safari/604.1`), 'chrome');
  assert.equal(deviceBrowser(`${IPHONE} FxiOS/140.0 Mobile/15E148 Safari/605.1.15`), 'firefox');
  assert.equal(deviceBrowser(MAC), 'safari');
  assert.equal(deviceBrowser(WINDOWS), 'chrome');
  assert.equal(deviceBrowser(`${WINDOWS} Edg/140.0.0.0`), 'edge');
  assert.equal(deviceBrowser(`${ANDROID} Chrome/140.0.0.0 Mobile Safari/537.36 EdgA/140.0.0.0`), 'edge');
  assert.equal(deviceBrowser(`${WINDOWS} OPR/120.0.0.0`), 'opera');
  assert.equal(deviceBrowser(`${ANDROID} SamsungBrowser/28.0 Chrome/130.0.0.0 Mobile Safari/537.36`), 'samsung');
  assert.equal(deviceBrowser('Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:140.0) Gecko/20100101 Firefox/140.0'), 'firefox');
  assert.equal(deviceBrowser(''), 'other');
});

test('застосунок з іконки на iPhone — safari; браузер усередині іншого застосунку — in_app', () => {
  assert.equal(deviceBrowser(`${IPHONE} Mobile/15E148`), 'safari');
  assert.equal(deviceBrowser(`${IPHONE} Mobile/15E148 Instagram 350.0.0.0`), 'in_app');
  assert.equal(deviceBrowser(`Mozilla/5.0 (Linux; Android 14; Pixel 8; wv) ${BLINK} Version/4.0 Chrome/140.0.0.0 Mobile Safari/537.36`), 'in_app');
});

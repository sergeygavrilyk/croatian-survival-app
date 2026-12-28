// Віртуальний Android через adb: запуск, мережа, розмір екрана, знімки, відео.
import { execFileSync, spawn } from 'node:child_process';
import { writeFileSync } from 'node:fs';

const PACKAGE = 'app.croatiasurvival.probe';
const PORT = 9222;
const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const adb = (...args) => execFileSync('adb', args, { encoding: 'utf8', maxBuffer: 1 << 26 }).trim();
const shell = (command) => adb('shell', command);

export const port = PORT;

export function install(apk) {
  adb('install', '-r', apk);
  shell('settings put system accelerometer_rotation 0');
  shell('settings put secure show_ime_with_hard_keyboard 1');
}

/** Запустити й відкрити канал до екрана застосунку */
export async function launch() {
  shell(`am start -W -n ${PACKAGE}/.MainActivity`);
  for (let i = 0; i < 100; i++) {
    const pid = shell(`pidof ${PACKAGE} || true`);
    if (pid && shell('cat /proc/net/unix').includes(`webview_devtools_remote_${pid}`)) {
      adb('forward', `tcp:${PORT}`, `localabstract:webview_devtools_remote_${pid}`);
      return;
    }
    await wait(100);
  }
  throw new Error('Застосунок не запустився');
}

export const kill = () => shell(`am force-stop ${PACKAGE}`);
export const home = () => shell('input keyevent KEYCODE_HOME');
export const back = () => shell('input keyevent KEYCODE_BACK');
export const openLink = (url) => shell(`am start -W -a android.intent.action.VIEW -d '${url}' ${PACKAGE}`);

export function setOnline(online) {
  shell(`cmd connectivity airplane-mode ${online ? 'disable' : 'enable'}`);
}

/** Який застосунок зараз на екрані */
export function foregroundApp() {
  return /ResumedActivity:.* ([\w.]+)\/\S+/.exec(shell('dumpsys activity activities'))?.[1] ?? '';
}
export const keyboardShown = () => shell('dumpsys input_method').includes('mInputShown=true');
export const isForeground = () => foregroundApp() === PACKAGE;

export async function setScreen({ width, height, density, landscape = false }) {
  shell(`wm size ${width}x${height}`);
  shell(`wm density ${density}`);
  // Нахил — від природного положення: у вертикального екрана горизонтальне — 1
  shell(`settings put system user_rotation ${landscape ? 1 : 0}`);
  await wait(3000);
}

export function screenshot(file) {
  writeFileSync(file, execFileSync('adb', ['exec-out', 'screencap', '-p'], { maxBuffer: 1 << 27 }));
}

export function startVideo(name) {
  const remote = `/sdcard/${name}.mp4`;
  const recorder = spawn('adb', ['shell', 'screenrecord', '--time-limit', '180', '--bit-rate', '3000000', remote], { stdio: 'ignore' });
  const finished = new Promise((resolve) => recorder.on('exit', resolve));
  return async (file) => {
    shell('pkill -INT screenrecord || true');
    await finished;
    await wait(1000);
    adb('pull', remote, file);
  };
}

/** Збої застосунку з журналу системи */
export function crashes() {
  return shell('logcat -b crash -d').split('\n').filter((line) => line.includes(PACKAGE));
}

export function about() {
  const webview = /Current WebView package.*?: \(([^)]+)\)/.exec(shell('dumpsys webviewupdate'))?.[1] ?? '?';
  return `Android ${shell('getprop ro.build.version.release')}, вбудований браузер ${webview}`;
}

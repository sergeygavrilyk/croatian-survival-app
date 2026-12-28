// Дописує в щойно створений Android-проєкт (cap add android) те, чого немає в шаблоні Capacitor.
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const root = join(import.meta.dirname, '..');
const { appId } = JSON.parse(readFileSync(join(root, 'capacitor.config.json'), 'utf8'));
const file = join(root, 'android/app/src/main/AndroidManifest.xml');
let manifest = readFileSync(file, 'utf8');

function insert(before, text) {
  if (!manifest.includes(before)) throw new Error(`Шаблон Capacitor змінився: у маніфесті немає «${before}»`);
  manifest = manifest.replace(before, text + before);
}

// Повернення з входу через Google (src/deep-link.ts)
insert(
  '</activity>',
  `    <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="${appId}" />
            </intent-filter>
        `,
);
// Без цього дозволу вбудований браузер завжди вважає, що мережа є (navigator.onLine)
insert('</manifest>', '    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />\n');

writeFileSync(file, manifest);

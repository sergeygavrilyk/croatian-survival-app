// Чи потрібен PR віртуальний Android: git diff --name-only … | node needs-android.mjs → true / false.
// Збірка екранів іде завжди; Android — коли змінилося те, що в застосунку поводиться інакше, ніж на сайті:
// офлайн і сховище телефона, вхід, а також самі екрани, які проходить test/scenario.mjs.
import { readFileSync } from 'node:fs';

const WATCHED = [
  /^mobile\//,
  /^\.github\/workflows\/mobile\.yml$/,
  // Вхід
  /^app\/login\//, /^components\/AuthShell/, /^lib\/(auth|session-user)\b/,
  // «Сьогодні», тренажер, урок
  /^app\/(page|trainer\/page|\(main\)\/lesson\/.*)\.tsx$/,
  /^components\/(Today|PlanCard|AppShell|FlashcardTrainer|WriteTrainer|Trainer|lesson\/|story\/|ui\/BottomNav)/,
  /^lib\/(today|day-plan|trainer-deck|lesson-(content|flow|place)|story-data|navigation)\b/,
  // Офлайн, черга, запис прогресу
  /offline/i,
  /^app\/actions\/(progress|srs|offline.*)\.ts$/,
  /^lib\/(learning|progress-write|server-context|phone-backup)/,
  // React, Supabase
  /^package(-lock)?\.json$/,
];
const isTest = (file) => /\.test\.ts$|^e2e\//.test(file);

const files = readFileSync(0, 'utf8').split('\n').filter(Boolean);
console.log(files.some((file) => !isTest(file) && WATCHED.some((pattern) => pattern.test(file))));

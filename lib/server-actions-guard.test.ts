import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

// Номер server action = ключ + файл + ім'я (lib/server-action-key.ts). Сторінка, відкрита до оновлення, викликає старі
// номери, тому дію не можна просто перейменувати, перенести чи прибрати: спершу додаємо нову, а стара лишається
// ще на один випуск. Нову дію — дописати сюди; прибрану — викреслити в наступному випуску.
// Так само зі зміною параметрів: нова версія має приймати виклик зі старими.
const DIR = join(import.meta.dirname, '..', 'app', 'actions');
const ACTIONS: Record<string, string[]> = {
  'adult-content.ts': ['setAdultContent'],
  'analytics.ts': ['trackEvent'],
  'assessment.ts': ['moveToLevel', 'submitAssessment'],
  'chat.ts': ['saveChatMessage', 'startConversation'],
  'dictionary.ts': ['saveDictionaryWord'],
  'goals.ts': ['setMainGoal'],
  'interference.ts': ['answerTypicalError'],
  'learning-settings.ts': ['setDailyGoal', 'setGoals', 'setLevel'],
  'mascot.ts': ['setMascot'],
  'mistakes.ts': ['rateMistake'],
  'offline-sync.ts': ['syncOfflineOps'],
  'offline.ts': ['getOfflinePlan'],
  'onboarding.ts': ['completeOnboarding', 'getPlacementTest', 'submitPlacement'],
  'progress.ts': ['completeLesson'],
  'reading.ts': ['completeReading', 'saveReadingWord'],
  'report.ts': ['sendReport', 'setReportStatus'],
  'restart.ts': ['restartProgress', 'undoProgressRestart'],
  'roleplay.ts': ['finishRoleplay', 'sendRoleplayMessage', 'startRoleplay'],
  'speaking.ts': ['finishSpeakingSession', 'recordSpeakingAttempt', 'startSpeakingSession'],
  'srs.ts': ['rateFlashcard'],
  'translate.ts': ['quickTranslateToCroatian'],
  'writing.ts': ['recordWritingAttempt'],
};

test('server actions не зникають і не змінюють імен: їх викликають сторінки, відкриті до оновлення сайту', () => {
  const found: Record<string, string[]> = {};
  for (const file of readdirSync(DIR).filter((f) => f.endsWith('.ts')).sort()) {
    const src = readFileSync(join(DIR, file), 'utf8');
    found[file] = [...src.matchAll(/^export (?:async function|const) (\w+)/gm)].map((m) => m[1]).sort();
  }
  assert.deepEqual(found, ACTIONS);
});

test('ключ дій задано в next.config.ts до збірки', () => {
  const config = readFileSync(join(import.meta.dirname, '..', 'next.config.ts'), 'utf8');
  assert.match(config, /process\.env\.NEXT_SERVER_ACTIONS_ENCRYPTION_KEY = actionKey/);
  // у код іде лише «є / немає», а не сам ключ
  assert.match(config, /SERVER_ACTION_KEY: actionKey \? "fixed" : "random"/);
});

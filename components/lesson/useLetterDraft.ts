'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import { nowMs } from '@/lib/clock';
import { clearLetterDraft, draftKey, readLetterDraft, saveLetterDraft, type LetterDraft } from '@/lib/letter-draft';
import { currentUserId } from '@/lib/offline-client';
import { browserStorage, readOfflineRaw } from '@/lib/offline-copy';

/** Пауза після останньої літери, після якої чернетка йде в сховище */
const SAVE_DELAY_MS = 400;

/** Чернетка, з якою відкрили вправу (або null). Вправу показуємо лише після дії людини — сервер її не малює. */
export function useSavedLetter(exerciseId: string, steps: number): LetterDraft | null {
  const [draft] = useState(() => {
    const userId = currentUserId();
    return userId ? readLetterDraft(readOfflineRaw(browserStorage(), draftKey(userId)), exerciseId, steps, nowMs()) : null;
  });
  return draft;
}

/**
 * Зберігати чернетку: за мить після зміни, а коли сторінку ховають чи закривають — одразу.
 * Повертає `close`: лист закінчено — дописати останнє й отримати функцію, яка прибере чернетку, коли текст уже в базі.
 */
export function useKeepLetter(exerciseId: string, { parts, step, reached, helped }: LetterDraft): () => () => void {
  const unsaved = useRef<LetterDraft | null>(null);
  const flush = useCallback(() => {
    if (!unsaved.current) return;
    saveLetterDraft(browserStorage(), currentUserId(), exerciseId, unsaved.current, nowMs());
    unsaved.current = null;
  }, [exerciseId]);

  useEffect(() => {
    unsaved.current = { parts, step, reached, helped };
    const timer = setTimeout(flush, SAVE_DELAY_MS);
    return () => clearTimeout(timer);
  }, [parts, step, reached, helped, flush]);

  useEffect(() => {
    // iPhone і Android не завжди повідомляють про закриття: останній надійний сигнал — сторінку сховано
    document.addEventListener('visibilitychange', flush);
    window.addEventListener('pagehide', flush);
    return () => {
      document.removeEventListener('visibilitychange', flush);
      window.removeEventListener('pagehide', flush);
      flush();
    };
  }, [flush]);

  return useCallback(() => {
    flush();
    const [userId, closedAt] = [currentUserId(), nowMs()];
    return () => clearLetterDraft(browserStorage(), userId, exerciseId, closedAt);
  }, [exerciseId, flush]);
}

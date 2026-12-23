'use client';

import { useCallback, useEffect, useState } from 'react';
import { useOnline } from '@/components/useOnline';
import { createDialogueStore, dialogueUrl, type DialogueTurn } from '@/lib/dialogue-lines';

/** Діалоги цього візиту — спільні для списку (завантаження наперед) і відкритого діалогу. */
export const dialogueStore = createDialogueStore(async (id) => {
  const res = await fetch(dialogueUrl(id), { credentials: 'same-origin' });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json();
});

/** Репліки відкритого діалогу. `initial` — їх уже надіслав сервер (діалог відкрито за посиланням). */
export function useDialogueTurns(id: string, initial: DialogueTurn[] | null): { turns: DialogueTurn[] | null; failed: boolean; retry: () => void } {
  const online = useOnline();
  const [attempt, setAttempt] = useState(0);
  const [result, setResult] = useState<{ id: string; turns: DialogueTurn[] | null } | null>(null);
  const turns = initial ?? dialogueStore.peek(id) ?? (result?.id === id ? result.turns : null);
  const missing = turns === null;

  // Повтор — кнопкою або сам, щойно повернулася мережа
  useEffect(() => {
    if (!missing) return;
    let current = true;
    dialogueStore.get(id).then(
      (loaded) => current && setResult({ id, turns: loaded }),
      () => current && setResult({ id, turns: null }),
    );
    return () => {
      current = false;
    };
  }, [id, missing, attempt, online]);

  const retry = useCallback(() => {
    setResult(null);
    setAttempt((n) => n + 1);
  }, []);

  return { turns, failed: missing && result?.id === id, retry };
}

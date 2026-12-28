'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import { playCroatian, stopCroatianAudio } from '@/utils/speech';

/**
 * Озвучення кількох реплік поспіль: репліка → пауза → наступна. Один звук на всю сторінку (utils/speech.ts), тож
 * новий звук чи мікрофон зупиняє й це. Пішли з екрана — тиша.
 */
export function useScriptPlayer(lines: readonly string[]) {
  const [line, setLine] = useState<number | null>(null); // репліка, що звучить
  const [failed, setFailed] = useState(false);
  const timerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const runRef = useRef(0); // номер прослуховування: стара черга реплік не продовжується після «Стоп»

  const halt = useCallback(() => {
    runRef.current += 1;
    if (timerRef.current) clearTimeout(timerRef.current);
    stopCroatianAudio();
  }, []);
  useEffect(() => halt, [halt]);

  const stop = useCallback(() => {
    halt();
    setLine(null);
  }, [halt]);

  const play = ({ pauseMs, rate }: { pauseMs: number; rate?: number }) => {
    halt();
    setFailed(false);
    const run = runRef.current;
    const from = (i: number) => {
      if (run !== runRef.current) return;
      if (i >= lines.length) {
        setLine(null);
        return;
      }
      setLine(i);
      playCroatian(lines[i], {
        raw: true,
        rate,
        onEnded: () => {
          if (run === runRef.current) timerRef.current = setTimeout(() => from(i + 1), pauseMs);
        },
        onError: () => {
          if (run !== runRef.current) return;
          setFailed(true);
          setLine(null);
        },
        // звук перебили іншим (▶ біля речення, мікрофон) — запис не «звучить» далі сам
        onStop: () => {
          if (run === runRef.current) setLine(null);
        },
      });
    };
    from(0);
  };

  return { line, playing: line !== null, failed, play, stop };
}

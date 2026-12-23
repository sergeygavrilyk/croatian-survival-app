'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import { speechChunks } from '@/lib/reading';
import { playCroatian, stopCroatianAudio } from '@/utils/speech';

/**
 * Озвучення довгого хорватського тексту шматками (TTS не приймає довгих рядків); toggle під час звучання — «Стоп».
 * Один звук на весь застосунок: 🔊 біля слова або новий ▶ зупиняє читання тексту.
 */
export function usePlayText(text: string): { playing: boolean; toggle: () => void } {
  const [playing, setPlaying] = useState(false);
  const stopRef = useRef(false);

  useEffect(
    () => () => {
      stopRef.current = true;
      stopCroatianAudio();
    },
    [text],
  );

  const toggle = useCallback(() => {
    if (playing) {
      stopRef.current = true;
      stopCroatianAudio();
      setPlaying(false);
      return;
    }
    const chunks = speechChunks(text);
    stopRef.current = false;
    setPlaying(true);
    const next = (i: number) => {
      if (stopRef.current || i >= chunks.length) {
        setPlaying(false);
        return;
      }
      playCroatian(chunks[i], {
        raw: true,
        onEnded: () => next(i + 1),
        onError: () => setPlaying(false),
        onStop: () => {
          stopRef.current = true;
          setPlaying(false);
        },
      });
    };
    next(0);
  }, [playing, text]);

  return { playing, toggle };
}

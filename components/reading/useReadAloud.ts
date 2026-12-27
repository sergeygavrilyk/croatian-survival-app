'use client';

import { useEffect, useRef, useState } from 'react';
import { speechChunks } from '@/lib/reading';
import { playCroatian, stopCroatianAudio } from '@/utils/speech';

/** Озвучення всього тексту шматками (TTS не приймає довгих рядків); повторний виклик — зупинити. */
export function useReadAloud(body: string): { playing: boolean; toggle: () => void } {
  const [playing, setPlaying] = useState(false);
  const stopRef = useRef(false);

  useEffect(
    () => () => {
      stopRef.current = true;
      stopCroatianAudio();
    },
    [body],
  );

  const toggle = () => {
    if (playing) {
      stopRef.current = true;
      stopCroatianAudio();
      setPlaying(false);
      return;
    }
    const chunks = speechChunks(body);
    stopRef.current = false;
    setPlaying(true);
    const next = (i: number) => {
      if (stopRef.current || i >= chunks.length) {
        setPlaying(false);
        return;
      }
      // один звук на весь застосунок: 🔊 біля слова або новий ▶ зупиняє читання тексту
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
  };

  return { playing, toggle };
}

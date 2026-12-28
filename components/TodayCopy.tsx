'use client';

import { useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { canPrefetchNow, savePage } from '@/lib/offline-prefetch-client';
import { renderedAtOf, todayCopyAction } from '@/lib/today-copy';

/** Сторінка спершу відкривається й заспокоюється. */
const START_DELAY_MS = 4000;
/** Показано копію, бо сервер мовчав: скільки разів ще глянути, чи прийшла свіжа сторінка. */
const CHECK_EVERY_MS = 2000;
const MAX_CHECKS = 15;
/** Старша за це сторінка на екрані — найімовірніше, копія. */
const LOOKS_LIKE_COPY_MS = 10_000;

/**
 * Копія «Сьогодні» для роботи без інтернету (lib/today-copy.ts). Нічого не малює, крім позначок для копії й замірів
 * швидкості (components/WebVitals.tsx): коли сервер склав сторінку, скільки це тривало, чи щойно він прокинувся.
 */
export default function TodayCopy({ renderedAt, serverMs, cold }: { renderedAt: number; serverMs: number; cold: boolean }) {
  const router = useRouter();
  useEffect(() => {
    let timer: number;
    let checks = 0;
    let stopped = false;
    const check = async () => {
      if (!canPrefetchNow()) return;
      try {
        const copy = await (await caches.open('pages')).match('/', { ignoreVary: true });
        const action = todayCopyAction(renderedAt, renderedAtOf(await copy?.text()));
        if (stopped) return;
        if (action === 'save') await savePage('/');
        // Людина саме пише в полі — не чіпаємо сторінку
        else if (action === 'show' && !document.activeElement?.matches('input, textarea')) router.refresh();
        else if (checks++ < MAX_CHECKS && Date.now() - renderedAt > LOOKS_LIKE_COPY_MS + START_DELAY_MS) timer = window.setTimeout(check, CHECK_EVERY_MS);
      } catch {
        // мережа пропала чи сховище недоступне — спробуємо наступного разу
      }
    };
    timer = window.setTimeout(check, START_DELAY_MS);
    return () => {
      stopped = true;
      window.clearTimeout(timer);
    };
  }, [renderedAt, router]);

  return <i hidden data-rendered={renderedAt} data-ms={serverMs} data-cold={cold ? 1 : 0} />;
}

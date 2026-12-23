'use client';

import Hr from '@/components/ui/Hr';
import { MASCOT_SCENES, sceneSrc, type MascotSceneName } from '@/lib/mascot';
import { useStoredMascot } from '@/utils/use-stored-mascot';

/**
 * Сцена з талісманом для порожньої сторінки (UI-010): малюнок обраного далматинця й репліка хорватською з перекладом.
 * Стоїть замість іконки в EmptyState (`art`). `audio` — кнопка 🔊 (`<AudioButton />`) зі сторінки, а не звідси:
 * сторінка 404 входить у код кожної сторінки, тож тут — лише найлегше (звичайний img, без озвучення; lib/js-budget.ts).
 */
export default function MascotScene({ scene, audio }: { scene: MascotSceneName; audio?: React.ReactNode }) {
  const kind = useStoredMascot();
  const { hr, ua } = MASCOT_SCENES[scene];
  return (
    <div className="mb-6 flex flex-col items-center">
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src={sceneSrc(scene, kind)} width={288} height={198} alt="" draggable={false} className="h-auto w-72 max-w-full select-none" />
      <div className="relative mt-3 flex min-h-14 items-center gap-1 rounded-card border border-line bg-surface px-5 py-1.5 text-left shadow-sm">
        {/* хвостик хмаринки — до песика */}
        <span aria-hidden="true" className="absolute -top-[7px] left-1/2 size-3 -translate-x-1/2 rotate-45 border-t border-l border-line bg-surface" />
        <div>
          <Hr as="p" className="font-heading text-h3">
            {hr}
          </Hr>
          <p className="text-label font-normal text-ink-muted">{ua}</p>
        </div>
        {audio && <div className="-mr-3.5">{audio}</div>}
      </div>
    </div>
  );
}

'use client';

import { Headphones, WifiOff } from 'lucide-react';
import AudioButton from '@/components/ui/AudioButton';
import { buttonClasses } from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import { useOnline } from '@/components/useOnline';
import { track } from '@/lib/analytics-client';
import { groupBySentence, markLessonReturn, type NativeAudioLink } from '@/lib/native-audio';
import { browserStorage } from '@/lib/offline-copy';
import { stopCroatianAudio } from '@/utils/speech';

/**
 * «Як це звучить у місцевих» під останнім діалогом: речення стандартною (🔊 — наше озвучення) і кнопки
 * «Послухати носія» — запис на сайті правовласника, у новому вікні (DESIGN_SYSTEM §4). Без мережі — підпис замість кнопки.
 */
export default function NativeAudioCard({ lessonId, level, links }: { lessonId: string; level: string | null; links: readonly NativeAudioLink[] }) {
  const online = useOnline();
  if (links.length === 0) return null;
  const sources = [...new Set(links.map((l) => l.source))];

  const onOpen = () => {
    stopCroatianAudio();
    markLessonReturn(browserStorage(), lessonId, Date.now());
    track('native_audio_opened', { lesson_id: lessonId, level: level ?? undefined, source: 'lesson' });
  };

  return (
    <Card className="flex flex-col gap-3 p-4" data-testid="native-audio">
      <h3 className="font-heading text-h3">Як це звучить у місцевих</h3>
      <p className="text-body text-ink-muted">Те саме речення: спершу стандартною хорватською, потім — голосом місцевих.</p>
      {groupBySentence(links).map((group) => (
        <div key={group.hr} className="flex flex-col gap-3">
          <div className="flex items-center gap-2 rounded-control bg-surface-muted py-2 pr-1 pl-3">
            <div className="min-w-0 flex-1">
              <Hr as="p" className="text-body font-semibold break-words">{group.hr}</Hr>
              <p className="text-label font-normal text-ink-muted">{group.ua}</p>
            </div>
            <AudioButton text={group.hr} label="Прослухати стандартною хорватською" />
          </div>
          <ul className="flex flex-col gap-3">
            {group.links.map((link) => (
              <li key={link.url} className="flex flex-wrap items-center justify-between gap-2">
                <div className="min-w-0">
                  <p className="text-body font-semibold">{link.title_ua}</p>
                  <p className="text-label font-normal text-ink-muted">{link.place}</p>
                </div>
                {online ? (
                  <a
                    href={link.url}
                    target="_blank"
                    rel="noopener noreferrer"
                    onClick={onOpen}
                    aria-label={`Послухати носія: ${link.title_ua}, ${link.place} (зовнішній сайт)`}
                    className={buttonClasses('secondary', 'sm', 'min-h-11 shrink-0 px-3')}
                  >
                    <Headphones className="size-4" aria-hidden="true" />
                    Послухати носія
                  </a>
                ) : (
                  <span className="flex min-h-11 shrink-0 items-center gap-2 rounded-control bg-surface-muted px-3 text-label text-ink-muted">
                    <WifiOff className="size-4" aria-hidden="true" />
                    Без мережі
                  </span>
                )}
              </li>
            ))}
          </ul>
        </div>
      ))}
      <p className="text-label font-normal text-ink-muted" aria-live="polite">
        {online
          ? `Відкриється сайт: ${sources.join(', ')}. Прокрутіть до назви міста й натисніть ▶. Потрібен інтернет.`
          : 'Записи відкриються, коли з’явиться інтернет. Урок можна проходити далі.'}
      </p>
    </Card>
  );
}

import Hr from '@/components/ui/Hr';
import type { StoryPicture } from '@/lib/story';
import { cn } from '@/lib/ui';

/**
 * Малюнок історії: підпис і «автор · джерело · ліцензія». Над вправою — `bare`: без підпису, бо він підказав би відповідь.
 * Звичайний img: SVG віддається як є і працює без інтернету (файли public/ — у кеші застосунку).
 */
export default function StoryPictureCard({ picture, bare = false, className }: { picture: StoryPicture; bare?: boolean; className?: string }) {
  return (
    <figure className={cn('overflow-hidden rounded-card border border-line bg-surface', bare && 'mx-auto w-full max-w-72 md:max-w-sm', className)}>
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src={picture.src} alt={picture.alt} width={960} height={640} className="block h-auto w-full" />
      {!bare && (
        <figcaption className="px-4 py-3">
          {picture.title_hr && (
            <Hr as="p" className="font-heading text-body-lg">
              {picture.title_hr}
            </Hr>
          )}
          <p className="text-body text-ink-muted">{picture.title_ua}</p>
          <p className="mt-1 text-caption text-ink-muted">{picture.credit}</p>
        </figcaption>
      )}
    </figure>
  );
}

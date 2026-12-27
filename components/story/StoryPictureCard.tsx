import Hr from '@/components/ui/Hr';
import type { StoryPicture } from '@/lib/story';
import { cn } from '@/lib/ui';

/**
 * Малюнок історії: підпис, «автор · джерело · ліцензія» і посилання на них. Над вправою — `bare`: без підпису, бо він
 * підказав би відповідь; висока картина там зменшується, щоб варіанти відповіді лишались на екрані. Картини не обрізаємо.
 * Звичайний img: SVG — у кеші застосунку, фото — у кеші `lesson-photos` (lib/pwa-cache.ts), тож без інтернету теж є.
 */
export default function StoryPictureCard({ picture, bare = false, className }: { picture: StoryPicture; bare?: boolean; className?: string }) {
  const { width = 960, height = 640, source_url, license_url } = picture;
  const tall = height > width * 0.8;
  return (
    <figure
      className={cn('overflow-hidden rounded-card border border-line bg-surface', bare && (tall ? 'mx-auto w-fit' : 'mx-auto w-full max-w-72 md:max-w-sm'), className)}
    >
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img
        src={picture.src}
        alt={picture.alt}
        width={width}
        height={height}
        className={cn('block h-auto', tall ? cn('mx-auto w-auto max-w-full', bare ? 'max-h-56 md:max-h-64' : 'max-h-[30rem]') : 'w-full')}
      />
      {!bare && (
        <figcaption className="px-4 py-3">
          {picture.title_hr && (
            <Hr as="p" className="font-heading text-body-lg">
              {picture.title_hr}
            </Hr>
          )}
          <p className="text-body text-ink-muted">{picture.title_ua}</p>
          <p className="mt-1 text-caption text-ink-muted">{picture.credit}</p>
          {(source_url || license_url) && (
            <p className="-mb-2 flex flex-wrap gap-x-5 text-caption">
              {source_url && <CreditLink href={source_url}>Джерело</CreditLink>}
              {license_url && <CreditLink href={license_url}>Ліцензія</CreditLink>}
            </p>
          )}
        </figcaption>
      )}
    </figure>
  );
}

function CreditLink({ href, children }: { href: string; children: string }) {
  return (
    <a href={href} target="_blank" rel="noopener noreferrer" className="inline-flex min-h-11 items-center text-primary underline underline-offset-2">
      {children}
      <span className="sr-only"> (відкриється в новій вкладці)</span>
    </a>
  );
}

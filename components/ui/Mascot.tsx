'use client';

import { mascotInfo, type MascotKind } from '@/lib/mascot';
import { cn } from '@/lib/ui';

/**
 * Талісман-далматинець (Pjegica, Šime або Točka — вибір у профілі). Малюнок SVG 200×200 з прозорим фоном.
 * hello — легенько хитає головою двічі (вітання); pop — «вискакує» (святковий екран). Із «Зменшити рух» — стоїть.
 * Без alt — декоративний (поруч є текст); SVG маленький, віддається як є й працює офлайн.
 */
export default function Mascot({
  kind,
  size = 64,
  alt = '',
  hello,
  pop,
  className,
}: {
  kind: MascotKind | null | undefined;
  size?: number;
  alt?: string;
  hello?: boolean;
  pop?: boolean;
  className?: string;
}) {
  const m = mascotInfo(kind);
  return (
    // Звичайний img: SVG маленький і віддається як є, next/image лише додавав ~6 КБ коду кожній сторінці з талісманом
    // eslint-disable-next-line @next/next/no-img-element
    <img
      src={m.src}
      width={size}
      height={size}
      alt={alt}
      draggable={false}
      className={cn('shrink-0 select-none', hello && 'origin-bottom animate-hello', pop && 'animate-pop', className)}
    />
  );
}

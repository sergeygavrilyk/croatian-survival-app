import { iconArt, topicArt } from '@/lib/topic-art';
import { cn } from '@/lib/ui';

/**
 * Значок теми модуля, ситуації чи мети: малюнок (lib/topic-art.ts) або емодзі, якщо малюнка немає. Декоративний — назва завжди поруч.
 * `level` — лише для тем модулів: рівень без малюнків лишається з емодзі. Ситуації й мети — без `level`.
 * Розмір — від розміру шрифту плитки (`text-3xl` тощо): малюнок трохи більший за емодзі, бо має тонкі деталі.
 */
export default function TopicIcon({ level, icon, className }: { level?: string | null; icon: string; className?: string }) {
  const src = level === undefined ? iconArt(icon) : topicArt(level, icon);
  if (!src) return icon;
  return (
    // eslint-disable-next-line @next/next/no-img-element
    <img src={src} width={64} height={64} alt="" draggable={false} className={cn('shrink-0 select-none', className ?? 'size-[1.45em]')} />
  );
}

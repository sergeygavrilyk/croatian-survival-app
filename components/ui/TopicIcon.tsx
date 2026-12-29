import { topicArt } from '@/lib/topic-art';
import { cn } from '@/lib/ui';

/**
 * Значок теми модуля: малюнок (lib/topic-art.ts) або емодзі, якщо малюнка немає. Декоративний — назва теми завжди поруч.
 * Розмір — від розміру шрифту плитки (`text-3xl` тощо): малюнок трохи більший за емодзі, бо має тонкі деталі.
 */
export default function TopicIcon({ level, icon, className }: { level: string | null | undefined; icon: string; className?: string }) {
  const src = topicArt(level, icon);
  if (!src) return icon;
  return (
    // eslint-disable-next-line @next/next/no-img-element
    <img src={src} width={64} height={64} alt="" draggable={false} className={cn('shrink-0 select-none', className ?? 'size-[1.45em]')} />
  );
}

import Link from 'next/link';
import { ChevronRight } from 'lucide-react';
import TopicIcon from './TopicIcon';
import { cn } from '@/lib/ui';

/**
 * Рядок ситуації в картці групи: знак, назва, кількість (docs/DESIGN_SYSTEM.md §9.4). Уся ширина — посилання.
 * Плитка знака — на світлому фоні кольору рівня (`tileClassName`, §3.4). Картку (`Card` з `p-0 overflow-hidden`) дає сторінка.
 */
export default function ScenarioRow({
  emoji,
  title,
  meta,
  href,
  tileClassName,
}: {
  emoji: string;
  title: string;
  /** Напр. «9 фраз · 1 діалог» */
  meta?: string;
  href: string;
  /** Фон плитки знака, напр. levelStyle('A0').soft; за замовчуванням нейтральний */
  tileClassName?: string;
}) {
  return (
    <Link
      href={href}
      className="flex min-h-14 items-center gap-3 px-4 py-2.5 transition-colors duration-150 hover:bg-surface-muted focus-visible:-outline-offset-2"
    >
      <span
        aria-hidden="true"
        className={cn('flex size-11 shrink-0 items-center justify-center rounded-card text-2xl leading-none', tileClassName ?? 'bg-surface-muted')}
      >
        <TopicIcon icon={emoji} />
      </span>
      <span className="min-w-0 flex-1">
        <span className="block font-heading text-body-lg font-semibold">{title}</span>
        {meta && <span className="block text-label font-normal text-ink-muted">{meta}</span>}
      </span>
      <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
    </Link>
  );
}

'use client';

import { useState } from 'react';
import { levelStyle } from '@/lib/levels';
import { WORD_CATEGORIES, type WordCategory } from '@/lib/lexeme-labels';
import { cn } from '@/lib/ui';
import Button from '@/components/ui/Button';
import Sheet from '@/components/ui/Sheet';
import Skeleton from '@/components/ui/Skeleton';

function Chip({ active, activeClassName, onClick, children }: { active: boolean; activeClassName?: string; onClick: () => void; children: React.ReactNode }) {
  return (
    <button
      type="button"
      aria-pressed={active}
      onClick={onClick}
      className={cn(
        'flex min-h-11 items-center rounded-full border px-4 text-label transition-colors duration-150',
        active ? cn('border-transparent', activeClassName ?? 'bg-primary text-white') : 'border-line bg-surface text-ink-muted hover:text-ink',
      )}
    >
      {children}
    </button>
  );
}

/** Панель «Фільтри» словника (UI-008): рівень і категорія; список змінюється лише після «Показати слова». */
export default function DictionaryFilters({
  level,
  category,
  levels,
  onApply,
  onClose,
}: {
  level: string;
  category: WordCategory;
  /** Рівні, у яких є слова; null — ще завантажуються */
  levels: readonly string[] | null;
  onApply: (level: string, category: WordCategory) => void;
  onClose: () => void;
}) {
  const [draftLevel, setDraftLevel] = useState(level);
  const [draftCategory, setDraftCategory] = useState(category);
  return (
    <Sheet title="Фільтри" onClose={onClose}>
      <div role="group" aria-labelledby="filter-level">
        <h3 id="filter-level" className="mb-2 text-label">
          Рівень слів
        </h3>
        {levels === null ? (
          <Skeleton className="h-11 rounded-full" />
        ) : (
          <div className="flex flex-wrap gap-2">
            {['ALL', ...levels].map((l) => (
              <Chip key={l} active={draftLevel === l} activeClassName={l === 'ALL' ? undefined : levelStyle(l).solid} onClick={() => setDraftLevel(l)}>
                {l === 'ALL' ? 'Усі' : l}
              </Chip>
            ))}
          </div>
        )}
      </div>
      <div role="group" aria-labelledby="filter-category">
        <h3 id="filter-category" className="mb-2 text-label">
          Категорія слів
        </h3>
        <div className="flex flex-wrap gap-2">
          {WORD_CATEGORIES.map((c) => (
            <Chip key={c.id} active={draftCategory === c.id} onClick={() => setDraftCategory(c.id)}>
              {c.label}
            </Chip>
          ))}
        </div>
      </div>
      <div className="flex gap-3">
        <Button
          variant="tertiary"
          onClick={() => {
            setDraftLevel('ALL');
            setDraftCategory('all');
          }}
        >
          Скинути
        </Button>
        <Button className="flex-1" onClick={() => onApply(draftLevel, draftCategory)}>
          Показати слова
        </Button>
      </div>
    </Sheet>
  );
}

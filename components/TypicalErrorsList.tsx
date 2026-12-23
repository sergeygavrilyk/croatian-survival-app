'use client';

import { useState } from 'react';
import { BookCheck, Check, ChevronDown, X } from 'lucide-react';
import AudioButton from '@/components/ui/AudioButton';
import Button from '@/components/ui/Button';
import EmptyState from '@/components/ui/EmptyState';
import TypicalErrorExplanation from '@/components/TypicalErrorExplanation';
import { countUk } from '@/lib/format';
import {
  categoryIcon, categoryLabel, countByCategory, groupByCategory, isSpoken, QUIZ_SIZE, spokenSample, typicalHref, type TypicalError,
} from '@/lib/interference';
import { cn } from '@/lib/ui';

/**
 * «Типові помилки» (§19): спершу пояснення, потім вправа. Картки за категоріями — неправильно → правильно,
 * натиск відкриває правило й приклади. Головна дія — «Перевірити себе» (вибрана категорія або всі).
 */
export default function TypicalErrorsList({ items, initialCategory }: { items: TypicalError[]; initialCategory: string | null }) {
  const [category, setCategory] = useState<string | null>(initialCategory);
  const [full, setFull] = useState<ReadonlySet<string>>(() => new Set());
  // Перша картка вже відкрита: видно, що всередині є пояснення
  const [open, setOpen] = useState<ReadonlySet<string>>(() => new Set(groupByCategory(items, {})[0]?.items.slice(0, 1).map((e) => e.id)));

  if (items.length === 0) {
    return (
      <EmptyState
        icon={<BookCheck className="size-6" aria-hidden="true" />}
        title="Каталог помилок ще порожній"
        text="Тут з’являться типові помилки українців у хорватській: оманливі слова, відмінки, порядок слів."
      />
    );
  }

  const total = category ? items.filter((e) => e.category === category).length : items.length;

  const pick = (next: string | null) => {
    setCategory(next);
    // адреса пам'ятає категорію: «Назад» із вправи повертає до неї
    window.history.replaceState(null, '', typicalHref('list', next));
  };
  const toggle = (id: string) =>
    setOpen((prev) => {
      const next = new Set(prev);
      if (!next.delete(id)) next.add(id);
      return next;
    });

  return (
    <>
      <p className="mb-4 text-body text-ink-muted">
        Помилки, які українці часто роблять у хорватській. Натисніть на картку, щоб побачити пояснення й приклади.
      </p>
      <Button block href={typicalHref('quiz', category)}>
        Перевірити себе · {countUk(Math.min(total, QUIZ_SIZE), ['питання', 'питання', 'питань'])}
      </Button>

      <div className="scroll-row scroll-fade -mx-5 mt-5 flex gap-2 px-5 pb-1" role="group" aria-label="Категорія помилок">
        {[{ category: null as string | null, count: items.length }, ...countByCategory(items)].map((c) => {
          const active = c.category === category;
          return (
            <button
              key={c.category ?? 'all'}
              type="button"
              aria-pressed={active}
              onClick={() => pick(c.category)}
              className={cn(
                'flex min-h-11 shrink-0 items-center gap-1.5 rounded-full border px-3 text-label transition-colors duration-150',
                active ? 'border-primary bg-primary-soft text-primary-ink' : 'border-line bg-surface text-ink-muted hover:text-ink',
              )}
            >
              <span aria-hidden="true">{c.category ? categoryIcon(c.category) : '✨'}</span>
              {c.category ? categoryLabel(c.category) : 'Усі'} · {c.count}
            </button>
          );
        })}
      </div>

      {groupByCategory(items, { only: category, full }).map((group) => (
        <section key={group.category} aria-labelledby={`typical-${group.category}`} className="mt-6">
          <h2 id={`typical-${group.category}`} className="mb-3 flex items-center gap-2 font-heading text-h3">
            <span aria-hidden="true">{categoryIcon(group.category)}</span>
            {categoryLabel(group.category)}
            <span className="text-label text-ink-muted">{group.total}</span>
          </h2>
          <ul className="flex flex-col gap-3">
            {group.items.map((e) => (
              <ErrorRow key={e.id} error={e} open={open.has(e.id)} onToggle={() => toggle(e.id)} />
            ))}
          </ul>
          {group.hidden > 0 && (
            <Button block variant="tertiary" className="mt-2 text-primary-ink" onClick={() => setFull((prev) => new Set(prev).add(group.category))}>
              Показати ще {group.hidden}
            </Button>
          )}
        </section>
      ))}
    </>
  );
}

function ErrorRow({ error, open, onToggle }: { error: TypicalError; open: boolean; onToggle: () => void }) {
  const spoken = isSpoken(error.category);
  // Для вимови й наголосу «неправильно / правильно» — підказка кирилицею: озвучуємо лише саме слово
  const audio = spoken ? spokenSample(error) : error.correct_text;
  const lang = spoken ? undefined : 'hr';
  return (
    <li className="relative rounded-card border border-line bg-surface p-4 shadow-sm">
      <h3>
        {/* after:inset-0 — натискається вся картка; 🔊 і пояснення — над цим шаром */}
        <button
          type="button"
          aria-expanded={open}
          onClick={onToggle}
          className="flex w-full items-start justify-between gap-3 text-left font-heading text-h3 after:absolute after:inset-0 after:rounded-card"
        >
          {error.title_ua}
          <ChevronDown className={cn('size-6 shrink-0 text-ink-muted transition-transform duration-150', open && 'rotate-180')} aria-hidden="true" />
        </button>
      </h3>
      <div className="mt-2 flex flex-col gap-1 text-body">
        <div className="flex items-start gap-2 text-ink-muted">
          <X className="mt-0.5 size-5 shrink-0" aria-hidden="true" />
          <span className="sr-only">Неправильно:</span>
          <span lang={lang} className="min-w-0 flex-1 line-through">{error.incorrect_text}</span>
        </div>
        <div className="flex items-start gap-2">
          <Check className="mt-0.5 size-5 shrink-0 text-success-ink" aria-hidden="true" />
          <span className="sr-only">Правильно:</span>
          <span lang={lang} className="min-w-0 flex-1 font-semibold">{error.correct_text}</span>
          {open && audio && <AudioButton text={audio} label={`Прослухати «${audio}»`} className="relative -my-2.5 -mr-2" />}
        </div>
      </div>
      {open && <TypicalErrorExplanation error={error} className="relative mt-3" />}
    </li>
  );
}

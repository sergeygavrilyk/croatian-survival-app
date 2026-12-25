import { TrendingUp } from 'lucide-react';
import SkillsCard from '@/components/SkillsCard';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import EmptyState from '@/components/ui/EmptyState';
import LevelBadge from '@/components/ui/LevelBadge';
import PageHeader from '@/components/ui/PageHeader';
import { countUk, pluralUk } from '@/lib/format';
import { levelStyle } from '@/lib/levels';
import type { ProgressSummary } from '@/lib/progress';
import type { SkillsOverview } from '@/lib/skill-progress';
import { weekCheer } from '@/lib/today';
import { cn } from '@/lib/ui';

/** «Мій прогрес» (UI-012, 2026-12-23): усі числа й графіки, які раніше стояли на початку «Профілю» (docs/DESIGN_SYSTEM.md §10). */
export default function ProgressView({
  summary,
  skills,
  timeZone,
  progressError,
}: {
  summary: ProgressSummary;
  /** null — не вдалося завантажити */
  skills: SkillsOverview | null;
  timeZone: string;
  progressError: boolean;
}) {
  const empty = summary.inLearning === 0 && summary.lessonsCompleted === 0;
  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <PageHeader title="Мій прогрес" backHref="/profile" />
      <main className="mx-auto flex max-w-2xl flex-col gap-4 px-5 pt-4">
        {progressError && (
          <p role="alert" className="rounded-card border border-warning-line bg-warning-soft p-4 text-body text-warning-ink">
            Частину даних не вдалося завантажити. Оновіть сторінку.
          </p>
        )}
        {/* Тест чи перевірку можна пройти й до першого уроку */}
        {empty && !progressError && (skills?.checks || skills?.placement) && <SkillsCard skills={skills} timeZone={timeZone} />}
        {empty && !progressError ? (
          <EmptyState
            icon={<TrendingUp className="size-6" aria-hidden="true" />}
            title="Прогресу ще немає"
            text="Пройдіть перший урок — тут з'являться ваші слова, повторення й активність."
            action={<Button href="/lessons">До уроків</Button>}
          />
        ) : (
          <>
            <div className="grid grid-cols-2 gap-3">
              <StatTile value={summary.lessonsCompleted} label={pluralUk(summary.lessonsCompleted, ['урок пройдено', 'уроки пройдено', 'уроків пройдено'])} />
              <StatTile value={summary.inLearning} label={`${pluralUk(summary.inLearning, ['слово', 'слова', 'слів'])} у повтореннях`} />
              <StatTile value={summary.longTerm} label="знаю надовго" hint="повтор через 3+ тижні" />
              <StatTile
                value={summary.dueNow}
                label="повторити зараз"
                action={summary.dueNow > 0 ? { href: '/trainer', label: 'Повторити' } : undefined}
              />
            </div>
            {skills && <SkillsCard skills={skills} timeZone={timeZone} />}
            <ActivityChart summary={summary} />
            {summary.byLevel.length > 0 && <WordsByLevel byLevel={summary.byLevel} total={summary.inLearning} />}
          </>
        )}
      </main>
    </div>
  );
}

function StatTile({ label, value, hint, action }: { label: string; value: number; hint?: string; action?: { href: string; label: string } }) {
  return (
    <Card className="flex flex-col p-4">
      <p className="font-heading text-h1 tabular-nums">{value.toLocaleString('uk-UA')}</p>
      <p className="text-label font-normal text-ink-muted">{label}</p>
      {hint && <p className="text-caption text-ink-subtle">{hint}</p>}
      {action && (
        <Button href={action.href} size="sm" variant="secondary" className="mt-2 min-h-11 self-start">
          {action.label}
        </Button>
      )}
    </Card>
  );
}

/** Навчання цього тижня, Пн–Нд (уроки, вправи, повторення, читання): одна серія, стовпці ≤ 24 px, підказка при наведенні / фокусі, таблиця для читачів екрана. */
function ActivityChart({ summary }: { summary: ProgressSummary }) {
  const max = Math.max(1, ...summary.activity.map((d) => d.count));
  const peak = summary.activity.reduce((a, b) => (b.count > a.count ? b : a), summary.activity[0]);
  return (
    <Card>
      <h2 className="font-heading text-h3">Навчання цього тижня</h2>
      <p className="text-label font-normal text-ink-muted">
        Уроків, вправ, повторень і текстів: {summary.weekActions} · днів із заняттями: {summary.activeDays}
      </p>
      <p className="mt-1 text-body text-ink-muted">{weekCheer(summary.activeDays)}</p>

      <ul className="mt-4 grid h-36 grid-cols-7 items-end gap-2 border-b border-line" aria-hidden="true">
        {summary.activity.map((d) => {
          const isToday = d.when === 'today';
          const showLabel = d.count > 0 && (d === peak || isToday);
          return (
            <li key={d.date} className="group relative flex h-full flex-col items-center justify-end">
              {showLabel && <span className="mb-1 text-caption tabular-nums text-ink-muted">{d.count}</span>}
              <span
                className="pointer-events-none absolute -top-7 z-10 hidden whitespace-nowrap rounded-control bg-ink px-2 py-1 text-caption text-white group-hover:block"
                role="tooltip"
              >
                {d.label}: {d.count}
              </span>
              <span
                className={cn('w-full max-w-6 rounded-t-[4px]', d.count > 0 ? 'bg-success' : 'bg-transparent')}
                style={{ height: d.count > 0 ? `${Math.max(6, Math.round((d.count / max) * 100))}%` : 0 }}
              />
            </li>
          );
        })}
      </ul>
      <ul className="mt-2 grid grid-cols-7 gap-2" aria-hidden="true">
        {summary.activity.map((d) => (
          <li key={d.date} className={cn('text-center text-caption', d.when === 'today' ? 'font-bold text-ink' : 'text-ink-subtle')}>
            {d.label}
          </li>
        ))}
      </ul>

      {/* sr-only — на обгортці: таблиця ігнорує width: 1px і розтягувала сторінку ширше за телефон */}
      <div className="sr-only">
        <table>
          <caption>Навчальні дії цього тижня: уроки, вправи, повторення, читання</caption>
          <thead>
            <tr>
              <th scope="col">День</th>
              <th scope="col">Дій</th>
            </tr>
          </thead>
          <tbody>
            {summary.activity.map((d) => (
              <tr key={d.date}>
                <th scope="row">
                  {d.label}, {d.date}
                </th>
                <td>{d.when === 'future' ? 'ще попереду' : d.count}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </Card>
  );
}

/** Слова за рівнями CEFR: горизонтальні смуги однієї серії, значення біля кінця смуги. */
function WordsByLevel({ byLevel, total }: { byLevel: ProgressSummary['byLevel']; total: number }) {
  const max = Math.max(1, ...byLevel.map((l) => l.count));
  return (
    <Card>
      <h2 className="font-heading text-h3">Слова за рівнями</h2>
      <p className="text-label font-normal text-ink-muted">{countUk(total, ['слово', 'слова', 'слів'])} у повтореннях</p>
      <ul className="mt-4 flex flex-col gap-3">
        {byLevel.map((l) => (
          <li key={l.level} className="flex items-center gap-3">
            <LevelBadge level={l.level} className="w-10 justify-center" />
            <span className="flex flex-1 items-center gap-2">
              <span
                className={cn('h-3 rounded-r-[4px]', levelStyle(l.level).bar)}
                style={{ width: `${Math.max(2, (l.count / max) * 85)}%` }}
                aria-hidden="true"
              />
              <span className="text-label tabular-nums">{l.count}</span>
            </span>
          </li>
        ))}
      </ul>
    </Card>
  );
}

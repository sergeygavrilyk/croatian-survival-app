import { BookOpen, Check, Forward, Headphones, Layers, MessagesSquare, Mic, PencilLine, SpellCheck, type LucideIcon } from 'lucide-react';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import LevelBadge from '@/components/ui/LevelBadge';
import ProgressBar from '@/components/ui/ProgressBar';
import { SKILL_LABELS, type Skill, type SkillsOverview, type SkillView } from '@/lib/skill-progress';
import { cn } from '@/lib/ui';

const ICONS: Record<Skill, LucideIcon> = {
  listening: Headphones,
  reading: BookOpen,
  speaking: Mic,
  writing: PencilLine,
  interaction: MessagesSquare,
  mediation: Forward,
  vocabulary: Layers,
  grammar: SpellCheck,
};

/**
 * «Мій прогрес» → «Навички» (2026-12-24, docs/DESIGN_SYSTEM.md §10): бал кожної навички з останньої перевірки рівня,
 * слова й граматика — з тесту рівня. Рівень біля навички — лише після фінальної перевірки. Стан — іконкою й числом, не лише кольором (§98).
 */
export default function SkillsCard({ skills, timeZone }: { skills: SkillsOverview; timeZone: string }) {
  const { checks, placement } = skills;
  const date = (iso: string) => new Date(iso).toLocaleDateString('uk-UA', { day: '2-digit', month: '2-digit', year: 'numeric', timeZone });
  const hasLevel = checks?.skills.some((s) => s.level) ?? false;

  return (
    <Card>
      <section aria-labelledby="skills-title">
        <h2 id="skills-title" className="font-heading text-h3">
          Навички
        </h2>
        {checks ? (
          <SkillList title={`За останньою перевіркою рівня, ${date(checks.at)}`} skills={checks.skills} date={date} />
        ) : (
          <p className="mt-2 text-body text-ink-muted">
            Пройдіть перевірку рівня — тут з&apos;являться аудіювання, читання, говоріння, письмо, спілкування й переказ.
          </p>
        )}
        {placement && (
          <div className="mt-5 border-t border-line pt-1">
            <SkillList title={`За тестом рівня, ${date(placement.at)}`} skills={placement.skills} date={date} />
          </div>
        )}
        <Button href="/lessons/tests" variant="secondary" block className="mt-5">
          До перевірок рівня
        </Button>
        {(checks || placement) && (
          <p className="mt-3 text-caption text-ink-muted">
            Це оцінка застосунку за кількома завданнями, а не офіційний сертифікат.
            {checks && !hasLevel && ' Рівень біля навички з’явиться після фінальної перевірки.'}
          </p>
        )}
      </section>
    </Card>
  );
}

function SkillList({ title, skills, date }: { title: string; skills: SkillView[]; date: (iso: string) => string }) {
  return (
    <>
      <p className="mt-2 text-label font-normal text-ink-muted">{title}</p>
      <ul className="mt-3 flex flex-col gap-4" aria-label={title}>
        {skills.map((s) => {
          const Icon = ICONS[s.skill];
          return (
            <li key={s.skill} className="flex items-center gap-3">
              <Icon className="size-5 shrink-0 text-ink-muted" aria-hidden="true" />
              <div className="min-w-0 flex-1">
                <div className="flex items-center gap-2">
                  <span className="text-body">{SKILL_LABELS[s.skill]}</span>
                  {s.level && <LevelBadge level={s.level} />}
                  {s.percent === null ? (
                    <span className="ml-auto text-label font-normal text-ink-muted">ще не перевіряли</span>
                  ) : (
                    <span className={cn('ml-auto flex items-center gap-1 text-label tabular-nums', s.ok ? 'text-success-ink' : 'text-warning-ink')}>
                      {s.ok && <Check className="size-4" strokeWidth={3} aria-hidden="true" />}
                      {`${s.percent}\u00a0%`}
                    </span>
                  )}
                </div>
                {s.percent !== null && (
                  <ProgressBar value={s.percent} label={SKILL_LABELS[s.skill]} className="mt-1.5" barClassName={s.ok ? 'bg-success' : 'bg-warning'} />
                )}
                {s.earlier && <p className="mt-1 text-caption text-ink-muted">перевірка {date(s.earlier)}</p>}
              </div>
            </li>
          );
        })}
      </ul>
    </>
  );
}

import AudioButton from '@/components/ui/AudioButton';
import Card from '@/components/ui/Card';
import Hr from '@/components/ui/Hr';
import type { LevelStyle } from '@/lib/levels';
import { initials, type StoryPerson } from '@/lib/story';
import { cn } from '@/lib/ui';

/** «Хто є хто»: ім'я, фах, роки й чим людина відома. Замість портрета — ініціали кольору рівня. */
export default function StoryPeople({ people, level }: { people: readonly StoryPerson[]; level: LevelStyle }) {
  return (
    <ul className="flex flex-col gap-3 lg:grid lg:grid-cols-2">
      {people.map((p) => (
        <li key={p.name}>
          <Card className="flex h-full items-start gap-3 p-3">
            <span
              aria-hidden="true"
              className={cn('flex size-14 shrink-0 items-center justify-center rounded-control font-heading text-h3', level.soft, level.ink)}
            >
              {initials(p.name)}
            </span>
            <div className="min-w-0 flex-1">
              <Hr as="h3" className="font-heading text-h3 break-words">
                {p.name}
              </Hr>
              <p className="text-label font-normal text-ink-muted">
                <Hr>{p.role_hr}</Hr> — {p.role_ua}, {p.years}
              </p>
              <p className="mt-1 text-body">
                {p.work_hr && (
                  <Hr className="block font-semibold">{p.work_hr}</Hr>
                )}
                {p.work_ua}
              </p>
            </div>
            <AudioButton text={`${p.name}, ${p.role_hr}`} label={`Прослухати «${p.name}»`} />
          </Card>
        </li>
      ))}
    </ul>
  );
}

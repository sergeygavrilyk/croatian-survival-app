'use client';

import { useMemo, useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { Check, ExternalLink, Inbox, RotateCcw, X } from 'lucide-react';
import { setReportStatus } from '@/app/actions/report';
import Button from '@/components/ui/Button';
import Card from '@/components/ui/Card';
import EmptyState from '@/components/ui/EmptyState';
import ErrorState from '@/components/ui/ErrorState';
import { groupReports, REASON_LABELS, TARGET_LABELS, type ReportGroup, type ReportRow, type ReportStatus } from '@/lib/content-reports';
import { countUk } from '@/lib/format';
import { cn } from '@/lib/ui';

const TABS = [
  { closed: false, href: '/admin/reports', label: 'Нові' },
  { closed: true, href: '/admin/reports?closed=1', label: 'Закриті' },
];

const FACTS = [
  { key: 'title', label: 'Де' },
  { key: 'shown', label: 'На екрані' },
  { key: 'answer', label: 'Правильно' },
  { key: 'given', label: 'Людина відповіла' },
] as const;

/** Повідомлення людей для адміністратора: про те саме — разом, найновіші — вгорі; закрити всю групу одним дотиком. */
export default function ReportsView({ reports, closed }: { reports: ReportRow[] | null; closed: boolean }) {
  const router = useRouter();
  const [gone, setGone] = useState<ReadonlySet<string>>(() => new Set());
  const [failed, setFailed] = useState(false);
  const groups = useMemo(() => groupReports((reports ?? []).filter((r) => !gone.has(r.id))), [reports, gone]);
  const count = groups.reduce((n, g) => n + g.reports.length, 0);

  const move = async (group: ReportGroup, status: ReportStatus) => {
    const ids = group.reports.map((r) => r.id);
    setFailed(false);
    if (await setReportStatus(ids, status).catch(() => false)) {
      setGone((prev) => new Set([...prev, ...ids]));
      router.refresh();
    } else setFailed(true);
  };

  return (
    <main className="mx-auto flex max-w-3xl flex-col gap-4 px-4 py-6 sm:px-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="font-heading text-h1">Повідомлення</h1>
        <nav aria-label="Які повідомлення" className="flex gap-1 rounded-control bg-surface-muted p-1">
          {TABS.map((t) => (
            <Link
              key={t.href}
              href={t.href}
              aria-current={t.closed === closed ? 'page' : undefined}
              className={cn('flex min-h-11 items-center rounded-control px-4 text-label', t.closed === closed ? 'bg-surface text-primary-ink shadow-sm' : 'text-ink-muted hover:text-ink')}
            >
              {t.label}
            </Link>
          ))}
        </nav>
      </div>

      {failed && (
        <p role="alert" className="rounded-card border border-danger-line bg-danger-soft p-3 text-body text-danger-ink">
          Не вдалося змінити. Перевірте інтернет і спробуйте ще раз.
        </p>
      )}

      {reports === null ? (
        <ErrorState text="Не вдалося завантажити повідомлення. Оновіть сторінку." onRetry={() => router.refresh()} />
      ) : groups.length === 0 ? (
        <EmptyState
          icon={<Inbox className="size-6" aria-hidden="true" />}
          title={closed ? 'Закритих ще немає' : 'Нових повідомлень немає'}
          text={closed ? 'Тут будуть виправлені й відхилені.' : 'Коли людина натисне «Повідомити про помилку», це з’явиться тут.'}
        />
      ) : (
        <>
          <p className="text-label font-normal text-ink-muted" aria-live="polite">
            {countUk(count, ['повідомлення', 'повідомлення', 'повідомлень'])}
          </p>
          <ul className="flex flex-col gap-3">
            {groups.map((g) => (
              <li key={g.key}>
                <GroupCard group={g} closed={closed} onMove={(status) => move(g, status)} />
              </li>
            ))}
          </ul>
        </>
      )}
    </main>
  );
}

function GroupCard({ group, closed, onMove }: { group: ReportGroup; closed: boolean; onMove: (status: ReportStatus) => Promise<void> }) {
  const [busy, setBusy] = useState(false);
  const { reports } = group;
  const [first] = reports;
  const move = async (status: ReportStatus) => {
    setBusy(true);
    await onMove(status);
    setBusy(false);
  };
  return (
    <Card className="flex flex-col gap-3">
      <p className="text-label text-ink-muted">
        {TARGET_LABELS[first.target]}
        {reports.length > 1 && ` · ${countUk(reports.length, ['повідомлення', 'повідомлення', 'повідомлень'])}`}
        {closed && ` · ${first.status === 'done' ? 'виправлено' : 'відхилено'}`}
      </p>
      <ul className="flex flex-col gap-3">
        {reports.map((r) => (
          <li key={r.id} className="border-l-4 border-primary-soft pl-3">
            <p className="text-body-lg font-semibold">{REASON_LABELS[r.reason]}</p>
            {r.comment && <p className="mt-0.5 text-body break-words whitespace-pre-line">{r.comment}</p>}
            <dl className="mt-1 text-label font-normal break-words text-ink-muted">
              {FACTS.filter((f) => r.context[f.key]).map((f) => (
                <div key={f.key}>
                  <dt className="inline">{f.label}: </dt>
                  <dd className="inline text-ink">{r.context[f.key]}</dd>
                </div>
              ))}
            </dl>
            <p className="mt-1 text-caption text-ink-muted">
              {new Date(r.createdAt).toLocaleString('uk-UA', { dateStyle: 'short', timeStyle: 'short', timeZone: 'Europe/Zagreb' })}
              {r.appVersion && ` · збірка ${r.appVersion}`}
            </p>
          </li>
        ))}
      </ul>
      <div className="flex flex-wrap gap-2">
        {closed ? (
          <Button size="sm" variant="secondary" loading={busy} onClick={() => void move('new')}>
            <RotateCcw className="size-4" aria-hidden="true" />
            Повернути в нові
          </Button>
        ) : (
          <>
            <Button size="sm" loading={busy} onClick={() => void move('done')}>
              <Check className="size-4" aria-hidden="true" />
              Виправлено
            </Button>
            <Button size="sm" variant="secondary" disabled={busy} onClick={() => void move('dismissed')}>
              <X className="size-4" aria-hidden="true" />
              Відхилити
            </Button>
          </>
        )}
        {first.context.path && (
          <Button size="sm" variant="tertiary" href={first.context.path}>
            <ExternalLink className="size-4" aria-hidden="true" />
            Відкрити сторінку
          </Button>
        )}
      </div>
    </Card>
  );
}

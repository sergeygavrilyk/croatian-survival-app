'use client';

import { useState, type ComponentProps } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { Check, ChevronRight, Inbox, KeyRound, LogOut, MessageSquareWarning } from 'lucide-react';
import { clearPageCaches } from '@/lib/offline-prefetch-client';
import { browserStorage, clearHiddenCopies } from '@/lib/offline-copy';
import ReportButton from '@/components/report/ReportButton';
import Card from '@/components/ui/Card';
import Button from '@/components/ui/Button';
import LevelBadge from '@/components/ui/LevelBadge';
import Mascot from '@/components/ui/Mascot';
import Sheet from '@/components/ui/Sheet';
import SwitchRow from '@/components/ui/SwitchRow';
import { DAILY_GOALS, LEARNING_GOALS } from '@/lib/onboarding';
import { countUk, pluralUk } from '@/lib/format';
import type { ProgressSummary } from '@/lib/progress';
import { authErrorUk } from '@/lib/auth';
import { cn } from '@/lib/ui';
import { GoalsSheet, LevelSheet, MinutesSheet } from '@/components/LearningSheets';
import MascotPicker from '@/components/MascotPicker';
import RestartProgress from '@/components/RestartProgress';
import SpeechConsentSection from '@/components/SpeechConsentSection';
import { setMascot as saveMascot } from '@/app/actions/mascot';
import { setAdultContent } from '@/app/actions/adult-content';
import { DEFAULT_MASCOT, MASCOTS, storeMascot, type MascotKind } from '@/lib/mascot';

export interface ProfileData {
  goals: string[];
  dailyGoalMinutes: number | null;
  currentLevel: string | null;
}

interface PlacementData {
  estimated_cefr: string;
  confidence: string;
  recommended_start: string;
  completed_at: string;
}

const CONFIDENCE_LABEL: Record<string, string> = { high: 'надійна', medium: 'приблизна', low: 'ненадійна' };

/** Клієнт Supabase (~70 КБ стиснених) потрібен лише для «Вийти» й зміни пароля — завантажуємо, коли натиснули. */
const loadSupabase = async () => (await import('@/utils/supabase/client')).createClient();

/**
 * Профіль (docs/DESIGN_SYSTEM.md §10; UI-012, 2026-12-23): коротко про прогрес → навчання → налаштування → акаунт.
 * Рядки замість карток на пів екрана; графіки — на «Мій прогрес» (/profile/progress).
 */
export default function ProfileView({
  email,
  name,
  summary,
  progressError,
  profile: initialProfile,
  placement,
  levels,
  mascot: initialMascot,
  mascotAvailable,
  adultContent,
  newReports,
  restart,
}: {
  email: string;
  /** Ім'я для привітання (displayName: з акаунта або частина email) */
  name: string;
  summary: ProgressSummary;
  progressError: boolean;
  profile: ProfileData | null;
  placement: PlacementData | null;
  /** Рівні з опублікованими уроками */
  levels: string[];
  /** Обраний талісман (null — не обрано) */
  mascot: MascotKind | null;
  /** false — у базі ще немає колонки (міграція M18): вибір не показуємо */
  mascotAvailable: boolean;
  /** Перемикач «Показувати контент 18+» (M26); null — колонки ще немає, перемикач не показуємо */
  adultContent: boolean | null;
  /** Адміністратор: скільки нових повідомлень про помилки; null — людина не адміністратор */
  newReports: number | null;
  /** «Почати з початку» (M33); null — функцій у базі ще немає, розділ не показуємо */
  restart: ComponentProps<typeof RestartProgress> | null;
}) {
  const router = useRouter();
  const [message, setMessage] = useState<{ ok: boolean; text: string } | null>(null);
  const [mascot, setMascot] = useState<MascotKind | null>(initialMascot);
  // Збережене в панелі видно в рядку одразу, до відповіді сервера на router.refresh()
  const [profile, setProfile] = useState(initialProfile);
  const [open, setOpen] = useState<'level' | 'minutes' | 'goals' | 'mascot' | null>(null);
  const close = () => setOpen(null);
  const saved = (patch: Partial<ProfileData>) => {
    setProfile((p) => (p ? { ...p, ...patch } : p));
    close();
    router.refresh();
  };
  const empty = summary.inLearning === 0 && summary.lessonsCompleted === 0;

  const logout = async () => {
    try {
      const { error } = await (await loadSupabase()).auth.signOut();
      if (error) throw error; // без мережі сеанс лишається — не вдаємо, що людина вийшла
    } catch {
      setMessage({ ok: false, text: 'Не вдалося вийти. Перевірте інтернет і спробуйте ще раз.' });
      return;
    }
    // збережені для офлайну сторінки (§76) — особисті («Сьогодні», прогрес): на спільному телефоні не лишаємо
    await clearPageCaches().catch(() => {});
    router.push('/login');
    router.refresh();
  };

  const resetPassword = async () => {
    if (!email) return;
    const supabase = await loadSupabase().catch(() => null);
    if (!supabase) {
      setMessage({ ok: false, text: 'Не вдалося надіслати лист. Перевірте інтернет і спробуйте ще раз.' });
      return;
    }
    const { error } = await supabase.auth.resetPasswordForEmail(email, {
      redirectTo: `${window.location.origin}/reset-password`,
    });
    setMessage(error ? { ok: false, text: `Не вдалося надіслати лист. ${authErrorUk(error.message)}` } : { ok: true, text: 'Лист для зміни пароля надіслано на вашу пошту.' });
  };

  const goals = (profile?.goals ?? []).map((g) => LEARNING_GOALS.find((x) => x.key === g)?.label ?? g);
  return (
    <div className="min-h-screen pb-28 lg:pb-10">
      <header className="mx-auto flex max-w-2xl items-center gap-3 px-5 pt-[calc(2rem+env(safe-area-inset-top))] pb-4">
        <Mascot kind={mascot} size={72} />
        <div className="min-w-0">
          <h1 className="font-heading text-h1">Профіль</h1>
          <p className="truncate text-body text-ink-muted">
            <span lang="hr">Bok</span>, {name}!
          </p>
        </div>
      </header>

      <main className="mx-auto flex max-w-2xl flex-col gap-5 px-5">
        {progressError && (
          <p role="alert" className="rounded-card border border-warning-line bg-warning-soft p-4 text-body text-warning-ink">
            Частину даних не вдалося завантажити. Оновіть сторінку.
          </p>
        )}
        {empty && !progressError ? (
          <Card className="flex flex-col items-start gap-3">
            <p className="text-body text-ink-muted">Пройдіть перший урок — тут з&apos;являться ваші слова, уроки й дні занять.</p>
            <Button href="/lessons">До уроків</Button>
          </Card>
        ) : (
          <ShortProgress summary={summary} />
        )}

        <Section id="learning" title="Навчання">
          <PanelRow onClick={() => setOpen('level')} label="Рівень і тест рівня" hint={placement ? placementText(placement) : undefined}>
            {profile?.currentLevel ? <LevelBadge level={profile.currentLevel} /> : 'не обрано'}
          </PanelRow>
          <PanelRow onClick={() => setOpen('minutes')} label="Щоденна ціль">
            {DAILY_GOALS.find((d) => d.minutes === profile?.dailyGoalMinutes)?.label ?? 'не обрано'}
          </PanelRow>
          <PanelRow onClick={() => setOpen('goals')} label="Мета" hint={goals.length > 1 ? `Також: ${goals.slice(1).join(', ')}` : undefined}>
            {goals[0] ?? 'не обрано'}
          </PanelRow>
          {mascotAvailable && (
            <PanelRow onClick={() => setOpen('mascot')} label="Талісман">
              <span lang="hr">{MASCOTS[mascot ?? DEFAULT_MASCOT].name}</span>
            </PanelRow>
          )}
        </Section>

        {/* Перемикачі з'являються за умовою (iPhone, колонка в базі) — без жодного розділ сховано */}
        <Section id="settings" title="Налаштування" className="hidden has-[[role=switch]]:flex">
          <SpeechConsentSection />
          {adultContent !== null && <AdultContentRow initial={adultContent} />}
        </Section>

        <Section id="help" title="Допомога">
          <ReportButton
            about={{ target: 'app' }}
            trigger={(openReport) => (
              <button type="button" aria-haspopup="dialog" onClick={openReport} className={ROW}>
                <MessageSquareWarning className="size-5 shrink-0 text-ink-muted" aria-hidden="true" />
                <span className="min-w-0 flex-1">
                  <span className="block text-body">Написати нам</span>
                  <span className="block text-caption text-ink-muted">Щось не працює або маєте ідею</span>
                </span>
                <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
              </button>
            )}
          />
          {newReports !== null && (
            <Link href="/admin/reports" className={ROW}>
              <Inbox className="size-5 shrink-0 text-ink-muted" aria-hidden="true" />
              <span className="flex-1 text-body">Повідомлення від людей</span>
              <span className={cn('text-label', newReports > 0 ? 'rounded-full bg-primary-soft px-2.5 py-0.5 text-primary-ink' : 'text-ink-muted')}>
                {newReports > 0 ? countUk(newReports, ['нове', 'нові', 'нових']) : 'нових немає'}
              </span>
              <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
            </Link>
          )}
        </Section>

        <Section id="account" title="Акаунт">
          <p className="truncate px-4 py-4 text-body text-ink-muted">{email}</p>
          <button type="button" onClick={() => void resetPassword()} className={ROW}>
            <KeyRound className="size-5 text-ink-muted" aria-hidden="true" />
            <span className="flex-1 text-body">Змінити пароль</span>
            <ChevronRight className="size-5 text-ink-subtle" aria-hidden="true" />
          </button>
          {message && (
            <p role={message.ok ? 'status' : 'alert'} className={cn('px-4 py-3 text-body', message.ok ? 'bg-success-soft text-success-ink' : 'bg-danger-soft text-danger-ink')}>
              {message.text}
            </p>
          )}
          {restart && <RestartProgress {...restart} />}
          <button type="button" onClick={() => void logout()} className={cn(ROW, 'text-danger-ink hover:bg-danger-soft')}>
            <LogOut className="size-5" aria-hidden="true" />
            <span className="flex-1 text-body">Вийти з акаунту</span>
          </button>
        </Section>
      </main>

      {open === 'level' && (
        <LevelSheet level={profile?.currentLevel ?? null} levels={levels} test={placement ? placementText(placement) : null} onSaved={saved} onClose={close} />
      )}
      {open === 'minutes' && <MinutesSheet minutes={profile?.dailyGoalMinutes ?? null} onSaved={saved} onClose={close} />}
      {open === 'goals' && <GoalsSheet goals={profile?.goals ?? []} onSaved={saved} onClose={close} />}
      {open === 'mascot' && <MascotSheet value={mascot} onValue={setMascot} onClose={close} />}
    </div>
  );
}

// ---------------------------------------------------------------- частини
const ROW = 'flex min-h-14 w-full items-center gap-3 px-4 py-2 text-left transition-colors duration-150 hover:bg-surface-muted focus-visible:-outline-offset-2';

function placementText(p: PlacementData): string {
  const date = new Date(p.completed_at).toLocaleDateString('uk-UA');
  return `Тест рівня ${date}: ${p.estimated_cefr}, ${CONFIDENCE_LABEL[p.confidence] ?? p.confidence} оцінка застосунку`;
}

/** Група рядків: назва й одна картка. */
function Section({ id, title, className, children }: { id: string; title: string; className?: string; children: React.ReactNode }) {
  return (
    <section id={id} aria-labelledby={`${id}-title`} className={cn('scroll-mt-6 flex-col gap-2', className ?? 'flex')}>
      <h2 id={`${id}-title`} className="text-label text-ink-muted">
        {title}
      </h2>
      <Card className="divide-y divide-line overflow-hidden p-0">{children}</Card>
    </section>
  );
}

/** Рядок, що відкриває панель знизу: назва, теперішнє значення. */
function PanelRow({ onClick, label, hint, children }: { onClick: () => void; label: string; hint?: string; children: React.ReactNode }) {
  return (
    <button type="button" aria-haspopup="dialog" onClick={onClick} className={ROW}>
      <span className="min-w-0 flex-1">
        <span className="block text-body">{label}</span>
        {hint && <span className="block text-caption text-ink-muted">{hint}</span>}
      </span>
      <span className="max-w-[55%] text-right text-label text-ink-muted">{children}</span>
      <ChevronRight className="size-5 shrink-0 text-ink-subtle" aria-hidden="true" />
    </button>
  );
}

/** Три числа, дні занять за тиждень і вхід до «Мого прогресу». */
function ShortProgress({ summary }: { summary: ProgressSummary }) {
  const numbers = [
    { value: summary.lessonsCompleted, label: pluralUk(summary.lessonsCompleted, ['урок пройдено', 'уроки пройдено', 'уроків пройдено']) },
    { value: summary.inLearning, label: pluralUk(summary.inLearning, ['слово повторюю', 'слова повторюю', 'слів повторюю']) },
    { value: summary.longTerm, label: 'знаю надовго' },
  ];
  return (
    <Card className="flex flex-col p-0">
      <div className="grid grid-cols-3 gap-3 px-4 pt-4">
        {numbers.map((n, i) => (
          <p key={i}>
            <span className="block font-heading text-h1 tabular-nums">{n.value.toLocaleString('uk-UA')}</span>
            <span className="block text-caption text-ink-muted">{n.label}</span>
          </p>
        ))}
      </div>
      <ul aria-label="Дні занять за тиждень" className="flex justify-between px-4 py-4">
        {summary.activity.map((d) => (
          <li key={d.date} className="flex flex-col items-center gap-1">
            <span
              aria-hidden="true"
              className={cn('flex size-7 items-center justify-center rounded-full', d.count > 0 ? 'bg-success text-white' : d.when === 'future' ? 'border border-dashed border-line-strong' : 'border border-field')}
            >
              {d.count > 0 && <Check className="size-4" strokeWidth={3} />}
            </span>
            <span className="text-caption text-ink-muted">{d.label}</span>
            <span className="sr-only">{d.when === 'future' ? 'ще попереду' : d.count > 0 ? 'займалися' : 'без занять'}</span>
          </li>
        ))}
      </ul>
      <Link
        href="/profile/progress"
        className="flex min-h-12 items-center gap-2 rounded-b-card border-t border-line px-4 text-label text-primary-ink transition-colors duration-150 hover:bg-primary-soft focus-visible:-outline-offset-2"
      >
        <span className="flex-1">Мій прогрес докладно</span>
        <ChevronRight className="size-5 shrink-0" aria-hidden="true" />
      </Link>
    </Card>
  );
}

/** Талісман: Pjegica, Šime або Točka (рішення власника 2026-10-20). Зберігається одразу, копія — у браузері. */
function MascotSheet({ value, onValue: setValue, onClose }: { value: MascotKind | null; onValue: (kind: MascotKind | null) => void; onClose: () => void }) {
  const [saving, setSaving] = useState(false);
  const [note, setNote] = useState<{ ok: boolean; text: string } | null>(null);

  const choose = async (kind: MascotKind) => {
    if (kind === value || saving) return;
    const prev = value;
    setValue(kind);
    setSaving(true);
    setNote(null);
    const res = await saveMascot(kind);
    setSaving(false);
    if (res.ok) {
      storeMascot(window.localStorage, kind);
      setNote({ ok: true, text: `Готово! Тепер з вами ${MASCOTS[kind].name}.` });
    } else {
      setValue(prev);
      setNote({ ok: false, text: res.error });
    }
  };

  return (
    <Sheet title="Талісман" onClose={onClose}>
      <p className="text-body text-ink-muted">Вітає на «Сьогодні» й радіє разом з вами після уроку.</p>
      <MascotPicker value={value ?? DEFAULT_MASCOT} onChange={(k) => void choose(k)} disabled={saving} />
      {note && (
        <p role={note.ok ? 'status' : 'alert'} className={cn('text-label', note.ok ? 'text-success-ink' : 'text-danger-ink')}>
          {note.text}
        </p>
      )}
    </Sheet>
  );
}

/**
 * «Показувати контент 18+» (рішення власника 2026-11-13; DESIGN_SYSTEM.md §10): за замовчуванням вимкнено.
 * Увімкнути — лише після підтвердження «мені 18+»; вимкнути — одним натиском. Зберігається одразу (profiles.adult_content).
 */
function AdultContentRow({ initial }: { initial: boolean }) {
  const [enabled, setEnabled] = useState(initial);
  const [confirming, setConfirming] = useState(false);
  const [saving, setSaving] = useState(false);
  const [note, setNote] = useState<{ ok: boolean; text: string } | null>(null);

  const save = async (next: boolean) => {
    setSaving(true);
    setNote(null);
    const res = await setAdultContent(next).catch(() => ({ ok: false as const, error: 'Немає зв’язку. Перевірте інтернет і спробуйте ще раз.' }));
    setSaving(false);
    setConfirming(false);
    if (res.ok) {
      setEnabled(next);
      if (!next) {
        // На телефоні могли лишитися уроки й картки 18+ (§76): прибираємо копії, прогрес — у базі
        clearHiddenCopies(browserStorage());
        await clearPageCaches().catch(() => {});
      }
      setNote({
        ok: true,
        text: next
          ? 'Контент 18+ увімкнено.'
          : 'Контент 18+ приховано. Уроки для роботи без інтернету збережуться знову, коли ви їх відкриєте.',
      });
    } else {
      setNote({ ok: false, text: res.error });
    }
  };

  const toggle = () => {
    if (saving) return;
    if (enabled) void save(false);
    else setConfirming(true);
  };

  return (
    <SwitchRow
      id="adult-title"
      label="Показувати контент 18+"
      hint="Модуль «18+» у кінці B1 і грубі слова (позначка «грубо (18+)»): лайка й образи, щоб розуміти живу мову."
      checked={enabled}
      disabled={saving}
      onToggle={toggle}
    >
      {confirming && (
        <div role="alertdialog" aria-labelledby="adult-confirm" className="flex flex-col gap-3 rounded-card border border-warning-line bg-warning-soft p-4">
          <p id="adult-confirm" className="text-body text-warning-ink">
            Підтвердьте, що вам уже виповнилося 18 років.
          </p>
          <div className="grid grid-cols-2 gap-2">
            <Button variant="tertiary" size="sm" onClick={() => setConfirming(false)} disabled={saving}>
              Скасувати
            </Button>
            <Button size="sm" loading={saving} onClick={() => void save(true)}>
              Так, мені 18+
            </Button>
          </div>
        </div>
      )}
      {note && (
        <p role={note.ok ? 'status' : 'alert'} className={cn('text-label', note.ok ? 'text-success-ink' : 'text-danger-ink')}>
          {note.text}
        </p>
      )}
    </SwitchRow>
  );
}

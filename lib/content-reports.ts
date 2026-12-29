/**
 * «Повідомити про помилку»: про що й чому пише людина. Чиста логіка без бази й браузера; тести — content-reports.test.ts.
 * Переліки мають збігатися з CHECK у міграції M40 (public.content_reports). Запис — lib/content-reports-repo-supabase.ts,
 * кнопка — components/report/ReportButton.tsx, список для адміністратора — /admin/reports.
 */
import { isUuidValue } from './offline-queue.ts';

export const REPORT_TARGETS = ['exercise', 'word', 'phrase', 'dialogue', 'text', 'grammar', 'assessment', 'mistake', 'ai', 'app'] as const;
export type ReportTarget = (typeof REPORT_TARGETS)[number];

export const REPORT_REASONS = ['also_correct', 'translation', 'croatian', 'audio', 'ai_wrong', 'ai_harmful', 'broken', 'idea', 'other'] as const;
export type ReportReason = (typeof REPORT_REASONS)[number];

export const REPORT_COMMENT_MAX = 500;
const CONTEXT_MAX = 400;

export const TARGET_LABELS: Record<ReportTarget, string> = {
  exercise: 'Вправа', word: 'Слово', phrase: 'Фраза', dialogue: 'Діалог', text: 'Текст', grammar: 'Граматика',
  assessment: 'Перевірка рівня', mistake: 'Мої помилки', ai: 'Відповідь AI', app: 'Застосунок',
};

export const REASON_LABELS: Record<ReportReason, string> = {
  also_correct: 'Моя відповідь теж правильна',
  translation: 'Помилка в перекладі',
  croatian: 'Помилка в хорватській',
  audio: 'Звук не той або не працює',
  ai_wrong: 'AI помилився',
  ai_harmful: 'AI написав щось образливе чи небезпечне',
  broken: 'Щось не працює',
  idea: 'Маю ідею',
  other: 'Інше',
};

const CONTENT: readonly ReportReason[] = ['translation', 'croatian', 'audio', 'broken', 'other'];
const ANSWERED: readonly ReportReason[] = ['also_correct', ...CONTENT];
const REASONS_FOR: Record<ReportTarget, readonly ReportReason[]> = {
  exercise: ANSWERED,
  assessment: ANSWERED,
  mistake: ['also_correct', 'ai_wrong', 'ai_harmful', 'croatian', 'broken', 'other'], // пояснення тут пише AI
  word: CONTENT,
  phrase: CONTENT,
  dialogue: CONTENT,
  text: CONTENT,
  grammar: ['croatian', 'translation', 'broken', 'other'],
  ai: ['ai_wrong', 'ai_harmful', 'audio', 'broken', 'other'],
  app: ['broken', 'idea', 'other'],
};

/** Причини для цього виду, найімовірніша — першою. */
export function reportReasons(target: ReportTarget): readonly ReportReason[] {
  return REASONS_FOR[target];
}

/** Без слів людини таке повідомлення нічого не скаже. */
export function commentRequired(target: ReportTarget, reason: ReportReason): boolean {
  return target === 'app' || reason === 'other' || reason === 'idea';
}

/** Що було на екрані — щоб зрозуміти повідомлення без листування. */
export interface ReportContext {
  /** Назва уроку, тексту, діалогу */
  title?: string;
  /** Завдання, слово, репліка */
  shown?: string;
  /** Правильна відповідь */
  answer?: string;
  /** Що відповіла людина */
  given?: string;
  /** Адреса сторінки */
  path?: string;
}
const CONTEXT_KEYS = ['title', 'shown', 'answer', 'given', 'path'] as const;

export interface ContentReport {
  target: ReportTarget;
  targetId: string | null;
  lessonId: string | null;
  reason: ReportReason;
  comment: string | null;
  context: ReportContext;
  appVersion: string | null;
}

const text = (v: unknown, max: number): string | null => (typeof v === 'string' && v.trim() ? v.trim().slice(0, max) : null);

/** Повідомлення з браузера чи черги → перевірене; null — некоректне. Дані з телефона: довіряти їм не можна. */
export function parseReport(input: unknown): ContentReport | null {
  if (!input || typeof input !== 'object' || Array.isArray(input)) return null;
  const r = input as Record<string, unknown>;
  const target = REPORT_TARGETS.find((t) => t === r.target);
  const reason = target && REASONS_FOR[target].find((x) => x === r.reason);
  if (!target || !reason) return null;
  const comment = text(r.comment, REPORT_COMMENT_MAX);
  if (!comment && commentRequired(target, reason)) return null;
  return {
    target,
    targetId: isUuidValue(r.targetId) ? r.targetId : null,
    lessonId: isUuidValue(r.lessonId) ? r.lessonId : null,
    reason,
    comment,
    context: reportContext(r.context),
    appVersion: text(r.appVersion, 40),
  };
}

/** Лише відомі поля й обмежена довжина; адресу адміністратор відкриває посиланням, тож — тільки сторінка нашого сайту. */
export function reportContext(input: unknown): ReportContext {
  const raw = input && typeof input === 'object' ? (input as Record<string, unknown>) : {};
  const context: ReportContext = {};
  for (const key of CONTEXT_KEYS) {
    const value = text(raw[key], CONTEXT_MAX);
    if (value) context[key] = value;
  }
  if (context.path && !isAppPath(context.path)) delete context.path;
  return context;
}

/** Шлях усередині сайту: «//інший-сайт» і «javascript:» — ні. */
export function isAppPath(path: string): boolean {
  return /^\/(?![/\\])[^\s]*$/.test(path);
}

// ---------------------------------------------------------------- список адміністратора
export type ReportStatus = 'new' | 'done' | 'dismissed';
export const isReportStatus = (v: unknown): v is ReportStatus => v === 'new' || v === 'done' || v === 'dismissed';

export interface ReportRow extends ContentReport {
  id: string;
  status: ReportStatus;
  createdAt: string;
}

export interface ReportGroup {
  key: string;
  /** Найновіше — першим */
  reports: ReportRow[];
}

/** Повідомлення про те саме (вправу, слово, репліку) — разом; групи — за найновішим повідомленням. */
export function groupReports(rows: readonly ReportRow[]): ReportGroup[] {
  const groups = new Map<string, ReportRow[]>();
  for (const row of [...rows].sort((a, b) => b.createdAt.localeCompare(a.createdAt))) {
    const about = row.context.shown ?? row.context.title;
    // Листи про застосунок — кожен про своє
    const key = row.target === 'app' ? row.id : `${row.target}:${row.targetId ?? ''}:${about ?? row.id}`;
    groups.set(key, [...(groups.get(key) ?? []), row]);
  }
  return [...groups].map(([key, reports]) => ({ key, reports }));
}

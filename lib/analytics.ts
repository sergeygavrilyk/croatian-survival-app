/**
 * Аналітика навчання (§71–73 ТЗ) — чиста логіка без бази даних і без браузера.
 *
 * Подія складається з назви (лише зі списку §71) і властивостей (§72).
 * Поширені властивості винесені в окремі колонки analytics_events
 * (lesson_id, lexeme_id, level, success, duration_ms…), решта — у jsonb `properties`.
 */
import { isLevelCode } from './levels.ts';

/** Назви подій з §71 (+ тести рівня §60). Додавати нові — лише разом з оновленням docs/ANALYTICS.md. */
export const EVENT_NAMES = [
  'app_open',
  'onboarding_started',
  'onboarding_completed',
  'placement_started',
  'placement_completed',
  'assessment_started',
  'assessment_completed',
  'lesson_started',
  'lesson_completed',
  'exercise_started',
  'exercise_completed',
  'review_started',
  'review_completed',
  'speaking_started',
  'speaking_completed',
  'conversation_started',
  'conversation_completed',
  'reading_started',
  'reading_completed',
  'word_saved',
  'word_mastered',
  'what_to_say_used',
  'what_did_i_hear_used',
  'subscription_started',
  'subscription_cancelled',
  // службові: офлайн без втрат (2026-11-16) — дію покладено в чергу на телефоні / черга відправлена; не навчальні події
  'offline_queued',
  'offline_synced',
  // службові: підказка «Додати на початковий екран» (§76, 2026-11-16) — показано / людина відповіла; не навчальні події
  'install_hint_shown',
  'install_hint_result',
  // службова: сторінки наперед для офлайну (§76, 2026-11-16) — скільки збережено / не вдалося; не навчальна подія
  'offline_prefetched',
  // службова: як браузер відпрацював розпізнавання мовлення (діагностика Safari, 2026-10-21); не навчальна подія
  'speech_diagnostic',
  // службова: швидкість сторінок у реальних користувачів — LCP / INP / CLS (lib/web-vitals.ts); не навчальна подія
  'web_vital',
  // службові: «Почати з початку» і повернення попереднього прогресу (lib/restart.ts); не навчальні події
  'progress_restarted',
  'progress_restored',
  // службова: «Послухати носія» — відкрито запис на зовнішньому сайті (lib/native-audio.ts); не навчальна подія
  'native_audio_opened',
  // службова: «Продовжити» — урок відкрито з місця, де людина зупинилася (lib/lesson-place.ts); не навчальна подія
  'lesson_resumed',
  // службова: людина обрала головну мету (онбординг або «Сьогодні»); не навчальна подія
  'main_goal_chosen',
] as const;

export type EventName = (typeof EVENT_NAMES)[number];

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const MAX_PROPERTIES_BYTES = 4000;

/** Властивості, які клієнт може передати (§72 + кілька службових). */
export interface EventProps {
  session_id?: string;
  level?: string;
  module_id?: string;
  unit_id?: string;
  lesson_id?: string;
  skill?: string;
  lexeme_id?: string;
  exercise_id?: string;
  exercise_type?: string;
  difficulty?: number | string;
  duration_ms?: number;
  success?: boolean;
  attempt?: number;
  source?: string;
  path?: string;
  /** Довільні числа для підсумків (кількість карток, правильних відповідей тощо) */
  count?: number;
  correct_count?: number;
  added_to_review?: number;
  /** Результат перевірки введеного слова: exact / diacritics / typo / wrong */
  verdict?: string;
  /** Ситуації (phrases / conversations) */
  situation?: string;
  phrase_id?: string;
  /** Онбординг і тест рівня */
  goals?: string;
  /** Головна мета (main_goal_chosen, практика під мету) */
  goal?: string;
  /** Практика під мету: ключ діалогу, набору фраз чи тексту (lib/goal-practice.ts) */
  practice?: string;
  daily_goal_minutes?: number;
  self_level?: string;
  estimated_level?: string;
  recommended_start?: string;
  confidence?: string;
  /** Тести рівня (§60): module / mid / final, адреса тесту, частка правильних */
  assessment_kind?: string;
  assessment_slug?: string;
  score?: number;
  /** speech_diagnostic: послідовність подій розпізнавання («st@0 au@120 … end@4100») і платформа */
  speech_trace?: string;
  speech_platform?: string;
  /** «Прослухайте діалог чи оголошення»: скільки разів слухали, чи вмикали «Повільніше» (lib/listening.ts) */
  plays?: number;
  slow_used?: boolean;
  /** «Граматика рівня»: тема, яку тренують (lib/grammar.ts) */
  grammar_topic_id?: string;
  /** Офлайн-черга: вид дії (offline_queued), скільки не прийнято сервером і скільки найдовше чекала (offline_synced);
   *  offline_prefetched: kind — lessons / lessons_situations, count — збережено сторінок, failed — не вдалося */
  kind?: string;
  failed?: number;
  age_ms?: number;
  /** «Словник»: фільтр «Категорія», з якого додали слово (lib/lexeme-labels.ts WORD_CATEGORIES; `all` — без фільтра) */
  category?: string;
  /** web_vital (lib/web-vitals.ts): метрика LCP / INP / CLS, значення (мс; CLS — без одиниць), оцінка good / needs-improvement / poor,
   *  тип переходу (navigate, reload, soft-navigation…) і тип мережі браузера (4g, 3g…, лише Chromium) */
  metric?: string;
  value?: number;
  rating?: string;
  navigation_type?: string;
  effective_type?: string;
  /** web_vital LCP — обставини відкриття (lib/open-context.ts): очікування першого байта й робота сервера (мс), пауза від
   *  попереднього відкриття (хв), перше після оновлення сайту, холодний старт сервера, показано копію з телефона та її вік (хв) */
  ttfb?: number;
  server_ms?: number;
  pause_min?: number;
  after_update?: boolean;
  cold?: boolean;
  from_copy?: boolean;
  copy_age_min?: number;
  /** app_open: чи відкрито з іконки і скільки дотиків бачить екран (надсилає браузер; touch_points — лише щоб упізнати iPad, не зберігаємо);
   *  os і browser визначає сервер (lib/device-details.ts) */
  standalone?: boolean;
  touch_points?: number;
  os?: string;
  browser?: string;
  device?: string;
  app_version?: string;
}

/** Рядок для вставки в public.analytics_events (без user_id — його ставить сервер). */
export interface AnalyticsRow {
  event_name: EventName;
  session_id: string | null;
  lesson_id: string | null;
  lexeme_id: string | null;
  level: string | null;
  success: boolean | null;
  duration_ms: number | null;
  device: string | null;
  app_version: string | null;
  properties: Record<string, unknown>;
  occurred_at: string;
}

export function isEventName(name: unknown): name is EventName {
  return typeof name === 'string' && (EVENT_NAMES as readonly string[]).includes(name);
}

const uuidOrNull = (v: unknown): string | null => (typeof v === 'string' && UUID_RE.test(v) ? v : null);

const shortText = (v: unknown, max = 64): string | null =>
  typeof v === 'string' && v.trim() ? v.trim().slice(0, max) : null;

const nonNegativeInt = (v: unknown, max = 86_400_000): number | null =>
  typeof v === 'number' && Number.isFinite(v) && v >= 0 ? Math.min(Math.round(v), max) : null;

/**
 * Перевіряє і нормалізує подію. Повертає null, якщо подія некоректна —
 * аналітика ніколи не повинна ламати навчання, тому помилки не кидаються.
 */
export function buildAnalyticsRow(name: unknown, props: EventProps = {}, now: Date = new Date()): AnalyticsRow | null {
  if (!isEventName(name)) return null;
  if (props === null || typeof props !== 'object' || Array.isArray(props)) return null;

  const level = isLevelCode(props.level) ? props.level : null;

  // Усе, що не винесено в колонки, — у properties (лише прості значення, з обмеженням розміру)
  const extra: Record<string, unknown> = {};
  const columnKeys = new Set(['session_id', 'lesson_id', 'lexeme_id', 'level', 'success', 'duration_ms', 'device', 'app_version']);
  for (const [key, value] of Object.entries(props)) {
    if (columnKeys.has(key) || value === undefined || value === null) continue;
    if (!/^[a-z][a-z0-9_]{0,39}$/.test(key)) continue;
    if (typeof value === 'string') extra[key] = value.slice(0, 200);
    else if (typeof value === 'number' && Number.isFinite(value)) extra[key] = value;
    else if (typeof value === 'boolean') extra[key] = value;
  }
  if (JSON.stringify(extra).length > MAX_PROPERTIES_BYTES) return null;

  return {
    event_name: name,
    session_id: uuidOrNull(props.session_id),
    lesson_id: uuidOrNull(props.lesson_id),
    lexeme_id: uuidOrNull(props.lexeme_id),
    level,
    success: typeof props.success === 'boolean' ? props.success : null,
    duration_ms: nonNegativeInt(props.duration_ms),
    device: shortText(props.device, 16),
    app_version: shortText(props.app_version, 32),
    properties: extra,
    occurred_at: now.toISOString(),
  };
}

/** Грубий тип пристрою з User-Agent: для аналітики цього достатньо. */
export function deviceFromUserAgent(ua: string | null | undefined): string {
  if (!ua) return 'unknown';
  if (/iPad|Tablet/i.test(ua)) return 'tablet';
  if (/Mobi|Android|iPhone/i.test(ua)) return 'mobile';
  return 'desktop';
}

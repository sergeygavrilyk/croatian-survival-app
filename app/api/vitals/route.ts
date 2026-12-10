import { trackEvent } from '@/lib/learning';
import { optionalLearningContext, withRequestMeta } from '@/lib/server-context';
import { MAX_WEB_VITAL_BODY_BYTES, parseWebVitalBody } from '@/lib/web-vitals';

/**
 * Web Vitals реальних користувачів (LCP / INP / CLS) → подія `web_vital` в analytics_events.
 * Браузер шле `navigator.sendBeacon` (components/WebVitals.tsx): так значення доходять і тоді, коли сторінку закривають.
 * Відповідь завжди 204 — аналітика нічого не ламає; гість, хибне чи завелике тіло — нічого не пишемо.
 */
export async function POST(request: Request) {
  try {
    const length = Number(request.headers.get('content-length') ?? 0);
    if (length > MAX_WEB_VITAL_BODY_BYTES) return noContent();

    const props = parseWebVitalBody(await request.text());
    if (!props) return noContent();

    const ctx = await optionalLearningContext();
    if (!ctx) return noContent();

    await trackEvent(ctx.repo, ctx.userId, 'web_vital', await withRequestMeta(props));
  } catch (error) {
    console.error('Помилка запису Web Vitals:', error);
  }
  return noContent();
}

function noContent() {
  return new Response(null, { status: 204, headers: { 'Cache-Control': 'no-store' } });
}

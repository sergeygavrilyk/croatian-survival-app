import { checkDatabase } from '@/lib/health';

/**
 * Для монітора доступності: сайт і база живі — 200 {"status":"ok"}, база не відповідає — 503 {"status":"error"}.
 * Без входу; причину збою не показуємо.
 */
export const dynamic = 'force-dynamic';

export async function GET() {
  const status = await checkDatabase(process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY);
  return Response.json({ status }, { status: status === 'ok' ? 200 : 503, headers: { 'Cache-Control': 'no-store' } });
}

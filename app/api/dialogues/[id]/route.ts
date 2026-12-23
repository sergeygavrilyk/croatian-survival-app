import { createClient } from '@/utils/supabase/server';
import { isDialogueId } from '@/lib/dialogue-lines';
import { readDialogueTurns } from '@/lib/dialogue-lines-repo-supabase';

/**
 * Репліки одного діалогу «Ситуацій» — коли людина його відкрила (lib/dialogue-lines.ts). Адреса, а не server action:
 * її кешує service worker, і відкритий раз діалог працює без інтернету. Доступ — як у самої сторінки ситуації:
 * лише опубліковане (RLS).
 */
export async function GET(_request: Request, { params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const headers = { 'Cache-Control': 'no-store' };
  if (!isDialogueId(id)) return Response.json({ error: 'not_found' }, { status: 404, headers });
  try {
    const turns = await readDialogueTurns(await createClient(), id);
    if (!turns) return Response.json({ error: 'not_found' }, { status: 404, headers });
    return Response.json({ total: turns.length, turns }, { headers });
  } catch (err) {
    console.error('Репліки діалогу не завантажились:', err instanceof Error ? err.message : err);
    return Response.json({ error: 'failed' }, { status: 500, headers });
  }
}

/**
 * Слово уроку, яке людина вибрала на підсумку, → у повторення на завтра (разом зі словами бази).
 * Без мережі чи коли сервер дав збій — у чергу на телефоні (lib/offline-queue.ts), відправиться само.
 */
import { saveDictionaryWord } from '@/app/actions/dictionary';
import { isBrowserOffline, queuedQuietly, queueProgress } from '@/lib/offline-client';

export type WordSaveResult = 'added' | 'queued' | 'error';

export async function saveLessonWord(lexemeId: string): Promise<WordSaveResult> {
  const at = new Date();
  const queue = () => queueProgress('word_saved', { source: 'dictionary', from: 'lesson', lexeme_id: lexemeId }, at);
  if (isBrowserOffline() && queue()) return 'queued';
  try {
    const res = await saveDictionaryWord(lexemeId, undefined, 'lesson');
    return res.ok || (res.retry && queue()) ? 'added' : 'error';
  } catch (error) {
    if (!queue()) return 'error';
    return queuedQuietly(error) ? 'added' : 'queued';
  }
}

/** Замість lib/ai-gemini.ts: ключ AI — лише на сервері, у застосунку моделі немає (перевірені фрази працюють). */
import { AIError, type AIProvider } from '@/lib/ai-provider';

export function getAIProvider(): AIProvider {
  throw new AIError('not_configured', 'AI — лише на сервері');
}
